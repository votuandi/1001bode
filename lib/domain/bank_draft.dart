import 'question.dart';
import 'question_draft.dart';
import 'tag.dart';

/// An unfinished edit in the question bank editor, kept between app starts
/// (US-56-AC3).
class BankDraft {
  const BankDraft({
    required this.question,
    required this.tagIds,
    this.baseTagIds,
  });

  /// Throws when [json] is not a whole draft ([BankDraftUnreadableException]
  /// is what the repository makes of it).
  factory BankDraft.fromJson(Map<String, dynamic> json) => BankDraft(
    question: QuestionDraft(
      type: QuestionType.values.byName(json['type'] as String),
      content: json['content'] as String,
      options: _four(json['options']),
      correctIndex: switch (json['correct'] as int?) {
        final i? => RangeError.checkValidIndex(
          i,
          _four<String>(json['options']),
        ),
        null => null,
      },
      verdicts: _four(json['verdicts']),
      imagePath: json['image'] as String?,
      optionImages: _four(json['option_images']),
      lockOptionOrder: json['lock_option_order'] as bool,
      optionLockHintDone: json['lock_hint_done'] as bool,
      // Not in a draft kept before US-57.
      shortAnswers: [
        for (final v in json['short_answers'] as List<dynamic>? ?? const [])
          v as String,
      ],
    ),
    tagIds: (json['tags'] as List<dynamic>).cast<String>().toSet(),
    baseTagIds: (json['base_tags'] as List<dynamic>?)?.cast<String>().toSet(),
  );

  static List<T> _four<T>(Object? json) {
    final list = [for (final v in json! as List<dynamic>) v as T];
    if (list.length != optionCount) {
      throw FormatException('Expected $optionCount items', json);
    }
    return list;
  }

  final QuestionDraft question;
  final Set<String> tagIds;

  /// The tags the edit started from: what differs in [tagIds] is what the
  /// teacher changed. Null in a draft that did not record them.
  final Set<String>? baseTagIds;

  /// The tags to go on with. For a stored question, its [stored] tags of now
  /// with the teacher's changes on top, so a tag put on it in the meantime
  /// stays; a new question ([stored] null) keeps [tagIds], and so does a
  /// draft without [baseTagIds], where a tag taken off must not come back.
  ///
  /// Only tags the question may still have: deleted ones are dropped, and of
  /// a group that takes one tag the stored one wins.
  Set<String> tagsNow({
    required Set<String>? stored,
    required Iterable<TagGroupWithTags> groups,
  }) {
    final base = baseTagIds;
    final wanted = stored == null || base == null
        ? tagIds
        : {
            ...stored.difference(base.difference(tagIds)),
            ...tagIds.difference(base),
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
    'short_answers': question.shortAnswers,
    'tags': tagIds.toList(),
    'base_tags': ?baseTagIds?.toList(),
  };
}

/// A kept edit that cannot be read. It is still stored: only the teacher
/// decides to drop it.
class BankDraftUnreadableException implements Exception {
  const BankDraftUnreadableException(this.cause);

  final Object cause;

  @override
  String toString() => 'BankDraftUnreadableException: $cause';
}
