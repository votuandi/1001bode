import 'package:shuffler/shuffler.dart';
import 'package:test/test.dart';

import 'support/random_exam.dart';

ShuffleThreePartSet _exam(
  int part1,
  int part2,
  int part3, {
  bool pinned = false,
}) => ShuffleThreePartSet(
  part1: [
    for (var i = 0; i < part1; i++)
      ShuffleQuestion(
        correctIndex: i % 4,
        keepPosition: pinned,
        lockOptionOrder: pinned,
      ),
  ],
  part2: [
    for (var i = 0; i < part2; i++)
      ShuffleTrueFalse(
        verdicts: [i.isEven, true, i % 3 == 0, false],
        keepPosition: pinned,
        lockStatementOrder: pinned,
      ),
  ],
  part3: [
    for (var i = 0; i < part3; i++) ShuffleShortAnswer(keepPosition: pinned),
  ],
);

void main() {
  test('a passage of Phần I stays together', () {
    final exam = ShuffleThreePartSet(
      part1: [
        for (var i = 0; i < 12; i++)
          ShuffleQuestion(
            correctIndex: i % 4,
            groupId: i >= 4 && i < 8 ? 'g' : null,
          ),
      ],
      part2: _exam(0, 4, 0).part2,
      part3: _exam(0, 0, 6).part3,
    );
    for (var seed = 0; seed < 50; seed++) {
      final [v] = generateThreePartVariants(
        exam,
        1,
        101,
        baseSeed: seed,
      ).variants;
      final first = v.part1.questionOrder.indexOf(4);
      expect(v.part1.questionOrder.sublist(first, first + 4), [4, 5, 6, 7]);
    }
  });

  test('everything pinned prints the exam as written', () {
    final [v] = generateThreePartVariants(
      _exam(3, 2, 2, pinned: true),
      1,
      101,
      baseSeed: 5,
    ).variants;
    expect(v.part1.questionOrder, [0, 1, 2]);
    expect(v.part1.answerKey, [0, 1, 2]);
    expect(v.trueFalseOrder, [0, 1]);
    expect(v.statementOrders, [
      [0, 1, 2, 3],
      [0, 1, 2, 3],
    ]);
    expect(v.trueFalseKey, [
      [true, true, true, false],
      [false, true, false, false],
    ]);
    expect(v.shortAnswerOrder, [0, 1]);
  });

  test('a set may have one part only', () {
    for (final exam in [_exam(5, 0, 0), _exam(0, 5, 0), _exam(0, 0, 5)]) {
      expect(generateThreePartVariants(exam, 3, 101).variants, hasLength(3));
    }
  });

  test('the structures of the national exam give four distinct variants', () {
    for (final (a, b, c) in [(12, 4, 6), (18, 4, 6)]) {
      for (var seed = 0; seed < 100; seed++) {
        final result = generateThreePartVariants(
          _exam(a, b, c),
          4,
          101,
          baseSeed: seed,
        );
        expect(result.warnings, isEmpty, reason: '$a/$b/$c seed $seed');
      }
    }
  });

  test('LOW_DIVERSITY counts all three parts', () {
    final result = generateThreePartVariants(_exam(1, 1, 1), 6, 101);
    expect(result.warnings.single.code, ShuffleWarningCode.lowDiversity);
    expect(result.variants, hasLength(6));
    // Phần I alone would be different enough; the parts printed the same in
    // every variant are not.
    final pinned = _exam(0, 8, 8, pinned: true);
    expect(
      generateThreePartVariants(
        ShuffleThreePartSet(
          part1: _exam(8, 0, 0).part1,
          part2: pinned.part2,
          part3: pinned.part3,
        ),
        2,
        101,
      ).warnings,
      hasLength(1),
    );
  });

  test('threePartSimilarity: same question or same answers in a place', () {
    final exam = _exam(2, 2, 2);
    final v = buildThreePartVariant(exam, 101, 1);
    expect(threePartSimilarity(v, v), 1);
    final other = ShuffledThreePartVariant(
      code: 102,
      seed: 0,
      part1: ShuffledVariant(
        code: 102,
        seed: 0,
        questionOrder: v.part1.questionOrder.reversed.toList(),
        optionOrders: v.part1.optionOrders,
        answerKey: [for (final k in v.part1.answerKey) (k + 1) % 4],
      ),
      trueFalseOrder: v.trueFalseOrder.reversed.toList(),
      statementOrders: v.statementOrders,
      trueFalseKey: [
        v.trueFalseKey.first,
        [for (final t in v.trueFalseKey.last) !t],
      ],
      shortAnswerOrder: v.shortAnswerOrder.reversed.toList(),
    );
    expect(threePartSimilarity(v, other), closeTo(1 / 6, 1e-9));
  });

  test('impossible input is refused', () {
    expect(
      () => generateThreePartVariants(_exam(0, 0, 0), 1, 101),
      throwsArgumentError,
    );
    expect(
      () => generateThreePartVariants(
        const ShuffleThreePartSet(
          part1: [],
          part2: [
            ShuffleTrueFalse(verdicts: [true, false, true]),
          ],
          part3: [],
        ),
        1,
        101,
      ),
      throwsArgumentError,
    );
    expect(
      () => generateThreePartVariants(_exam(3, 1, 1), 0, 101),
      throwsArgumentError,
    );
  });

  test('24 variants of the largest sheet take less than a second', () {
    final exam = randomThreePartExam(1, full: true).examSet;
    final watch = Stopwatch()..start();
    generateThreePartVariants(exam, 24, 101, baseSeed: 3);
    expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
  });
}
