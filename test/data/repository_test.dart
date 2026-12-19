import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/dev_data_repository.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/sheet_review.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

VariantDraft _variant(int code) => VariantDraft(
  code: code,
  seed: code,
  questionOrder: const [1, 0],
  optionOrders: const [
    [3, 2, 1, 0],
    [0, 1, 2, 3],
  ],
  answerKey: const [3, 0],
  contentHash: 'hash',
);

SubmissionDraft _submission(String variantId) => SubmissionDraft(
  variantId: variantId,
  studentCode: '123456',
  rawMarks: const [
    [0.9, 0.1, 0.05, 0.0],
    [0.02, 0.85, 0.1, 0.0],
  ],
  score: 5,
  correctCount: 1,
  status: SubmissionStatus.auto,
  scannedAt: DateTime.utc(2026, 12, 16, 8),
  machineAnswers: _machineAnswers,
);

const _machineAnswers = [SheetAnswer(choice: 0), SheetAnswer(choice: 1)];

Future<int> _count(AppDatabase db, String table) async {
  final row = await db
      .customSelect('SELECT COUNT(*) AS c FROM "$table"')
      .getSingle();
  return row.read<int>('c');
}

Future<Map<String, int>> _counts(AppDatabase db) async => {
  for (final t in ['exam_set', 'question', 'option', 'variant', 'submission'])
    t: await _count(db, t),
};

/// Records every write statement and whether it ran inside a transaction.
class _WriteRecorder extends QueryInterceptor {
  final writes = <(String, bool)>[];

  void _record(QueryExecutor executor, String statement) =>
      writes.add((statement, executor is TransactionExecutor));

  @override
  Future<int> runInsert(QueryExecutor e, String s, List<Object?> a) {
    _record(e, s);
    return super.runInsert(e, s, a);
  }

  @override
  Future<int> runUpdate(QueryExecutor e, String s, List<Object?> a) {
    _record(e, s);
    return super.runUpdate(e, s, a);
  }

  @override
  Future<int> runDelete(QueryExecutor e, String s, List<Object?> a) {
    _record(e, s);
    return super.runDelete(e, s, a);
  }

  @override
  Future<void> runBatched(QueryExecutor e, BatchedStatements statements) {
    for (final s in statements.statements) {
      _record(e, s);
    }
    return super.runBatched(e, statements);
  }

  @override
  Future<void> runCustom(QueryExecutor e, String s, List<Object?> a) {
    // PRAGMA and CREATE TABLE come from opening/migrating, not from writes.
    final ddl = RegExp(r'^\s*(PRAGMA|CREATE)\b', caseSensitive: false);
    if (!ddl.hasMatch(s)) _record(e, s);
    return super.runCustom(e, s, a);
  }
}

