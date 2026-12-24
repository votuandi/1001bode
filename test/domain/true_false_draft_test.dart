import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:bode1001/domain/question_list.dart';
import 'package:flutter_test/flutter_test.dart';

QuestionDraft _complete() => QuestionDraft(
  type: QuestionType.trueFalse,
  content: 'Phần dẫn',
  options: const ['1', '2', '3', '4'],
  verdicts: const [true, false, true, false],
);

QuestionWithOptions _stored(QuestionDraft draft) => QuestionWithOptions(
  Question(
    id: 'q',
    examSetId: 'e',
    position: 0,
    type: draft.type,
    content: draft.content,
    lockOptionOrder: false,
  ),
  [
    for (final (i, o) in draft.toOptionDrafts().indexed)
      AnswerOption(
        id: '$i',
        questionId: 'q',
        originalIndex: i,
        content: o.content,
        isCorrect: o.isCorrect,
        undecided: o.undecided,
      ),
  ],
);

void main() {
  void expectIncomplete(QuestionDraft draft, Matcher issue) {
    expect(draft.isComplete, isFalse);
    expect(isQuestionComplete(_stored(draft)), isFalse);
    expect(QuestionIssue.of(_stored(draft)), issue);
  }

  test('US-56-AC1 complete only with the stem, four texts and four '
      'Đúng/Sai', () {
    expect(_complete().isComplete, isTrue);
    expect(isQuestionComplete(_stored(_complete())), isTrue);
    expect(QuestionIssue.of(_stored(_complete())), isNull);

    expectIncomplete(_complete().withContent(' '), isA<MissingContent>());
    for (var i = 0; i < 4; i++) {
      expectIncomplete(
        _complete().withOption(i, ' '),
        isA<MissingOptions>().having((m) => m.indexes, 'indexes', [i]),
      );
      final verdicts = [..._complete().verdicts]..[i] = null;
      final undecided = QuestionDraft(
        type: QuestionType.trueFalse,
        content: 'Phần dẫn',
        options: const ['1', '2', '3', '4'],
        verdicts: verdicts,
      );
      expectIncomplete(
        undecided,
        isA<MissingVerdicts>().having((m) => m.indexes, 'indexes', [i]),
      );
      expect(undecided.firstMissingPart, i);
    }
  });

  test('all statements may be Đúng, or all Sai', () {
    for (final value in [true, false]) {
      var draft = _complete();
      for (var i = 0; i < 4; i++) {
        draft = draft.withVerdict(i, value);
      }
      expect(isQuestionComplete(_stored(draft)), isTrue);
    }
  });

  test('changing the type keeps the texts and never turns the correct '
      'answer into Đúng/Sai', () {
    const mcq = QuestionDraft(
      content: 'Câu',
      options: ['1', '2', '3', '4'],
      correctIndex: 1,
    );
    final changed = mcq.withType(QuestionType.trueFalse);
    expect(changed.options, mcq.options);
    expect(changed.missingVerdicts, {0, 1, 2, 3});
    expect(changed.toOptionDrafts().every((o) => o.undecided), isTrue);
    expect(changed.withType(QuestionType.mcq4), mcq);
  });
}
