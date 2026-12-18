/// Scoring rules shared by the exam-set form (US-10) and grading:
/// score = correct answers × max score ÷ number of questions, rounded by the
/// set's step (docs/01-ke-hoach-san-pham.md, "Tính điểm").
library;

/// How a score is rounded ("Làm tròn điểm"). Stored as
/// `exam_set.rounding_step`; 0 means no rounding.
enum ScoreRounding {
  quarter(0.25),
  tenth(0.1),
  none(0);

  const ScoreRounding(this.step);

  final double step;

  /// The rounding stored as [step]; an unknown step counts as no rounding.
  static ScoreRounding fromStep(double step) => values.firstWhere(
    (r) => (r.step - step).abs() < 1e-9,
    orElse: () => none,
  );
}

/// Points one correct answer is worth.
double pointsPerQuestion({
  required double maxScore,
  required int questionCount,
}) => maxScore / questionCount;

/// [raw] rounded to the nearest multiple of the rounding step, halves up.
double roundScore(double raw, ScoreRounding rounding) {
  if (rounding == ScoreRounding.none) return raw;
  // The epsilon keeps 6.65 / 0.1 = 66.4999… rounding up like 66.5.
  final steps = (raw / rounding.step + 0.5 + 1e-9).floorToDouble();
  return _clean(steps * rounding.step);
}

/// The score of a sheet with [correct] right answers out of [questionCount].
double computeScore({
  required int correct,
  required int questionCount,
  required double maxScore,
  required ScoreRounding rounding,
}) => roundScore(correct * maxScore / questionCount, rounding);

/// A score or a point value for display: decimal comma, at most two
/// decimals, no trailing zeros ("0,5", "10", "0,33").
String formatScore(double value) {
  var text = value.toStringAsFixed(2);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '');
    if (text.endsWith('.')) text = text.substring(0, text.length - 1);
  }
  return text.replaceAll('.', ',');
}

/// Drops floating-point noise such as 0.30000000000000004.
double _clean(double value) => double.parse(value.toStringAsFixed(6));
