import 'package:bode1001/domain/scoring.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('pointsPerQuestion', () {
    test('is the max score split over the questions', () {
      expect(pointsPerQuestion(maxScore: 10, questionCount: 20), 0.5);
      expect(pointsPerQuestion(maxScore: 10, questionCount: 40), 0.25);
      expect(
        pointsPerQuestion(maxScore: 10, questionCount: 30),
        closeTo(1 / 3, 1e-9),
      );
    });
  });

  group('roundScore', () {
    test('rounds to the nearest step, half up', () {
      expect(roundScore(2.333, ScoreRounding.quarter), 2.25);
      expect(roundScore(2.375, ScoreRounding.quarter), 2.5);
      expect(roundScore(6.66, ScoreRounding.tenth), 6.7);
      expect(roundScore(6.65, ScoreRounding.tenth), 6.7);
    });

    test('keeps the raw score without rounding', () {
      expect(roundScore(2.333, ScoreRounding.none), 2.333);
    });

    test('has no float noise', () {
      // 0.1 * 3 is 0.30000000000000004 in floating point.
      expect(roundScore(0.3, ScoreRounding.tenth), 0.3);
      expect(roundScore(7 * 10 / 30, ScoreRounding.tenth), 2.3);
    });
  });

  group('computeScore', () {
    test('correct answers times points per question, rounded', () {
      expect(
        computeScore(
          correct: 7,
          questionCount: 30,
          maxScore: 10,
          rounding: ScoreRounding.quarter,
        ),
        2.25,
      );
      expect(
        computeScore(
          correct: 20,
          questionCount: 20,
          maxScore: 5,
          rounding: ScoreRounding.quarter,
        ),
        5,
      );
    });
  });

  group('ScoreRounding', () {
    test('maps to and from the stored step', () {
      for (final r in ScoreRounding.values) {
        expect(ScoreRounding.fromStep(r.step), r);
      }
      expect(ScoreRounding.fromStep(0.25), ScoreRounding.quarter);
      expect(ScoreRounding.fromStep(0), ScoreRounding.none);
    });
  });

  group('formatScore', () {
    test('uses a decimal comma and drops trailing zeros', () {
      expect(formatScore(0.5), '0,5');
      expect(formatScore(10), '10');
      expect(formatScore(0.25), '0,25');
      expect(formatScore(1 / 3), '0,33');
    });
  });
}
