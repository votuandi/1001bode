import 'package:shuffler/shuffler.dart';
import 'package:test/test.dart';

import 'support/random_exam.dart';

void main() {
  group('generateVariants', () {
    test('numbers codes from startCode and returns count variants', () {
      final result = generateVariants(plainExam(10), 4, 101, baseSeed: 7);

      expect(result.variants.map((v) => v.code), [101, 102, 103, 104]);
    });

    // US-16-AC1
    test('every variant holds every question exactly once', () {
      final result = generateVariants(plainExam(40), 8, 101, baseSeed: 1);

      for (final v in result.variants) {
        expect(v.questionOrder.toList()..sort(), List.generate(40, (i) => i));
        expect(v.optionOrders, hasLength(40));
        expect(v.answerKey, hasLength(40));
        for (final perm in v.optionOrders) {
          expect(perm.toList()..sort(), [0, 1, 2, 3]);
        }
      }
    });

    // US-16-AC2
    test('answer key points at the original correct option', () {
      final exam = plainExam(30);
      final result = generateVariants(exam, 6, 101, baseSeed: 3);

      for (final v in result.variants) {
        for (var i = 0; i < v.answerKey.length; i++) {
          final question = exam.questions[v.questionOrder[i]];
          expect(v.optionOrders[i][v.answerKey[i]], question.correctIndex);
        }
      }
    });

    // US-16-AC3 (and US-14-AC1, shuffle half)
    test('keep-position questions stay at their index', () {
      final exam = ShuffleExamSet([
        for (var q = 0; q < 20; q++)
          ShuffleQuestion(correctIndex: q % 4, keepPosition: q == 0 || q == 19),
      ]);
      final result = generateVariants(exam, 10, 101, baseSeed: 5);

      for (final v in result.variants) {
        expect(v.questionOrder.first, 0);
        expect(v.questionOrder.last, 19);
      }
      // The other questions do move.
      expect(
        result.variants.map((v) => v.questionOrder.join(',')).toSet(),
        hasLength(greaterThan(1)),
      );
    });

    // US-16-AC3 (and US-14-AC1, shuffle half)
    test('lock-option-order questions keep A–D', () {
      final exam = ShuffleExamSet([
        for (var q = 0; q < 20; q++)
          ShuffleQuestion(correctIndex: 3, lockOptionOrder: q.isEven),
      ]);
      final result = generateVariants(exam, 10, 101, baseSeed: 5);

      for (final v in result.variants) {
        for (var i = 0; i < 20; i++) {
          if (v.questionOrder[i].isEven) {
            expect(v.optionOrders[i], [0, 1, 2, 3]);
            expect(v.answerKey[i], 3);
          }
        }
      }
    });

    test('every question kept and locked gives identical variants', () {
      final exam = ShuffleExamSet([
        for (var q = 0; q < 8; q++)
          ShuffleQuestion(
            correctIndex: q % 4,
            keepPosition: true,
            lockOptionOrder: true,
          ),
      ]);
      final result = generateVariants(exam, 3, 101, baseSeed: 2);

      for (final v in result.variants) {
        expect(v.questionOrder, List.generate(8, (i) => i));
        expect(v.answerKey, [0, 1, 2, 3, 0, 1, 2, 3]);
      }
      expect(
        result.warnings.map((w) => w.code),
        contains(ShuffleWarningCode.lowDiversity),
      );
    });

    // US-16-AC4
    test('40 questions: 8–12 per letter, no run longer than 3', () {
      final result = generateVariants(plainExam(40), 24, 101, baseSeed: 11);

      for (final v in result.variants) {
        for (final count in letterCounts(v.answerKey)) {
          expect(count, inInclusiveRange(8, 12));
        }
        expect(longestRun(v.answerKey), lessThanOrEqualTo(3));
      }
    });

    // US-16-AC5
    test('same seed gives the same result', () {
      final exam = randomExam(99, minQuestions: 30).examSet;
      final a = generateVariants(exam, 12, 101, baseSeed: 42);
      final b = generateVariants(exam, 12, 101, baseSeed: 42);

      expect(a.variants, b.variants);
      expect(a.warnings, b.warnings);
    });

    test('a different base seed gives different variants', () {
      final a = generateVariants(plainExam(40), 4, 101, baseSeed: 1);
      final b = generateVariants(plainExam(40), 4, 101, baseSeed: 2);

      expect(a.variants, isNot(b.variants));
    });

    test('the stored seed rebuilds the same variant', () {
      final exam = randomExam(5, minQuestions: 20).examSet;
      final result = generateVariants(exam, 6, 101, baseSeed: 8);

      for (final v in result.variants) {
        expect(buildVariant(exam, v.code, v.seed), v);
      }
    });

    // US-16-AC5
    test('24 variants of a 60-question exam take under 1 second', () {
      final exam = randomExam(2024, minQuestions: 60, maxQuestions: 60).examSet;
      // Warm up the VM once so the measurement is the algorithm, not JIT.
      generateVariants(exam, 2, 1, baseSeed: 0);

      final watch = Stopwatch()..start();
      final result = generateVariants(exam, 24, 101, baseSeed: 77);
      watch.stop();

      expect(result.variants, hasLength(24));
      expect(watch.elapsedMilliseconds, lessThan(1000));
    });

    // US-16-AC6
    test('5 questions for 10 variants warns LOW_DIVERSITY', () {
      final result = generateVariants(plainExam(5), 10, 101, baseSeed: 1);

      final warning = result.warnings.singleWhere(
        (w) => w.code == ShuffleWarningCode.lowDiversity,
      );
      expect(warning.code.id, 'LOW_DIVERSITY');
      expect(warning.maxSimilarity, greaterThan(defaultSimilarityThreshold));
      expect(warning.variantCodes, isNotEmpty);
    });

    test('a 40-question exam with 8 variants has no warning', () {
      final result = generateVariants(plainExam(40), 8, 101, baseSeed: 1);

      expect(result.warnings, isEmpty);
    });

    test('a 1-question exam works', () {
      final result = generateVariants(plainExam(1), 2, 101, baseSeed: 1);

      for (final v in result.variants) {
        expect(v.questionOrder, [0]);
        expect(v.optionOrders.single[v.answerKey.single], 0);
      }
    });

    test('rejects bad input', () {
      expect(() => generateVariants(plainExam(0), 1, 101), throwsArgumentError);
      expect(() => generateVariants(plainExam(4), 0, 101), throwsArgumentError);
      expect(
        () => generateVariants(
          ShuffleExamSet([ShuffleQuestion(correctIndex: 4)]),
          1,
          101,
        ),
        throwsArgumentError,
      );
    });
  });

  group('similarity', () {
    test('is the share of positions with the same question or letter', () {
      const a = ShuffledVariant(
        code: 1,
        seed: 0,
        questionOrder: [0, 1, 2, 3],
        optionOrders: [
          [0, 1, 2, 3],
          [0, 1, 2, 3],
          [0, 1, 2, 3],
          [0, 1, 2, 3],
        ],
        answerKey: [0, 1, 2, 3],
      );
      const b = ShuffledVariant(
        code: 2,
        seed: 0,
        questionOrder: [0, 2, 1, 3],
        optionOrders: [
          [1, 0, 2, 3],
          [0, 1, 2, 3],
          [0, 1, 2, 3],
          [0, 1, 2, 3],
        ],
        answerKey: [1, 1, 0, 0],
      );

      // Position 0: same question; 1: same letter; 2: neither; 3: same
      // question.
      expect(similarity(a, b), 0.75);
    });
  });
}
