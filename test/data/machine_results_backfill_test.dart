import 'dart:math';

import 'package:bode1001/data/machine_results_backfill.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omr/omr.dart';

/// What the camera read for [answerFills]: the fill threshold came from every
/// bubble of the sheet, answers plus student number and variant code
/// ([extraFills]), which `raw_marks` does not keep.
List<SheetAnswer> _cameraReading(
  List<List<double>> answerFills,
  List<double> extraFills,
) {
  final threshold = fillThresholdOtsu([
    for (final q in answerFills) ...q,
    ...extraFills,
  ]);
  return [
    for (final q in answerFills)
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

double _clamp(double v) => v.clamp(0.0, 1.0);

double _normal(Random r, double mean, double sd) {
  final u = 1 - r.nextDouble();
  final v = r.nextDouble();
  return mean + sd * sqrt(-2 * log(u)) * cos(2 * pi * v);
}

/// One random sheet: a pen (dark or faint), questions blank, marked, faint,
/// erased or with two marks, and a student number filled in or not.
(List<List<double>>, List<double>) _randomSheet(Random r) {
  final paper = 0.03 + r.nextDouble() * 0.12;
  final ink = 0.35 + r.nextDouble() * 0.6;
  double blank() => _clamp(_normal(r, paper, 0.02 + r.nextDouble() * 0.03));
  double mark() => _clamp(_normal(r, ink, 0.08));
  double between() => _clamp(paper + (ink - paper) * r.nextDouble());

  final count = 5 + r.nextInt(56);
  final answers = [
    for (var q = 0; q < count; q++)
      () {
        final row = [blank(), blank(), blank(), blank()];
        final kind = r.nextInt(10);
        final at = r.nextInt(4);
        if (kind < 6) row[at] = mark();
        if (kind == 6) row[at] = between();
        if (kind == 7) {
          row[at] = mark();
          row[(at + 1) % 4] = r.nextBool() ? mark() : between();
        }
        return row;
      }(),
  ];
  final grid =
      SheetV1.digitRows *
      (SheetV1.studentIdColumns + SheetV1.variantCodeColumns);
  final filled = switch (r.nextInt(3)) {
    0 => 0,
    1 => SheetV1.studentIdColumns,
    _ => SheetV1.studentIdColumns + 1 + r.nextInt(SheetV1.variantCodeColumns),
  };
  final extras = [for (var i = 0; i < grid; i++) i < filled ? mark() : blank()];
  return (answers, extras);
}

void main() {
  group(
    'US-27 rule 2: v8 backfill never claims a reading the camera did not make',
    () {
      test(
        '2000 random sheets: every answer is the camera\'s or "cần xem lại"',
        () {
          final silent = <String>[];
          for (var seed = 0; seed < 2000; seed++) {
            final (answers, extras) = _randomSheet(Random(seed));
            final camera = _cameraReading(answers, extras);
            final backfill = machineAnswersFromMarks(answers);
            for (var q = 0; q < answers.length; q++) {
              if (backfill[q].needsReview) continue;
              if (backfill[q] != camera[q]) {
                silent.add(
                  'seed $seed q${q + 1}: ${backfill[q]} vs ${camera[q]}',
                );
              }
            }
          }
          expect(silent, isEmpty, reason: silent.take(5).join('\n'));
        },
      );

      test('a clear sheet is read as is', () {
        expect(
          machineAnswersFromMarks(const [
            [0.92, 0.05, 0.04, 0.06],
            [0.05, 0.06, 0.04, 0.05],
            [0.05, 0.9, 0.91, 0.04],
            [0.04, 0.05, 0.88, 0.06],
          ]),
          const [
            SheetAnswer(choice: 0),
            SheetAnswer(),
            SheetAnswer(multiple: true),
            SheetAnswer(choice: 2),
          ],
        );
      });
    },
  );
}
