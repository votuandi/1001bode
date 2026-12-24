import 'question.dart';
import 'question_draft.dart';
import 'tag.dart';

/// An unfinished edit in the question bank editor, kept between app starts
/// (US-56-AC3).
class BankDraft {
  const BankDraft({
    required this.question,
    required this.tagIds,
    this.baseTagIds = const {},
  });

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
    baseTagIds: (json['base_tags'] as List<dynamic>).cast<String>().toSet(),
  );

  final QuestionDraft question;
  final Set<String> tagIds;

  /// The tags the edit started from: what differs in [tagIds] is what the
  /// teacher changed.
  final Set<String> baseTagIds;

  /// The tags to go on with. For a stored question, its [stored] tags of now
  /// with the teacher's changes on top, so a tag put on it in the meantime
  /// stays; a new question ([stored] null) keeps [tagIds].
  ///
  /// Only tags the question may still have: deleted ones are dropped, and of
  /// a group that takes one tag the stored one wins.
  Set<String> tagsNow({
    required Set<String>? stored,
    required Iterable<TagGroupWithTags> groups,
  }) {
    final wanted = stored == null
        ? tagIds
        : {
            ...stored.difference(baseTagIds.difference(tagIds)),
            ...tagIds.difference(baseTagIds),
          };
    final result = <String>{};
    for (final g in groups.where((g) => g.group.forQuestions)) {
      final live = {for (final t in g.tags) t.id};
      final own = wanted.where(live.contains);
      result.addAll(g.group.singleSelect ? own.take(1) : own);
    }
    return result;
  }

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
    'base_tags': baseTagIds.toList(),
  };
}
