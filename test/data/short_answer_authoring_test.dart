import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:bode1001/domain/question_structure.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';
import '../support/three_part_set.dart';

/// One accepted answer, one that does not fit the sheet, one repeated.
final _typed = const QuestionDraft(
  type: QuestionType.shortAnswer,
  content: 'Tính',
).withShortAnswers(['0,5', '12345', '0,5']);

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

  Future<Question> add(String setId) => exams.addQuestion(
    setId,
    type: _typed.type,
    content: _typed.content,
    options: _typed.toOptionDrafts(),
    shortAnswers: _typed.acceptedAnswers,
    unfinishedAnswers: _typed.unfinishedAnswers,
  );

  Future<void> expectKept(String setId) async {
    final row = (await exams.getQuestions(setId)).single;
    expect(row.question.shortAnswers, ['0,5']);
    expect(row.question.unfinishedAnswers, ['12345', '0,5']);
    expect(QuestionDraft.fromQuestion(row).shortAnswers, _typed.shortAnswers);
    expect(isQuestionComplete(row), isFalse);
  }

  test('US-57-AC4 what is typed but not acceptable is stored, duplicated, '
      'deleted and restored, never as an accepted answer', () async {
    final set = await threeParts();
    final question = await add(set.id);
    await expectKept(set.id);
    final copy = await exams.duplicateExamSet(set.id, title: 'Bản sao');
    await expectKept(copy.id);
    final removed = (await exams.removeQuestion(question.id))!;
    await exams.restoreQuestion(removed);
    await expectKept(set.id);
    final deleted = (await exams.deleteExamSet(set.id))!;
    await exams.restoreExamSet(deleted);
    await expectKept(set.id);

    await exams.updateQuestion(
      question.copyWith(shortAnswers: ['0,5', '0,50'], unfinishedAnswers: []),
      const [],
    );
    final row = (await exams.getQuestions(set.id)).single;
    expect(row.question.shortAnswers, ['0,5', '0,50']);
    expect(isQuestionComplete(row), isTrue);
  });

  test('US-57-AC4 it goes to the bank, inside it and back', () async {
    final set = await threeParts();
    final question = await add(set.id);
    final [id] = await bank.saveFromExamSet(
      set.id,
      {question.id},
      tagIds: const {},
      includeDuplicates: false,
    );
    final copy = await bank.duplicateBankQuestion(id);
    final other = await threeParts();
    await bank.copyToExamSet(copy.id, other.id);
    await expectKept(other.id);
    for (final s in await bank.watchBankQuestionSummaries().first) {
      expect(s.question.unfinishedAnswers, _typed.unfinishedAnswers);
    }
    // Not the same question as the finished one.
    expect(
      await bank.findDuplicates(
        'Tính',
        const [],
        type: QuestionType.shortAnswer,
        shortAnswers: ['0,5'],
      ),
      isEmpty,
    );
  });

  test('unfinished answers are refused on the other types', () async {
    final set = await threeParts();
    await expectLater(
      exams.addQuestion(
        set.id,
        content: 'Câu',
        options: mcqOptions,
        unfinishedAnswers: ['1,'],
      ),
      throwsA(isA<QuestionStructureException>()),
    );
  });
}
