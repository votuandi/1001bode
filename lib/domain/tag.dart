/// At most this many tag groups (US-46-AC2).
const maxTagGroups = 20;

/// At most this many tags in one group (US-46-AC2).
const maxTagsPerGroup = 50;

/// Key two names are compared by: trimmed, lower case. Group names are unique
/// app-wide and tag names unique inside their group under this key
/// (US-46-AC1).
String tagNameKey(String name) => name.trim().toLowerCase();

/// Colour of a tag group: a key of `tagColor` in design/tokens.json.
enum TagColor { blue, teal, purple, amber, rose, slate }

/// A group of tags ("nhóm tag"), e.g. Khối lớp or Mức độ.
class TagGroup {
  const TagGroup({
    required this.id,
    required this.name,
    required this.color,
    required this.singleSelect,
    required this.forQuestions,
    required this.forExamSets,
    required this.position,
  });

  final String id;
  final String name;
  final TagColor color;

  /// At most one tag of this group per question or exam set.
  final bool singleSelect;

  /// Tags of this group may be put on bank questions.
  final bool forQuestions;

  /// Tags of this group may be put on exam sets.
  final bool forExamSets;

  /// 0-based display order among groups.
  final int position;

  TagGroup copyWith({
    String? name,
    TagColor? color,
    bool? singleSelect,
    bool? forQuestions,
    bool? forExamSets,
  }) => TagGroup(
    id: id,
    name: name ?? this.name,
    color: color ?? this.color,
    singleSelect: singleSelect ?? this.singleSelect,
    forQuestions: forQuestions ?? this.forQuestions,
    forExamSets: forExamSets ?? this.forExamSets,
    position: position,
  );
}

/// One tag of a [TagGroup].
class Tag {
  const Tag({
    required this.id,
    required this.groupId,
    required this.name,
    required this.position,
  });

  final String id;
  final String groupId;
  final String name;

  /// 0-based order inside its group.
  final int position;
}

/// A group with its tags in [Tag.position] order.
class TagGroupWithTags {
  const TagGroupWithTags(this.group, this.tags);

  final TagGroup group;
  final List<Tag> tags;
}

/// A write that would break a tag rule: two tags of a single-select group on
/// one item, or a tag on an item kind its group is not used for.
class TagRuleException implements Exception {
  const TagRuleException(this.message);

  final String message;

  @override
  String toString() => 'TagRuleException: $message';
}

/// A group or tag name already used (case ignored): another group, or another
/// tag of the same group.
class TagNameTakenException extends TagRuleException {
  const TagNameTakenException(this.name) : super('Name taken: $name');

  final String name;
}

/// Adding would go past [maxTagGroups] or [maxTagsPerGroup].
class TagLimitException extends TagRuleException {
  const TagLimitException(super.message);
}

/// How many bank questions and exam sets carry a tag (or a group's tags):
/// what a delete would untag (US-46-AC4).
class TagUsage {
  const TagUsage({required this.questions, required this.examSets});

  static const none = TagUsage(questions: 0, examSets: 0);

  final int questions;
  final int examSets;

  bool get isEmpty => questions == 0 && examSets == 0;

  @override
  bool operator ==(Object other) =>
      other is TagUsage &&
      other.questions == questions &&
      other.examSets == examSets;

  @override
  int get hashCode => Object.hash(questions, examSets);

  @override
  String toString() => 'TagUsage($questions questions, $examSets exam sets)';
}

/// One tag row of the edit screen (K08): an existing tag when [id] is set,
/// otherwise a new one.
class TagEdit {
  const TagEdit({this.id, required this.name});

  final String? id;
  final String name;
}

/// The edit screen (K08) as saved: the group's settings and its tags in
/// display order. Existing tags missing from [tags] are deleted.
class TagGroupEdit {
  const TagGroupEdit({
    this.id,
    required this.name,
    required this.color,
    required this.singleSelect,
    required this.forQuestions,
    required this.forExamSets,
    required this.tags,
  });

  /// Null for a new group.
  final String? id;
  final String name;
  final TagColor color;
  final bool singleSelect;
  final bool forQuestions;
  final bool forExamSets;
  final List<TagEdit> tags;

  TagGroupEdit copyWith({
    String? name,
    TagColor? color,
    bool? singleSelect,
    bool? forQuestions,
    bool? forExamSets,
    List<TagEdit>? tags,
  }) => TagGroupEdit(
    id: id,
    name: name ?? this.name,
    color: color ?? this.color,
    singleSelect: singleSelect ?? this.singleSelect,
    forQuestions: forQuestions ?? this.forQuestions,
    forExamSets: forExamSets ?? this.forExamSets,
    tags: tags ?? this.tags,
  );
}
