import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/scoring.dart';
import 'package:flutter_test/flutter_test.dart';

/// [correct] right answers out of [total], the rest marked wrong.
List<SheetAnswer> _answers(int correct, int total, List<int> key) => [
  for (var i = 0; i < total; i++)
    SheetAnswer(choice: i < correct ? key[i] : (key[i] + 1) % 4),
];

final key20 = List.filled(20, 0);
final key30 = List.filled(30, 2);
final key40 = List.filled(40, 1);

void main() {
  group('US-25-AC1 score = correct × max ÷ questions, rounded by the set', () {
    SheetGrade grade(List<int> key, int correct, ScoreRounding r) => gradeSheet(
      answers: _answers(correct, key.length, key),
      answerKey: key,
      maxScore: 10,
      rounding: r,
    );

    test('rounding to 0,25', () {
      // 7 × 10 ÷ 30 = 2,333… → 2,25.
      expect(grade(key30, 7, ScoreRounding.quarter).score, 2.25);
      // 17 × 10 ÷ 20 = 8,5 exactly.
      expect(grade(key20, 17, ScoreRounding.quarter).score, 8.5);
      // 23 × 10 ÷ 30 = 7,666… → 7,75.
      expect(grade(key30, 23, ScoreRounding.quarter).score, 7.75);
    });

    test('rounding to 0,1', () {
      // 7 × 10 ÷ 30 = 2,333… → 2,3.
      expect(grade(key30, 7, ScoreRounding.tenth).score, 2.3);
      // 27 × 10 ÷ 40 = 6,75 → 6,8 (half up).
      expect(grade(key40, 27, ScoreRounding.tenth).score, 6.8);
    });

    test('no rounding keeps the exact value', () {
      expect(
        grade(key30, 7, ScoreRounding.none).score,
        closeTo(7 * 10 / 30, 1e-12),
      );
      expect(grade(key40, 27, ScoreRounding.none).score, 6.75);
    });

    test('uses the max score of the set', () {
      final g = gradeSheet(
        answers: _answers(15, 20, key20),
        answerKey: key20,
        maxScore: 5,
        rounding: ScoreRounding.quarter,
      );
      expect(g.score, 3.75);
      expect(g.maxScore, 5);
    });
  });

  group('gradeSheet', () {
    test('sorts every question into correct, wrong, blank or review', () {
      final g = gradeSheet(
        answers: const [
          SheetAnswer(choice: 0),
          SheetAnswer(choice: 1),
          SheetAnswer(),
          SheetAnswer(needsReview: true),
          SheetAnswer(multiple: true),
        ],
        answerKey: const [0, 2, 3, 1, 0],
        maxScore: 10,
        rounding: ScoreRounding.quarter,
      );
      expect(g.outcomes, [
        AnswerOutcome.correct,
        AnswerOutcome.wrong,
        AnswerOutcome.blank,
        AnswerOutcome.needsReview,
        AnswerOutcome.wrong,
      ]);
      expect(g.correctCount, 1);
      expect(g.reviewCount, 1);
      expect(g.questionCount, 5);
      expect(g.score, 2);
    });

    test('a question the sheet does not have counts as blank, not right', () {
      final g = gradeSheet(
        answers: const [SheetAnswer(choice: 0)],
        answerKey: const [0, 0],
        maxScore: 10,
        rounding: ScoreRounding.none,
      );
      expect(g.outcomes, [AnswerOutcome.correct, AnswerOutcome.blank]);
      expect(g.score, 5);
    });

    test('an all-right sheet gets the max score', () {
      final g = gradeSheet(
        answers: _answers(40, 40, key40),
        answerKey: key40,
        maxScore: 10,
        rounding: ScoreRounding.tenth,
      );
      expect(g.score, 10);
      expect(g.correctCount, 40);
    });
  });

  group('US-25-AC3 the same sheet is not saved twice within 3 seconds', () {
    const key = SheetFingerprint(
      variantCode: '102',
      studentCode: '012345',
      choices: [0, 1, null, 3],
    );

    test('a repeat inside the window is caught, after it is not', () {
      final guard = RepeatSheetGuard();
      expect(guard.isRepeat(key, const Duration(seconds: 10)), isFalse);
      guard.remember(key, const Duration(seconds: 10));
      expect(guard.isRepeat(key, const Duration(milliseconds: 12999)), isTrue);
      expect(guard.isRepeat(key, const Duration(seconds: 13)), isFalse);
    });

    test('another student, variant or answer is a new sheet', () {
      final guard = RepeatSheetGuard()..remember(key, Duration.zero);
      const now = Duration(seconds: 1);
      for (final other in const [
        SheetFingerprint(
          variantCode: '102',
          studentCode: '012346',
          choices: [0, 1, null, 3],
        ),
        SheetFingerprint(
          variantCode: '103',
          studentCode: '012345',
          choices: [0, 1, null, 3],
        ),
        SheetFingerprint(
          variantCode: '102',
          studentCode: '012345',
          choices: [0, 1, 2, 3],
        ),
        SheetFingerprint(
          variantCode: '102',
          studentCode: null,
          choices: [0, 1, null, 3],
        ),
      ]) {
        expect(guard.isRepeat(other, now), isFalse, reason: '$other');
      }
      expect(
        guard.isRepeat(
          const SheetFingerprint(
            variantCode: '102',
            studentCode: '012345',
            choices: [0, 1, null, 3],
          ),
          now,
        ),
        isTrue,
      );
    });

    test('every saved sheet is remembered, not only the last one', () {
      const other = SheetFingerprint(
        variantCode: '101',
        studentCode: '000001',
        choices: [0],
      );
      final guard = RepeatSheetGuard()
        ..remember(key, Duration.zero)
        ..remember(other, const Duration(seconds: 1));
      expect(guard.isRepeat(key, const Duration(seconds: 2)), isTrue);
    });
  });
}