void main() {
  late AppDatabase db;
  late ExamSetRepository examSets;
  late VariantRepository variants;
  late SubmissionRepository submissions;

  setUp(() {
    db = openTestDatabase();
    examSets = ExamSetRepository(db);
    variants = VariantRepository(db);
    submissions = SubmissionRepository(db);
  });
  tearDown(() => db.close());

  /// One exam set with 2 questions, 2 variants and a submission per variant.
  Future<ExamSet> seedFull(String title) async {
    final set = await examSets.createExamSet(title: title);
    await examSets.addQuestion(set.id, content: 'Câu 1', options: _options);
    await examSets.addQuestion(set.id, content: 'Câu 2', options: _options);
    final saved = await variants.addVariants(set.id, [
      _variant(101),
      _variant(102),
    ]);
    for (final v in saved) {
      await submissions.addSubmission(_submission(v.id));
    }
    return set;
  }

  group('exam sets', () {
    test('create, read back, update and list last edited first', () async {
      var now = DateTime.utc(2026, 1, 1);
      final repo = ExamSetRepository(db, clock: () => now);
      final first = await repo.createExamSet(
        title: 'Đề 1',
        subject: 'Toán',
        grade: 12,
        durationMin: 45,
      );
      now = DateTime.utc(2026, 1, 2);
      final second = await repo.createExamSet(title: 'Đề 2');

      expect(first.shortId, hasLength(6));
      expect(first.shortId, isNot(second.shortId));
      expect(first.status, ExamSetStatus.draft);
      expect(first.maxScore, 10);
      expect(first.roundingStep, 0.25);

      now = DateTime.utc(2026, 1, 3);
      await repo.updateExamSet(
        first.copyWith(title: 'Đề 1 (sửa)', status: ExamSetStatus.locked),
      );
      final listed = await repo.watchExamSets().first;
      expect(listed.map((e) => e.title), ['Đề 1 (sửa)', 'Đề 2']);
      final reread = listed.first;
      expect(reread.id, first.id);
      expect(reread.shortId, first.shortId);
      expect(reread.subject, 'Toán');
      expect(reread.grade, 12);
      expect(reread.durationMin, 45);
      expect(reread.status, ExamSetStatus.locked);
      expect(reread.createdAt.isAtSameMomentAs(first.createdAt), isTrue);
      expect(reread.updatedAt.isAtSameMomentAs(now), isTrue);
    });

    test('the list stream emits again after each change', () async {
      final emissions = <int>[];
      final sub = examSets.watchExamSets().listen(
        (list) => emissions.add(list.length),
      );
      await pumpEventQueue();
      final set = await examSets.createExamSet(title: 'Đề');
      await pumpEventQueue();
      await examSets.deleteExamSet(set.id);
      await pumpEventQueue();
      await sub.cancel();
      expect(emissions, [0, 1, 0]);
    });

    test('updating a missing exam set fails loudly', () async {
      final ghost = ExamSet(
        id: 'missing',
        shortId: 'ABCDEF',
        title: 'x',
        maxScore: 10,
        roundingStep: 0.25,
        status: ExamSetStatus.draft,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      );
      expect(() => examSets.updateExamSet(ghost), throwsStateError);
    });
  });

  group('questions and options', () {
    test('add appends positions and stores options A–D in order', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      final q1 = await examSets.addQuestion(
        set.id,
        content: 'Câu 1',
        options: _options,
        lockOptionOrder: true,
      );
      final q2 = await examSets.addQuestion(
        set.id,
        content: 'Câu 2',
        options: _options,
      );
      expect([q1.position, q2.position], [0, 1]);

      final listed = await examSets.watchQuestions(set.id).first;
      expect(listed.map((q) => q.question.content), ['Câu 1', 'Câu 2']);
      expect(listed.first.question.lockOptionOrder, isTrue);
      expect(listed.first.question.type, QuestionType.mcq4);
      expect(listed.first.options.map((o) => o.originalIndex), [0, 1, 2, 3]);
      expect(listed.first.options.map((o) => o.content), ['A', 'B', 'C', 'D']);
      expect(listed.first.options.map((o) => o.isCorrect), [
        true,
        false,
        false,
        false,
      ]);
    });

    test('update replaces content and options', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      final q = await examSets.addQuestion(
        set.id,
        content: 'Cũ',
        options: _options,
      );
      await examSets.updateQuestion(
        Question(
          id: q.id,
          examSetId: set.id,
          position: q.position,
          type: q.type,
          content: 'Mới',
          lockOptionOrder: false,
        ),
        const [
          OptionDraft(content: 'W'),
          OptionDraft(content: 'X', isCorrect: true),
          OptionDraft(content: 'Y'),
          OptionDraft(content: 'Z'),
        ],
      );
      final [stored] = await examSets.watchQuestions(set.id).first;
      expect(stored.question.content, 'Mới');
      expect(stored.options.map((o) => o.content), ['W', 'X', 'Y', 'Z']);
      expect(stored.options[1].isCorrect, isTrue);
      expect(await _count(db, 'option'), 4);
    });

    test('delete removes its options and closes the position gap', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      final ids = [
        for (final c in ['1', '2', '3'])
          (await examSets.addQuestion(
            set.id,
            content: c,
            options: _options,
          )).id,
      ];
      await examSets.deleteQuestion(ids[1]);
      final listed = await examSets.watchQuestions(set.id).first;
      expect(listed.map((q) => q.question.content), ['1', '3']);
      expect(listed.map((q) => q.question.position), [0, 1]);
      expect(await _count(db, 'option'), 8);
    });
  });

  group('US-14-AC1 shuffle options of a question', () {
    test('both flags and the hint state are saved and read back', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      final q = await examSets.addQuestion(
        set.id,
        content: 'Câu 1',
        options: _options,
      );
      expect(q.keepPosition, isFalse);
      expect(q.lockOptionOrder, isFalse);
      await examSets.updateQuestion(
        q.copyWith(
          keepPosition: true,
          lockOptionOrder: true,
          optionLockHintDone: true,
        ),
        _options,
      );
      final [stored] = await examSets.getQuestions(set.id);
      expect(stored.question.keepPosition, isTrue);
      expect(stored.question.lockOptionOrder, isTrue);
      expect(stored.question.optionLockHintDone, isTrue);
    });

    test('a duplicate and an undone delete keep the flags', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      final q = await examSets.addQuestion(
        set.id,
        content: 'Câu 1',
        options: _options,
        keepPosition: true,
        lockOptionOrder: true,
        optionLockHintDone: true,
      );
      final copy = await examSets.duplicateExamSet(set.id, title: 'Bản sao');
      final [copied] = await examSets.getQuestions(copy.id);
      expect(copied.question.keepPosition, isTrue);
      expect(copied.question.lockOptionOrder, isTrue);
      expect(copied.question.optionLockHintDone, isTrue);

      final deleted = await examSets.removeQuestion(q.id);
      await examSets.restoreQuestion(deleted!);
      final [restored] = await examSets.getQuestions(set.id);
      expect(restored.question.keepPosition, isTrue);
      expect(restored.question.lockOptionOrder, isTrue);
      expect(restored.question.optionLockHintDone, isTrue);
    });

    test('the flags of a locked set cannot change', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      final q = await examSets.addQuestion(
        set.id,
        content: 'Câu 1',
        options: _options,
      );
      await examSets.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
      await expectLater(
        examSets.updateQuestion(
          q.copyWith(keepPosition: true, lockOptionOrder: true),
          _options,
        ),
        throwsStateError,
      );
      final [stored] = await examSets.getQuestions(set.id);
      expect(stored.question.keepPosition, isFalse);
      expect(stored.question.lockOptionOrder, isFalse);
    });
  });

  group('variants and submissions', () {
    test('JSON columns round-trip exactly', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      await variants.addVariants(set.id, [_variant(102), _variant(101)]);
      final listed = await variants.watchVariants(set.id).first;
      expect(listed.map((v) => v.code), [101, 102]);
      final v = (await variants.findByCode(set.id, 101))!;
      expect(v.questionOrder, [1, 0]);
      expect(v.optionOrders, [
        [3, 2, 1, 0],
        [0, 1, 2, 3],
      ]);
      expect(v.answerKey, [3, 0]);

      final s = await submissions.addSubmission(_submission(v.id));
      expect(s.machineStudentCode, s.studentCode);
      expect(s.machineStatus, SubmissionStatus.auto);
      await submissions.saveReview(
        s.id,
        const SheetReviewSave(
          studentCode: '654321',
          manualAnswers: [SheetAnswer(choice: 3), SheetAnswer()],
          score: 5,
          correctCount: 1,
          status: SubmissionStatus.edited,
        ),
      );
      final [stored] = await submissions.watchForExamSet(set.id).first;
      expect(stored.studentCode, '654321');
      expect(stored.status, SubmissionStatus.edited);
      expect(stored.score, 5);
      expect(stored.manualAnswers, const [
        SheetAnswer(choice: 3),
        SheetAnswer(),
      ]);
      // US-27-AC1: the machine result is untouched.
      expect(stored.rawMarks, [
        [0.9, 0.1, 0.05, 0.0],
        [0.02, 0.85, 0.1, 0.0],
      ]);
      expect(stored.machineAnswers, _machineAnswers);
      expect(stored.machineStudentCode, s.machineStudentCode);
      expect(stored.machineStatus, SubmissionStatus.auto);
    });

    test('US-27 a review of a gone sheet fails', () async {
      await expectLater(
        submissions.saveReview(
          'gone',
          const SheetReviewSave(
            studentCode: null,
            manualAnswers: null,
            score: 0,
            correctCount: 0,
            status: SubmissionStatus.auto,
          ),
        ),
        throwsStateError,
      );
      expect(await submissions.getForReview('gone'), isNull);
    });
  });

  group('US-26 results of an exam set', () {
    test('rows carry the variant code, newest scan first', () async {
      final set = await seedFull('Đề');
      await seedFull('Khác');
      final rows = await submissions.watchResults(set.id).first;
      expect(rows.map((r) => r.variantCode).toSet(), {101, 102});
      expect(rows, hasLength(2));
    });

    test('US-26-AC1 the stream emits on a new sheet and on a fix', () async {
      final set = await seedFull('Đề');
      final v = (await variants.findByCode(set.id, 101))!;
      final emitted = <List<double?>>[];
      final sub = submissions
          .watchResults(set.id)
          .listen(
            (rows) => emitted.add([for (final r in rows) r.submission.score]),
          );
      await pumpEventQueue();
      final added = await submissions.addSubmission(_submission(v.id));
      await pumpEventQueue();
      await submissions.saveReview(
        added.id,
        const SheetReviewSave(
          studentCode: null,
          manualAnswers: null,
          score: 9,
          correctCount: 2,
          status: SubmissionStatus.edited,
        ),
      );
      await pumpEventQueue();
      await sub.cancel();
      expect(emitted.map((e) => e.length), [2, 3, 3]);
      expect(emitted.last, contains(9.0));
    });

    test('delete returns the row; restore puts it back unchanged', () async {
      final set = await seedFull('Đề');
      final [first, _] = await submissions.watchForExamSet(set.id).first;
      final deleted = await submissions.deleteSubmission(first.id);
      expect(deleted?.id, first.id);
      expect(await _count(db, 'submission'), 1);
      expect(await submissions.deleteSubmission(first.id), isNull);

      await submissions.restoreSubmission(deleted!);
      final rows = await submissions.watchForExamSet(set.id).first;
      final back = rows.singleWhere((s) => s.id == first.id);
      expect(back.studentCode, first.studentCode);
      expect(back.score, first.score);
      expect(back.rawMarks, first.rawMarks);
      expect(back.scannedAt, first.scannedAt);
    });

    test('image paths still used by a row', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      final [v] = await variants.addVariants(set.id, [_variant(101)]);
      await submissions.addSubmission(
        SubmissionDraft(
          variantId: v.id,
          rawMarks: const [],
          status: SubmissionStatus.auto,
          imagePath: 'submission_images/a.jpg',
          scannedAt: DateTime.utc(2026),
        ),
      );
      expect(
        await submissions.usedImagePaths({
          'submission_images/a.jpg',
          'submission_images/b.jpg',
        }),
        {'submission_images/a.jpg'},
      );
    });
  });

  group('US-08-AC1 foreign keys on, cascades delete dependants', () {
    test('foreign_keys pragma is on for the connection', () async {
      final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(row.data.values.single, 1);
    });

    test('a question for a missing exam set is rejected', () async {
      // The repository checks the set first; the foreign key is the backstop.
      expect(
        () => examSets.addQuestion('missing', content: 'x', options: _options),
        throwsStateError,
      );
      expect(
        () => db
            .into(db.questions)
            .insert(
              QuestionsCompanion.insert(
                id: 'q',
                examSetId: 'missing',
                position: 0,
                type: QuestionType.mcq4,
                content: 'x',
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('deleting an exam set removes questions, options, variants and '
        'submissions of that set only', () async {
      final doomed = await seedFull('Xoá');
      await seedFull('Giữ');
      expect(await _counts(db), {
        'exam_set': 2,
        'question': 4,
        'option': 16,
        'variant': 4,
        'submission': 4,
      });

      await examSets.deleteExamSet(doomed.id);

      expect(await _counts(db), {
        'exam_set': 1,
        'question': 2,
        'option': 8,
        'variant': 2,
        'submission': 2,
      });
    });

    test('deleting a variant removes its submissions', () async {
      final set = await seedFull('Đề');
      final [first, _] = await variants.watchVariants(set.id).first;
      await variants.deleteVariant(first.id);
      expect(await _count(db, 'variant'), 1);
      expect(await _count(db, 'submission'), 1);
    });

    test('deleting a submission keeps the variant', () async {
      final set = await seedFull('Đề');
      final all = await submissions.watchForExamSet(set.id).first;
      await submissions.deleteSubmission(all.first.id);
      expect(await _count(db, 'submission'), 1);
      expect(await _count(db, 'variant'), 2);
    });

    test('wiping all data empties every table', () async {
      await seedFull('Đề');
      await DevDataRepository(db).createSampleData();
      await DevDataRepository(db).deleteAllData();
      expect((await _counts(db)).values, everyElement(0));
    });
  });

  group('US-08-AC2 every write runs in a transaction', () {
    test('no repository write runs outside a transaction', () async {
      await db.close();
      final recorder = _WriteRecorder();
      db = openTestDatabase(NativeDatabase.memory().interceptWith(recorder));
      examSets = ExamSetRepository(db);
      variants = VariantRepository(db);
      submissions = SubmissionRepository(db);

      final set = await seedFull('Đề');
      final dev = DevDataRepository(db);
      await dev.createSampleData();
      await examSets.updateExamSet(set.copyWith(title: 'Sửa'));
      final [q1, _] = await examSets.watchQuestions(set.id).first;
      await examSets.updateQuestion(q1.question, _options);
      await examSets.deleteQuestion(q1.question.id);
      final [v1, _] = await variants.watchVariants(set.id).first;
      final [s1, ...] = await submissions.watchForExamSet(set.id).first;
      await submissions.saveReview(
        s1.id,
        const SheetReviewSave(
          studentCode: null,
          manualAnswers: null,
          score: 0,
          correctCount: 0,
          status: SubmissionStatus.edited,
        ),
      );
      final gone = await submissions.deleteSubmission(s1.id);
      await submissions.restoreSubmission(gone!);
      await submissions.deleteSubmission(s1.id);
      await variants.deleteVariant(v1.id);
      // US-45: bank and tag writes.
      final bank = QuestionBankRepository(db);
      final tags = TagRepository(db);
      final group = await tags.createGroup(name: 'Chương');
      final tag = await tags.createTag(group.id, 'Chương 1');
      await tags.renameTag(tag.id, 'Chương 2');
      await tags.updateGroup(group.copyWith(singleSelect: true));
      final bq = await bank.addBankQuestion(
        content: 'Kho',
        options: _options,
        tagIds: {tag.id},
      );
      await bank.updateBankQuestion(bq, _options);
      final draft = await examSets.createExamSet(title: 'Nháp');
      await bank.copyToExamSet(bq.id, draft.id);
      await tags.setExamSetTags(draft.id, {tag.id});
      await tags.deleteTag(tag.id);
      await tags.deleteGroup(group.id);
      await bank.deleteBankQuestion(bq.id);
      // US-09: duplicate, delete and undo.
      await examSets.duplicateExamSet(draft.id, title: 'Nháp (bản sao)');
      final deleted = await examSets.deleteExamSet(set.id);
      await examSets.restoreExamSet(deleted!);
      await examSets.deleteExamSet(set.id);
      await dev.deleteAllData();

      expect(recorder.writes, isNotEmpty);
      final outside = [
        for (final (sql, inTx) in recorder.writes)
          if (!inTx) sql,
      ];
      expect(outside, isEmpty);
    });

    test('a question whose 5th option fails leaves no rows behind', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      await expectLater(
        examSets.addQuestion(
          set.id,
          content: 'Năm đáp án',
          options: [
            ..._options,
            const OptionDraft(content: 'E'),
          ],
        ),
        throwsA(isA<SqliteException>()),
      );
      expect(await _count(db, 'question'), 0);
      expect(await _count(db, 'option'), 0);
    });

    test('a failing option update keeps the old options', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      final q = await examSets.addQuestion(
        set.id,
        content: 'Câu',
        options: _options,
      );
      await expectLater(
        examSets.updateQuestion(q, [
          ..._options,
          const OptionDraft(content: 'E'),
        ]),
        throwsA(isA<SqliteException>()),
      );
      final [stored] = await examSets.watchQuestions(set.id).first;
      expect(stored.options.map((o) => o.content), ['A', 'B', 'C', 'D']);
    });

    test('variants with a duplicate code are stored all or none', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      await expectLater(
        variants.addVariants(set.id, [_variant(101), _variant(101)]),
        throwsA(isA<SqliteException>()),
      );
      expect(await _count(db, 'variant'), 0);
    });
  });

  test('sample data has two exam sets with rows in every table', () async {
    await DevDataRepository(db).createSampleData();
    final sets = await examSets.watchExamSets().first;
    expect(sets, hasLength(2));
    expect(sets.map((s) => s.status), containsAll(ExamSetStatus.values));
    expect((await _counts(db)).values, everyElement(greaterThan(0)));
  });

  group('exam set info (US-10)', () {
    test('summary of one set counts questions and graded sheets', () async {
      final set = await seedFull('Đề');
      final summary = await examSets.getExamSetSummary(set.id);
      expect(summary!.examSet.title, 'Đề');
      expect(summary.questionTotal, 2);
      expect(summary.variantTotal, 2);
      expect(summary.submissionTotal, 2);
      expect(await examSets.getExamSetSummary('missing'), isNull);
    });

    test('saving can clear optional fields', () async {
      final set = await examSets.createExamSet(
        title: 'Đề',
        subject: 'Toán',
        grade: 10,
        durationMin: 15,
        questionCount: 20,
      );
      await examSets.saveExamSetInfo(
        ExamSet(
          id: set.id,
          shortId: set.shortId,
          title: 'Đề mới',
          subject: 'Toán',
          maxScore: 10,
          roundingStep: 0.25,
          status: set.status,
          createdAt: set.createdAt,
          questionCount: 20,
          updatedAt: set.updatedAt,
        ),
      );
      final saved = await examSets.watchExamSet(set.id).first;
      expect(saved!.title, 'Đề mới');
      expect(saved.grade, isNull);
      expect(saved.durationMin, isNull);
    });

    test('trimming deletes the extra questions at the end only', () async {
      final set = await examSets.createExamSet(title: 'Đề', questionCount: 5);
      for (var i = 1; i <= 5; i++) {
        await examSets.addQuestion(
          set.id,
          content: 'Câu $i',
          options: _options,
        );
      }
      await examSets.saveExamSetInfo(
        set.copyWith(questionCount: 3),
        trimQuestions: true,
      );
      final left = await examSets.watchQuestions(set.id).first;
      expect(
        [for (final q in left) q.question.content],
        ['Câu 1', 'Câu 2', 'Câu 3'],
      );
      expect(await _count(db, 'option'), 12);
    });

    test('without trimming the questions stay', () async {
      final set = await examSets.createExamSet(title: 'Đề', questionCount: 2);
      await examSets.addQuestion(set.id, content: 'Câu 1', options: _options);
      await examSets.addQuestion(set.id, content: 'Câu 2', options: _options);
      await examSets.saveExamSetInfo(set.copyWith(questionCount: 1));
      expect((await examSets.watchQuestions(set.id).first).length, 2);
    });

    test('a locked set is never trimmed', () async {
      final set = await seedFull('Đề');
      final locked = set.copyWith(
        status: ExamSetStatus.locked,
        questionCount: 2,
      );
      await examSets.updateExamSet(locked);
      expect(
        () => examSets.saveExamSetInfo(
          locked.copyWith(questionCount: 1),
          trimQuestions: true,
        ),
        throwsStateError,
      );
      expect(await _count(db, 'question'), 2);
    });

    test(
      'rescoring recomputes every graded sheet with the new scale',
      () async {
        final set = await seedFull('Đề');
        final locked = set.copyWith(
          status: ExamSetStatus.locked,
          questionCount: 2,
        );
        await examSets.updateExamSet(locked);
        // Each sheet has 1 of 2 correct: 5 of 10 before.
        await examSets.saveExamSetInfo(
          locked.copyWith(maxScore: 5),
          rescore: true,
        );
        final scores = await db
            .customSelect('SELECT score, correct_count FROM submission')
            .map(
              (r) => (r.read<double?>('score'), r.read<int?>('correct_count')),
            )
            .get();
        expect(scores, [(2.5, 1), (2.5, 1)]);
      },
    );

    test(
      'rescoring rounds by the chosen step and skips ungraded sheets',
      () async {
        final set = await examSets.createExamSet(title: 'Đề', questionCount: 3);
        final [variant] = await variants.addVariants(set.id, [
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
        ]);
        await submissions.addSubmission(
          SubmissionDraft(
            variantId: variant.id,
            rawMarks: const [],
            score: 3.25,
            correctCount: 1,
            status: SubmissionStatus.auto,
            scannedAt: DateTime.utc(2026),
          ),
        );
        await submissions.addSubmission(
          SubmissionDraft(
            variantId: variant.id,
            rawMarks: const [],
            status: SubmissionStatus.needsReview,
            scannedAt: DateTime.utc(2026),
          ),
        );
        await examSets.saveExamSetInfo(
          set.copyWith(roundingStep: 0.1),
          rescore: true,
        );
        final scores = await db
            .customSelect('SELECT score FROM submission ORDER BY score DESC')
            .map((r) => r.read<double?>('score'))
            .get();
        // 1 × 10 / 3 = 3.33… → 3.3 with step 0.1.
        expect(scores, [3.3, null]);
      },
    );
  });
}
