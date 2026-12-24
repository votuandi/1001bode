import 'package:shuffler/shuffler.dart'
    show
        ShuffledThreePartVariant,
        ShuffledVariant,
        defaultSimilarityThreshold,
        similarity,
        threePartSimilarity;

import 'exam_parts.dart';
import 'question.dart';
import 'question_draft.dart' show optionLetter;
import 'question_list.dart' show questionsOfPart;
import 'variant.dart';
import 'variant_parts.dart';

/// A stored variant does not fit the questions of its exam set (a question
/// or option it points to is missing, or its lists disagree). Screens show
/// an error instead of a guessed preview (AGENTS.md rule 2).
class VariantMismatch implements Exception {
  const VariantMismatch(this.message);

  final String message;

  @override
  String toString() => 'VariantMismatch: $message';
}

/// One option, or statement of a true/false question, as printed in a
/// variant.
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

  /// From the stored answer key of the variant; for a statement, that it is
  /// Đúng.
  final bool isCorrect;
}

/// Text shared by the printed questions [first]–[last] of a part.
typedef PreviewPassage = ({String text, int first, int last});

/// One question as printed in a variant.
class PreviewQuestion {
  const PreviewQuestion({
    required this.originalPosition,
    this.passage,
    required this.content,
    required this.imagePath,
    required this.options,
    required this.correctIndex,
    this.type = QuestionType.mcq4,
    this.shortAnswers = const [],
  });

  final QuestionType type;

  /// 0-based position in the original exam set ("Câu 14 gốc" is 13), within
  /// its part in a "3 phần" set.
  final int originalPosition;

  /// Present only on the first printed member. Numbers are one-based.
  final PreviewPassage? passage;
  final String content;
  final String? imagePath;

  /// Options (or statements a–d) in printed order; none for a short answer.
  final List<PreviewOption> options;

  /// Printed index (0=A … 3=D) of the correct option; null for a question
  /// without one.
  final int? correctIndex;

  /// Accepted answers of a short-answer question.
  final List<String> shortAnswers;
}

/// The questions of one part as printed; [part] is null for a "4 đáp án" set.
typedef PreviewPart = ({SheetPart? part, List<PreviewQuestion> questions});

/// [previewVariant] for either kind of set: one list per part in use, each
/// numbered from 1 (US-59). Throws [VariantMismatch] when the stored variant
/// does not hold exactly the questions of each part and their answers.
List<PreviewPart> previewParts(
  Variant variant,
  List<QuestionWithOptions> questions,
) {
  final (part2, part3) = (variant.trueFalse, variant.shortAnswer);
  if (part2 == null &&
      part3 == null &&
      questions.every((q) => q.question.type == QuestionType.mcq4)) {
    return [(part: null, questions: previewVariant(variant, questions))];
  }
  try {
    checkThreePartVariant(variant.asDraft, questions);
  } on ArgumentError catch (e) {
    throw VariantMismatch('${e.message}');
  }
  final byPosition = {for (final q in questions) q.question.position: q};
  final places = {
    for (final part in SheetPart.values)
      for (final (i, q) in questionsOfPart(questions, part).indexed)
        q.question.position: i,
  };

  final passages2 = _passages(part2!.questionOrder, byPosition);
  final passages3 = _passages(part3!.questionOrder, byPosition);

  PreviewQuestion preview(
    int position,
    PreviewPassage? passage, {
    List<PreviewOption> options = const [],
    List<String> shortAnswers = const [],
  }) {
    final q = byPosition[position]!.question;
    return PreviewQuestion(
      type: q.type,
      originalPosition: places[position]!,
      passage: passage,
      content: q.content,
      imagePath: q.imagePath,
      options: options,
      correctIndex: null,
      shortAnswers: shortAnswers,
    );
  }

  List<PreviewOption> statements(int printed) {
    final source = {
      for (final o in byPosition[part2.questionOrder[printed]]!.options)
        o.originalIndex: o,
    };
    return [
      for (final (k, original) in part2.statementOrders[printed].indexed)
        PreviewOption(
          originalIndex: original,
          content: source[original]!.content,
          imagePath: source[original]!.imagePath,
          isCorrect: part2.answerKey[printed][k],
        ),
    ];
  }

  return [
    for (final (:part, questions: rows) in [
      (
        part: SheetPart.multipleChoice,
        questions: _previewFourAnswers(variant, questions, places),
      ),
      (
        part: SheetPart.trueFalse,
        questions: [
          for (final (i, position) in part2.questionOrder.indexed)
            preview(position, passages2[i], options: statements(i)),
        ],
      ),
      (
        part: SheetPart.shortAnswer,
        questions: [
          for (final (i, position) in part3.questionOrder.indexed)
            preview(position, passages3[i], shortAnswers: part3.answerKey[i]),
        ],
      ),
    ])
      if (rows.isNotEmpty) (part: part, questions: rows),
  ];
}

