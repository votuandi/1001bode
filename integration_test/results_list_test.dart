import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/sheet_review.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/grading/submission_recorder.dart';
import 'package:bode1001/ui/undo_snack_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'common/app.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-26: totals follow new sheets, filter, 500 rows scroll, '
      'delete with undo, the picture goes after undo expires', (tester) async {
    await pumpBodeApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BodeApp)),
    );
    final examSets = container.read(examSetRepositoryProvider);
    final variants = container.read(variantRepositoryProvider);
    final submissions = container.read(submissionRepositoryProvider);
    final images = container.read(submissionImageStoreProvider);

    final set = await examSets.createExamSet(
      title: 'Kiểm tra 15 phút – Chương 1',
      questionCount: 2,
    );
    for (var i = 0; i < 2; i++) {
      await examSets.addQuestion(set.id, content: 'Câu $i', options: _options);
    }
    final [v101, v102] = await variants.addVariants(set.id, [
      for (final code in [101, 102])
        VariantDraft(
          code: code,
          seed: code,
          questionOrder: const [0, 1],
          optionOrders: const [
            [0, 1, 2, 3],
            [0, 1, 2, 3],
          ],
          answerKey: const [0, 0],
          contentHash: 'h',
        ),
    ]);
    await examSets.updateExamSet(
      (await examSets.getExamSet(set.id))!
          .copyWith(status: ExamSetStatus.locked),
    );

    container.read(appRouterProvider).go(AppRoutes.examSetQuestions(set.id));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kết quả'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có bài nào được chấm'), findsOneWidget);

    // AC1: a new sheet shows in the totals right away.
    final picture = await images.save(
      img.encodeJpg(img.Image(width: 40, height: 56)),
    );
    await submissions.addSubmission(
      SubmissionDraft(
        variantId: v102.id,
        studentCode: '012347',
        rawMarks: const [],
        score: 6,
        status: SubmissionStatus.needsReview,
        imagePath: picture,
        scannedAt: DateTime.now(),
      ),
    );
    for (var i = 0; i < 499; i++) {
      await submissions.addSubmission(
        SubmissionDraft(
          variantId: v101.id,
          studentCode: (100000 + i).toString(),
          rawMarks: const [],
          score: 8,
          status: SubmissionStatus.auto,
          scannedAt: DateTime(2026, 12, 1).add(Duration(minutes: i)),
        ),
      );
    }
    await tester.pumpAndSettle();
    expect(find.text('Kết quả 500'), findsOneWidget);
    expect(find.text('Cần xem lại 1'), findsOneWidget);

    // AC2: the 500 rows scroll to the oldest one.
    final list = find.byKey(const Key('resultsList'));
    for (
      var i = 0;
      i < 100 && find.text('SBD 100000').evaluate().isEmpty;
      i++
    ) {
      await tester.fling(list, const Offset(0, -2000), 6000);
      await tester.pumpAndSettle();
    }
    expect(find.text('SBD 100000'), findsOneWidget);
    for (
      var i = 0;
      i < 100 && find.text('Cần xem lại 1').evaluate().isEmpty;
      i++
    ) {
      await tester.fling(list, const Offset(0, 2000), 6000);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Cần xem lại 1'));
    await tester.pumpAndSettle();
    expect(find.text('SBD 012347'), findsOneWidget);
    expect(find.text('SBD 100000'), findsNothing);

    // AC3: delete, undo, delete again; the picture goes once undo expires.
    await tester.fling(find.text('SBD 012347'), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Đã xoá 1 bài'), findsOneWidget);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(find.text('SBD 012347'), findsOneWidget);
    expect(await (await images.resolve(picture)).exists(), isTrue);

    await tester.fling(find.text('SBD 012347'), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Kết quả 499'), findsOneWidget);
    // Real time on the device: keep frames coming while the undo window
    // runs out, then the picture is deleted.
    final file = await images.resolve(picture);
    final deadline = DateTime.now().add(
      undoSnackBarDuration + const Duration(seconds: 10),
    );
    while (await file.exists() && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Đã xoá 1 bài'), findsNothing);
    expect(await file.exists(), isFalse);
  });

  testWidgets(
    'US-42-AC1/2: statistics update after manual review across variants',
    (tester) async {
      await pumpBodeApp(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(BodeApp)),
      );
      final sets = container.read(examSetRepositoryProvider);
      final submissions = container.read(submissionRepositoryProvider);
      final set = await sets.createExamSet(
        title: 'Thử thống kê',
        questionCount: 2,
      );
      for (var i = 0; i < 2; i++) {
        await sets.addQuestion(
          set.id,
          content: 'Nội dung $i',
          options: _options,
        );
      }
      final variants = await container
          .read(variantRepositoryProvider)
          .addVariants(set.id, [
            for (final swapped in [false, true])
              VariantDraft(
                code: swapped ? 102 : 101,
                seed: 0,
                questionOrder: swapped ? [1, 0] : [0, 1],
                optionOrders: [
                  for (var i = 0; i < 2; i++)
                    swapped ? [1, 0, 2, 3] : [0, 1, 2, 3],
                ],
                answerKey: swapped ? [1, 1] : [0, 0],
                contentHash: 'h',
              ),
          ]);
      await sets.updateExamSet(
        (await sets.getExamSet(set.id))!.copyWith(status: ExamSetStatus.locked),
      );
      const a = SheetAnswer(choice: 0), b = SheetAnswer(choice: 1);
      await submissions.addSubmission(
        SubmissionDraft(
          variantId: variants.first.id,
          rawMarks: const [],
          machineAnswers: const [a, b],
          score: 5,
          status: SubmissionStatus.auto,
          scannedAt: DateTime.now(),
        ),
      );
      final pending = await submissions.addSubmission(
        SubmissionDraft(
          variantId: variants.last.id,
          rawMarks: const [],
          machineAnswers: const [a, a],
          score: 0,
          status: SubmissionStatus.needsReview,
          scannedAt: DateTime.now(),
        ),
      );
      container.read(appRouterProvider).go(AppRoutes.examSetQuestions(set.id));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Kết quả'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thống kê'));
      await tester.pumpAndSettle();
      expect(find.text('Chưa tính 1 bài cần xem lại.'), findsOneWidget);
      await submissions.saveReview(
        pending.id,
        const SheetReviewSave(
          studentCode: null,
          manualAnswers: [b, b],
          score: 10,
          correctCount: 2,
          status: SubmissionStatus.edited,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chưa tính 1 bài cần xem lại.'), findsNothing);
      expect(find.text('Câu 2 (đề gốc) · 50% đúng'), findsWidgets);
      expect(find.text('Câu 1 (đề gốc) · 100% đúng'), findsWidgets);
    },
  );
}
