@Tags(['property'])
library;

import 'dart:math';

import 'package:shuffler/shuffler.dart';
import 'package:test/test.dart';

void main() {
  test('US-40-AC1 keeps a passage together across 1000 seeded exams', () {
    var moved = false;
    var reordered = false;
    for (var seed = 0; seed < 1000; seed++) {
      final rng = Random(seed);
      final start = 1 + rng.nextInt(5);
      final end = start + 2 + rng.nextInt(6);
      final pin = seed % 3 == 0 ? start + 1 : end + 2;
      final shuffle = seed.isEven;
      final questions = [
        for (var i = 0; i < end + 7; i++)
          ShuffleQuestion(
            correctIndex: rng.nextInt(4),
            keepPosition: i == pin,
            lockOptionOrder: i.isEven,
            groupId: i >= start && i < end
                ? 'a'
                : i >= end + 3 && i < end + 6
                ? 'b'
                : null,
            shuffleWithinGroup: i >= start && i < end && shuffle,
          ),
      ];
      for (final v in generateVariants(
        ShuffleExamSet(questions),
        4,
        101,
        baseSeed: seed,
        maxAttempts: 3,
      ).variants) {
        final order = v.questionOrder;
        expect(
          order,
          unorderedEquals(List.generate(questions.length, (i) => i)),
        );
        expect(order[pin], pin);
        for (final (i, q) in order.indexed) {
          expect(v.optionOrders[i][v.answerKey[i]], questions[q].correctIndex);
          if (q.isEven) expect(v.optionOrders[i], [0, 1, 2, 3]);
        }
        for (final (a, b) in [(start, end), (end + 3, end + 6)]) {
          final positions = [for (var i = a; i < b; i++) order.indexOf(i)];
          expect(
            positions.reduce(max) - positions.reduce(min),
            b - a - 1,
            reason: 'seed $seed, $order',
          );
          if (a != start || !shuffle) {
            expect(positions, orderedEquals(positions.toList()..sort()));
          } else if (positions.first != positions.reduce(min)) {
            reordered = true;
          }
          if (positions.reduce(min) != a) moved = true;
        }
      }
    }
    expect(moved, isTrue);
    expect(reordered, isTrue);
  });
}
