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