/// Questions of [variant] in printed order, read only from its stored
/// `question_order`, `option_orders` and `answer_key` (US-18-AC1, AGENTS.md
/// rule 4): nothing is shuffled again. Throws [VariantMismatch] when the
/// stored lists do not fit [questions]. Phần I only for a "3 phần" set: use
/// [previewParts] there.
List<PreviewQuestion> previewVariant(
  Variant variant,
  List<QuestionWithOptions> questions,
) => _previewFourAnswers(variant, questions, null);

/// [places] gives the original place to show for a position when it is not
/// the position itself.
List<PreviewQuestion> _previewFourAnswers(
  Variant variant,
  List<QuestionWithOptions> questions,
  Map<int, int>? places,
) {
  final n = variant.questionOrder.length;
  if (variant.optionOrders.length != n || variant.answerKey.length != n) {
    throw VariantMismatch(
      'Variant ${variant.code} has lists of different '
      'lengths',
    );
  }
  final byPosition = {for (final q in questions) q.question.position: q};
  final passages = _passages(variant.questionOrder, byPosition);
  return [
    for (var i = 0; i < n; i++)
      _previewQuestion(
        variant,
        i,
        passages[i],
        byPosition[variant.questionOrder[i]] ??
            (throw VariantMismatch(
              'Variant ${variant.code} prints question '
              '${variant.questionOrder[i]}, which is missing',
            )),
        places,
      ),
  ];
}

/// Per question printed in [order]: the passage above it, on the first
/// member of each group only. Throws [VariantMismatch] when a group is split
/// or lost its passage.
List<PreviewPassage?> _passages(
  List<int> order,
  Map<int, QuestionWithOptions> byPosition,
) {
  final ranges = <String, ({int first, int last})>{};
  for (final (i, position) in order.indexed) {
    final id = byPosition[position]?.question.groupId;
    if (id == null) continue;
    final previous = ranges[id];
    if (previous != null && previous.last != i) {
      throw const VariantMismatch('Split question group');
    }
    ranges[id] = (first: previous?.first ?? i + 1, last: i + 1);
  }
  return [
    for (final (i, position) in order.indexed)
      switch (ranges[byPosition[position]?.question.groupId]) {
        (:final first, :final last) when first == i + 1 => (
          text:
              byPosition[position]!.question.passage ??
              (throw const VariantMismatch('Missing passage')),
          first: first,
          last: last,
        ),
        _ => null,
      },
  ];
}

