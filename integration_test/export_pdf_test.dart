import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/core/pdf/exam_package_pdf.dart';
import 'package:bode1001/core/pdf/exam_paper_pdf.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/domain/exam_header.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:bode1001/features/pdf/exam_paper_data.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart'
    show ScanResult, ScanSuccess, VariantCodeSource, scanImage;
import 'package:opencv_dart/opencv.dart' as cv;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

import 'common/app.dart';

const _count = 40;
const _codes = [101, 102, 103, 104, 105, 106];
const _copies = 10;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-21 journey 1–2, 5 and AC1–AC4: 6 codes × 10 copies of 40 '
      'questions, interleaved, built on the device', (tester) async {
    await pumpBodeApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BodeApp)),
    );
    final repo = container.read(examSetRepositoryProvider);
    final variants = container.read(variantRepositoryProvider);
    // File names of this run only: Download may hold other files.
    final run = DateTime.now().microsecondsSinceEpoch;
    final stem = 'KiemTra${run}_Toan_Lop10';
    final set = await repo.createExamSet(
      title: 'Kiểm tra $run',
      subject: 'Toán',
      grade: 10,
      durationMin: 45,
      questionCount: _count,
    );
    for (var i = 0; i < _count; i++) {
      await repo.addQuestion(
        set.id,
        content: 'Tập nghiệm của bất phương trình 2x − 4 > 0 là (câu $i)',
        options: [
          for (var k = 0; k < 4; k++)
            OptionDraft(content: 'Đáp án $k (câu $i)', isCorrect: k == i % 4),
        ],
      );
    }
    final plan = await variants.planVariants(
      set.id,
      const ShuffleSettings(count: 6, startCode: 101),
    );
    await variants.saveVariants(set.id, plan);
    expect((await repo.getExamSet(set.id))!.published, isFalse);

    container.read(appRouterProvider).go(AppRoutes.examSetQuestions(set.id));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mã đề').first);
    await tester.pumpAndSettle();

    // S12: every code, "Gộp để in", 10 copies, interleaved, answer key.
    await tester.tap(find.byKey(const Key('variantListExport')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('exportCopies')),
        matching: find.byType(TextField),
      ),
      '$_copies',
    );
    await tester.pumpAndSettle();
    await hideKeyboard(tester);
    final create = find.byKey(const Key('exportCreate'));
    await tester.ensureVisible(create);
    await tester.pumpAndSettle();

    final watch = Stopwatch()..start();
    await tester.tap(create);
    final done = find.byKey(const Key('exportDone'));
    var sawProgress = false;
    while (done.evaluate().isEmpty &&
        find.byKey(const Key('exportError')).evaluate().isEmpty &&
        watch.elapsed < const Duration(seconds: 60)) {
      // The screen keeps drawing frames while the isolate works.
      await tester.pump(const Duration(milliseconds: 50));
      sawProgress |= find
          .textContaining(RegExp(r'^Đang tạo \d/6 mã…$'))
          .evaluate()
          .isNotEmpty;
    }
    watch.stop();
    binding.reportData = {'us21_export_ms': watch.elapsedMilliseconds};
    expect(done, findsOneWidget);
    expect(sawProgress, isTrue);
    // AC3 on the emulator; the mid-range phone is measured by the owner.
    expect(watch.elapsed, lessThan(const Duration(seconds: 20)));
    expect(find.text('Đã tạo xong 2 file'), findsOneWidget);
    expect(find.text('6 mã đề × 10 bản, xếp xen kẽ'), findsOneWidget);

    // AC4: the first export marks the set published.
    expect((await repo.getExamSet(set.id))!.published, isTrue);

    // AC2: the combined file holds codes × copies × pages per code, in the
    // order 101…106, 101…106. Pages per code come from each paper alone.
    final l10n = lookupAppLocalizations(const Locale('vi'));
    final stored = await variants.watchVariants(set.id).first;
    final questions = await repo.getQuestions(set.id);
    final fonts = await ExamPaperFonts.load();
    final perCode = <int, int>{};
    for (final v in stored) {
      final paper = examPaperFor(
        examSet: (await repo.getExamSet(set.id))!,
        printHeader: const PrintHeader(),
        variant: v,
        questions: questions,
        images: const {},
        l10n: l10n,
      );
      final bytes = await renderExamPaperInIsolate(paper, fonts);
      perCode[v.code] = await Printing.raster(bytes, dpi: 10).length + 1;
    }
    final dir = Directory('${(await getTemporaryDirectory()).path}/exports');
    final file = File('${dir.path}/${stem}_gop_in.pdf');
    expect(file.existsSync(), isTrue);
    final bytes = await file.readAsBytes();
    final total = await Printing.raster(bytes, dpi: 10).length;
    final order = packageCodeOrder(_codes, copies: _copies, interleave: true);
    expect(total, [for (final c in order) perCode[c]!].reduce((a, b) => a + b));
    if (perCode.values.toSet().length == 1) {
      expect(total, _codes.length * _copies * perCode[101]!);
    }

    // AC1: the sheet closing each copy reads back, through pdfium and the
    // app's grading pipeline (markers, perspective, QR), as that copy's
    // code, 40 questions and this set. Copies after the first reuse its page
    // content, so a later round is checked too. The short id is random, so
    // the QR must read for any payload; packages/omr/test/qr_reader_test.dart
    // sweeps seeded payloads deterministically.
    final sheetPages = <int>[];
    var at = 0;
    for (final c in order) {
      at += perCode[c]!;
      sheetPages.add(at - 1);
    }
    final checked = [...sheetPages.take(7), sheetPages.last];
    final rasters = await Printing.raster(
      bytes,
      pages: checked,
      dpi: 150,
    ).toList();
    for (final (i, page) in rasters.indexed) {
      final copy = sheetPages.indexOf(checked[i]);
      final gray = _onWhitePaper(page);
      final (_, png) = cv.imencode('.png', gray);
      gray.dispose();
      final scan = await _scan(png);
      expect(scan, isA<ScanSuccess>(), reason: 'sheet ${copy + 1}: $scan');
      scan as ScanSuccess;
      expect(scan.variantCodeSource, VariantCodeSource.qr);
      final qr = scan.payload!;
      expect(qr.variantCode, '${order[copy]}', reason: 'sheet ${copy + 1}');
      expect(qr.questionCount, _count);
      expect(qr.shortId, set.shortId);
    }

    // Journey 5: "Lưu vào máy" copies both files into Download. They are
    // removed again even when the test fails from here on.
    addTearDown(() async {
      for (final file in await _downloads(stem)) {
        await file.delete();
      }
      expect(await _downloads(stem), isEmpty);
    });
    final save = find.byKey(const Key('exportSave'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    // The copy runs on a native thread; wait for its answer.
    final saved = find.text('Đã lưu 2 file vào Download');
    final failed = find.text('Không thực hiện được. Hãy thử lại.');
    for (var i = 0; i < 200; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (saved.evaluate().isNotEmpty || failed.evaluate().isNotEmpty) break;
    }
    expect(failed, findsNothing);
    expect(saved, findsOneWidget);
    expect(await _downloads(stem), hasLength(2));

    // Leaving S13 empties the export folder.
    container.read(appRouterProvider).go(AppRoutes.examSets);
    await tester.pumpAndSettle();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(dir.existsSync(), isFalse);
  });
}

/// Files in Download whose name holds [stem], unfinished ones
/// (".pending-…") included.
Future<List<File>> _downloads(String stem) async => [
  await for (final f in Directory('/storage/emulated/0/Download').list())
    if (f is File && f.uri.pathSegments.last.contains(stem)) f,
];

/// Grades [png] off the UI isolate, as the app does (top level so the
/// isolate closure captures nothing but the bytes).
Future<ScanResult> _scan(Uint8List png) =>
    Isolate.run(() => scanImage(png, includeWarpedImage: false));

cv.Mat _onWhitePaper(PdfRaster page) {
  final rgba = page.pixels;
  final out = Uint8List(page.width * page.height);
  for (var i = 0, j = 0; i < out.length; i++, j += 4) {
    final luma =
        (rgba[j] * 299 + rgba[j + 1] * 587 + rgba[j + 2] * 114) ~/ 1000;
    final alpha = rgba[j + 3];
    out[i] = (luma * alpha + 255 * (255 - alpha)) ~/ 255;
  }
  return cv.Mat.fromList(page.height, page.width, cv.MatType.CV_8UC1, out);
}
