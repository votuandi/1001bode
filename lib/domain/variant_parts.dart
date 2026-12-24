import 'question.dart';
import 'short_answer.dart';
import 'variant.dart';

/// Phần II of a shuffled variant: its true/false questions as printed.
class TrueFalsePart {
  const TrueFalsePart({
    required this.questionOrder,
    required this.statementOrders,
    required this.answerKey,
  });

  /// Original [Question.position]s, in printed order.
  final List<int> questionOrder;

  /// Per printed question: original statement indexes in printed order.
  final List<List<int>> statementOrders;

  /// Per printed question: whether each statement, as printed, is Đúng.
  final List<List<bool>> answerKey;
}

/// Phần III of a shuffled variant: its short-answer questions as printed.
class ShortAnswerPart {
  const ShortAnswerPart({required this.questionOrder, required this.answerKey});

  /// Original [Question.position]s, in printed order.
  final List<int> questionOrder;

  /// Per printed question: every accepted way to write the answer.
  final List<List<String>> answerKey;
}

/// Throws [ArgumentError] unless [draft] can be stored for a "3 phần" set
/// with [questions]: every part is there, holds exactly the questions of its
/// type, each once, and has an order and a key for each of them; and each key
/// is the answer its question has, in the printed order.
void checkThreePartVariant(
  VariantDraft draft,
  List<QuestionWithOptions> questions,
) {
  Never refuse(String why) =>
      throw ArgumentError('Variant ${draft.code} cannot be stored: $why');

  final part2 = draft.trueFalse;
  final part3 = draft.shortAnswer;
  if (part2 == null || part3 == null) refuse('a part is missing');

  void checkOrder(QuestionType type, List<int> order) {
    final expected = [
      for (final q in questions)
        if (q.question.type == type) q.question.position,
    ]..sort();
    if (!_same([...order]..sort(), expected)) {
      refuse('${type.name} questions $order, expected $expected');
    }
  }

  void checkPermutations(QuestionType type, List<List<int>> orders, int count) {
    if (orders.length != count ||
        orders.any((o) => !_same([...o]..sort(), const [0, 1, 2, 3]))) {
      refuse('bad ${type.name} option orders');
    }
  }

  final byPosition = {for (final q in questions) q.question.position: q};

  /// Whether each option of the question printed at [i], as printed, is
  /// marked correct (or Đúng).
  List<bool> marks(List<int> order, List<List<int>> optionOrders, int i) {
    final options = {
      for (final o in byPosition[order[i]]!.options) o.originalIndex: o,
    };
    return [
      for (final original in optionOrders[i])
        switch (options[original]) {
          final o? when !o.undecided => o.isCorrect,
          _ => refuse('option $original of question ${order[i]} is not set'),
        },
    ];
  }

  checkOrder(QuestionType.mcq4, draft.questionOrder);
  checkPermutations(
    QuestionType.mcq4,
    draft.optionOrders,
    draft.questionOrder.length,
  );
  if (draft.answerKey.length != draft.questionOrder.length ||
      draft.answerKey.any((k) => k < scoreAllAnswer || k >= optionCount)) {
    refuse('bad mcq4 answer key');
  }
  for (final (i, key) in draft.answerKey.indexed) {
    final question = byPosition[draft.questionOrder[i]]!.question;
    final correct = marks(draft.questionOrder, draft.optionOrders, i);
    if (question.scoreAll != (key == scoreAllAnswer) ||
        key != scoreAllAnswer &&
            (!correct[key] || correct.where((c) => c).length != 1)) {
      refuse('wrong answer of question ${question.position}');
    }
  }

  checkOrder(QuestionType.trueFalse, part2.questionOrder);
  checkPermutations(
    QuestionType.trueFalse,
    part2.statementOrders,
    part2.questionOrder.length,
  );
  if (part2.answerKey.length != part2.questionOrder.length ||
      part2.answerKey.any((k) => k.length != optionCount)) {
    refuse('bad trueFalse answer key');
  }
  for (final (i, key) in part2.answerKey.indexed) {
    if (!_same(key, marks(part2.questionOrder, part2.statementOrders, i))) {
      refuse('wrong verdicts of question ${part2.questionOrder[i]}');
    }
  }

  checkOrder(QuestionType.shortAnswer, part3.questionOrder);
  if (part3.answerKey.length != part3.questionOrder.length ||
      part3.answerKey.any((k) => k.isEmpty || !k.every(isValidShortAnswer))) {
    refuse('bad shortAnswer answer key');
  }
  for (final (i, key) in part3.answerKey.indexed) {
    final position = part3.questionOrder[i];
    if (!_same(key, byPosition[position]!.question.shortAnswers)) {
      refuse('wrong answers of question $position');
    }
  }
}

bool _same<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
