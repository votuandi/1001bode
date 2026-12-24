/// Number of options of a multiple-choice question (A–D).
const optionCount = 4;

/// One question as the shuffler sees it. Content stays with the caller; the
/// shuffler works on indexes only.
class ShuffleQuestion {
  const ShuffleQuestion({
    required this.correctIndex,
    this.keepPosition = false,
    this.groupId,
    this.shuffleWithinGroup = false,
    this.lockOptionOrder = false,
  });

  /// Original index (0–3) of the correct option.
  final int correctIndex;

  /// Stays at its index in every variant (US-14).
  final bool keepPosition;

  /// Consecutive members form one passage block.
  final String? groupId;
  final bool shuffleWithinGroup;

  /// Options are printed in their original A–D order (US-14).
  final bool lockOptionOrder;
}

/// The questions of an exam set, in original order. The index of a question
/// in [questions] is its original position.
class ShuffleExamSet {
  const ShuffleExamSet(this.questions);

  final List<ShuffleQuestion> questions;
}

/// One shuffled variant ("mã đề"). Store all of it: grading and printing read
/// these lists and never rebuild them from [seed] (AGENTS.md rule 4).
class ShuffledVariant {
  const ShuffledVariant({
    required this.code,
    required this.seed,
    required this.questionOrder,
    required this.optionOrders,
    required this.answerKey,
  });

  /// Printed code, e.g. 101.
  final int code;

  /// Seed this variant was built from (`buildVariant(set, code, seed)`).
  final int seed;

  /// Original question indexes, in printed order.
  final List<int> questionOrder;

  /// Per printed question: original option indexes in printed order, so
  /// `optionOrders[i][printed] == original`.
  final List<List<int>> optionOrders;

  /// Per printed question: printed index (0=A … 3=D) of the correct option.
  final List<int> answerKey;

  @override
  bool operator ==(Object other) {
    if (other is! ShuffledVariant ||
        other.code != code ||
        other.seed != seed ||
        !listEquals(other.questionOrder, questionOrder) ||
        !listEquals(other.answerKey, answerKey) ||
        other.optionOrders.length != optionOrders.length) {
      return false;
    }
    for (var i = 0; i < optionOrders.length; i++) {
      if (!listEquals(other.optionOrders[i], optionOrders[i])) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    code,
    seed,
    Object.hashAll(questionOrder),
    Object.hashAll(optionOrders.map(Object.hashAll)),
    Object.hashAll(answerKey),
  );

  @override
  String toString() =>
      'ShuffledVariant($code, seed $seed, order $questionOrder, '
      'key $answerKey)';
}

/// Warning codes, with the ids the app shows or logs.
enum ShuffleWarningCode {
  /// The exam is too short for the number of variants: some variants stay
  /// more alike than the similarity threshold allows.
  lowDiversity('LOW_DIVERSITY');

  const ShuffleWarningCode(this.id);

  final String id;
}

class ShuffleWarning {
  const ShuffleWarning({
    required this.code,
    required this.variantCodes,
    required this.maxSimilarity,
  });

  final ShuffleWarningCode code;

  /// Variants that could not get below the threshold.
  final List<int> variantCodes;

  /// Highest similarity of any of them to an earlier variant (0–1).
  final double maxSimilarity;

  @override
  bool operator ==(Object other) =>
      other is ShuffleWarning &&
      other.code == code &&
      other.maxSimilarity == maxSimilarity &&
      listEquals(other.variantCodes, variantCodes);

  @override
  int get hashCode =>
      Object.hash(code, maxSimilarity, Object.hashAll(variantCodes));

  @override
  String toString() =>
      'ShuffleWarning(${code.id}, $variantCodes, max $maxSimilarity)';
}

class ShuffleResult {
  const ShuffleResult(this.variants, this.warnings);

  final List<ShuffledVariant> variants;
  final List<ShuffleWarning> warnings;
}

/// Whether [a] and [b] hold equal values. Internal to the package.
bool listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
