/// Question kinds. `type` exists from v1 so later kinds need no migration.
enum QuestionType { mcq4 }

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
    this.sourceBankId,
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

  /// Bank question this was copied from, if any. A plain id, not a foreign
  /// key: the copy stays as it is when the bank question changes or goes.
  final String? sourceBankId;

  /// A copy with [content] and, when [imagePath] is given, the picture it
  /// returns (null removes the picture).
  Question copyWith({String? content, String? Function()? imagePath}) =>
      Question(
        id: id,
        examSetId: examSetId,
        position: position,
        type: type,
        content: content ?? this.content,
        imagePath: imagePath == null ? this.imagePath : imagePath(),
        lockOptionOrder: lockOptionOrder,
        groupId: groupId,
        sourceBankId: sourceBankId,
      );
}

/// One answer choice of a [Question].
class AnswerOption {
  const AnswerOption({
    required this.id,
    required this.questionId,
    required this.originalIndex,
    required this.content,
    this.imagePath,
    required this.isCorrect,
  });

  final String id;
  final String questionId;

  /// 0–3: A–D as authored.
  final int originalIndex;
  final String content;
  final String? imagePath;
  final bool isCorrect;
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
  });

  final String content;
  final String? imagePath;
  final bool isCorrect;
}
