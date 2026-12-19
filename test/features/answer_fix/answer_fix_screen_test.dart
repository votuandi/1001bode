import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/answer_fix/answer_fix_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

List<OptionDraft> _options(int n) => [
  for (var i = 0; i < 4; i++)
    OptionDraft(content: 'Câu $n đáp án ${'ABCD'[i]}', isCorrect: i == 0),
];

class _Harness {
  _Harness() : db = openTestDatabase() {
    examSets = ExamSetRepository(db);
    variants = VariantRepository(db);
    submissions = SubmissionRepository(db);
  }

  final AppDatabase db;
  late final ExamSetRepository examSets;
  late final VariantRepository variants;
  late final SubmissionRepository submissions;
  late ExamSet set;
  late List<Variant> codes;

  /// Three questions, every answer A. Variant 101 prints A–D as written;
  /// 102 prints them reversed. One sheet each, both marked the original C
  /// on question 2 and A elsewhere: 2 of 3 right.
  Future<void> seed(WidgetTester tester) async {
    await tester.runAsync(() async {
      set = await examSets.createExamSet(title: 'Kiểm tra', questionCount: 3);
      for (var i = 1; i <= 3; i++) {
        await examSets.addQuestion(
          set.id,
          content: 'Câu hỏi số $i',
          options: _options(i),
        );
      }
      codes = await variants.addVariants(set.id, [
        const VariantDraft(
          code: 101,
          seed: 1,
          questionOrder: [0, 1, 2],
          optionOrders: [
            [0, 1, 2, 3],
            [0, 1, 2, 3],
            [0, 1, 2, 3],
          ],
          answerKey: [0, 0, 0],
          contentHash: 'h',
        ),
        const VariantDraft(
          code: 102,
          seed: 2,
          questionOrder: [2, 1, 0],
          optionOrders: [
            [3, 2, 1, 0],
            [3, 2, 1, 0],
            [3, 2, 1, 0],
          ],
          answerKey: [3, 3, 3],
          contentHash: 'h',
        ),
      ]);
      await examSets.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
      for (final (v, answers) in [
        (codes[0], const [0, 2, 0]),
        (codes[1], const [3, 1, 3]),
      ]) {
        await submissions.addSubmission(
          SubmissionDraft(
            variantId: v.id,
            rawMarks: const [],
            score: 6.75,
            correctCount: 2,
            status: SubmissionStatus.auto,
            scannedAt: DateTime(2026, 12, 19, 14),
            machineAnswers: [for (final a in answers) SheetAnswer(choice: a)],
          ),
        );
      }
    });
  }

  Future<void> openFix(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 19, 15, 5)),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider)
        .push(AppRoutes.examSetQuestions(set.id));
    await settle(tester);
    await tester.tap(find.byTooltip('Thêm thao tác'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('examSetActionFixAnswer')));
    await settle(tester);
    expect(find.byType(AnswerFixScreen), findsOneWidget);
  }

  /// Taps "Chấm lại" and lets the regrading transaction finish: Drift
  /// needs real time, which the fake clock of `testWidgets` never gives.
  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.text('Chấm lại'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await settle(tester);
  }

  Future<List<double?>> scores(WidgetTester tester) async {
    final rows = await runDb(
      tester,
      () => submissions.watchForExamSet(set.id).first,
    );
    return [for (final s in rows) s.score];
  }

  Future<List<Variant>> stored(WidgetTester tester) =>
      runDb(tester, () => variants.watchVariants(set.id).first);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('change question 2 from A to C: every code, every sheet, logged '
      'in the exam-set screen', (tester) async {
    final h = _Harness();
    addTearDown(h.db.close);
    await h.seed(tester);
    await h.openFix(tester);

    expect(find.text('Câu 2'), findsOneWidget);
    expect(find.text('Đáp án A'), findsNWidgets(3));
    await tester.tap(find.byKey(const ValueKey('answerFixQuestion-2')));
    await settle(tester);
    expect(find.text('Câu 2: chọn đáp án đúng'), findsOneWidget);
    expect(find.text('Cho điểm câu này với mọi bài'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('answerFixOption-2')));
    await settle(tester);

    expect(find.text('Đổi đáp án câu 2 từ A sang C?'), findsOneWidget);
    expect(
      find.text(
        'Đáp án sẽ đổi ở cả 2 mã đề. 2 bài đã chấm sẽ được chấm lại tự '
        'động; bài đã sửa tay giữ nguyên lựa chọn.',
      ),
      findsOneWidget,
    );
    await h.confirm(tester);

    expect(find.text('Đã chấm lại 2 bài, 2 bài thay đổi điểm'), findsOneWidget);
    expect(find.text('Đáp án C'), findsOneWidget);
    final [v101, v102] = await h.stored(tester);
    expect(v101.answerKey, [0, 2, 0]);
    expect(v102.answerKey, [3, 1, 3]);
    expect(await h.scores(tester), [10, 10]);

    // Back in the exam-set screen, the change is in the log.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byKey(const Key('answerChangeLog')), findsOneWidget);
    expect(find.text('Nhật ký đổi đáp án'), findsOneWidget);
    expect(find.text('Câu 2: A → C'), findsOneWidget);
    expect(
      find.text('15:05 19/12/2026 · chấm lại 2 bài, 2 bài đổi điểm'),
      findsOneWidget,
    );
  });

  testWidgets('"Cho điểm câu này với mọi bài" marks the question in the '
      'answer table', (tester) async {
    final h = _Harness();
    addTearDown(h.db.close);
    await h.seed(tester);
    await h.openFix(tester);

    await tester.tap(find.byKey(const ValueKey('answerFixQuestion-3')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('answerFixScoreAll')));
    await settle(tester);
    expect(find.text('Cho điểm câu 3 với mọi bài?'), findsOneWidget);
    await h.confirm(tester);
    expect(find.text('Đã chấm lại 2 bài, 0 bài thay đổi điểm'), findsOneWidget);
    final [v101, v102] = await h.stored(tester);
    expect(v101.answerKey, [0, 0, scoreAllAnswer]);
    expect(v102.answerKey, [scoreAllAnswer, 3, 3]);

    // The answer table (US-18) shows the mark and what it means.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Câu 3: A → Cho điểm mọi bài'), findsOneWidget);
    await tester.tap(find.text('Mã đề'));
    await settle(tester);
    final segment = find.text('Bảng đáp án');
    if (segment.evaluate().isNotEmpty) {
      await tester.tap(segment.first);
      await settle(tester);
    }
    expect(find.byKey(const ValueKey('answerTableCell-2-101')), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('answerTableCell-2-101')))
          .data,
      scoreAllMark,
    );
    expect(find.text('* Câu cho điểm mọi bài'), findsOneWidget);
  });

  testWidgets('cancelling the dialog changes nothing', (tester) async {
    final h = _Harness();
    addTearDown(h.db.close);
    await h.seed(tester);
    await h.openFix(tester);
    await tester.tap(find.byKey(const ValueKey('answerFixQuestion-1')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('answerFixOption-1')));
    await settle(tester);
    await tester.tap(find.text('Huỷ'));
    await settle(tester);
    expect(find.text('Đáp án A'), findsNWidgets(3));
    final [v101, _] = await h.stored(tester);
    expect(v101.answerKey, [0, 0, 0]);
  });
}
