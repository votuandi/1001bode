import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/core/pdf/exam_package_pdf.dart';
import 'package:bode1001/core/sheet_layout/sheet_layout.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/domain/exam_set.dart' show ExamSetKind, PartPoints;
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart' show decodeQrText, detectArucoMarkers;
import 'package:opencv_dart/opencv.dart' as cv;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

import 'common/app.dart';

const _counts = SheetPartCounts(
  multipleChoice: 12,
  trueFalse: 4,
  shortAnswer: 6,
);
const _dpi = 150.0;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Pumps until [finder] or the error state shows: the PDFs are built in an
/// isolate.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 600 && finder.evaluate().isEmpty; i++) {
    if (find.byKey(const Key('exportError')).evaluate().isNotEmpty) break;
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsOneWidget);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-60: export a "3 phần" set with a picture and formulas; each '
      'code ends with its v2 sheet, the answer key opens, and blank sheets '
      'have no code', (tester) async {
    await pumpBodeApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BodeApp)),
    );
    final repo = container.read(examSetRepositoryProvider);
    final variants = container.read(variantRepositoryProvider);
    final images = container.read(questionImageStoreProvider);
    final picture = await images.importImage(
      img.encodePng(
        img.Image(width: 400, height: 200)..clear(img.ColorRgb8(200, 60, 60)),
      ),
    );
    addTearDown(() async => (await images.resolve(picture)).delete());

    final set = await repo.createExamSet(
      title: 'Thi thử tốt nghiệp',
      subject: 'Toán',
      grade: 12,
      durationMin: 90,
      kind: ExamSetKind.threeParts,
      partPoints: const PartPoints(part1: 0.25, part2: 1, part3: 0.5),
      partCounts: _counts,
    );
    for (var i = 0; i < _counts.multipleChoice; i++) {
      await repo.addQuestion(
        set.id,
        content: 'Nghiệm của phương trình \$2x = ${2 * i}\$ là',
        options: [
          for (var k = 0; k < 4; k++)
            OptionDraft(content: '\$x = ${i + k}\$', isCorrect: k == 0),
        ],
      );
    }
    for (var i = 0; i < _counts.trueFalse; i++) {
      await repo.addQuestion(
        set.id,
        type: QuestionType.trueFalse,
        content: r'Cho hàm số $y = x^3 - 3x$. Xét tính đúng sai của các ý sau:',
        imagePath: i == 0 ? picture : null,
        options: [
          for (var k = 0; k < 4; k++)
            OptionDraft(
              content: 'Đạo hàm của hàm số tại \$x = $k\$ là một số dương',
              isCorrect: k > 1,
            ),
        ],
      );
    }
    for (var i = 0; i < _counts.shortAnswer; i++) {
      await repo.addQuestion(
        set.id,
        type: QuestionType.shortAnswer,
        content: 'Tính \$\\frac{${2 * i + 1}}{2}\$, viết ở dạng số thập phân.',
        options: const [],
        shortAnswers: ['$i,5', '$i,50'],
      );
    }
    await variants.saveVariants(
      set.id,
      await variants.planVariants(
        set.id,
        const ShuffleSettings(count: 2, startCode: 101),
      ),
    );

    final router = container.read(appRouterProvider)
      ..go(AppRoutes.examSetQuestions(set.id));
    await tester.pumpAndSettle();
    await _tap(tester, find.byType(Tab).at(1));

    // Journey 1: one file per code.
    await _tap(tester, find.byKey(const Key('variantListExport')));
    await _tap(
      tester,
      find.byKey(ValueKey('exportKind-${ExamPackageKind.perVariant.name}')),
    );
    await tester.ensureVisible(find.byKey(const Key('exportCreate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exportCreate')));
    await _waitFor(tester, find.byKey(const Key('exportDone')));
    expect(find.text('Đã tạo xong 3 file'), findsOneWidget);

    // Journey 2: pages of the exam, then the sheet of that code.
    final exports = '${(await getTemporaryDirectory()).path}/exports';
    const stem = 'ThiThuTotNghiep_Toan_Lop12';
    for (final code in [101, 102]) {
      final pages = await Printing.raster(
        await File('$exports/${stem}_ma$code.pdf').readAsBytes(),
        dpi: _dpi,
      ).toList();
      expect(pages.length, greaterThan(2));
      for (final page in pages) {
        expect(_ink(page), greaterThan(1000));
      }
      _expectSheet(pages.last, set.shortId, '$code');
    }

    // Journey 3: the answer key opens.
    final key = File('$exports/${stem}_dap_an.pdf');
    expect(await Printing.raster(await key.readAsBytes()).length, 1);
    final open = find.byTooltip('Mở ${stem}_dap_an.pdf');
    await tester.ensureVisible(open);
    await tester.pumpAndSettle();
    await tester.tap(open);
    await _waitFor(tester, find.byKey(const Key('exportFilePreview')));

    // Blank sheets: the same layout, without a code.
    router.go(AppRoutes.examSetQuestions(set.id));
    await tester.pumpAndSettle();
    await _tap(tester, find.byType(Tab).at(1));
    await _tap(tester, find.byKey(const Key('blankMenu')));
    await _tap(tester, find.text('In phiếu trống').last);
    await tester.ensureVisible(find.byKey(const Key('exportCreate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exportCreate')));
    await _waitFor(tester, find.byKey(const Key('exportDone')));
    final [blank] = await Printing.raster(
      await File('$exports/${stem}_phieu_trong.pdf').readAsBytes(),
      dpi: _dpi,
    ).toList();
    _expectSheet(blank, set.shortId, '');

    router.go(AppRoutes.examSets);
    await tester.pumpAndSettle();
  });
}

int _ink(PdfRaster page) {
  final rgba = page.pixels;
  var ink = 0;
  for (var j = 0; j < rgba.length; j += 4) {
    if (rgba[j + 3] > 128 && rgba[j] < 100) ink++;
  }
  return ink;
}

/// The four v2 markers are found and the QR names this set, [code] and the
/// question count of each part.
void _expectSheet(PdfRaster page, String shortId, String code) {
  final gray = _onWhitePaper(page);
  try {
    final (_, png) = cv.imencode('.png', gray);
    expect({
      for (final m in detectArucoMarkers(png).markers) m.id,
    }, SheetV2.markerIds.toSet());
    final payload = SheetQrPayload.decode(decodeQrText(gray));
    expect(payload.version, SheetV2.version);
    expect(payload.partCounts, _counts);
    expect(payload.variantCode, code);
    expect(payload.shortId, shortId);
  } finally {
    gray.dispose();
  }
}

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
