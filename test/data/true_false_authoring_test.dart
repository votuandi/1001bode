import 'dart:io';

import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/question_images.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/domain/bank_draft.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';
import '../support/three_part_set.dart';

/// a Đúng, b Sai, c and d not chosen.
final _halfDone = QuestionDraft(
  type: QuestionType.trueFalse,
  content: 'Cho hàm số y = x²',
  options: const ['Ý a', 'Ý b', 'Ý c', 'Ý d'],
).withVerdict(0, true).withVerdict(1, false);

const _halfVerdicts = [true, false, null, null];

void main() {
  late AppDatabase db;
  late ExamSetRepository exams;
  late QuestionBankRepository bank;

  setUp(() {
    db = openTestDatabase();
    exams = ExamSetRepository(db);
    bank = QuestionBankRepository(db);
  });
  tearDown(() => db.close());

  Future<ExamSet> threeParts() => exams.createExamSet(
    title: 'Đề 3 phần',
    kind: ExamSetKind.threeParts,
    partPoints: threePartPoints,
    partCounts: threePartCounts,
  );

  Future<Question> add(String setId, QuestionDraft draft) => exams.addQuestion(
    setId,
    type: draft.type,
    content: draft.content,
    options: draft.toOptionDrafts(),
  );

  Future<QuestionWithOptions> single(String setId) async =>
      (await exams.getQuestions(setId)).single;

  void expectHalfDone(QuestionWithOptions row) {
    expect(QuestionDraft.fromQuestion(row).verdicts, _halfVerdicts);
    expect(isQuestionComplete(row), isFalse);
  }

  group('US-56-AC1 a statement without Đúng or Sai is never read as Sai', () {
    test('stored, edited, duplicated, deleted and restored', () async {
      final set = await threeParts();
      final question = await add(set.id, _halfDone);
      expectHalfDone(await single(set.id));

      final copy = await exams.duplicateExamSet(set.id, title: 'Bản sao');
      expectHalfDone(await single(copy.id));

      final removed = (await exams.removeQuestion(question.id))!;
      await exams.restoreQuestion(removed);
      expectHalfDone(await single(set.id));

      final deleted = (await exams.deleteExamSet(set.id))!;
      await exams.restoreExamSet(deleted);
      expectHalfDone(await single(set.id));

      final done = _halfDone.withVerdict(2, true).withVerdict(3, false);
      await exams.updateQuestion(question, done.toOptionDrafts());
      final stored = await single(set.id);
      expect(QuestionDraft.fromQuestion(stored).verdicts, [
        true,
        false,
        true,
        false,
      ]);
      expect(isQuestionComplete(stored), isTrue);
    });

    test('copied to the bank, inside it and back to an exam set', () async {
      final set = await threeParts();
      final question = await add(set.id, _halfDone);
      final [id] = await bank.saveFromExamSet(
        set.id,
        {question.id},
        tagIds: const {},
        includeDuplicates: false,
      );
      final copy = await bank.duplicateBankQuestion(id);
      final other = await threeParts();
      await bank.copyToExamSet(copy.id, other.id);

      expectHalfDone(await single(other.id));
      for (final summary in await bank.watchBankQuestionSummaries().first) {
        expect(summary.verdicts, _halfVerdicts);
      }
    });

    test('not a duplicate of the same question with Sai chosen', () async {
      final sai = _halfDone.withVerdict(2, false).withVerdict(3, false);
      await bank.addBankQuestion(
        type: sai.type,
        content: sai.content,
        options: sai.toOptionDrafts(),
      );
      Future<int> same(QuestionDraft d) async => (await bank.findDuplicates(
        d.content,
        d.toOptionDrafts(),
        type: d.type,
      )).length;
      expect(await same(sai), 1);
      expect(await same(_halfDone), 0);
    });
  });

  test('US-56-AC2 a "4 đáp án" set refuses a Đúng/Sai question, written, '
      'changed into one or picked from the bank', () async {
    final set = await exams.createExamSet(title: 'Đề 4 đáp án');
    await expectLater(add(set.id, _halfDone), throwsStateError);
    final mcq = await exams.addQuestion(
      set.id,
      content: 'Câu 1',
      options: mcqOptions,
    );
    await expectLater(
      exams.updateQuestion(
        mcq.copyWith(type: QuestionType.trueFalse),
        _halfDone.toOptionDrafts(),
      ),
      throwsStateError,
    );
    final stored = await bank.addBankQuestion(
      type: QuestionType.trueFalse,
      content: 'Câu kho',
      options: statements,
    );
    await expectLater(
      bank.appendFromBank(set.id, [stored.id]),
      throwsStateError,
    );
    final row = await single(set.id);
    expect(row.question.type, QuestionType.mcq4);
    expect(correctOf(row), [1]);
  });

  group('US-56-AC3 unfinished edits of the bank editor', () {
    final draft = BankDraft(
      question: _halfDone
          .withImage('question_images/q.jpg')
          .withOptionImage(3, 'question_images/d.jpg')
          .withLockOptionOrder(true),
      tagIds: const {'t1', 't2'},
      baseTagIds: const {'t1', 't3'},
    );

    test('are kept whole, one per question, outside the bank list', () async {
      final stored = await bank.addBankQuestion(
        type: QuestionType.trueFalse,
        content: 'Câu kho',
        options: statements,
      );
      await bank.saveDraft(null, draft);
      const edit = BankDraft(
        question: QuestionDraft(content: 'Đang sửa', correctIndex: 2),
        tagIds: {},
      );
      await bank.saveDraft(stored.id, edit);

      final kept = (await bank.getDraft(null))!;
      expect(kept.question, draft.question);
      expect(kept.tagIds, draft.tagIds);
      expect(kept.baseTagIds, draft.baseTagIds);
      expect((await bank.getDraft(stored.id))!.question, edit.question);
      expect(await bank.watchBankQuestions().first, hasLength(1));

      await bank.deleteDraft(null);
      expect(await bank.getDraft(null), isNull);
      await bank.deleteBankQuestion(stored.id);
      expect(await bank.getDraft(stored.id), isNull);
    });

    test('an unreadable one neither stops the picture sweep nor loses its '
        'pictures', () async {
      final base = await Directory.systemTemp.createTemp('bode_draft');
      addTearDown(() => base.delete(recursive: true));
      final hourAgo = DateTime.now().subtract(const Duration(hours: 1));
      for (final name in ['q', 'orphan']) {
        final file = File('${base.path}/question_images/$name.jpg');
        await file.create(recursive: true);
        await file.setLastModified(hourAgo);
      }
      await db.customStatement(
        "INSERT INTO bank_draft (id, draft) VALUES ('new', "
        '\'{"type":"loại lạ","image":"question_images/q.jpg"}\')',
      );
      final images = QuestionImageStore(db, baseDirectory: () async => base);
      expect(await images.deleteOrphans(), 1);
      expect(
        await (await images.resolve('question_images/q.jpg')).exists(),
        isTrue,
      );
    });

    test('keep their pictures through the start-up sweep', () async {
      final base = await Directory.systemTemp.createTemp('bode_draft');
      addTearDown(() => base.delete(recursive: true));
      final hourAgo = DateTime.now().subtract(const Duration(hours: 1));
      for (final name in ['q', 'd', 'orphan']) {
        final file = File('${base.path}/question_images/$name.jpg');
        await file.create(recursive: true);
        await file.setLastModified(hourAgo);
      }
      await bank.saveDraft(null, draft);
      final images = QuestionImageStore(db, baseDirectory: () async => base);
      expect(await images.deleteOrphans(), 1);
      expect(
        await (await images.resolve('question_images/q.jpg')).exists(),
        isTrue,
      );
      expect(
        await (await images.resolve('question_images/d.jpg')).exists(),
        isTrue,
      );
    });
  });
}

List<int> correctOf(QuestionWithOptions row) => [
  for (final o in row.options)
    if (o.isCorrect) o.originalIndex,
];
