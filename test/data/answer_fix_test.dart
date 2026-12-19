import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/answer_fix_repository.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/sheet_review.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:bode1001/domain/variant_preview.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';

List<OptionDraft> _options(int correct, int n) => [
  for (var i = 0; i < 4; i++)
    OptionDraft(content: 'Câu $n đáp án $i', isCorrect: i == correct),
];

void main() {
  late AppDatabase db;
  late ExamSetRepository examSets;
  late VariantRepository variants;
  late SubmissionRepository submissions;
  late AnswerFixRepository fixes;
  final now = DateTime.utc(2026, 12, 19, 14, 20);

  setUp(() {
    db = openTestDatabase();
    examSets = ExamSetRepository(db);
    var seeds = 0;
    variants = VariantRepository(db, newSeed: () => 4242 + seeds++);
    submissions = SubmissionRepository(db);
    fixes = AnswerFixRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  /// A set of 10 questions, question n correct at n % 4, shuffled into 6.
  Future<ExamSet> lockedSet() async {
    final set = await examSets.createExamSet(title: 'KT', questionCount: 10);
    for (var i = 0; i < 10; i++) {
      await examSets.addQuestion(
        set.id,
        content: 'Câu $i',
        options: _options(i % 4, i),
      );
    }
    final plan = await variants.planVariants(
      set.id,
      const ShuffleSettings(count: 6, startCode: 101),
    );
    await variants.saveVariants(set.id, plan);
    return set;
  }

  Future<Question> questionAt(String setId, int position) async =>
      (await examSets.getQuestions(setId))
          .firstWhere((q) => q.question.position == position)
          .question;

  /// A sheet of [v] with every answer right except the question at original
  /// [position], marked as original option [mark].
  Future<Submission> sheet(
    Variant v, {
    required int position,
    required int mark,
  }) {
    final printed = v.questionOrder.indexOf(position);
    final answers = [
      for (var i = 0; i < v.answerKey.length; i++)
        SheetAnswer(
          choice: i == printed
              ? v.optionOrders[i].indexOf(mark)
              : v.answerKey[i],
        ),
    ];
    final g = gradeSheet(
      answers: answers,
      answerKey: v.answerKey,
      maxScore: 10,
      rounding: .quarter,
    );
    return submissions.addSubmission(
      SubmissionDraft(
        variantId: v.id,
        rawMarks: const [],
        score: g.score,
        correctCount: g.correctCount,
        status: SubmissionStatus.auto,
        scannedAt: now,
        machineAnswers: answers,
      ),
    );
  }

  Future<Submission> reload(String id) async =>
      (await submissions.getForReview(id))!.submission;

  test(
    'US-28-AC1 every stored variant gets the new letter of question 9',
    () async {
      final set = await lockedSet();
      final q9 = await questionAt(set.id, 8); // correct: original A (8 % 4)
      final summary = await fixes.changeAnswer(set.id, q9.id, 2);
      expect(summary!.regraded, 0);
      final stored = await variants.watchVariants(set.id).first;
      expect(stored, hasLength(6));
      for (final v in stored) {
        final printed = v.questionOrder.indexOf(8);
        expect(v.optionOrders[printed][v.answerKey[printed]], 2);
      }
      // The question itself now has C correct.
      final options = (await examSets.getQuestions(set.id))
          .firstWhere((q) => q.question.id == q9.id)
          .options;
      expect(
        [for (final o in options) o.isCorrect],
        [false, false, true, false],
      );
    },
  );

  test('US-28-AC2 sheets are regraded; answers fixed by hand stay', () async {
    final set = await lockedSet();
    final q9 = await questionAt(set.id, 8);
    final vs = await variants.watchVariants(set.id).first;
    // Marked C on question 9: wrong now, right after the change.
    final markedC = await sheet(vs[0], position: 8, mark: 2);
    // Marked A (the old answer): right now, wrong after.
    final markedA = await sheet(vs[1], position: 8, mark: 0);
    // Read as A, the teacher fixed it to C by hand.
    final fixed = await sheet(vs[2], position: 8, mark: 0);
    final manual = [...fixed.machineAnswers!];
    final printed = vs[2].questionOrder.indexOf(8);
    manual[printed] = SheetAnswer(
      choice: vs[2].optionOrders[printed].indexOf(2),
    );
    await submissions.saveReview(
      fixed.id,
      SheetReviewSave(
        studentCode: null,
        manualAnswers: manual,
        score: 9,
        correctCount: 9,
        status: SubmissionStatus.edited,
      ),
    );
    expect(markedC.score, 9);
    expect(markedA.score, 10);

    final summary = await fixes.changeAnswer(set.id, q9.id, 2);
    expect(summary!.regraded, 3);
    expect(summary.changedScores, 3);

    expect((await reload(markedC.id)).score, 10);
    expect((await reload(markedA.id)).score, 9);
    final after = await reload(fixed.id);
    expect(after.score, 10);
    expect(after.correctCount, 10);
    expect(after.status, SubmissionStatus.edited);
    expect(after.manualAnswers, manual);
    expect(after.machineAnswers, fixed.machineAnswers);
  });

  test('"Cho điểm câu này với mọi bài" gives the point to every sheet, '
      'blank included', () async {
    final set = await lockedSet();
    final q9 = await questionAt(set.id, 8);
    final vs = await variants.watchVariants(set.id).first;
    final wrong = await sheet(vs[0], position: 8, mark: 3);
    final right = await sheet(vs[1], position: 8, mark: 0);
    final summary = await fixes.changeAnswer(set.id, q9.id, scoreAllAnswer);
    expect(summary!.regraded, 2);
    expect(summary.changedScores, 1);
    expect((await reload(wrong.id)).score, 10);
    expect((await reload(right.id)).score, 10);
    for (final v in await variants.watchVariants(set.id).first) {
      expect(v.answerKey[v.questionOrder.indexOf(8)], scoreAllAnswer);
    }
    expect((await questionAt(set.id, 8)).scoreAll, isTrue);

    // Variants added afterwards score it as well.
    final plan = await variants.planVariants(
      set.id,
      const ShuffleSettings(count: 1, startCode: 107),
    );
    await variants.saveVariants(set.id, plan);
    final added = (await variants.findByCode(set.id, 107))!;
    expect(added.answerKey[added.questionOrder.indexOf(8)], scoreAllAnswer);

    // Choosing a letter again ends it.
    await fixes.changeAnswer(set.id, q9.id, 1);
    expect((await questionAt(set.id, 8)).scoreAll, isFalse);
    expect((await reload(right.id)).score, 9);
  });

  test('US-28-AC3 every change is logged: question, from, to, when', () async {
    var minutes = 0;
    fixes = AnswerFixRepository(
      db,
      clock: () => now.add(Duration(minutes: minutes++)),
    );
    final set = await lockedSet();
    final q9 = await questionAt(set.id, 8);
    final vs = await variants.watchVariants(set.id).first;
    await sheet(vs[0], position: 8, mark: 2);
    await fixes.changeAnswer(set.id, q9.id, 2);
    await fixes.changeAnswer(set.id, q9.id, scoreAllAnswer);
    final log = await fixes.watchChanges(set.id).first;
    expect(log, hasLength(2));
    final first = log.last;
    expect(first.questionId, q9.id);
    expect(first.position, 8);
    expect(first.fromAnswer, 0);
    expect(first.toAnswer, 2);
    expect(first.changedAt.isAtSameMomentAs(now), isTrue);
    expect(first.regradedCount, 1);
    expect(first.changedScoreCount, 1);
    expect(log.first.fromAnswer, 2);
    expect(log.first.toAnswer, scoreAllAnswer);
  });

  test('US-28-AC4 the answer table is built from the new keys', () async {
    final set = await lockedSet();
    final q1 = await questionAt(set.id, 0); // correct: original A
    await fixes.changeAnswer(set.id, q1.id, 3);
    final stored = await variants.watchVariants(set.id).first;
    final table = AnswerTable.of(stored);
    for (final (c, v) in stored.indexed) {
      final printed = v.questionOrder.indexOf(0);
      final letter = table.letter(printed, c);
      final shownOption = v.optionOrders[printed][letter.codeUnitAt(0) - 0x41];
      expect(shownOption, 3);
    }
  });

  test('the same answer again changes nothing and logs nothing', () async {
    final set = await lockedSet();
    final q9 = await questionAt(set.id, 8);
    expect(await fixes.changeAnswer(set.id, q9.id, 0), isNull);
    expect(await fixes.watchChanges(set.id).first, isEmpty);
  });

  test('a draft set is edited in the editor, not here', () async {
    final set = await examSets.createExamSet(title: 'Nháp', questionCount: 1);
    final q = await examSets.addQuestion(
      set.id,
      content: 'Câu',
      options: _options(0, 0),
    );
    expect(() => fixes.changeAnswer(set.id, q.id, 1), throwsStateError);
    expect(() => fixes.changeAnswer(set.id, q.id, 7), throwsArgumentError);
  });

  test('deleting the set and undoing keeps the log', () async {
    final set = await lockedSet();
    final q9 = await questionAt(set.id, 8);
    await fixes.changeAnswer(set.id, q9.id, scoreAllAnswer);
    final deleted = (await examSets.deleteExamSet(set.id))!;
    await examSets.restoreExamSet(deleted);
    expect(await fixes.watchChanges(set.id).first, hasLength(1));
    expect((await questionAt(set.id, 8)).scoreAll, isTrue);
  });
}
