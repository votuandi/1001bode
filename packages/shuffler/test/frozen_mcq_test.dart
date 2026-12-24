import 'package:shuffler/shuffler.dart';
import 'package:shuffler/src/prng.dart';
import 'package:test/test.dart';

/// The result of a "4 đáp án" shuffle is frozen (US-59-AC3): these values
/// were computed before "3 phần" sets existed. Never update them to match
/// the code; a change means the same seed now prints another exam.
void main() {
  test('one small set, written out', () {
    const exam = ShuffleExamSet([
      ShuffleQuestion(correctIndex: 0),
      ShuffleQuestion(correctIndex: 1, keepPosition: true),
      ShuffleQuestion(correctIndex: 2, lockOptionOrder: true),
      ShuffleQuestion(correctIndex: 3, groupId: 'g', shuffleWithinGroup: true),
      ShuffleQuestion(correctIndex: 0, groupId: 'g', shuffleWithinGroup: true),
      ShuffleQuestion(correctIndex: 1),
    ]);
    final result = generateVariants(exam, 2, 101, baseSeed: 2026);
    expect([
      for (final v in result.variants)
        '${v.code} ${v.seed} ${v.questionOrder} ${v.optionOrders} '
            '${v.answerKey}',
    ], _small);
  });

  test('300 random sets with kept, locked and grouped questions', () {
    // FNV-1a over every stored number and warning.
    var hash = 0x811C9DC5;
    void add(int value) {
      for (var shift = 0; shift < 32; shift += 8) {
        hash = ((hash ^ ((value >> shift) & 0xFF)) * 0x01000193) & 0xFFFFFFFF;
      }
    }

    for (var seed = 0; seed < 300; seed++) {
      final result = generateVariants(
        _exam(seed),
        1 + seed % 6,
        101,
        baseSeed: seed * 7919,
      );
      for (final v in result.variants) {
        [v.code, v.seed, ...v.questionOrder, ...v.answerKey].forEach(add);
        v.optionOrders.expand((o) => o).forEach(add);
      }
      for (final w in result.warnings) {
        w.variantCodes.forEach(add);
        add((w.maxSimilarity * 1e6).round());
      }
    }
    expect(hash, _randomHash);
  });
}

const _small = [
  '101 2987861773 [0, 1, 3, 4, 5, 2] '
      '[[1, 2, 0, 3], [1, 3, 0, 2], [2, 0, 1, 3], [2, 3, 1, 0], '
      '[2, 1, 0, 3], [0, 1, 2, 3]] [2, 0, 3, 3, 1, 2]',
  '102 3858777462 [0, 1, 5, 2, 3, 4] '
      '[[1, 0, 2, 3], [1, 3, 2, 0], [1, 0, 2, 3], [0, 1, 2, 3], '
      '[0, 1, 2, 3], [2, 3, 1, 0]] [1, 0, 0, 2, 3, 3]',
];
const _randomHash = 3909229535;

/// Built with the package's own generator, whose sequence is fixed too.
ShuffleExamSet _exam(int seed) {
  final rng = Prng(seed + 1);
  final questions = <ShuffleQuestion>[];
  final n = 1 + rng.nextInt(50);
  while (questions.length < n) {
    final grouped = rng.nextInt(8) == 0;
    final id = grouped ? 'g${questions.length}' : null;
    final within = grouped && rng.nextInt(2) == 0;
    for (var k = grouped ? 2 + rng.nextInt(3) : 1; k > 0; k--) {
      questions.add(
        ShuffleQuestion(
          correctIndex: rng.nextInt(4),
          keepPosition: rng.nextInt(10) == 0,
          lockOptionOrder: rng.nextInt(10) == 0,
          groupId: id,
          shuffleWithinGroup: within,
        ),
      );
    }
  }
  return ShuffleExamSet(questions);
}
