/// Question kinds.
enum QuestionType {
  /// Four answers A–D, one correct (Phần I).
  mcq4,

  /// Four statements a–d, each Đúng or Sai (Phần II). The statements are the
  /// question's [AnswerOption]s; [AnswerOption.isCorrect] means Đúng.
  trueFalse,

  /// The pupil fills in the answer (Phần III); see [Question.shortAnswers].
  shortAnswer,
}

/// Number of options of a [QuestionType.mcq4] question (A–D) and of
/// statements of a [QuestionType.trueFalse] one (a–d).
const optionCount = 4;

/// One question of an exam set, in authoring order ([position]).
class Question {
  const Question({
    required this.id,
    required this.examSetId,
    required this.position,
    required this.type,
    required this.content,
    this.imagePath,
    required this.lockOptionOrder,
    this.groupId,
    this.passage,
    this.shuffleWithinGroup = false,
    this.sourceBankId,
    this.keepPosition = false,
    this.optionLockHintDone = false,
    this.scoreAll = false,
    this.shortAnswers = const [],
    this.unfinishedAnswers = const [],
  });

  final String id;
  final String examSetId;

  /// 0-based order in the original (unshuffled) exam set.
  final int position;
  final QuestionType type;
  final String content;
  final String? imagePath;

  /// Keep A–D in place when shuffling (e.g. "Cả A, B, C đều đúng").
  final bool lockOptionOrder;
  final String? groupId;
  final String? passage;
  final bool shuffleWithinGroup;

  /// Bank question this was copied from, if any. A plain id, not a foreign
  /// key: the copy stays as it is when the bank question changes or goes.
  final String? sourceBankId;

  /// Stays at [position] in every variant when the set is shuffled (US-14).
  final bool keepPosition;

  /// The hint to turn on [lockOptionOrder] was shown once (US-14-AC2).
  final bool optionLockHintDone;

  /// Every sheet scores on this question, whatever was marked ("Cho điểm
  /// câu này với mọi bài", US-28). Only set on a locked set; its options keep
  /// the last correct answer.
  final bool scoreAll;

  /// Every accepted way to write the answer of a
  /// [QuestionType.shortAnswer] question, e.g. `0,5` and `0,50`; empty for
  /// the other types.
  final List<String> shortAnswers;

  /// What is typed as an answer of a [QuestionType.shortAnswer] question but
  /// cannot be accepted (US-57): it does not fit the sheet or is listed
  /// twice. Kept so that nothing typed is lost; the question is not complete
  /// while there is any.
  final List<String> unfinishedAnswers;

  /// A copy with the given fields; when [imagePath] is given, the picture it
  /// returns (null removes the picture).
  Question copyWith({
    QuestionType? type,
    String? content,
    String? Function()? imagePath,
    bool? lockOptionOrder,
    bool? keepPosition,
    bool? optionLockHintDone,
    List<String>? shortAnswers,
    List<String>? unfinishedAnswers,
  }) => Question(
    id: id,
    examSetId: examSetId,
    position: position,
    type: type ?? this.type,
    content: content ?? this.content,
    imagePath: imagePath == null ? this.imagePath : imagePath(),
    lockOptionOrder: lockOptionOrder ?? this.lockOptionOrder,
    groupId: groupId,
    passage: passage,
    shuffleWithinGroup: shuffleWithinGroup,
    sourceBankId: sourceBankId,
    keepPosition: keepPosition ?? this.keepPosition,
    optionLockHintDone: optionLockHintDone ?? this.optionLockHintDone,
    scoreAll: scoreAll,
    shortAnswers: shortAnswers ?? this.shortAnswers,
    unfinishedAnswers: unfinishedAnswers ?? this.unfinishedAnswers,
  );
}

/// One answer choice of a [Question], or one statement of a true/false one.
class AnswerOption {
  const AnswerOption({
    required this.id,
    required this.questionId,
    required this.originalIndex,
    required this.content,
    this.imagePath,
    required this.isCorrect,
    this.undecided = false,
  });

  final String id;
  final String questionId;

  /// 0–3: A–D (statements a–d) as authored.
  final int originalIndex;
  final String content;
  final String? imagePath;

  /// The correct answer; for a true/false statement, that it is Đúng.
  final bool isCorrect;

  /// A true/false statement whose Đúng or Sai was not chosen yet (US-56);
  /// [isCorrect] is then false and means nothing.
  final bool undecided;
}

/// A question together with its options ordered by [AnswerOption.originalIndex].
class QuestionWithOptions {
  const QuestionWithOptions(this.question, this.options);

  final Question question;
  final List<AnswerOption> options;
}

/// Input for a new or replaced answer option.
class OptionDraft {
  const OptionDraft({
    required this.content,
    this.imagePath,
    this.isCorrect = false,
    this.undecided = false,
  });

  final String content;
  final String? imagePath;
  final bool isCorrect;

  /// As [AnswerOption.undecided].
  final bool undecided;
}
