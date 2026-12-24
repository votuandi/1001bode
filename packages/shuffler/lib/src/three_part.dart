import 'model.dart';
import 'prng.dart';
import 'shuffle.dart';

/// One Phần II question: four statements a–d, each Đúng or Sai.
class ShuffleTrueFalse {
  const ShuffleTrueFalse({
    required this.verdicts,
    this.keepPosition = false,
    this.lockStatementOrder = false,
  });

  /// Whether each statement is Đúng, in original order.
  final List<bool> verdicts;

  /// Stays at its index within Phần II in every variant.
  final bool keepPosition;

  /// Statements are printed in their original a–d order.
  final bool lockStatementOrder;
}

/// One Phần III question: only its place can change.
class ShuffleShortAnswer {
  const ShuffleShortAnswer({this.keepPosition = false});

  /// Stays at its index within Phần III in every variant.
  final bool keepPosition;
}

/// The questions of a "3 phần" set (US-59), in original order. The index of
/// a question in its list is its original position within the part; a part
/// may be empty, not all of them.
class ShuffleThreePartSet {
  const ShuffleThreePartSet({
    required this.part1,
    required this.part2,
    required this.part3,
  });

  final List<ShuffleQuestion> part1;
  final List<ShuffleTrueFalse> part2;
  final List<ShuffleShortAnswer> part3;
}

/// One shuffled variant of a "3 phần" set. Every index counts within its
/// part. Store all of it (AGENTS.md rule 4).
class ShuffledThreePartVariant {
  const ShuffledThreePartVariant({
    required this.code,
    required this.seed,
    required this.part1,
    required this.trueFalseOrder,
    required this.statementOrders,
    required this.trueFalseKey,
    required this.shortAnswerOrder,
  });

  final int code;

  /// Seed this variant was built from
  /// (`buildThreePartVariant(set, code, seed)`).
  final int seed;

  /// Phần I, exactly as `buildVariant` shuffles it alone; its lists are empty
  /// when the set has no Phần I.
  final ShuffledVariant part1;

  /// Original Phần II indexes, in printed order.
  final List<int> trueFalseOrder;

  /// Per printed Phần II question: original statement indexes in printed
  /// order.
  final List<List<int>> statementOrders;

  /// Per printed Phần II question: whether each statement, as printed, is
  /// Đúng.
  final List<List<bool>> trueFalseKey;

  /// Original Phần III indexes, in printed order.
  final List<int> shortAnswerOrder;

  @override
  bool operator ==(Object other) =>
      other is ShuffledThreePartVariant &&
      other.code == code &&
      other.seed == seed &&
      other.part1 == part1 &&
      listEquals(other.trueFalseOrder, trueFalseOrder) &&
      _rowsEqual(other.statementOrders, statementOrders) &&
      _rowsEqual(other.trueFalseKey, trueFalseKey) &&
      listEquals(other.shortAnswerOrder, shortAnswerOrder);

  @override
  int get hashCode => Object.hash(
    code,
    seed,
    part1,
    Object.hashAll(trueFalseOrder),
    Object.hashAll(statementOrders.map(Object.hashAll)),
    Object.hashAll(trueFalseKey.map(Object.hashAll)),
    Object.hashAll(shortAnswerOrder),
  );

  @override
  String toString() =>
      'ShuffledThreePartVariant($code, seed $seed, I $part1, '
      'II $trueFalseOrder $trueFalseKey, III $shortAnswerOrder)';
}

class ThreePartShuffleResult {
  const ThreePartShuffleResult(this.variants, this.warnings);

  final List<ShuffledThreePartVariant> variants;
  final List<ShuffleWarning> warnings;
}

/// [generateVariants] for a "3 phần" set: each part is shuffled within
/// itself, and variants are told apart by all three together
/// ([threePartSimilarity]).
ThreePartShuffleResult generateThreePartVariants(
  ShuffleThreePartSet examSet,
  int count,
  int startCode, {
  int baseSeed = 0,
  double similarityThreshold = defaultSimilarityThreshold,
  int maxAttempts = defaultMaxAttempts,
}) {
  _check(examSet);
  final (variants, warnings) = pickDistinctVariants(
    count: count,
    startCode: startCode,
    baseSeed: baseSeed,
    similarityThreshold: similarityThreshold,
    maxAttempts: maxAttempts,
    build: (code, seed) => _build(examSet, code, seed),
    similarity: threePartSimilarity,
  );
  return ThreePartShuffleResult(variants, warnings);
}

