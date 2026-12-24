import 'exam_parts.dart';
import 'exam_set.dart';
import 'question.dart';
import 'question_draft.dart';

/// A place to write or fix a question: [index] is 0-based within [part], or
/// within the whole set when [part] is null (a "4 đáp án" set).
typedef QuestionPlace = ({SheetPart? part, int index});

/// How far one part of a "3 phần" set is written (US-58).
class PartStatus {
  const PartStatus({
    required this.part,
    required this.written,
    required this.planned,
  });

  final SheetPart part;
  final int written;

  /// Null for a set stored before the parts had a count.
  final int? planned;

  int get _limit => planned ?? part.maxQuestions;

  /// Questions that can still be added; never more than the sheet holds.
  int get room => written >= _limit ? 0 : _limit - written;

  int get unwritten => planned == null ? 0 : room;

  bool get overPlanned => written > _limit;
}

/// The questions of [part] in authoring order; all of them when null.
List<QuestionWithOptions> questionsOfPart(
  List<QuestionWithOptions> questions,
  SheetPart? part,
) => part == null
    ? questions
    : [
        for (final q in questions)
          if (q.question.type.part == part) q,
      ];

/// What the question list of a set (S05, US-13) shows about its progress:
/// how many questions are written, which are incomplete, whether more can be
/// added and whether the set is ready to shuffle.
class QuestionListStatus {
  const QuestionListStatus._({
    required this.written,
    required this.planned,
    required this.incomplete,
    this.parts = const [],
    this._incompletePlace,
  });

  /// Status of [questions] (in authoring order) against the planned count
  /// "Số câu" ([planned], null when the set has none).
  factory QuestionListStatus.of(
    List<QuestionWithOptions> questions, {
    required int? planned,
  }) => QuestionListStatus._(
    written: questions.length,
    planned: planned,
    incomplete: List.unmodifiable([
      for (final (i, q) in questions.indexed)
        if (!isQuestionComplete(q)) i,
    ]),
  );

  /// Status of the [questions] of [set]: each part of a "3 phần" set is
  /// counted on its own, so a full Phần I never hides a missing Phần II.
  factory QuestionListStatus.ofSet(
    ExamSet set,
    List<QuestionWithOptions> questions,
  ) {
    final all = QuestionListStatus.of(questions, planned: set.questionCount);
    if (set.kind != ExamSetKind.threeParts) return all;
    QuestionPlace? incomplete;
    final parts = <PartStatus>[];
    for (final part in SheetPart.values) {
      final rows = questionsOfPart(questions, part);
      parts.add(
        PartStatus(
          part: part,
          written: rows.length,
          planned: set.partCounts?.of(part),
        ),
      );
      final i = rows.indexWhere((q) => !isQuestionComplete(q));
      if (i >= 0) incomplete ??= (part: part, index: i);
    }
    return QuestionListStatus._(
      written: all.written,
      planned: all.planned,
      incomplete: all.incomplete,
      parts: List.unmodifiable(parts),
      incompletePlace: incomplete,
    );
  }

  final int written;
  final int? planned;

  /// Phần I, II, III of a "3 phần" set; empty for a "4 đáp án" set.
  final List<PartStatus> parts;
  final QuestionPlace? _incompletePlace;

  PartStatus? partStatus(SheetPart part) =>
      parts.where((p) => p.part == part).firstOrNull;

  /// The first part another question can go to.
  PartStatus? get firstPartWithRoom =>
      parts.where((p) => p.room > 0).firstOrNull;

  /// 0-based places of the written questions that are not complete.
  final List<int> incomplete;

  /// Questions still to write before the planned count is reached.
  int get unwritten {
    if (parts.isNotEmpty) return parts.fold(0, (sum, p) => sum + p.unwritten);
    final target = planned;
    return target == null || written >= target ? 0 : target - written;
  }

  /// More questions are written than planned (the count was lowered without
  /// trimming, or the set was locked).
  bool get overPlanned {
    if (parts.isNotEmpty) return parts.any((p) => p.overPlanned);
    final target = planned;
    return target != null && written > target;
  }

