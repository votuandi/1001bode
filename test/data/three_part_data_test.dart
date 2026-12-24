import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/answer_fix_repository.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_bank.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:bode1001/domain/question_structure.dart';
import 'package:bode1001/domain/sheet_review.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/domain/variant_parts.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:drift/drift.dart' show TableInfo;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/three_part_set.dart';

Matcher _refuses(QuestionStructureProblem problem) => throwsA(
  isA<QuestionStructureException>()
      .having((e) => e.problem, 'problem', problem)
      .having((e) => e.detail, 'detail', isNotEmpty),
);

/// Everything a question holds besides its ids.
List<Object?> _content(QuestionWithOptions q) => [
  q.question.position,
  q.question.type,
  q.question.content,
  q.question.imagePath,
  q.question.lockOptionOrder,
  q.question.shortAnswers,
  for (final o in q.options)
    [o.originalIndex, o.content, o.imagePath, o.isCorrect],
];

void main() {
  late AppDatabase db;
  late ExamSetRepository sets;
  late QuestionBankRepository bank;
  late VariantRepository variants;
  late SubmissionRepository submissions;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    sets = ExamSetRepository(db);
    bank = QuestionBankRepository(db);
    variants = VariantRepository(db);
    submissions = SubmissionRepository(db);
  });
  tearDown(() => db.close());

  Future<int> rows(TableInfo<dynamic, dynamic> table) async =>
      (await db
              .customSelect(
                'SELECT COUNT(*) AS n FROM "${table.actualTableName}"',
              )
              .getSingle())
          .read<int>('n');

  Future<Map<String, List<Map<String, Object?>>>> dump() async => {
    for (final table in db.allTables)
      table.actualTableName: [
        for (final row
            in await db
                .customSelect(
                  'SELECT * FROM "${table.actualTableName}" ORDER BY '
                  '${table.$primaryKey.map((c) => c.name).join(', ')}',
                )
                .get())
          row.data,
      ],
  };

  group('a "3 phần" set reads back as written', () {
    test('kind, points and all three question types', () async {
      final set = await addThreePartSet(db);
      final stored = (await sets.getExamSet(set.id))!;
      expect(stored.kind, ExamSetKind.threeParts);
      expect(stored.partPoints, threePartPoints);
      final questions = await sets.getQuestions(set.id);
      expect(questions.map((q) => q.question.type), [
        QuestionType.mcq4,
        QuestionType.mcq4,
        QuestionType.trueFalse,
        QuestionType.trueFalse,
        QuestionType.shortAnswer,
        QuestionType.shortAnswer,
      ]);
      expect(questions[2].options.map((o) => o.isCorrect), [
        true,
        false,
        true,
        false,
      ]);
      expect(questions[3].question.lockOptionOrder, isTrue);
      expect(questions[4].question.shortAnswers, ['0,5', '0,50']);
      expect(questions[4].options, isEmpty);
      expect(questions.every(isQuestionComplete), isTrue);
    });

    test('a set with questions keeps its kind, and nothing is dropped by '
        'saving it as "4 đáp án"', () async {
      final set = await addThreePartSet(db);
      final before = await dump();
      await expectLater(
        sets.updateExamSet(
          ExamSet(
            id: set.id,
            shortId: set.shortId,
            title: 'Tên mới',
            maxScore: 10,
            roundingStep: 0.25,
            status: ExamSetStatus.draft,
            createdAt: set.createdAt,
            updatedAt: set.updatedAt,
          ),
        ),
        throwsStateError,
      );
      expect(await dump(), before);
      await sets.updateExamSet(set.copyWith(title: 'Tên mới'));
      final stored = (await sets.getExamSet(set.id))!;
      expect(stored.title, 'Tên mới');
      expect(stored.kind, ExamSetKind.threeParts);
      expect(stored.partPoints, threePartPoints);
    });

    test('points must come with the kind and be real numbers', () async {
      for (final (kind, points) in [
        (ExamSetKind.threeParts, null),
        (ExamSetKind.mcq4, threePartPoints),
        (
          ExamSetKind.threeParts,
          const PartPoints(part1: -1, part2: 1, part3: 1),
        ),
        (
          ExamSetKind.threeParts,
          const PartPoints(part1: 1, part2: double.nan, part3: 1),
        ),
      ]) {
        await expectLater(
          sets.createExamSet(
            title: 'Sai',
            kind: kind,
            partPoints: points,
            partCounts: kind == ExamSetKind.threeParts ? threePartCounts : null,
          ),
          throwsArgumentError,
        );
      }
      expect(await rows(db.examSets), 0);
    });

    test('a "4 đáp án" set takes only four-answer questions', () async {
      final set = await sets.createExamSet(title: 'Cũ');
      expect(set.kind, ExamSetKind.mcq4);
      await expectLater(
        sets.addQuestion(
          set.id,
          type: QuestionType.trueFalse,
          content: 'x',
          options: statements,
        ),
        throwsStateError,
      );
      expect(await rows(db.questions), 0);
    });
  });

  group('US-54-AC2/AC3 data that does not fit the type is refused', () {
    final cases =
        <
          (
            String,
            QuestionType,
            List<OptionDraft>,
            List<String>,
            QuestionStructureProblem,
          )
        >[
          (
            'three statements',
            QuestionType.trueFalse,
            statements.sublist(1),
            [],
            QuestionStructureProblem.statementCount,
          ),
          (
            'five statements',
            QuestionType.trueFalse,
            [...statements, const OptionDraft(content: 'e')],
            [],
            QuestionStructureProblem.statementCount,
          ),
          (
            'no statement',
            QuestionType.trueFalse,
            [],
            [],
            QuestionStructureProblem.statementCount,
          ),
          (
            'statements with a short answer',
            QuestionType.trueFalse,
            statements,
            ['1'],
            QuestionStructureProblem.unexpectedShortAnswers,
          ),
          (
            'four answers with a short answer',
            QuestionType.mcq4,
            mcqOptions,
            ['1'],
            QuestionStructureProblem.unexpectedShortAnswers,
          ),
          (
            'a short answer with options',
            QuestionType.shortAnswer,
            mcqOptions,
            ['1'],
            QuestionStructureProblem.unexpectedOptions,
          ),
          (
            'an answer the sheet cannot hold',
            QuestionType.shortAnswer,
            [],
            ['1', '12345'],
            QuestionStructureProblem.invalidShortAnswer,
          ),
          (
            'the same answer twice',
            QuestionType.shortAnswer,
            [],
            ['1', '1'],
            QuestionStructureProblem.repeatedShortAnswer,
          ),
        ];
    for (final (name, type, options, answers, problem) in cases) {
      test('$name, in a set and in the bank', () async {
        final set = await addThreePartSet(db);
        final target = (await sets.getQuestions(set.id)).first.question;
        final bankQuestion = await bank.addBankQuestion(
          content: 'Kho',
          options: mcqOptions,
        );
        final before = await dump();

        await expectLater(
          sets.addQuestion(
            set.id,
            type: type,
            content: 'x',
            options: options,
            shortAnswers: answers,
          ),
          _refuses(problem),
        );
        await expectLater(
          sets.updateQuestion(
            Question(
              id: target.id,
              examSetId: set.id,
              position: target.position,
              type: type,
              content: 'x',
              lockOptionOrder: false,
              shortAnswers: answers,
            ),
            options,
          ),
          _refuses(problem),
        );
        await expectLater(
          bank.addBankQuestion(
            type: type,
            content: 'x',
            options: options,
            shortAnswers: answers,
          ),
          _refuses(problem),
        );
        await expectLater(
          bank.updateBankQuestion(
            BankQuestion(
              id: bankQuestion.id,
              type: type,
              content: 'x',
              lockOptionOrder: false,
              contentHash: '',
              createdAt: bankQuestion.createdAt,
              updatedAt: bankQuestion.updatedAt,
              shortAnswers: answers,
            ),
            options,
          ),
          _refuses(problem),
        );
        expect(await dump(), before);
      });
    }

    test('unfinished text is kept but not complete', () async {
      final set = await addThreePartSet(db);
      await sets.addQuestion(
        set.id,
        type: QuestionType.trueFalse,
        content: 'Dẫn',
        options: [
          ...statements.take(3),
          const OptionDraft(content: ' '),
        ],
      );
      await sets.addQuestion(
        set.id,
        type: QuestionType.shortAnswer,
        content: 'Chưa có đáp số',
        options: const [],
      );
      final written = await sets.getQuestions(set.id);
      // Each at the end of its part.
      expect(written.indexed.where((e) => !isQuestionComplete(e.$2)), [
        (4, written[4]),
        (7, written[7]),
      ]);
    });
  });

  group('question bank', () {
    test('all types go set → bank → set unchanged', () async {
      final set = await addThreePartSet(db);
      final original = await sets.getQuestions(set.id);
      final saved = await bank.saveFromExamSet(
        set.id,
        {for (final q in original) q.question.id},
        tagIds: const {},
        includeDuplicates: true,
      );
      final other = await sets.createExamSet(
        title: 'Khác',
        kind: ExamSetKind.threeParts,
        partPoints: threePartPoints,
        partCounts: threePartCounts,
      );
      await bank.appendFromBank(other.id, saved);
      final copied = await sets.getQuestions(other.id);
      expect(copied.map(_content), original.map(_content));
    });

    test('updating and duplicating keep the accepted answers', () async {
      final q = await bank.addBankQuestion(
        type: QuestionType.shortAnswer,
        content: 'Tính',
        options: const [],
        shortAnswers: ['0,5'],
      );
      await bank.updateBankQuestion(
        BankQuestion(
          id: q.id,
          type: q.type,
          content: q.content,
          lockOptionOrder: false,
          contentHash: q.contentHash,
          createdAt: q.createdAt,
          updatedAt: q.updatedAt,
          shortAnswers: const ['0,5', '0,50'],
        ),
        const [],
      );
      final copy = await bank.duplicateBankQuestion(q.id);
      final stored = (await bank.getBankQuestion(copy.id))!;
      expect(stored.question.type, QuestionType.shortAnswer);
      expect(stored.question.shortAnswers, ['0,5', '0,50']);
    });

    test('type and accepted answers tell questions apart', () {
      final mcq = questionContentHash('x', mcqOptions);
      final trueFalse = questionContentHash(
        'x',
        mcqOptions,
        type: QuestionType.trueFalse,
      );
      String short(List<String> answers) => questionContentHash(
        'x',
        const [],
        type: QuestionType.shortAnswer,
        shortAnswers: answers,
      );
      expect(trueFalse, isNot(mcq));
      expect(short(['1']), isNot(short(['2'])));
      expect(short(['1', '2']), short(['2', '1']));
    });
  });

  group('US-54-AC4 a variant stores all three parts', () {
    test('order, statement order and answers read back as stored', () async {
      final (set, _) = await addGradedThreePartSet(db);
      final v = (await variants.findByCode(set.id, 101))!;
      expect(v.questionOrder, threePartDraft.questionOrder);
      expect(v.optionOrders, threePartDraft.optionOrders);
      expect(v.answerKey, threePartDraft.answerKey);
      final part2 = threePartDraft.trueFalse!;
      expect(v.trueFalse!.questionOrder, part2.questionOrder);
      expect(v.trueFalse!.statementOrders, part2.statementOrders);
      expect(v.trueFalse!.answerKey, part2.answerKey);
      final part3 = threePartDraft.shortAnswer!;
      expect(v.shortAnswer!.questionOrder, part3.questionOrder);
      expect(v.shortAnswer!.answerKey, part3.answerKey);
    });

    VariantDraft draft({
      List<int> part1 = const [1, 0],
      TrueFalsePart? part2,
      ShortAnswerPart? part3,
      bool withParts = true,
    }) => VariantDraft(
      code: 102,
      seed: 1,
      questionOrder: part1,
      optionOrders: threePartDraft.optionOrders,
      answerKey: threePartDraft.answerKey,
      contentHash: 'h',
      trueFalse: withParts ? part2 ?? threePartDraft.trueFalse : null,
      shortAnswer: withParts ? part3 ?? threePartDraft.shortAnswer : null,
    );

    final bad = {
      'no parts': draft(withParts: false),
      'a question of another part': draft(part1: [1, 2]),
      'a question twice': draft(part1: [1, 1]),
      'a missing true/false question': draft(
        part2: const TrueFalsePart(
          questionOrder: [2],
          statementOrders: [
            [0, 1, 2, 3],
          ],
          answerKey: [
            [true, true, true, true],
          ],
        ),
      ),
      'a statement twice': draft(
        part2: TrueFalsePart(
          questionOrder: const [2, 3],
          statementOrders: const [
            [0, 1, 2, 2],
            [0, 1, 2, 3],
          ],
          answerKey: threePartDraft.trueFalse!.answerKey,
        ),
      ),
      'three true/false values': draft(
        part2: TrueFalsePart(
          questionOrder: const [2, 3],
          statementOrders: threePartDraft.trueFalse!.statementOrders,
          answerKey: const [
            [true, false, true],
            [true, false, true, false],
          ],
        ),
      ),
      'the letter of a wrong option (US-59)': VariantDraft(
        code: 102,
        seed: 1,
        questionOrder: threePartDraft.questionOrder,
        optionOrders: threePartDraft.optionOrders,
        answerKey: const [2, 1],
        contentHash: 'h',
        trueFalse: threePartDraft.trueFalse,
        shortAnswer: threePartDraft.shortAnswer,
      ),
      'verdicts of the unshuffled statements (US-59)': draft(
        part2: TrueFalsePart(
          questionOrder: threePartDraft.trueFalse!.questionOrder,
          statementOrders: threePartDraft.trueFalse!.statementOrders,
          answerKey: const [
            [true, false, true, false],
            [true, false, true, false],
          ],
        ),
      ),
      'the answers of another question (US-59)': draft(
        part3: ShortAnswerPart(
          questionOrder: const [4, 5],
          answerKey: threePartDraft.shortAnswer!.answerKey,
        ),
      ),
      'no accepted answer': draft(
        part3: const ShortAnswerPart(
          questionOrder: [4, 5],
          answerKey: [
            ['1'],
            [],
          ],
        ),
      ),
      'an impossible answer': draft(
        part3: const ShortAnswerPart(
          questionOrder: [4, 5],
          answerKey: [
            ['1'],
            ['1,2,3'],
          ],
        ),
      ),
    };
    for (final MapEntry(key: name, value: wrong) in bad.entries) {
      test('refuses $name, storing none', () async {
        final set = await addThreePartSet(db);
        await expectLater(
          variants.addVariants(set.id, [threePartDraft, wrong]),
          throwsArgumentError,
        );
        expect(await rows(db.variants), 0);
      });
    }

    test('a "4 đáp án" set has no parts', () async {
      final set = await sets.createExamSet(title: 'Cũ');
      await expectLater(
        variants.addVariants(set.id, [threePartDraft]),
        throwsArgumentError,
      );
    });
  });

  group('a sheet stores what was read in all three parts', () {
    void expectParts(SheetPartMarks? marks, SheetPartAnswers? answers) {
      expect(marks!.trueFalse, threePartMarks.trueFalse);
      expect(marks.shortAnswer, threePartMarks.shortAnswer);
      expect(answers!.trueFalse, threePartAnswers.trueFalse);
      expect(answers.shortAnswer, threePartAnswers.shortAnswer);
    }

    test('graded sheet', () async {
      final (_, sheet) = await addGradedThreePartSet(db);
      final s = (await submissions.getForReview(sheet.id))!.submission;
      expectParts(s.partMarks, s.machinePartAnswers);
      expect(s.manualPartAnswers, isNull);
      expect(s.partAnswers, same(s.machinePartAnswers));
      expect(s.machineAnswers, hasLength(2));
    });

    test('sheet waiting for its code', () async {
      final set = await addThreePartSet(db);
      await submissions.queueForReview(
        setId: set.id,
        studentCode: null,
        rawMarks: const [],
        answers: const [],
        imagePath: null,
        scannedAt: DateTime(2026),
        blankCode: true,
        partMarks: threePartMarks,
        machinePartAnswers: threePartAnswers,
      );
      final sheet = await db.select(db.pendingSheets).getSingle();
      expectParts(sheet.partMarks, sheet.machinePartAnswers);
    });
  });

  group('US-54-AC5 copies keep all three question types', () {
    test('duplicating the set', () async {
      final (set, _) = await addGradedThreePartSet(db);
      final copy = await sets.duplicateExamSet(set.id, title: 'Bản sao');
      final stored = (await sets.getExamSet(copy.id))!;
      expect(stored.kind, ExamSetKind.threeParts);
      expect(stored.partPoints, threePartPoints);
      expect(
        (await sets.getQuestions(copy.id)).map(_content),
        (await sets.getQuestions(set.id)).map(_content),
      );
    });

    test('undoing the delete of a set', () async {
      final (set, _) = await addGradedThreePartSet(db);
      final before = await dump();
      final deleted = (await sets.deleteExamSet(set.id))!;
      expect(await rows(db.questions), 0);
      await sets.restoreExamSet(deleted);
      expect(await dump(), before);
    });

    test('undoing the delete of a question', () async {
      final set = await addThreePartSet(db);
      final before = await sets.getQuestions(set.id);
      for (final place in [2, 4]) {
        final deleted = await sets.removeQuestion(before[place].question.id);
        await sets.restoreQuestion(deleted!);
      }
      expect(
        (await sets.getQuestions(set.id)).map(_content),
        before.map(_content),
      );
    });
  });

  test('four-answer grading refuses a "3 phần" set', () async {
    final (set, sheet) = await addGradedThreePartSet(db);
    final before = await dump();
    await db.customStatement('UPDATE submission SET correct_count = 1');
    await expectLater(
      sets.saveExamSetInfo(set, rescore: true),
      throwsStateError,
    );
    await db.customStatement('UPDATE submission SET correct_count = NULL');
    await db.customStatement("UPDATE exam_set SET status = 'locked'");
    final first = (await sets.getQuestions(set.id)).first.question;
    await expectLater(
      AnswerFixRepository(db).changeAnswer(set.id, first.id, 0),
      throwsStateError,
    );
    await db.customStatement("UPDATE exam_set SET status = 'draft'");
    expect(await dump(), before);
    expect((await submissions.getForReview(sheet.id))!.submission.score, null);

    // US-58: neither a new sheet nor a review stores a Phần I-only score.
    final counts = await rows(db.submissions);
    await expectLater(
      submissions.addSubmission(
        SubmissionDraft(
          variantId: sheet.variantId,
          rawMarks: const [],
          score: 5,
          correctCount: 1,
          status: SubmissionStatus.auto,
          scannedAt: DateTime(2026),
        ),
      ),
      throwsA(isA<ThreePartGradingUnsupported>()),
    );
    await expectLater(
      submissions.saveReview(
        sheet.id,
        const SheetReviewSave(
          studentCode: '000001',
          manualAnswers: null,
          score: 5,
          correctCount: 1,
          status: SubmissionStatus.edited,
        ),
      ),
      throwsA(isA<ThreePartGradingUnsupported>()),
    );
    expect(await rows(db.submissions), counts);
    expect(await dump(), before);
  });

  test('the content hash of a set covers the new types', () async {
    final set = await addThreePartSet(db);
    final before = examContentHash(await sets.getQuestions(set.id));
    final q = (await sets.getQuestions(set.id))[5].question;
    await sets.updateQuestion(
      Question(
        id: q.id,
        examSetId: q.examSetId,
        position: q.position,
        type: q.type,
        content: q.content,
        lockOptionOrder: q.lockOptionOrder,
        shortAnswers: const ['12'],
      ),
      const [],
    );
    expect(examContentHash(await sets.getQuestions(set.id)), isNot(before));
  });
}
