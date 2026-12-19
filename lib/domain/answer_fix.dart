/// Changing the correct answer of a locked exam set and regrading every
/// graded sheet (US-28): the only change a shuffled set allows (AGENTS.md
/// rule 5). The new answer reaches each variant through its stored
/// `question_order` and `option_orders`; nothing is shuffled again.
library;

import 'grading.dart';
import 'scoring.dart';
import 'submission.dart';
import 'variant.dart';

/// [variant]'s answer key once the question at original [position] has
/// [answer]: an original option index 0–3 (A–D as authored), or
/// [scoreAllAnswer] when every sheet scores on it. Only the printed rows of
/// that question change.
///
/// Throws [ArgumentError] when [answer] is out of range or the variant does
/// not print the question with four options.
List<int> remapAnswerKey(Variant variant, int position, int answer) {
  if (answer != scoreAllAnswer && (answer < 0 || answer > 3)) {
    throw ArgumentError.value(answer, 'answer', 'not an option or all');
  }
  final key = [...variant.answerKey];
  var found = false;
  for (var i = 0; i < variant.questionOrder.length; i++) {
    if (variant.questionOrder[i] != position) continue;
    found = true;
    if (answer == scoreAllAnswer) {
      key[i] = scoreAllAnswer;
      continue;
    }
    final printed = variant.optionOrders[i].indexOf(answer);
    if (printed < 0) {
      throw ArgumentError(
        'Variant ${variant.code} does not print option $answer of question '
        '${position + 1}',
      );
    }
    key[i] = printed;
  }
  if (!found) {
    throw ArgumentError(
      'Variant ${variant.code} does not print question ${position + 1}',
    );
  }
  return List.unmodifiable(key);
}

/// What a sheet stores after regrading.
class Regrade {
  const Regrade({
    required this.score,
    required this.correctCount,
    required this.status,
  });

  final double? score;
  final int? correctCount;
  final SubmissionStatus status;
}

/// [submission] graded again against [answerKey] of its variant. Its answers
/// stay as they are: the teacher's when fixed by hand (US-28-AC2), the
/// reader's otherwise. A sheet with no stored answers cannot be regraded:
/// it keeps its score and becomes "cần xem lại" (AGENTS.md rule 2).
Regrade regradeSubmission(
  Submission submission, {
  required List<int> answerKey,
  required double maxScore,
  required ScoreRounding rounding,
}) {
  if (submission.manualAnswers == null && submission.machineAnswers == null) {
    return Regrade(
      score: submission.score,
      correctCount: submission.correctCount,
      status: SubmissionStatus.needsReview,
    );
  }
  final grade = gradeSheet(
    answers: submission.answers,
    answerKey: answerKey,
    maxScore: maxScore,
    rounding: rounding,
  );
  return Regrade(
    score: grade.score,
    correctCount: grade.correctCount,
    status: submission.status,
  );
}

/// One change of a correct answer, for the log in the exam-set screen
/// (US-28-AC3).
class AnswerChange {
  const AnswerChange({
    required this.id,
    required this.examSetId,
    required this.questionId,
    required this.position,
    required this.fromAnswer,
    required this.toAnswer,
    required this.changedAt,
    required this.regradedCount,
    required this.changedScoreCount,
  });

  final String id;
  final String examSetId;
  final String questionId;

  /// 0-based original position of the question when it was changed.
  final int position;

  /// Original option index 0–3, or [scoreAllAnswer].
  final int fromAnswer;
  final int toAnswer;
  final DateTime changedAt;

  /// Sheets graded again.
  final int regradedCount;

  /// Of them, sheets whose score changed.
  final int changedScoreCount;
}

/// What changing an answer did, for the snackbar.
class RegradeSummary {
  const RegradeSummary({required this.regraded, required this.changedScores});

  final int regraded;
  final int changedScores;
}
