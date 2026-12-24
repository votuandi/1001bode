import 'question.dart';
import 'short_answer.dart';

/// What is wrong with the parts of a question for its [QuestionType].
enum QuestionStructureProblem {
  /// A true/false question without exactly four statements a–d.
  statementCount,

  /// A short-answer question with options.
  unexpectedOptions,

  /// Accepted answers on a question that is not short-answer.
  unexpectedShortAnswers,

  /// An accepted answer that [isValidShortAnswer] refuses.
  invalidShortAnswer,

  /// The same accepted answer twice.
  repeatedShortAnswer,
}

/// A question refused because its data does not fit its type; nothing was
/// stored.
class QuestionStructureException implements Exception {
  const QuestionStructureException(this.problem, this.detail);

  final QuestionStructureProblem problem;

  /// For debugging; screens word their own message from [problem].
  final String detail;

  @override
  String toString() => 'QuestionStructureException(${problem.name}): $detail';
}

/// Throws [QuestionStructureException] unless [options] and [shortAnswers]
/// fit [type]. [unfinishedAnswers] may hold any text, on a short-answer
/// question.
///
/// Only the structure: texts may still be blank and a short-answer question
/// may have no answer yet while it is being written (`isQuestionComplete`
/// checks that). Options of a four-answer question are not checked here.
void checkQuestionStructure({
  required QuestionType type,
  required int optionTotal,
  required List<String> shortAnswers,
  List<String> unfinishedAnswers = const [],
}) {
  if (type != QuestionType.shortAnswer &&
      (shortAnswers.isNotEmpty || unfinishedAnswers.isNotEmpty)) {
    throw QuestionStructureException(
      QuestionStructureProblem.unexpectedShortAnswers,
      'a ${type.name} question has no short answers',
    );
  }
  switch (type) {
    case QuestionType.mcq4:
      break;
    case QuestionType.trueFalse:
      if (optionTotal != optionCount) {
        throw QuestionStructureException(
          QuestionStructureProblem.statementCount,
          'a true/false question has $optionCount statements, '
          'got $optionTotal',
        );
      }
    case QuestionType.shortAnswer:
      if (optionTotal != 0) {
        throw QuestionStructureException(
          QuestionStructureProblem.unexpectedOptions,
          'a short-answer question has no options, got $optionTotal',
        );
      }
      final seen = <String>{};
      for (final answer in shortAnswers) {
        if (!isValidShortAnswer(answer)) {
          throw QuestionStructureException(
            QuestionStructureProblem.invalidShortAnswer,
            '"$answer" cannot be filled in on the sheet',
          );
        }
        if (!seen.add(answer)) {
          throw QuestionStructureException(
            QuestionStructureProblem.repeatedShortAnswer,
            '"$answer" is listed twice',
          );
        }
      }
  }
}
