import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/core/pdf/exam_paper_pdf.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_header.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/pdf/exam_paper_providers.dart';
import 'package:bode1001/features/pdf/sample_sheet_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

const _count = 6;

/// Questions printed back to front, options rotated by the printed index.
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

class _Harness {
  _Harness() : db = openTestDatabase();

  final AppDatabase db;
  final papers = <ExamPaper>[];
  Object? renderError;
  late GoRouter router;

  Future<ExamSet> seed(WidgetTester tester, {double? pdfFontSize}) async =>
      (await tester.runAsync(() async {
        final repo = ExamSetRepository(db);
        await SettingsRepository(
          db,
        ).savePrintHeader(const PrintHeader(school: 'Trường THPT Chu Văn An'));
        final set = await repo.createExamSet(
          title: 'Kiểm tra 15 phút – Chương 1',
          subject: 'Toán',
          grade: 10,
          questionCount: _count,
          examPeriod: 'Kiểm tra giữa kỳ I',
          pdfFontSize: pdfFontSize,
        );
        for (var i = 0; i < _count; i++) {
          await repo.addQuestion(
            set.id,
            content: 'Nội dung câu gốc $i',
            options: [
              for (var k = 0; k < 4; k++)
                OptionDraft(content: 'Đáp án $i-$k', isCorrect: k == 0),
            ],
          );
        }
        await VariantRepository(db)
            .addVariants(set.id, [_draft(101), _draft(102)]);
        return set;
      }))!;

  Future<void> open(WidgetTester tester, String id, int code) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          examPaperRendererProvider.overrideWithValue((paper) async {
            if (renderError case final e?) throw e;
            papers.add(paper);
            return Uint8List.fromList([papers.length]);
          }),
          pdfPreviewBuilderProvider.overrideWithValue(
            (bytes) => Text('PDF ${bytes.single}'),
          ),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    router = ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider);
    router.push(AppRoutes.variantPreview(id, code));
    await settle(tester);
  }
}

void main() {
  testWidgets('journey 1–2, US-20-AC1: "Xem PDF" on S10 shows the paper of '
      'that code in the stored order', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id, 101);

    await tester.tap(find.byKey(const Key('variantPreviewPdf')));
    await settle(tester);

    expect(find.byKey(const Key('examPdfPreview')), findsOneWidget);
    expect(find.text('PDF 1'), findsOneWidget);
    expect(find.text('Mã đề 101'), findsOneWidget);
    final paper = h.papers.single;
    expect(paper.fontSize, 12);
    expect(paper.texts.variantCode, 'Mã đề 101');
    expect(
      [for (final l in paper.headerLeft) l.text],
      ['TRƯỜNG THPT CHU VĂN AN'],
    );
    expect(
      [for (final l in paper.headerRight) l.text],
      ['KIỂM TRA GIỮA KỲ I', 'Môn: Toán – Lớp 10'],
    );
    final stored = _draft(101);
    for (var i = 0; i < _count; i++) {
      final original = stored.questionOrder[i];
      expect(paper.questions[i].content, 'Nội dung câu gốc $original');
      expect(
        [for (final o in paper.questions[i].options) o.content],
        [for (final k in stored.optionOrders[i]) 'Đáp án $original-$k'],
      );
    }
    expectNoClippedText(
      tester,
      within: find.byKey(const Key('examPdfOptions')),
    );
  });

  testWidgets('journey 6: choosing 13 pt rebuilds the paper at 13 pt', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id, 102);
    await tester.tap(find.byKey(const Key('variantPreviewPdf')));
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('examPdfFontSize-13')));
    await settle(tester);

    expect(h.papers.map((p) => p.fontSize), [12, 13]);
    expect(h.papers.last.texts.variantCode, 'Mã đề 102');
    expect(find.text('PDF 2'), findsOneWidget);
    expect(find.text('11 pt'), findsOneWidget);
  });

  testWidgets('US-34 a set made with "Cỡ chữ trên đề" 13 opens at 13 pt', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, pdfFontSize: 13);
    await h.open(tester, set.id, 101);
    await tester.tap(find.byKey(const Key('variantPreviewPdf')));
    await settle(tester);

    expect(h.papers.map((p) => p.fontSize), [13]);
    expect(
      tester
          .widget<SegmentedButton<double>>(
            find.byKey(const Key('examPdfFontSize')),
          )
          .selected,
      {13},
    );
  });

  testWidgets('a paper that cannot be built shows an error, not a blank '
      'page', (tester) async {
    setPhone(tester);
    final h = _Harness()..renderError = StateError('broken');
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id, 101);
    await tester.tap(find.byKey(const Key('variantPreviewPdf')));
    await settle(tester);

    expect(find.byKey(const Key('examPdfError')), findsOneWidget);
    expect(find.text('Không tạo được PDF đề'), findsOneWidget);
    expect(find.byKey(const Key('examPdfPreview')), findsNothing);
  });

  testWidgets('large text: the font size picker stays readable', (
    tester,
  ) async {
    setPhone(tester, textScale: 2);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id, 101);
    await tester.tap(find.byKey(const Key('variantPreviewPdf')));
    await settle(tester);

    expect(find.byKey(const Key('examPdfFontSize')), findsOneWidget);
    expectNoClippedText(
      tester,
      within: find.byKey(const Key('examPdfOptions')),
    );
    expect(tester.takeException(), isNull);
  });
}
