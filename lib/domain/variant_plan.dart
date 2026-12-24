import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shuffler/shuffler.dart' hide optionCount;

import 'question.dart';
import 'variant.dart';

/// Most variants one "Trộn đề" or "Thêm mã đề" creates (S08: 1–24).
const maxVariantCount = 24;

/// Variant codes are three digits (US-17-AC1).
const minVariantCode = 100;
const maxVariantCode = 999;

/// Defaults of the "Trộn đề" sheet (S08).
const defaultVariantCount = 4;
const defaultStartCode = 101;

/// What the teacher chose in the "Trộn đề" sheet.
class ShuffleSettings {
  const ShuffleSettings({
    required this.count,
    required this.startCode,
    this.shuffleQuestions = true,
    this.shuffleOptions = true,
  });

  /// Number of variants to create.
  final int count;

  /// Code of the first one; the others follow (101, 102, …).
  final int startCode;

  /// "Đảo thứ tự câu": off keeps every question at its place.
  final bool shuffleQuestions;

  /// "Đảo thứ tự đáp án": off keeps A–D of every question.
  final bool shuffleOptions;

  /// Codes these settings create, in order.
  List<int> get codes => [for (var k = 0; k < count; k++) startCode + k];
}

/// Why [ShuffleSettings] cannot be used.
enum ShuffleSettingsProblem {
  /// Count outside 1–[maxVariantCount].
  count,

  /// A code would not be three digits.
  codeRange,

  /// A code is already used by a variant of the set.
  codeTaken,
}

/// The first problem of [settings], or null when they can be used.
/// [takenCodes] are the codes the exam set already has.
ShuffleSettingsProblem? checkShuffleSettings(
  ShuffleSettings settings, {
  Iterable<int> takenCodes = const [],
}) {
  if (settings.count < 1 || settings.count > maxVariantCount) {
    return ShuffleSettingsProblem.count;
  }
  final last = settings.startCode + settings.count - 1;
  if (settings.startCode < minVariantCode || last > maxVariantCode) {
    return ShuffleSettingsProblem.codeRange;
  }
  final taken = takenCodes.toSet();
  if (settings.codes.any(taken.contains)) {
    return ShuffleSettingsProblem.codeTaken;
  }
  return null;
}

/// Code after the highest of [codes] ([defaultStartCode] when there is none):
/// where "Thêm mã đề" continues.
int nextVariantCode(Iterable<int> codes) => codes.isEmpty
    ? defaultStartCode
    : codes.reduce((a, b) => a > b ? a : b) + 1;

/// Variants ready to store, computed before anything is saved so that a
/// [lowDiversity] warning can be shown first.
class VariantPlan {
  const VariantPlan({
    required this.settings,
    required this.baseSeed,
    required this.contentHash,
    required this.drafts,
    this.lowDiversity,
  });

  final ShuffleSettings settings;

  /// Random seed every variant's own seed was derived from.
  final int baseSeed;

  /// [examContentHash] of the questions the plan was built from.
  final String contentHash;
  final List<VariantDraft> drafts;

  /// Set when the exam is too short for this many variants (LOW_DIVERSITY):
  /// some of them stay alike. Must be shown before saving.
  final ShuffleWarning? lowDiversity;

  /// How many variants stay distinct enough: the variants before the first
  /// one that is too alike (at least 1). Null without [lowDiversity].
  int? get suggestedCount {
    final warning = lowDiversity;
    if (warning == null) return null;
    final first = warning.variantCodes.first - settings.startCode;
    return first < 1 ? 1 : first;
  }
}