  /// Another question fits under the planned count (US-13-AC2).
  bool get canAdd {
    if (parts.isNotEmpty) return firstPartWithRoom != null;
    final target = planned;
    return target == null || written < target;
  }

  /// "Trộn đề" is on: every planned question is written and complete.
  bool get readyToShuffle =>
      written > 0 && unwritten == 0 && !overPlanned && incomplete.isEmpty;

  /// [nextToFix] within its part.
  QuestionPlace? get nextPlaceToFix {
    if (parts.isEmpty) {
      final next = nextToFix;
      return next == null ? null : (part: null, index: next);
    }
    if (_incompletePlace case final place?) return place;
    final next = unwritten == 0 ? null : firstPartWithRoom;
    return next == null ? null : (part: next.part, index: next.written);
  }

  /// The question to open first to get ready: the first incomplete one,
  /// else the next one to write; null when nothing is left to write or fix.
  int? get nextToFix {
    if (incomplete.isNotEmpty) return incomplete.first;
    if (unwritten > 0) return written;
    return null;
  }
}

/// What a written question still lacks, for the warning chip of its row.
sealed class QuestionIssue {
  const QuestionIssue();

  /// The first thing [question] lacks; null when it is complete.
  static QuestionIssue? of(QuestionWithOptions question) {
    if (isQuestionComplete(question)) return null;
    final draft = QuestionDraft.fromQuestion(question);
    if (draft.missingContent) return const MissingContent();
    if (draft.type == QuestionType.shortAnswer) {
      if (draft.invalidContentFormula) return const InvalidFormula();
      return draft.missingShortAnswer
          ? const MissingShortAnswer()
          : const InvalidShortAnswer();
    }
    final missing = draft.missingOptions;
    if (missing.isNotEmpty) {
      return MissingOptions(List.unmodifiable(missing.toList()..sort()));
    }
    if (draft.invalidContentFormula) return const InvalidFormula();
    for (final i in draft.invalidOptionFormulas) {
      return InvalidFormula(i);
    }
    final undecided = draft.missingVerdicts;
    if (undecided.isNotEmpty) {
      return MissingVerdicts(List.unmodifiable(undecided));
    }
    return const MissingCorrect();
  }
}

final class InvalidFormula extends QuestionIssue {
  const InvalidFormula([this.option]);
  final int? option;
}

final class MissingContent extends QuestionIssue {
  const MissingContent();
}

/// Answers with neither text nor picture, as 0-based indexes (0 = A).
final class MissingOptions extends QuestionIssue {
  const MissingOptions(this.indexes);

  final List<int> indexes;
}

/// Statements without Đúng or Sai chosen, as 0-based indexes (0 = a).
final class MissingVerdicts extends QuestionIssue {
  const MissingVerdicts(this.indexes);

  final List<int> indexes;
}

/// A short-answer question without an answer.
final class MissingShortAnswer extends QuestionIssue {
  const MissingShortAnswer();
}

/// A typed short answer cannot be accepted.
final class InvalidShortAnswer extends QuestionIssue {
  const InvalidShortAnswer();
}

/// No answer, or more than one, is marked correct.
final class MissingCorrect extends QuestionIssue {
  const MissingCorrect();
}

/// The A–D index of the correct answer of a complete four-answer [question];
/// null for the other types.
int? correctIndexOf(QuestionWithOptions question) {
  if (question.question.type != QuestionType.mcq4) return null;
  for (final option in question.options) {
    if (option.isCorrect) return option.originalIndex;
  }
  return null;
}

/// Each row in the reorderable list is either a whole group or one question.
List<List<QuestionWithOptions>> questionBlocks(List<QuestionWithOptions> rows) {
  final blocks = <List<QuestionWithOptions>>[];
  for (final row in rows) {
    final id = row.question.groupId;
    if (id == null ||
        blocks.isEmpty ||
        blocks.last.first.question.groupId != id) {
      blocks.add([]);
    }
    blocks.last.add(row);
  }
  return blocks;
}
