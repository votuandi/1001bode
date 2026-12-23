import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant_plan.dart';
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
  var seeds = 0;

  setUp(() {
    db = openTestDatabase();
    examSets = ExamSetRepository(db);
    seeds = 0;
    variants = VariantRepository(db, newSeed: () => 1000 + seeds++);
    submissions = SubmissionRepository(db);
  });
  tearDown(() => db.close());

  Future<ExamSet> seedSet({int questions = 20}) async {
    final set = await examSets.createExamSet(
      title: 'Kiểm tra',
      questionCount: questions,
    );
    for (var i = 0; i < questions; i++) {
      await examSets.addQuestion(
        set.id,
        content: 'Câu $i',
        options: _options(i % 4, i),
      );
    }
    return set;
  }

  Future<void> shuffle(ExamSet set, {int count = 6, int start = 101}) async {
    final plan = await variants.planVariants(
      set.id,
      ShuffleSettings(count: count, startCode: start),
    );
    await variants.saveVariants(set.id, plan);
  }

  group('US-17-AC1 three-digit codes, unique in the set', () {
    test('creates 101–106', () async {
      final set = await seedSet();
      await shuffle(set);
      final stored = await variants.watchVariants(set.id).first;
      expect([for (final v in stored) v.code], [101, 102, 103, 104, 105, 106]);
    });

    test(
      'adding more continues after the last code, old ones unchanged',
      () async {
        final set = await seedSet();
        await shuffle(set);
        final before = await variants.watchVariants(set.id).first;
        final plan = await variants.planVariants(
          set.id,
          ShuffleSettings(
            count: 2,
            startCode: nextVariantCode([for (final v in before) v.code]),
          ),
        );
        await variants.saveVariants(set.id, plan);
        final after = await variants.watchVariants(set.id).first;
        expect(
          [for (final v in after) v.code],
          [101, 102, 103, 104, 105, 106, 107, 108],
        );
        for (var i = 0; i < before.length; i++) {
          expect(after[i].id, before[i].id);
          expect(after[i].answerKey, before[i].answerKey);
          expect(after[i].questionOrder, before[i].questionOrder);
        }
      },
    );

    test('a code already in the set is refused', () async {
      final set = await seedSet();
      await shuffle(set);
      expect(
        () => variants.planVariants(
          set.id,
          const ShuffleSettings(count: 2, startCode: 106),
        ),
        throwsArgumentError,
      );
    });

    test('codes outside 100–999 are refused', () async {
      final set = await seedSet();
      expect(
        () => variants.planVariants(
          set.id,
          const ShuffleSettings(count: 4, startCode: 998),
        ),
        throwsArgumentError,
      );
    });
  });

  group('US-17-AC2 each variant stores its shuffle', () {
    test(
      'seed, question order, option orders, answer key, content hash',
      () async {
        final set = await seedSet();
        await shuffle(set, count: 3);
        final questions = await examSets.getQuestions(set.id);
        final byPosition = {for (final q in questions) q.question.position: q};
        final stored = await variants.watchVariants(set.id).first;
        expect({for (final v in stored) v.seed}, hasLength(3));
        for (final v in stored) {
          expect(v.contentHash, examContentHash(questions));
          expect(v.questionOrder.toSet(), byPosition.keys.toSet());
          for (var i = 0; i < v.answerKey.length; i++) {
            final q = byPosition[v.questionOrder[i]]!;
            final original = v.optionOrders[i][v.answerKey[i]];
            expect(q.options[original].isCorrect, isTrue);
          }
        }
      },
    );

    test('a random base seed is used for every shuffle', () async {
      final a = await seedSet();
      final b = await seedSet();
      final planA = await variants.planVariants(
        a.id,
        const ShuffleSettings(count: 2, startCode: 101),
      );
      final planB = await variants.planVariants(
        b.id,
        const ShuffleSettings(count: 2, startCode: 101),
      );
      expect(planA.baseSeed, isNot(planB.baseSeed));
    });

    test('a set that changed after planning is not saved', () async {
      final set = await seedSet();
      final plan = await variants.planVariants(
        set.id,
        const ShuffleSettings(count: 2, startCode: 101),
      );
      final [first, ...] = await examSets.getQuestions(set.id);
      await examSets.updateQuestion(
        first.question.copyWith(content: 'Đã sửa'),
        _options(0, 0),
      );
      await expectLater(variants.saveVariants(set.id, plan), throwsStateError);
      expect(await variants.watchVariants(set.id).first, isEmpty);
      expect((await examSets.getExamSet(set.id))!.status, ExamSetStatus.draft);
    });

    test('a set that is not ready (incomplete question) is refused', () async {
      final set = await examSets.createExamSet(title: 'Dở', questionCount: 2);
      await examSets.addQuestion(
        set.id,
        content: 'Câu 1',
        options: _options(0, 1),
      );
      expect(
        () => variants.planVariants(
          set.id,
          const ShuffleSettings(count: 2, startCode: 101),
        ),
        throwsStateError,
      );
    });
  });

  group('US-17-AC3 the set is locked', () {
    test('status becomes locked and every edit is refused', () async {
      final set = await seedSet();
      await shuffle(set);
      expect((await examSets.getExamSet(set.id))!.status, ExamSetStatus.locked);
      final before = await examSets.getQuestions(set.id);
      final [first, ...] = before;
      await expectLater(
        examSets.updateQuestion(
          first.question.copyWith(content: 'Sửa'),
          _options(1, 0),
        ),
        throwsStateError,
      );
      await expectLater(
        examSets.addQuestion(set.id, content: 'Mới', options: _options(0, 99)),
        throwsStateError,
      );
      await expectLater(
        examSets.removeQuestion(first.question.id),
        throwsStateError,
      );
      await expectLater(
        examSets.moveQuestion(set.id, from: 0, to: 1),
        throwsStateError,
      );
      final after = await examSets.getQuestions(set.id);
      expect(examContentHash(after), examContentHash(before));
    });
  });

  group('US-17-AC4 "Trộn lại toàn bộ"', () {
    test('replaces every variant while nothing is graded', () async {
      final set = await seedSet();
      await shuffle(set);
      final before = await variants.watchVariants(set.id).first;
      final plan = await variants.planVariants(
        set.id,
        const ShuffleSettings(count: 4, startCode: 101),
        replace: true,
      );
      await variants.saveVariants(set.id, plan, replace: true);
      final after = await variants.watchVariants(set.id).first;
      expect([for (final v in after) v.code], [101, 102, 103, 104]);
      expect(
        after
            .map((v) => v.id)
            .toSet()
            .intersection(before.map((v) => v.id).toSet()),
        isEmpty,
      );
      expect((await examSets.getExamSet(set.id))!.status, ExamSetStatus.locked);
    });

    test('US-21-AC4: first export marks the set published; reshuffling '
        'clears it, adding codes keeps it', () async {
      final set = await seedSet();
      await shuffle(set, count: 2);
      expect((await examSets.getExamSet(set.id))!.published, isFalse);

      await examSets.markPublished(set.id);
      final first = (await examSets.getExamSet(set.id))!.publishedAt;
      expect(first, isNotNull);
      await examSets.markPublished(set.id);
      expect((await examSets.getExamSet(set.id))!.publishedAt, first);

      await shuffle(set, count: 1, start: 200);
      expect((await examSets.getExamSet(set.id))!.publishedAt, first);

      final plan = await variants.planVariants(
        set.id,
        const ShuffleSettings(count: 2, startCode: 101),
        replace: true,
      );
      await variants.saveVariants(set.id, plan, replace: true);
      expect((await examSets.getExamSet(set.id))!.published, isFalse);
    });

    test('US-44 pending sheet protects the original key even after planning a replacement', () async {
      final set = await seedSet();
      await shuffle(set);
      final original = (await variants.findByCode(set.id, 101))!;
      const settings = ShuffleSettings(count: 4, startCode: 101);
      final plan = await variants.planVariants(set.id, settings, replace: true);
      expect(plan.drafts.first.answerKey, isNot(original.answerKey));

      // A scan arrives after the menu was opened, before the write.
      await submissions.queueForReview(
        setId: set.id,
        studentCode: null,
        rawMarks: [
          for (final choice in original.answerKey)
            [for (var i = 0; i < 4; i++) i == choice ? 1.0 : 0.0],
        ],
        answers: [
          for (final choice in original.answerKey) SheetAnswer(choice: choice),
        ],
        imagePath: null,
        scannedAt: DateTime.utc(2026, 12, 23),
        blankCode: true,
      );
      await expectLater(
        variants.saveVariants(set.id, plan, replace: true),
        throwsStateError,
      );
      expect((await variants.findByCode(set.id, 101))!.id, original.id);
      final other = await seedSet();
      await shuffle(other);
      final otherPlan = await variants.planVariants(
        other.id,
        settings,
        replace: true,
      );
      await variants.saveVariants(other.id, otherPlan, replace: true);

      final pending = (await submissions.watchPending(set.id).first).single;
      final saved = await submissions.assignVariant(pending.id, 101);
      expect(saved.variantId, original.id);
      expect(saved.correctCount, original.answerKey.length);
    });

    test('is refused once a sheet is graded', () async {
      final set = await seedSet();
      await shuffle(set);
      final [v, ...] = await variants.watchVariants(set.id).first;
      await submissions.addSubmission(
        SubmissionDraft(
          variantId: v.id,
          rawMarks: const [],
          status: SubmissionStatus.auto,
          scannedAt: DateTime.utc(2026, 12, 18),
        ),
      );
      expect(await variants.watchSubmissionCount(set.id).first, 1);
      final plan = await variants.planVariants(
        set.id,
        const ShuffleSettings(count: 4, startCode: 101),
        replace: true,
      );
      await expectLater(
        variants.saveVariants(set.id, plan, replace: true),
        throwsStateError,
      );
      expect(await variants.watchVariants(set.id).first, hasLength(6));
    });
  });
}
