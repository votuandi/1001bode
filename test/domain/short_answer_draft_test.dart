import 'package:bode1001/domain/bank_draft.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:bode1001/domain/question_list.dart';
import 'package:bode1001/domain/short_answer.dart';
import 'package:flutter_test/flutter_test.dart';

const _question = QuestionDraft(
  type: QuestionType.shortAnswer,
  content: 'Tính',
);

QuestionWithOptions _stored(QuestionDraft draft) => QuestionWithOptions(
  Question(
    id: 'q',
    examSetId: 'e',
    position: 0,
    type: draft.type,
    content: draft.content,
    lockOptionOrder: false,
    shortAnswers: draft.acceptedAnswers,
    unfinishedAnswers: draft.unfinishedAnswers,
  ),
  const [],
);

void main() {
  test(
    'US-57-AC2 a point becomes a comma, spaces go, nothing else changes',
    () {
      for (final (typed, written) in [
        ('0.5', '0,5'),
        (' 0 , 5 ', '0,5'),
        ('-1.5\n', '-1,5'),
        ('\u22122', '-2'),
        ('\u20132', '-2'),
        ('1.2.3', '1,2,3'),
        ('12345', '12345'),
        ('abc', 'abc'),
        ('  ', ''),
      ]) {
        expect(normalizeShortAnswer(typed), written, reason: '"$typed"');
      }
    },
  );

  test('US-57-AC3 suggestions have the same value, fit the sheet and are not '
      'listed yet', () {
    for (final (typed, suggested) in [
      (['0,5'], ['0,50']),
      (['0,50'], ['0,5']),
      (['0,5', '0,50'], <String>[]),
      (['5'], ['5,0', '5,00']),
      (['05'], ['5', '5,0', '5,00']),
      (['-1,5'], <String>[]),
      (['-2'], ['-2,0']),
      (['-0'], ['0', '0,0', '0,00']),
      (['1234'], <String>[]),
      (['1,2,3', '', '1,'], <String>[]),
      (['12', '0,5'], ['12,0', '0,50']),
    ]) {
      final result = shortAnswerSuggestions(typed);
      expect(result, suggested, reason: '$typed');
      expect(result.every(isValidShortAnswer), isTrue);
    }
  });

  test('problems are told per field; a blank field is no answer', () {
    expect(shortAnswerProblems(['0,5', '', '12345', '0,5', '-']), [
      null,
      null,
      ShortAnswerProblem.notFillable,
      ShortAnswerProblem.repeated,
      ShortAnswerProblem.notFillable,
    ]);
    expect(['-', '1,', '-1,'].every(isShortAnswerStart), isTrue);
    expect(['123,', '1,2,', ',', '--', 'a'].any(isShortAnswerStart), isFalse);
  });

  test('US-57-AC1 complete only with a valid answer and no other text', () {
    void expectIssue(QuestionDraft draft, Matcher issue) {
      final stored = _stored(draft);
      expect(draft.isComplete, isFalse);
      expect(isQuestionComplete(stored), isFalse);
      expect(QuestionIssue.of(stored), issue);
    }

    expectIssue(_question, isA<MissingShortAnswer>());
    expectIssue(
      _question.withShortAnswers(['', ' ']),
      isA<MissingShortAnswer>(),
    );
    for (final typed in [
      ['12345'],
      ['1,2,3'],
      ['0,5', '1,'],
      ['0,5', '0,5'],
    ]) {
      final draft = _question.withShortAnswers(typed);
      expectIssue(draft, isA<InvalidShortAnswer>());
      expect(QuestionDraft.fromQuestion(_stored(draft)), draft);
    }
    final zero = _question.withShortAnswers(['0', '']);
    expect(zero.acceptedAnswers, ['0']);
    expect(zero.isComplete, isTrue);
    expect(isQuestionComplete(_stored(zero)), isTrue);
    expectIssue(zero.withContent(''), isA<MissingContent>());
    expectIssue(zero.withContent(r'$\frac{1$'), isA<InvalidFormula>());
  });

  test('changing the type drops only what the new type cannot hold, and says '
      'so before', () {
    const mcq = QuestionDraft(
      content: 'Câu',
      imagePath: 'question_images/q.jpg',
      options: ['1', '', '', ''],
      correctIndex: 1,
    );
    expect(mcq.losesAnswersAs(QuestionType.trueFalse), isFalse);
    expect(mcq.losesAnswersAs(QuestionType.shortAnswer), isTrue);
    final short = mcq.withType(QuestionType.shortAnswer);
    expect(short.content, 'Câu');
    expect(short.imagePath, mcq.imagePath);
    expect(short.losesAnswersAs(QuestionType.mcq4), isFalse);
    final answered = short.withShortAnswers(['5']);
    expect(answered.losesAnswersAs(QuestionType.mcq4), isTrue);
    expect(answered.withType(QuestionType.mcq4).shortAnswers, isEmpty);
    expect(
      const QuestionDraft().losesAnswersAs(QuestionType.shortAnswer),
      false,
    );
  });

  test('US-57-AC4 a kept question holds the answers as typed; one kept before '
      'US-57 opens without any', () {
    final draft = BankDraft(
      question: _question.withShortAnswers(['0,5', '1,2,3']),
      tagIds: const {},
    );
    final json = draft.toJson();
    expect(BankDraft.fromJson(json).question, draft.question);
    expect(
      BankDraft.fromJson({...json}..remove('short_answers'))
          .question
          .shortAnswers,
      isEmpty,
    );
    expect(
      () => BankDraft.fromJson({
        ...json,
        'short_answers': [1],
      }),
      throwsA(anything),
    );
  });
}
