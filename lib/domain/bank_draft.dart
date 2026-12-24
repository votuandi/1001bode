import 'question.dart';
import 'question_draft.dart';

/// An unfinished edit in the question bank editor, kept between app starts
/// (US-56-AC3).
class BankDraft {
  const BankDraft({required this.question, required this.tagIds});

  factory BankDraft.fromJson(Map<String, dynamic> json) => BankDraft(
    question: QuestionDraft(
      type: QuestionType.values.byName(json['type'] as String),
      content: json['content'] as String,
      options: (json['options'] as List<dynamic>).cast<String>().toList(),
      correctIndex: json['correct'] as int?,
      verdicts: (json['verdicts'] as List<dynamic>).cast<bool?>().toList(),
      imagePath: json['image'] as String?,
      optionImages: (json['option_images'] as List<dynamic>)
          .cast<String?>()
          .toList(),
      lockOptionOrder: json['lock_option_order'] as bool,
      optionLockHintDone: json['lock_hint_done'] as bool,
    ),
    tagIds: (json['tags'] as List<dynamic>).cast<String>().toSet(),
  );

  final QuestionDraft question;
  final Set<String> tagIds;

  Map<String, dynamic> toJson() => {
    'type': question.type.name,
    'content': question.content,
    'options': question.options,
    'correct': question.correctIndex,
    'verdicts': question.verdicts,
    'image': question.imagePath,
    'option_images': question.optionImages,
    'lock_option_order': question.lockOptionOrder,
    'lock_hint_done': question.optionLockHintDone,
    'tags': tagIds.toList(),
  };
}
