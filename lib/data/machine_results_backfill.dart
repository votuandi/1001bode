import 'package:drift/drift.dart';

import 'package:omr/omr.dart';

import '../domain/grading.dart';
import '../domain/scoring.dart';
import '../domain/submission.dart';
import 'database.dart';

/// v8 migration (US-27): sheets graded before the machine result was kept
/// apart had no fix by hand yet, so their student number is the machine's.
/// Their answers are read again from `raw_marks` ([machineAnswersFromMarks]);
/// a question that may have been read otherwise is "cần xem lại", never a
/// guess. When the answers read again do not give the stored result (fewer
/// right, or a question now unsure on a sheet stored as sure), the sheet is
/// regraded from them and becomes "cần xem lại": the score in the list then
/// matches the review screen and the teacher sees the sheet needs a look
/// (AGENTS.md rule 2).
Future<void> backfillMachineResults(AppDatabase db) async {
  final rows = await db
      .customSelect(
        'SELECT s.id, s.raw_marks, s.correct_count, s.status, '
        'v.answer_key, e.max_score, e.rounding_step FROM submission s '
        'JOIN variant v ON v.id = s.variant_id '
        'JOIN exam_set e ON e.id = v.exam_set_id',
      )
      .get();
  const marks = DoubleMatrixConverter();
  const answers = SheetAnswersConverter();
  const key = IntListConverter();
  for (final row in rows) {
    final read = machineAnswersFromMarks(
      marks.fromSql(row.read<String>('raw_marks')),
    );
    final grade = gradeSheet(
      answers: read,
      answerKey: key.fromSql(row.read<String>('answer_key')),
      maxScore: row.read<double>('max_score'),
      rounding: ScoreRounding.fromStep(row.read<double>('rounding_step')),
    );
    final storedAuto = row.read<String>('status') == SubmissionStatus.auto.name;
    final agrees =
        grade.correctCount == row.read<int>('correct_count') &&
        !(storedAuto && grade.reviewCount > 0);
    if (agrees) {
      await db.customUpdate(
        'UPDATE submission SET machine_answers = ?, '
        'machine_student_code = student_code, machine_status = status '
        'WHERE id = ?',
        variables: [
          Variable<String>(answers.toSql(read)),
          Variable<String>(row.read<String>('id')),
        ],
      );
    } else {
      const review = SubmissionStatus.needsReview;
      await db.customUpdate(
        'UPDATE submission SET machine_answers = ?, '
        'machine_student_code = student_code, machine_status = ?, '
        'status = ?, score = ?, correct_count = ? WHERE id = ?',
        variables: [
          Variable<String>(answers.toSql(read)),
          Variable<String>(review.name),
          Variable<String>(review.name),
          Variable<double>(grade.score),
          Variable<int>(grade.correctCount),
          Variable<String>(row.read<String>('id')),
        ],
      );
    }
  }
}

/// The reader's answer per question from the fill of each bubble A–D, for a
/// sheet graded before v8.
///
/// The camera's fill threshold came from every bubble of the sheet, the
/// student number and variant code grids included, and `raw_marks` keeps only
/// the answer bubbles. So each question is read again under thresholds built
/// from the answer bubbles plus stand-ins for the grids (none to all of their
/// columns filled, ink from faint to black, paper as on this sheet). A
/// question whose reading is not the same under all of them is "cần xem lại":
/// the camera may have read it either way.
List<SheetAnswer> machineAnswersFromMarks(List<List<double>> rawMarks) {
  final fills = [for (final q in rawMarks) ...q];
  if (fills.isEmpty) return const [];
  final thresholds = _possibleThresholds(fills);
  return [
    for (final q in rawMarks)
      _sameEverywhere([for (final t in thresholds) _read(q, t)]),
  ];
}

SheetAnswer _read(List<double> fills, FillThreshold t) =>
    switch (readMarkGroup(fills, t)) {
      MarkGroupReading(status: MarkStatus.marked, :final index) => SheetAnswer(
        choice: index,
      ),
      MarkGroupReading(status: MarkStatus.blank) => const SheetAnswer(),
      MarkGroupReading(status: MarkStatus.multiple) => const SheetAnswer(
        multiple: true,
      ),
      MarkGroupReading(status: MarkStatus.needsReview) => const SheetAnswer(
        needsReview: true,
      ),
    };

SheetAnswer _sameEverywhere(List<SheetAnswer> readings) =>
    readings.every((r) => r == readings.first)
    ? readings.first
    : const SheetAnswer(needsReview: true);

/// Thresholds the camera could have had for a sheet with answer bubbles
/// [fills]: the answers alone, and with the 90 grid bubbles of SheetLayout v1
/// added, of which none, the student number, or all columns are filled.
List<FillThreshold> _possibleThresholds(List<double> fills) {
  const digitColumns = SheetV1.studentIdColumns + SheetV1.variantCodeColumns;
  const gridBubbles = SheetV1.digitRows * digitColumns;
  final answersOnly = fillThresholdOtsu(fills);
  final paper = [
    for (final f in fills)
      if (f < answersOnly.threshold) f,
  ]..sort();
  final ink = [
    for (final f in fills)
      if (f >= answersOnly.threshold) f,
  ]..sort();
  // Paper of the grids: spread like this sheet's blank answer bubbles, or all
  // at its lightest or darkest blank bubble.
  final papers = paper.isEmpty
      ? [List<double>.filled(gridBubbles, answersOnly.blankLevel)]
      : [
          [
            for (var i = 0; i < gridBubbles; i++)
              paper[i * paper.length ~/ gridBubbles],
          ],
          List<double>.filled(gridBubbles, paper.first),
          List<double>.filled(gridBubbles, paper.last),
        ];
  // Ink of the grids: any pen from faint to black, and this sheet's marks
  // (lightest, middle, darkest). Wider than the same pen alone: a stand-in
  // too close to this sheet's ink missed readings the camera could make.
  final inks = {
    for (var v = 30; v <= 100; v += 5) v / 100,
    if (ink.isNotEmpty) ...[ink.first, ink[ink.length ~/ 2], ink.last],
  };
  final filledCounts = {
    0,
    for (var k = SheetV1.studentIdColumns; k <= digitColumns; k++) k,
  };
  return [
    answersOnly,
    for (final grid in papers)
      for (final k in filledCounts)
        if (k == 0)
          fillThresholdOtsu([...fills, ...grid])
        else
          for (final v in inks)
            fillThresholdOtsu([
              ...fills,
              ...grid.skip(k),
              for (var i = 0; i < k; i++) v,
            ]),
  ];
}
