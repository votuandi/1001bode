@Tags(['property'])
library;

import 'package:shuffler/shuffler.dart';
import 'package:test/test.dart';

import 'support/random_exam.dart';

/// Seeded property tests (US-16-AC1, AC2, AC3, AC5) over 1,000 random exam
/// sets. A failure names the exam seed so it can be replayed.
void main() {
  const examCount = 1000;

  test('invariants hold for $examCount random exam sets', () {
    for (var seed = 0; seed < examCount; seed++) {
      final fixture = randomExam(seed);
      final exam = fixture.examSet;
      final n = exam.questions.length;
      final count = 1 + seed % 8;
      final result = generateVariants(exam, count, 101, baseSeed: seed * 31);
      final reason = 'exam seed $seed ($n questions, $count variants)';

      expect(result.variants, hasLength(count), reason: reason);
      for (final v in result.variants) {
        // AC1: every question exactly once.
        expect(
          v.questionOrder.toList()..sort(),
          List.generate(n, (i) => i),
          reason: reason,
        );
        for (var i = 0; i < n; i++) {
          final original = v.questionOrder[i];
          final question = exam.questions[original];
          final perm = v.optionOrders[i];
          expect(perm.toList()..sort(), [0, 1, 2, 3], reason: reason);

          // AC2: the key letter shows the original correct content.
          final printedCorrect =
              fixture.optionTexts[original][perm[v.answerKey[i]]];
          expect(printedCorrect, fixture.correctText(original), reason: reason);

          // AC3: kept questions stay put, locked options keep A–D.
          if (question.keepPosition) {
            expect(original, i, reason: '$reason, position $i');
          }
          if (question.lockOptionOrder) {
            expect(perm, [0, 1, 2, 3], reason: '$reason, position $i');
          }
        }
        // The stored seed alone rebuilds the variant.
        expect(buildVariant(exam, v.code, v.seed), v, reason: reason);
      }

      // AC5: same input, same output.
      final again = generateVariants(exam, count, 101, baseSeed: seed * 31);
      expect(again.variants, result.variants, reason: reason);
      expect(again.warnings, result.warnings, reason: reason);
    }
  });

  test('40-question exams without locks stay balanced (AC4)', () {
    for (var seed = 0; seed < examCount; seed++) {
      final fixture = randomExam(
        seed,
        minQuestions: 40,
        maxQuestions: 40,
        keepPositionRate: 0.1,
        lockOptionRate: 0,
      );
      final result = generateVariants(fixture.examSet, 2, 101, baseSeed: seed);
      for (final v in result.variants) {
        for (final count in letterCounts(v.answerKey)) {
          expect(count, inInclusiveRange(8, 12), reason: 'exam seed $seed');
        }
        expect(
          longestRun(v.answerKey),
          lessThanOrEqualTo(3),
          reason: 'exam seed $seed',
        );
      }
    }
  });
}
