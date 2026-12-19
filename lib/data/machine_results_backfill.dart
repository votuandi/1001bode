import 'package:drift/drift.dart';

import 'package:omr/omr.dart';

import '../domain/grading.dart';
import 'database.dart';

/// v8 migration (US-27): sheets graded before the machine result was kept
/// apart had no fix by hand yet, so their student number and status are the
/// machine's. Their answers are read again from `raw_marks` with the same
/// fill classifier as the camera (threshold over the answer bubbles of that
/// sheet); an unsure bubble stays "cần xem lại", never a guess.
Future<void> backfillMachineResults(AppDatabase db) async {
  await db.customStatement(
    'UPDATE submission SET machine_student_code = student_code, '
    'machine_status = status',
  );
  final rows = await db
      .customSelect('SELECT id, raw_marks FROM submission')
      .get();
  const marks = DoubleMatrixConverter();
  const answers = SheetAnswersConverter();
  for (final row in rows) {
    final read = machineAnswersFromMarks(
      marks.fromSql(row.read<String>('raw_marks')),
    );
    await db.customUpdate(
      'UPDATE submission SET machine_answers = ? WHERE id = ?',
      variables: [
        Variable<String>(answers.toSql(read)),
        Variable<String>(row.read<String>('id')),
      ],
    );
  }
}

/// The reader's answer per question from the fill of each bubble A–D.
List<SheetAnswer> machineAnswersFromMarks(List<List<double>> rawMarks) {
  final fills = [for (final q in rawMarks) ...q];
  if (fills.isEmpty) return const [];
  final threshold = fillThresholdOtsu(fills);
  return [
    for (final q in rawMarks)
      switch (readMarkGroup(q, threshold)) {
        MarkGroupReading(status: MarkStatus.marked, :final index) =>
          SheetAnswer(choice: index),
        MarkGroupReading(status: MarkStatus.blank) => const SheetAnswer(),
        MarkGroupReading(status: MarkStatus.multiple) => const SheetAnswer(
          multiple: true,
        ),
        MarkGroupReading(status: MarkStatus.needsReview) => const SheetAnswer(
          needsReview: true,
        ),
      },
  ];
}
