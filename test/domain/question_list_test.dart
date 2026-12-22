import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_list.dart';
import 'package:flutter_test/flutter_test.dart';

QuestionWithOptions _q(
  int position, {
  String content = 'Câu hỏi',
  List<String> options = const ['A', 'B', 'C', 'D'],
  int? correct = 0,
}) => QuestionWithOptions(
  Question(
    id: 'q$position',
    examSetId: 's',
    position: position,
    type: QuestionType.mcq4,
    content: content,
    lockOptionOrder: false,
  ),
  [
    for (final (i, text) in options.indexed)
      AnswerOption(
        id: 'q$position-$i',
        questionId: 'q$position',
        originalIndex: i,
        content: text,
        isCorrect: i == correct,
      ),
  ],
);

void main() {
  test('invalid formulas warn even with a correct answer', () {
    expect(
      QuestionIssue.of(_q(0, content: r'$x')),
      isA<InvalidFormula>().having((issue) => issue.option, "option", isNull),
    );
    expect(
      QuestionIssue.of(_q(1, options: const ['A', r'$y', 'C', 'D'])),
      isA<InvalidFormula>().having((issue) => issue.option, "option", 1),
    );
  });
  group('QuestionListStatus', () {
    test('journey 5: 2 unwritten and 1 incomplete; question 7 comes first', () {
      final questions = [
        for (var i = 0; i < 18; i++)
          i == 6 ? _q(i, options: const ['A', 'B', 'C', '']) : _q(i),
      ];
      final status = QuestionListStatus.of(questions, planned: 20);

      expect(status.unwritten, 2);
      expect(status.incomplete, [6]);
      expect(status.nextToFix, 6);
      expect(status.canAdd, isTrue);
      expect(status.readyToShuffle, isFalse);
    });

    test('journey 6: every planned question written and complete', () {
      final status = QuestionListStatus.of([
        for (var i = 0; i < 3; i++) _q(i),
      ], planned: 3);

      expect(status.readyToShuffle, isTrue);
      expect(status.canAdd, isFalse);
      expect(status.nextToFix, isNull);
    });

    test('only unwritten questions point at the next one to write', () {
      final status = QuestionListStatus.of([_q(0)], planned: 3);
      expect(status.nextToFix, 1);
    });

    test('more than planned is not ready and cannot grow', () {
      final status = QuestionListStatus.of([
        for (var i = 0; i < 4; i++) _q(i),
      ], planned: 3);
      expect(status.overPlanned, isTrue);
      expect(status.canAdd, isFalse);
      expect(status.readyToShuffle, isFalse);
    });

    test('no planned count: any number, ready when complete', () {
      expect(QuestionListStatus.of([], planned: null).readyToShuffle, isFalse);
      final status = QuestionListStatus.of([_q(0)], planned: null);
      expect(status.canAdd, isTrue);
      expect(status.readyToShuffle, isTrue);
    });
  });

  group('QuestionIssue', () {
    test('names the first thing a question lacks', () {
      expect(QuestionIssue.of(_q(0)), isNull);
      expect(QuestionIssue.of(_q(0, content: ' ')), isA<MissingContent>());
      expect(
        QuestionIssue.of(_q(0, options: const ['A', '', 'C', ''])),
        isA<MissingOptions>().having((m) => m.indexes, 'indexes', [1, 3]),
      );
      expect(QuestionIssue.of(_q(0, correct: null)), isA<MissingCorrect>());
      expect(correctIndexOf(_q(0, correct: 2)), 2);
    });
  });
}