/// Builds variant [code] from [seed] alone, as [buildVariant] does.
ShuffledThreePartVariant buildThreePartVariant(
  ShuffleThreePartSet examSet,
  int code,
  int seed,
) {
  _check(examSet);
  return _build(examSet, code, seed);
}

/// Share of places, over all three parts, where [a] and [b] print the same
/// question or have the same answer: the letter in Phần I, all four verdicts
/// in Phần II.
double threePartSimilarity(
  ShuffledThreePartVariant a,
  ShuffledThreePartVariant b,
) {
  final part1 = a.part1.answerKey.length;
  final part2 = a.trueFalseKey.length;
  final part3 = a.shortAnswerOrder.length;
  final total = part1 + part2 + part3;
  if (total == 0 ||
      b.part1.answerKey.length != part1 ||
      b.trueFalseKey.length != part2 ||
      b.shortAnswerOrder.length != part3) {
    throw ArgumentError('Variants of different exam sets');
  }
  var same = 0;
  for (var i = 0; i < part1; i++) {
    if (a.part1.questionOrder[i] == b.part1.questionOrder[i] ||
        a.part1.answerKey[i] == b.part1.answerKey[i]) {
      same++;
    }
  }
  for (var i = 0; i < part2; i++) {
    if (a.trueFalseOrder[i] == b.trueFalseOrder[i] ||
        listEquals(a.trueFalseKey[i], b.trueFalseKey[i])) {
      same++;
    }
  }
  for (var i = 0; i < part3; i++) {
    if (a.shortAnswerOrder[i] == b.shortAnswerOrder[i]) same++;
  }
  return same / total;
}

void _check(ShuffleThreePartSet examSet) {
  final (part1, part2) = (examSet.part1, examSet.part2);
  if (part1.isEmpty && part2.isEmpty && examSet.part3.isEmpty) {
    throw ArgumentError.value(examSet, 'examSet', 'has no questions');
  }
  checkQuestions(part1);
  for (final (i, q) in part2.indexed) {
    if (q.verdicts.length != optionCount) {
      throw ArgumentError.value(
        q.verdicts,
        'part2[$i].verdicts',
        'must be $optionCount statements',
      );
    }
  }
}

ShuffledThreePartVariant _build(
  ShuffleThreePartSet examSet,
  int code,
  int seed,
) {
  // Phần I uses the seed as a four-answer set does; the other parts have
  // sequences of their own, so changing one part leaves the others alone.
  final part1 = buildQuestions(examSet.part1, code, seed);

  final part2 = examSet.part2;
  var rng = Prng(deriveSeed(seed, code, 2));
  final order2 = shuffleFree(
    [for (var i = 0; i < part2.length; i++) i],
    (q) => part2[q].keepPosition,
    rng,
  );
  final statementOrders = <List<int>>[];
  for (final q in order2) {
    final order = [for (var s = 0; s < optionCount; s++) s];
    if (!part2[q].lockStatementOrder) rng.shuffle(order);
    statementOrders.add(List.unmodifiable(order));
  }

  final part3 = examSet.part3;
  rng = Prng(deriveSeed(seed, code, 3));
  final order3 = shuffleFree(
    [for (var i = 0; i < part3.length; i++) i],
    (q) => part3[q].keepPosition,
    rng,
  );

  return ShuffledThreePartVariant(
    code: code,
    seed: seed,
    part1: part1,
    trueFalseOrder: List.unmodifiable(order2),
    statementOrders: List.unmodifiable(statementOrders),
    trueFalseKey: List.unmodifiable([
      for (final (i, q) in order2.indexed)
        List<bool>.unmodifiable([
          for (final s in statementOrders[i]) part2[q].verdicts[s],
        ]),
    ]),
    shortAnswerOrder: List.unmodifiable(order3),
  );
}

bool _rowsEqual<T>(List<List<T>> a, List<List<T>> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (!listEquals(a[i], b[i])) return false;
  }
  return true;
}
