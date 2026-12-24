import 'exam_parts.dart';
import 'question.dart';
import 'variant_parts.dart';

/// Answer-key value of a question every sheet scores on, whatever was marked
/// ("Cho điểm câu này với mọi bài", US-28).
const scoreAllAnswer = -1;

/// Shown in answer tables for a [scoreAllAnswer] question.
const scoreAllMark = '*';

/// A shuffled variant ("mã đề"). Everything needed to print and grade it is
/// stored here; nothing is recomputed from [seed] (AGENTS.md rule 4).
class Variant {
  const Variant({
    required this.id,
    required this.examSetId,
    required this.code,
    required this.seed,
    required this.questionOrder,
    required this.optionOrders,
    required this.answerKey,
    required this.contentHash,
    this.trueFalse,
    this.shortAnswer,
  });

  final String id;
  final String examSetId;

  /// Printed code, e.g. 101.
  final int code;
  final int seed;

  /// Original [Question.position]s, in printed order. In a "3 phần" set this
  /// and the next two fields are Phần I only.
  final List<int> questionOrder;

  /// Per printed question: original option indexes in printed order.
  final List<List<int>> optionOrders;

  /// Per printed question: printed index (0–3) of the correct option, or
  /// [scoreAllAnswer].
  final List<int> answerKey;
  final String contentHash;

  /// Phần II and III of a "3 phần" set; null in a "4 đáp án" set.
  final TrueFalsePart? trueFalse;
  final ShortAnswerPart? shortAnswer;

  /// What was stored, to check it again.
  VariantDraft get asDraft => VariantDraft(
    code: code,
    seed: seed,
    questionOrder: questionOrder,
    optionOrders: optionOrders,
    answerKey: answerKey,
    contentHash: contentHash,
    trueFalse: trueFalse,
    shortAnswer: shortAnswer,
  );

  /// Questions stored for each part; null in a "4 đáp án" set. Throws
  /// [StateError] when only one of Phần II and III is stored.
  SheetPartCounts? get partCounts => switch ((trueFalse, shortAnswer)) {
    (null, null) => null,
    (final part2?, final part3?) => SheetPartCounts(
      multipleChoice: answerKey.length,
      trueFalse: part2.answerKey.length,
      shortAnswer: part3.answerKey.length,
    ),
    _ => throw StateError('Variant $code lacks a part'),
  };

  /// Questions of all parts.
  int get questionTotal =>
      answerKey.length +
      (trueFalse?.answerKey.length ?? 0) +
      (shortAnswer?.answerKey.length ?? 0);
}

/// Input for a variant to store.
class VariantDraft {
  const VariantDraft({
    required this.code,
    required this.seed,
    required this.questionOrder,
    required this.optionOrders,
    required this.answerKey,
    required this.contentHash,
    this.trueFalse,
    this.shortAnswer,
  });

  final int code;
  final int seed;
  final List<int> questionOrder;
  final List<List<int>> optionOrders;
  final List<int> answerKey;
  final String contentHash;
  final TrueFalsePart? trueFalse;
  final ShortAnswerPart? shortAnswer;
}
