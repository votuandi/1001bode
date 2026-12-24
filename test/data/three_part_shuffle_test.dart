import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/answer_fix_repository.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:bode1001/domain/variant_preview.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';
import '../support/three_part_set.dart';

const _full = SheetPartCounts(multipleChoice: 2, trueFalse: 2, shortAnswer: 2);
const _settings = ShuffleSettings(count: 4, startCode: 101);

void main() {
  late AppDatabase db;
  late ExamSetRepository sets;
  late VariantRepository variants;
  setUp(() {
    db = openTestDatabase();
    sets = ExamSetRepository(db);
    variants = VariantRepository(db, newSeed: () => 7);
    addTearDown(db.close);
  });

  test('journey 1: four codes are stored with all three parts and the set is '
      'locked', () async {
    final set = await addThreePartSet(db, counts: _full);
    final plan = await variants.planVariants(set.id, _settings);
    expect(await variants.watchVariants(set.id).first, isEmpty);
    await variants.saveVariants(set.id, plan);

    final stored = await variants.watchVariants(set.id).first;
    expect(stored.map((v) => v.code), [101, 102, 103, 104]);
    final locked = (await sets.getExamSet(set.id))!;
    expect(locked.status, ExamSetStatus.locked);
    final questions = await sets.getQuestions(set.id);
    for (final (i, v) in stored.indexed) {
      final draft = plan.drafts[i];
      expect(v.trueFalse!.questionOrder, draft.trueFalse!.questionOrder);
      expect(v.trueFalse!.statementOrders, draft.trueFalse!.statementOrders);
      expect(v.trueFalse!.answerKey, draft.trueFalse!.answerKey);
      expect(v.shortAnswer!.questionOrder, draft.shortAnswer!.questionOrder);
      expect(v.shortAnswer!.answerKey, draft.shortAnswer!.answerKey);
      expect(previewParts(v, questions).map((p) => p.questions.length), [
        2,
        2,
        2,
      ]);
      // Câu II.2 has "Giữ thứ tự các ý" on.
      final kept = v.trueFalse!.questionOrder.indexOf(3);
      expect(v.trueFalse!.statementOrders[kept], [0, 1, 2, 3]);
    }

    // Locked: no question of any part can change.
    for (final q in questions) {
      await expectLater(sets.removeQuestion(q.question.id), throwsStateError);
      await expectLater(
        sets.updateQuestion(q.question.copyWith(content: 'Khác'), [
          for (final o in q.options)
            OptionDraft(content: o.content, isCorrect: o.isCorrect),
        ]),
        throwsStateError,
      );
    }
  });

  test('"Thêm mã đề" keeps the old codes; "Trộn lại" replaces them', () async {
    final set = await addShuffledThreePartSet(db);
    final before = await variants.watchVariants(set.id).first;
    await variants.saveVariants(
      set.id,
      await variants.planVariants(
        set.id,
        const ShuffleSettings(count: 2, startCode: 103),
      ),
    );
    final after = await variants.watchVariants(set.id).first;
    expect(after.map((v) => v.code), [101, 102, 103, 104]);
    expect(after.take(2).map((v) => v.id), before.map((v) => v.id));

    await variants.saveVariants(
      set.id,
      await variants.planVariants(set.id, _settings, replace: true),
      replace: true,
    );
    expect(await variants.watchVariants(set.id).first, hasLength(4));
  });

  group('US-59-AC4 nothing is shuffled while', () {
    Future<void> refused(String id) async {
      await expectLater(variants.planVariants(id, _settings), throwsStateError);
      expect(await variants.watchVariants(id).first, isEmpty);
      expect((await sets.getExamSet(id))!.status, ExamSetStatus.draft);
    }

    for (final (name, counts) in [
      ('Phần I', (3, 2, 2)),
      ('Phần II', (2, 3, 2)),
      ('Phần III', (2, 2, 3)),
      // As many questions as planned, but in the wrong parts.
      ('one part, with too many in another', (1, 3, 2)),
    ]) {
      test('$name lacks a question', () async {
        final set = await addThreePartSet(db);
        await db.customStatement(
          'UPDATE exam_set SET part_counts = ?, question_count = ?',
          ['[${counts.$1},${counts.$2},${counts.$3}]', 6],
        );
        await refused(set.id);
      });
    }

    test('a statement is "chưa chọn"', () async {
      final set = await addThreePartSet(db, counts: _full);
      await db.customStatement(
        "UPDATE option SET undecided = 1, is_correct = 0 WHERE id = (SELECT "
        "o.id FROM option o JOIN question q ON q.id = o.question_id WHERE "
        "q.type = 'true_false' LIMIT 1)",
      );
      await refused(set.id);
    });

    test('a short answer is unfinished', () async {
      final set = await addThreePartSet(db, counts: _full);
      await db.customStatement(
        "UPDATE question SET unfinished_answers = '[\"1,\"]' WHERE position = 5",
      );
      await refused(set.id);
    });

    test('the set changed after the plan was made', () async {
      final set = await addThreePartSet(db, counts: _full);
      final plan = await variants.planVariants(set.id, _settings);
      await db.customStatement(
        "UPDATE question SET short_answers = '[\"8\"]' WHERE position = 5",
      );
      await expectLater(variants.saveVariants(set.id, plan), throwsStateError);
      expect(await variants.watchVariants(set.id).first, isEmpty);
    });
  });

  test(
    'a shuffled and locked "3 phần" set is still not graded (US-62)',
    () async {
      final set = await addShuffledThreePartSet(db);
      final [variant, _] = await variants.watchVariants(set.id).first;
      final submissions = SubmissionRepository(db);
      await expectLater(
        submissions.addSubmission(
          SubmissionDraft(
            variantId: variant.id,
            rawMarks: const [],
            score: 1,
            correctCount: 2,
            status: SubmissionStatus.auto,
            scannedAt: DateTime(2026),
          ),
        ),
        throwsA(isA<ThreePartGradingUnsupported>()),
      );
      await submissions.queueForReview(
        setId: set.id,
        studentCode: null,
        rawMarks: const [],
        answers: const [SheetAnswer(choice: 0), SheetAnswer(choice: 1)],
        imagePath: null,
        scannedAt: DateTime(2026),
        blankCode: true,
      );
      final [sheet] = await submissions.watchPending(set.id).first;
      await expectLater(
        submissions.assignVariant(sheet.id, 101),
        throwsA(isA<ThreePartGradingUnsupported>()),
      );
      for (final q in await sets.getQuestions(set.id)) {
        await expectLater(
          AnswerFixRepository(db).changeAnswer(set.id, q.question.id, 0),
          throwsStateError,
        );
      }
      expect(await db.select(db.submissions).get(), isEmpty);
      expect(await submissions.watchPending(set.id).first, hasLength(1));
    },
  );
}
