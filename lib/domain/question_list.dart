import 'question.dart';
import 'question_draft.dart';

/// What the question list of a set (S05, US-13) shows about its progress:
/// how many questions are written, which are incomplete, whether more can be
/// added and whether the set is ready to shuffle.
class QuestionListStatus {
  const QuestionListStatus._({
    required this.written,
    required this.planned,
    required this.incomplete,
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

  final int written;
  final int? planned;

  /// 0-based places of the written questions that are not complete.
  final List<int> incomplete;

  /// Questions still to write before the planned count is reached.
  int get unwritten {
    final target = planned;
    return target == null || written >= target ? 0 : target - written;
  }

  /// More questions are written than planned (the count was lowered without
  /// trimming, or the set was locked).
  bool get overPlanned {
    final target = planned;
    return target != null && written > target;
  }

  /// Another question fits under the planned count (US-13-AC2).
  bool get canAdd {
    final target = planned;
    return target == null || written < target;
  }

  /// "Trộn đề" is on: every planned question is written and complete.
  bool get readyToShuffle =>
      written > 0 && unwritten == 0 && !overPlanned && incomplete.isEmpty;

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