/// Shuffles [questions] (in [Question.position] order, every one complete)
/// into the variants of [settings].
///
/// Pure: the same questions, settings and [baseSeed] give the same plan.
/// Throws [ArgumentError] when a question does not have four options with
/// exactly one correct.
VariantPlan planVariants(
  List<QuestionWithOptions> questions,
  ShuffleSettings settings, {
  required int baseSeed,
}) {
  final input = shuffleInput(
    questions,
    shuffleQuestions: settings.shuffleQuestions,
    shuffleOptions: settings.shuffleOptions,
  );
  final result = generateVariants(
    input,
    settings.count,
    settings.startCode,
    baseSeed: baseSeed,
  );
  final hash = examContentHash(questions);
  final positions = [for (final q in questions) q.question.position];
  final scoreAll = {
    for (final q in questions)
      if (q.question.scoreAll) q.question.position,
  };
  ShuffleWarning? lowDiversity;
  for (final warning in result.warnings) {
    if (warning.code == ShuffleWarningCode.lowDiversity) lowDiversity = warning;
  }
  return VariantPlan(
    settings: settings,
    baseSeed: baseSeed,
    contentHash: hash,
    lowDiversity: lowDiversity,
    drafts: [
      for (final v in result.variants)
        VariantDraft(
          code: v.code,
          seed: v.seed,
          questionOrder: [for (final i in v.questionOrder) positions[i]],
          optionOrders: v.optionOrders,
          // A question given to every sheet (US-28) stays so in variants
          // added later.
          answerKey: [
            for (final (k, i) in v.questionOrder.indexed)
              scoreAll.contains(positions[i]) ? scoreAllAnswer : v.answerKey[k],
          ],
          contentHash: hash,
        ),
    ],
  );
}

/// The shuffler's view of [questions]: correct index and the two flags of
/// each question (US-14). Switching off "Đảo thứ tự câu" or "Đảo thứ tự đáp
/// án" pins every question or every option order.
ShuffleExamSet shuffleInput(
  List<QuestionWithOptions> questions, {
  bool shuffleQuestions = true,
  bool shuffleOptions = true,
}) => ShuffleExamSet([
  for (final q in questions)
    ShuffleQuestion(
      correctIndex: _correctIndex(q),
      groupId: q.question.groupId,
      shuffleWithinGroup: q.question.shuffleWithinGroup,
      keepPosition: q.question.keepPosition || !shuffleQuestions,
      lockOptionOrder: q.question.lockOptionOrder || !shuffleOptions,
    ),
]);

int _correctIndex(QuestionWithOptions q) {
  if (q.options.length != optionCount) {
    throw ArgumentError('Question ${q.question.id} needs $optionCount options');
  }
  final correct = [
    for (final o in q.options)
      if (o.isCorrect) o.originalIndex,
  ];
  if (correct.length != 1) {
    throw ArgumentError('Question ${q.question.id} needs one correct option');
  }
  return correct.single;
}

/// Hash of everything a variant's answer key depends on: questions in order,
/// their text and illustrations, options and which is correct (or that every
/// sheet scores, US-28), and the two shuffle flags. Stored with every variant (US-17-AC2) to tell later
/// whether the set still matches what was printed.
String examContentHash(List<QuestionWithOptions> questions) {
  final payload = jsonEncode([
    for (final q in questions)
      [
        q.question.position,
        q.question.content,
        q.question.imagePath,
        q.question.keepPosition,
        q.question.lockOptionOrder,
        [
          for (final o in q.options)
            [o.originalIndex, o.content, o.imagePath, o.isCorrect],
        ],
        // Only when set, so hashes stored before US-28 still match.
        if (q.question.scoreAll) 'score_all',
        if (q.question.groupId != null)
          [
            q.question.groupId,
            q.question.passage,
            q.question.shuffleWithinGroup,
          ],
        // Only the types of US-54, so older hashes still match.
        if (q.question.type != QuestionType.mcq4)
          [q.question.type.name, q.question.shortAnswers],
      ],
  ]);
  return sha256.convert(utf8.encode(payload)).toString();
}

/// How many answers of [answerKey] are A, B, C and D; a [scoreAllAnswer]
/// question counts for none.
List<int> answerLetterCounts(List<int> answerKey) {
  final counts = List.filled(optionCount, 0);
  for (final letter in answerKey) {
    if (letter == scoreAllAnswer) continue;
    counts[letter]++;
  }
  return counts;
}
