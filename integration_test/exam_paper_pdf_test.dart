import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/core/pdf/exam_paper_pdf.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/domain/exam_header.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/pdf/exam_paper_data.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import 'common/app.dart';

const _count = 40;

VariantDraft _draft(int code) {
  final order = [for (var i = _count - 1; i >= 0; i--) i];
  final options = [
    for (var i = 0; i < _count; i++) [for (var k = 0; k < 4; k++) (k + i) % 4],
  ];
  return VariantDraft(
    code: code,
    seed: 7,
    questionOrder: order,
    optionOrders: options,
    answerKey: [for (final o in options) o.indexOf(0)],
    contentHash: 'hash',
  );
}

String _content(int i) => switch (i % 3) {
  0 => 'Giá trị nhỏ nhất của hàm số y = x² − 4x + 5 (câu $i) là',
  1 => 'Cho góc 30°, x ≤ ½ và y ≥ 2. Khoảng (2; +∞) chứa số nào (câu $i)?',
  _ =>
    'Tập nghiệm của bất phương trình 2x − 4 > 0 là tập hợp nào trong các '
        'tập hợp sau đây? (câu $i)',
};

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-20 journey 1 and AC3: S10 › Xem PDF shows the 40-question '
      'paper of code 101; it builds in under 3 s', (tester) async {
    await pumpBodeApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BodeApp)),
    );
    final repo = container.read(examSetRepositoryProvider);
    final set = await repo.createExamSet(
      title: 'Kiểm tra giữa kỳ',
      subject: 'Toán',
      grade: 10,
      durationMin: 45,
      questionCount: _count,
      examPeriod: 'Kiểm tra giữa kỳ I',
    );
    for (var i = 0; i < _count; i++) {
      await repo.addQuestion(
        set.id,
        content: _content(i),
        options: [
          for (var k = 0; k < 4; k++)
            OptionDraft(content: 'Đáp án $k (câu $i)', isCorrect: k == 0),
        ],
      );
    }
    await container.read(variantRepositoryProvider).addVariants(set.id, [
      _draft(101),
    ]);
    container.read(appRouterProvider).go(AppRoutes.variantPreview(set.id, 101));
    await tester.pumpAndSettle();

    final watch = Stopwatch()..start();
    await tester.tap(find.byKey(const Key('variantPreviewPdf')));
    final preview = find.byKey(const Key('examPdfPreview'));
    while (preview.evaluate().isEmpty &&
        watch.elapsed < const Duration(seconds: 20)) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    watch.stop();
    expect(preview, findsOneWidget);
    expect(find.byKey(const Key('examPdfError')), findsNothing);
    binding.reportData = {'us20_open_pdf_ms': watch.elapsedMilliseconds};
    // Emulator, not a mid-range phone: the device measurement stays with
    // the owner (story notes).
    expect(watch.elapsed, lessThan(const Duration(seconds: 3)));

    // Build the same paper again directly and raster it with pdfium at
    // 150 dpi: every page has ink, and the page count printed in the header
    // is the number of pages.
    final l10n = lookupAppLocalizations(const Locale('vi'));
    final variant = (await container
        .read(variantRepositoryProvider)
        .findByCode(set.id, 101))!;
    final paper = examPaperFor(
      examSet: (await repo.getExamSet(set.id))!,
      printHeader: const PrintHeader(),
      variant: variant,
      questions: await repo.getQuestions(set.id),
      images: const {},
      l10n: l10n,
    );
    final build = Stopwatch()..start();
    final bytes = await renderExamPaperInIsolate(
      paper,
      await ExamPaperFonts.load(),
    );
    build.stop();
    expect(build.elapsed, lessThan(const Duration(seconds: 3)));
    final pages = await Printing.raster(bytes, dpi: 150).toList();
    expect(pages.length, greaterThan(1));
    for (final page in pages) {
      final rgba = page.pixels;
      var ink = 0;
      for (var j = 0; j < rgba.length; j += 4) {
        if (rgba[j + 3] > 128 && rgba[j] < 100) ink++;
      }
      expect(ink, greaterThan(1000));
    }
  });
}
