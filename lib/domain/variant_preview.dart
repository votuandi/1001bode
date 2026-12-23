import 'package:shuffler/shuffler.dart'
    show ShuffledVariant, defaultSimilarityThreshold, similarity;

import 'question.dart';
import 'question_draft.dart' show optionLetter;
import 'variant.dart';

/// A stored variant does not fit the questions of its exam set (a question
/// or option it points to is missing, or its lists disagree). Screens show
/// an error instead of a guessed preview (AGENTS.md rule 2).
class VariantMismatch implements Exception {
  const VariantMismatch(this.message);

  final String message;

  @override
  String toString() => 'VariantMismatch: $message';
}

/// One option as printed in a variant.
class PreviewOption {
  const PreviewOption({
    required this.originalIndex,
    required this.content,
    required this.imagePath,
    required this.isCorrect,
  });

  /// A–D as authored (0–3).
  final int originalIndex;
  final String content;
  final String? imagePath;

  /// From the stored answer key of the variant.
  final bool isCorrect;
}

/// One question as printed in a variant.
class PreviewQuestion {
  const PreviewQuestion({
    required this.originalPosition,
    this.passage,
    required this.content,
    required this.imagePath,
    required this.options,
    required this.correctIndex,
  });

  /// 0-based position in the original exam set ("Câu 14 gốc" is 13).
  final int originalPosition;

  /// Present only on the first printed member. Numbers are one-based.
  final ({String text, int first, int last})? passage;
  final String content;
  final String? imagePath;

  /// Options in printed order (A–D of this variant).
  final List<PreviewOption> options;

  /// Printed index (0=A … 3=D) of the correct option.
  final int correctIndex;
}

/// Questions of [variant] in printed order, read only from its stored
/// `question_order`, `option_orders` and `answer_key` (US-18-AC1, AGENTS.md
/// rule 4): nothing is shuffled again. Throws [VariantMismatch] when the
/// stored lists do not fit [questions].
List<PreviewQuestion> previewVariant(
  Variant variant,
  List<QuestionWithOptions> questions,
) {
  final n = variant.questionOrder.length;
  if (variant.optionOrders.length != n || variant.answerKey.length != n) {
    throw VariantMismatch(
      'Variant ${variant.code} has lists of different '
      'lengths',
    );
  }
  final byPosition = {for (final q in questions) q.question.position: q};
  final ranges = <String, ({int first, int last})>{};
  for (final (i, position) in variant.questionOrder.indexed) {
    final id = byPosition[position]?.question.groupId;
    if (id == null) continue;
    final previous = ranges[id];
    if (previous != null && previous.last != i) {
      throw const VariantMismatch('Split question group');
    }
    ranges[id] = (first: previous?.first ?? i + 1, last: i + 1);
  }
  return [
    for (var i = 0; i < n; i++)
      _previewQuestion(
        variant,
        i,
        ranges[byPosition[variant.questionOrder[i]]?.question.groupId],
        byPosition[variant.questionOrder[i]] ??
            (throw VariantMismatch(
              'Variant ${variant.code} prints question '
              '${variant.questionOrder[i]}, which is missing',
            )),
      ),
  ];
}

PreviewQuestion _previewQuestion(
  Variant variant,
  int printed,
  ({int first, int last})? range,
  QuestionWithOptions source,
) {
  final order = variant.optionOrders[printed];
  final correct = variant.answerKey[printed];
  final byIndex = {for (final o in source.options) o.originalIndex: o};
  if (order.length != byIndex.length ||
      order.toSet().length != order.length ||
      (correct < 0 && correct != scoreAllAnswer) ||
      correct >= order.length) {
    throw VariantMismatch(
      'Variant ${variant.code}: options of question ${printed + 1} do not fit',
    );
  }
  return PreviewQuestion(
    originalPosition: source.question.position,
    passage: range != null && range.first == printed + 1
        ? (
            text:
                source.question.passage ??
                (throw const VariantMismatch('Missing passage')),
            first: range.first,
            last: range.last,
          )
        : null,
    content: source.question.content,
    imagePath: source.question.imagePath,
    correctIndex: correct,
    options: [
      for (final (k, original) in order.indexed)
        switch (byIndex[original]) {
          final o? => PreviewOption(
            originalIndex: original,
            content: o.content,
            imagePath: o.imagePath,
            isCorrect: k == correct || correct == scoreAllAnswer,
          ),
          null => throw VariantMismatch(
            'Variant ${variant.code}: option $original of question '
            '${printed + 1} is missing',
          ),
        },
    ],
  );
}

/// Answer letters of every variant: a row per printed question, a column per
/// code (S11). Built from the stored answer keys only.
class AnswerTable {
  AnswerTable._(this.codes, this._keys, this.questionCount);

  /// Throws [VariantMismatch] when the variants have different lengths.
  factory AnswerTable.of(List<Variant> variants) {
    final count = variants.isEmpty ? 0 : variants.first.answerKey.length;
    for (final v in variants) {
      if (v.answerKey.length != count) {
        throw VariantMismatch(
          'Variant ${v.code} has ${v.answerKey.length} '
          'answers, expected $count',
        );
      }
    }
    return AnswerTable._(
      [for (final v in variants) v.code],
      [for (final v in variants) v.answerKey],
      count,
    );
  }

  /// Variant codes, one per column.
  final List<int> codes;
  final List<List<int>> _keys;

  /// Rows: printed questions 1…[questionCount].
  final int questionCount;

  /// Letter (A–D) of question [row] (0-based) in column [column], or
  /// [scoreAllMark] when every sheet scores on it (US-28).
  String letter(int row, int column) => switch (_keys[column][row]) {
    scoreAllAnswer => scoreAllMark,
    final k => optionLetter(k),
  };

  /// Some question scores on every sheet; the table needs a note for
  /// [scoreAllMark].
  bool get hasScoreAll => _keys.any((k) => k.contains(scoreAllAnswer));
}

/// The two variants most alike, as the shuffler measures it (share of
/// positions with the same question or the same answer letter).
class SimilarPair {
  const SimilarPair(this.first, this.second, this.share);

  final int first;
  final int second;

  /// 0–1.
  final double share;

  /// Within what the shuffler aims for (US-16).
  bool get acceptable => share <= defaultSimilarityThreshold;
}

/// Most alike pair of [variants] (first wins on a tie), or null for fewer
/// than two.
SimilarPair? mostSimilarPair(List<Variant> variants) {
  SimilarPair? best;
  final shuffled = [for (final v in variants) _asShuffled(v)];
  for (var i = 0; i < shuffled.length; i++) {
    for (var j = i + 1; j < shuffled.length; j++) {
      final share = similarity(shuffled[i], shuffled[j]);
      if (best == null || share > best.share) {
        best = SimilarPair(shuffled[i].code, shuffled[j].code, share);
      }
    }
  }
  return best;
}

ShuffledVariant _asShuffled(Variant v) => ShuffledVariant(
  code: v.code,
  seed: v.seed,
  questionOrder: v.questionOrder,
  optionOrders: v.optionOrders,
  answerKey: v.answerKey,
);