PreviewQuestion _previewQuestion(
  Variant variant,
  int printed,
  PreviewPassage? passage,
  QuestionWithOptions source,
  Map<int, int>? places,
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
    originalPosition:
        places?[source.question.position] ?? source.question.position,
    passage: passage,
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

/// What one cell of an [AnswerTable] holds; screens word it.
sealed class AnswerCell {
  const AnswerCell();
}

/// A–D, or [scoreAllMark] when every sheet scores on the question (US-28).
final class LetterCell extends AnswerCell {
  const LetterCell(this.letter);

  final String letter;
}

/// Đúng or Sai of the four statements of a Phần II question, as printed.
final class VerdictsCell extends AnswerCell {
  const VerdictsCell(this.verdicts);

  final List<bool> verdicts;
}

/// Every accepted way to write the answer of a Phần III question.
final class ShortAnswerCell extends AnswerCell {
  const ShortAnswerCell(this.answers);

  final List<String> answers;
}

/// Rows of an [AnswerTable] numbered from 1 together: the whole set, or one
/// part of a "3 phần" set.
class AnswerTableSection {
  const AnswerTableSection._(this.part, this._columns, this.questionCount);

  /// Null for a "4 đáp án" set.
  final SheetPart? part;
  final List<List<AnswerCell>> _columns;

  /// Rows: printed questions 1…[questionCount].
  final int questionCount;

  /// The answer to question [row] (0-based) in column [column].
  AnswerCell cell(int row, int column) => _columns[column][row];
}

/// Answers of every variant: a row per printed question, a column per code
/// (S11), in one section per part (US-59). Built from the stored answer keys
/// only.
class AnswerTable {
  AnswerTable._(this._variants, this.sections);

  /// Throws [VariantMismatch] when the variants have different lengths or
  /// parts.
  factory AnswerTable.of(List<Variant> variants) {
    if (variants.isEmpty) return AnswerTable._(const [], const []);
    final first = variants.first;
    final threeParts = first.trueFalse != null || first.shortAnswer != null;
    for (final v in variants) {
      if ((v.trueFalse != null) != threeParts ||
          (v.shortAnswer != null) != threeParts) {
        throw VariantMismatch('Variant ${v.code} has other parts');
      }
    }

    AnswerTableSection section(
      SheetPart? part,
      List<AnswerCell> Function(Variant v) cells,
    ) {
      final columns = [for (final v in variants) cells(v)];
      final count = columns.first.length;
      for (final (i, column) in columns.indexed) {
        if (column.length != count) {
          throw VariantMismatch(
            'Variant ${variants[i].code} has ${column.length} '
            'answers, expected $count',
          );
        }
      }
      return AnswerTableSection._(part, columns, count);
    }

    List<AnswerCell> letters(Variant v) => [
      for (final k in v.answerKey)
        LetterCell(k == scoreAllAnswer ? scoreAllMark : optionLetter(k)),
    ];
    return AnswerTable._(
      variants,
      threeParts
          ? [
              for (final s in [
                section(SheetPart.multipleChoice, letters),
                section(
                  SheetPart.trueFalse,
                  (v) => [
                    for (final k in v.trueFalse!.answerKey) VerdictsCell(k),
                  ],
                ),
                section(
                  SheetPart.shortAnswer,
                  (v) => [
                    for (final k in v.shortAnswer!.answerKey)
                      ShortAnswerCell(k),
                  ],
                ),
              ])
                if (s.questionCount > 0) s,
            ]
          : [section(null, letters)],
    );
  }

  final List<Variant> _variants;
  final List<AnswerTableSection> sections;

  /// Variant codes, one per column.
  List<int> get codes => [for (final v in _variants) v.code];

  /// Letter of question [row] (0-based) in column [column] of a "4 đáp án"
  /// set, or of Phần I.
  String letter(int row, int column) =>
      switch (_variants[column].answerKey[row]) {
        scoreAllAnswer => scoreAllMark,
        final k => optionLetter(k),
      };

  /// Questions of all sections.
  int get questionCount => sections.fold(0, (sum, s) => sum + s.questionCount);

  /// Of a "3 phần" set.
  bool get hasParts => sections.any((s) => s.part != null);

  /// The same table with the codes from [start] up to [end] only.
  AnswerTable columns(int start, int end) =>
      AnswerTable.of(_variants.sublist(start, end));

  /// Some question scores on every sheet; the table needs a note for
  /// [scoreAllMark].
  bool get hasScoreAll =>
      _variants.any((v) => v.answerKey.contains(scoreAllAnswer));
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

/// Most alike pair of [variants] of one set (first wins on a tie), or null
/// for fewer than two.
SimilarPair? mostSimilarPair(List<Variant> variants) {
  SimilarPair? best;
  for (var i = 0; i < variants.length; i++) {
    for (var j = i + 1; j < variants.length; j++) {
      final (a, b) = (variants[i], variants[j]);
      final share = a.trueFalse == null && a.shortAnswer == null
          ? similarity(_asShuffled(a), _asShuffled(b))
          : threePartSimilarity(_asThreeParts(a), _asThreeParts(b));
      if (best == null || share > best.share) {
        best = SimilarPair(a.code, b.code, share);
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

ShuffledThreePartVariant _asThreeParts(Variant v) => ShuffledThreePartVariant(
  code: v.code,
  seed: v.seed,
  part1: _asShuffled(v),
  trueFalseOrder: v.trueFalse?.questionOrder ?? const [],
  statementOrders: v.trueFalse?.statementOrders ?? const [],
  trueFalseKey: v.trueFalse?.answerKey ?? const [],
  shortAnswerOrder: v.shortAnswer?.questionOrder ?? const [],
);
