/// Grading one answer sheet against the stored answer key of its variant
/// (docs/01-ke-hoach-san-pham.md, "Chấm bài bằng camera", step 10) and the
/// guard against saving the same sheet twice (US-25).
library;

import 'scoring.dart';
import 'variant.dart' show scoreAllAnswer;

/// What the reader saw for one question, in printed order.
class SheetAnswer {
  const SheetAnswer({
    this.choice,
    this.multiple = false,
    this.needsReview = false,
  });

  /// Printed option index 0–3 (A–D); null when blank or unsure.
  final int? choice;

  /// Two or more options clearly filled: wrong, never blank.
  final bool multiple;

  /// The reader was not sure (erased, faint, two marks near the threshold).
  final bool needsReview;

  @override
  bool operator ==(Object other) =>
      other is SheetAnswer &&
      other.choice == choice &&
      other.multiple == multiple &&
      other.needsReview == needsReview;

  @override
  int get hashCode => Object.hash(choice, multiple, needsReview);

  @override
  String toString() =>
      'SheetAnswer($choice, multiple: $multiple, '
      'needsReview: $needsReview)';
}

/// The result of one question.
enum AnswerOutcome { correct, wrong, blank, needsReview }

/// A graded sheet.
class SheetGrade {
  const SheetGrade({
    required this.outcomes,
    required this.score,
    required this.maxScore,
  });

  /// One per question of the variant, in printed order.
  final List<AnswerOutcome> outcomes;
  final double score;
  final double maxScore;

  int get questionCount => outcomes.length;
  int get correctCount =>
      outcomes.where((o) => o == AnswerOutcome.correct).length;

  /// Questions the teacher has to look at ("2 câu cần xem lại").
  int get reviewCount =>
      outcomes.where((o) => o == AnswerOutcome.needsReview).length;
}

/// Grades [answers] against [answerKey]: a question is right only when the
/// reader is sure of one mark and it is the key. An unsure question is never
/// counted right (no silent errors, AGENTS.md rule 2). A question missing
/// from [answers] counts as blank. A [scoreAllAnswer] question is right on
/// every sheet, blank or unsure included (US-28). Score = correct × [maxScore] ÷ number of
/// questions of the variant, rounded by [rounding].
SheetGrade gradeSheet({
  required List<SheetAnswer> answers,
  required List<int> answerKey,
  required double maxScore,
  required ScoreRounding rounding,
}) {
  final outcomes = [
    for (var i = 0; i < answerKey.length; i++)
      if (answerKey[i] == scoreAllAnswer)
        AnswerOutcome.correct
      else
        switch (i < answers.length ? answers[i] : const SheetAnswer()) {
          SheetAnswer(needsReview: true) => AnswerOutcome.needsReview,
          SheetAnswer(multiple: true) => AnswerOutcome.wrong,
          SheetAnswer(choice: null) => AnswerOutcome.blank,
          SheetAnswer(:final choice) when choice == answerKey[i] =>
            AnswerOutcome.correct,
          _ => AnswerOutcome.wrong,
        },
  ];
  final correct = outcomes.where((o) => o == AnswerOutcome.correct).length;
  return SheetGrade(
    outcomes: List.unmodifiable(outcomes),
    score: answerKey.isEmpty
        ? 0
        : computeScore(
            correct: correct,
            questionCount: answerKey.length,
            maxScore: maxScore,
            rounding: rounding,
          ),
    maxScore: maxScore,
  );
}

/// What makes two scans the same sheet (US-25-AC3): variant code, student
/// number and every answer.
class SheetFingerprint {
  const SheetFingerprint({
    required this.variantCode,
    required this.studentCode,
    required this.choices,
  });

  final String variantCode;
  final String? studentCode;
  final List<int?> choices;

  @override
  bool operator ==(Object other) =>
      other is SheetFingerprint &&
      other.variantCode == variantCode &&
      other.studentCode == studentCode &&
      _sameChoices(other.choices, choices);

  @override
  int get hashCode =>
      Object.hash(variantCode, studentCode, Object.hashAll(choices));

  @override
  String toString() => 'SheetFingerprint($variantCode, …)';

  static bool _sameChoices(List<int?> a, List<int?> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Remembers the sheets saved in the last [window] so a sheet left in front
/// of the camera, or captured again by hand, is not saved twice.
class RepeatSheetGuard {
  RepeatSheetGuard({this.window = const Duration(seconds: 3)});

  final Duration window;
  final _savedAt = <SheetFingerprint, Duration>{};

  /// [sheet] was saved less than [window] before [now] (monotonic time).
  bool isRepeat(SheetFingerprint sheet, Duration now) {
    _savedAt.removeWhere((_, at) => now - at >= window);
    final at = _savedAt[sheet];
    return at != null && now - at < window;
  }

  void remember(SheetFingerprint sheet, Duration now) => _savedAt[sheet] = now;
}

/// A sheet of a "3 phần" set cannot be graded yet: only Phần I has a grading
/// rule, and a score without the other parts would be wrong. US-62 grades all
/// three and removes this.
class ThreePartGradingUnsupported extends StateError {
  ThreePartGradingUnsupported(String examSetId)
    : super('Exam set $examSetId has three parts, which are not graded yet');
}
