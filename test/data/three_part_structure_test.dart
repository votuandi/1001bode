import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omr/omr.dart' show SheetLayoutException;

import '../support/test_database.dart';
import '../support/three_part_set.dart';

void main() {
  late AppDatabase db;
  late ExamSetRepository sets;

  setUp(() {
    db = openTestDatabase();
    sets = ExamSetRepository(db);
  });
  tearDown(() => db.close());

  Future<ExamSet> create(int part1, int part2, int part3) => sets.createExamSet(
    title: 'Đề 3 phần',
    kind: ExamSetKind.threeParts,
    partPoints: threePartPoints,
    partCounts: SheetPartCounts(
      multipleChoice: part1,
      trueFalse: part2,
      shortAnswer: part3,
    ),
  );

  Future<Question> add(ExamSet set, QuestionType type, String content) =>
      sets.addQuestion(
        set.id,
        type: type,
        content: content,
        options: switch (type) {
          QuestionType.mcq4 => mcqOptions,
          QuestionType.trueFalse => statements,
          QuestionType.shortAnswer => const [],
        },
        shortAnswers: type == QuestionType.shortAnswer ? ['1'] : const [],
      );

  /// Contents in stored order; the positions must be 0, 1, 2…
  Future<List<String>> contents(ExamSet set) async {
    final rows = await sets.getQuestions(set.id);
    expect(rows.map((q) => q.question.position), [
      for (var i = 0; i < rows.length; i++) i,
    ]);
    return [for (final q in rows) q.question.content];
  }

  Future<void> fill(ExamSet set) async {
    for (final (type, content) in [
      (QuestionType.shortAnswer, 'III.1'),
      (QuestionType.mcq4, 'I.1'),
      (QuestionType.trueFalse, 'II.1'),
      (QuestionType.mcq4, 'I.2'),
      (QuestionType.shortAnswer, 'III.2'),
      (QuestionType.trueFalse, 'II.2'),
    ]) {
      await add(set, type, content);
    }
  }

  group('US-58-AC1 the max score is always the total of the parts', () {
    test('when made, whatever is passed', () async {
      final set = await sets.createExamSet(
        title: 'Đề',
        kind: ExamSetKind.threeParts,
        maxScore: 7,
        questionCount: 99,
        partPoints: threePartPoints,
        partCounts: const SheetPartCounts(
          multipleChoice: 12,
          trueFalse: 4,
          shortAnswer: 6,
        ),
      );
      final stored = (await sets.getExamSet(set.id))!;
      expect((stored.maxScore, stored.questionCount), (10, 22));
      expect(stored.partCounts, set.partCounts);
    });

    test('when edited or duplicated', () async {
      final set = await create(12, 4, 6);
      await sets.saveExamSetInfo(
        set.copyWith(
          maxScore: 10,
          partPoints: const PartPoints(part1: 0.25, part2: 1, part3: 0.25),
        ),
      );
      final stored = (await sets.getExamSet(set.id))!;
      expect(stored.maxScore, 8.5);
      final copy = await sets.duplicateExamSet(set.id, title: 'Bản sao');
      expect(copy.partCounts, set.partCounts);
      expect((copy.maxScore, copy.questionCount), (8.5, 22));
    });
  });

  group('US-58-AC2 counts', () {
    test('beyond the sheet, or no question at all, are refused', () async {
      for (final (a, b, c) in [(41, 0, 0), (0, 9, 0), (0, 0, 7), (0, 0, 0)]) {
        await expectLater(
          create(a, b, c),
          throwsA(isA<SheetLayoutException>()),
        );
      }
      expect(await sets.watchExamSets().first, isEmpty);
      for (final (a, b, c) in [(40, 8, 6), (0, 0, 1), (0, 4, 6)]) {
        await create(a, b, c);
      }
    });

    test('a full or unused part takes no question, others still do', () async {
      final set = await create(1, 0, 1);
      await add(set, QuestionType.mcq4, 'I.1');
      await expectLater(add(set, QuestionType.mcq4, 'I.2'), throwsStateError);
      await expectLater(
        add(set, QuestionType.trueFalse, 'II.1'),
        throwsStateError,
      );
      await add(set, QuestionType.shortAnswer, 'III.1');
      expect(await contents(set), ['I.1', 'III.1']);
    });
  });

  group('US-58-AC3 a question is only in the part of its type', () {
    test('written in any order, deleted and restored', () async {
      final set = await create(3, 2, 2);
      await fill(set);
      const all = ['I.1', 'I.2', 'II.1', 'II.2', 'III.1', 'III.2'];
      expect(await contents(set), all);
      for (final row in await sets.getQuestions(set.id)) {
        final deleted = (await sets.removeQuestion(row.question.id))!;
        await sets.restoreQuestion(deleted);
        expect(await contents(set), all);
      }
      // Its part moved up meanwhile: it stays inside, never in another part.
      final rows = await sets.getQuestions(set.id);
      final deleted = (await sets.removeQuestion(rows[2].question.id))!;
      await sets.deleteQuestion(rows[0].question.id);
      await sets.deleteQuestion(rows[1].question.id);
      await sets.restoreQuestion(deleted);
      expect(await contents(set), ['II.2', 'II.1', 'III.1', 'III.2']);
    });

    test('dragging moves within a part only', () async {
      final set = await create(2, 2, 2);
      await fill(set);
      await sets.moveQuestion(set.id, from: 3, to: 2);
      final moved = ['I.1', 'I.2', 'II.2', 'II.1', 'III.1', 'III.2'];
      expect(await contents(set), moved);
      for (final (from, to) in [(0, 2), (4, 3), (5, 0)]) {
        await expectLater(
          sets.moveQuestion(set.id, from: from, to: to),
          throwsStateError,
        );
      }
      expect(await contents(set), moved);
    });

    test('changing the type moves it to the other part, if it fits', () async {
      final set = await create(3, 3, 2);
      await fill(set);
      Future<void> change(String content, QuestionType type) async {
        final row = (await sets.getQuestions(set.id))
            .firstWhere((q) => q.question.content == content);
        final draft = QuestionDraft.fromQuestion(row).withType(type);
        await sets.updateQuestion(
          row.question.copyWith(
            type: type,
            shortAnswers: draft.acceptedAnswers,
            unfinishedAnswers: draft.unfinishedAnswers,
          ),
          draft.toOptionDrafts(),
        );
      }

      await change('I.1', QuestionType.trueFalse);
      expect(await contents(set), [
        'I.2',
        'II.1',
        'II.2',
        'I.1',
        'III.1',
        'III.2',
      ]);
      await change('III.1', QuestionType.mcq4);
      expect(await contents(set), [
        'I.2',
        'III.1',
        'II.1',
        'II.2',
        'I.1',
        'III.2',
      ]);
      // Phần II is full now.
      await expectLater(
        change('I.2', QuestionType.trueFalse),
        throwsStateError,
      );
      expect((await contents(set)).first, 'I.2');
    });

    test('a passage goes to Phần I and stays there', () async {
      final set = await create(3, 2, 2);
      await add(set, QuestionType.trueFalse, 'II.1');
      await expectLater(
        sets.addQuestionGroup(
          set.id,
          passage: 'Đoạn',
          count: 4,
          shuffleWithinGroup: false,
        ),
        throwsStateError,
      );
      await sets.addQuestionGroup(
        set.id,
        passage: 'Đoạn',
        count: 3,
        shuffleWithinGroup: false,
      );
      expect(await contents(set), ['', '', '', 'II.1']);
      final member = (await sets.getQuestions(set.id))[1];
      await expectLater(
        sets.updateQuestion(
          member.question.copyWith(type: QuestionType.trueFalse),
          statements,
        ),
        throwsStateError,
      );
    });

    test('from the bank: copies, each in its part, all or none', () async {
      final bank = QuestionBankRepository(db);
      final short = await bank.addBankQuestion(
        type: QuestionType.shortAnswer,
        content: 'Kho III',
        options: const [],
        shortAnswers: ['2'],
      );
      final trueFalse = await bank.addBankQuestion(
        type: QuestionType.trueFalse,
        content: 'Kho II',
        options: statements,
      );
      final mcq = await bank.addBankQuestion(
        content: 'Kho I',
        options: mcqOptions,
      );
      final set = await create(1, 1, 1);
      await bank.appendFromBank(set.id, [short.id, trueFalse.id, mcq.id]);
      expect(await contents(set), ['Kho I', 'Kho II', 'Kho III']);
      final row = (await sets.getQuestions(set.id))[1].question;
      expect(row.sourceBankId, trueFalse.id);
      expect(row.id, isNot(trueFalse.id));
      await bank.deleteBankQuestion(trueFalse.id);
      expect(await contents(set), ['Kho I', 'Kho II', 'Kho III']);

      final small = await create(1, 1, 0);
      await expectLater(
        bank.appendFromBank(small.id, [mcq.id, short.id]),
        throwsStateError,
      );
      expect(await contents(small), isEmpty);
    });

    test('pasted questions fill Phần I, never past its count', () async {
      final set = await create(2, 1, 1);
      await add(set, QuestionType.shortAnswer, 'III.1');
      const draft = QuestionDraft(content: 'Dán');
      await sets.addQuestions(set.id, [draft, draft]);
      expect(await contents(set), ['Dán', 'Dán', 'III.1']);
      await expectLater(sets.addQuestions(set.id, [draft]), throwsStateError);
      await expectLater(
        sets.addQuestions(set.id, [draft], questionCount: 10),
        throwsArgumentError,
      );
      expect((await sets.getExamSet(set.id))!.maxScore, set.maxScore);
    });
  });

  group('US-58-AC4 the kind', () {
    ExamSet asMcq(ExamSet s) => ExamSet(
      id: s.id,
      shortId: s.shortId,
      title: s.title,
      maxScore: 10,
      roundingStep: s.roundingStep,
      status: s.status,
      createdAt: s.createdAt,
      updatedAt: s.updatedAt,
      questionCount: 20,
    );

    test('changes both ways while there is no question', () async {
      final set = await create(12, 4, 6);
      await sets.saveExamSetInfo(asMcq(set));
      var stored = (await sets.getExamSet(set.id))!;
      expect(stored.kind, ExamSetKind.mcq4);
      expect((stored.partPoints, stored.partCounts), (null, null));
      expect((stored.maxScore, stored.questionCount), (10, 20));
      await sets.saveExamSetInfo(set);
      stored = (await sets.getExamSet(set.id))!;
      expect(stored.kind, ExamSetKind.threeParts);
      expect(stored.partCounts, set.partCounts);

      await add(set, QuestionType.mcq4, 'I.1');
      await expectLater(sets.saveExamSetInfo(asMcq(set)), throwsStateError);
      expect((await sets.getExamSet(set.id))!.kind, ExamSetKind.threeParts);
    });

    test('and the counts stay once shuffled', () async {
      final set = await create(1, 0, 0);
      await db.customStatement("UPDATE exam_set SET status = 'locked'");
      await expectLater(sets.saveExamSetInfo(asMcq(set)), throwsStateError);
      await expectLater(
        sets.saveExamSetInfo(
          set.copyWith(partCounts: const SheetPartCounts(multipleChoice: 2)),
        ),
        throwsStateError,
      );
    });
  });

  group('lowering a count', () {
    const less = SheetPartCounts(multipleChoice: 1, trueFalse: 2);

    test('deletes only what is confirmed, from the end of each part', () async {
      final set = await create(2, 2, 2);
      await fill(set);
      await sets.saveExamSetInfo(
        set.copyWith(partCounts: less),
        trimQuestions: true,
      );
      expect(await contents(set), ['I.1', 'II.1', 'II.2']);
    });

    test('keeps every question otherwise', () async {
      final set = await create(2, 2, 2);
      await fill(set);
      await sets.saveExamSetInfo(set.copyWith(partCounts: less));
      expect(await contents(set), hasLength(6));
    });
  });

  test('US-58-AC5 a "4 đáp án" set is stored as before', () async {
    final set = await sets.createExamSet(
      title: 'Cũ',
      maxScore: 8,
      questionCount: 2,
    );
    expect(
      (set.kind, set.partPoints, set.partCounts),
      (ExamSetKind.mcq4, null, null),
    );
    expect((set.maxScore, set.questionCount), (8, 2));
    await add(set, QuestionType.mcq4, '1');
    await add(set, QuestionType.mcq4, '2');
    await expectLater(add(set, QuestionType.mcq4, '3'), throwsStateError);
    await sets.moveQuestion(set.id, from: 0, to: 1);
    expect(await contents(set), ['2', '1']);
    await expectLater(
      sets.createExamSet(title: 'Sai', partCounts: threePartCounts),
      throwsArgumentError,
    );
  });
}
