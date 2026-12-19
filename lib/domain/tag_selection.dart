import 'tag.dart';

/// How a tag sits on the items being tagged (US-47).
enum TagMark {
  /// On none of the items.
  none,

  /// On some but not all of the items (only when tagging several).
  partial,

  /// On every item.
  all,
}

/// What "Xong" in the tag picker does to each item: tags in [add] go on
/// every item, tags in [remove] come off every item, and tags left partial
/// stay only on the items that had them.
class TagPickerResult {
  const TagPickerResult({required this.add, required this.remove});

  final Set<String> add;
  final Set<String> remove;

  /// The tags of one item after the picker.
  Set<String> applyTo(Set<String> itemTagIds) => {
    ...itemTagIds.difference(remove),
    ...add,
  };
}

/// The tag picker's state: a [TagMark] per tag, built from the tags each
/// item has. Immutable; [toggle] returns a new selection.
class TagSelection {
  TagSelection._(this._initial, this._marks);

  /// [items] holds the tag ids of each item: one set for a question or an
  /// exam set, several for many questions at once.
  factory TagSelection.fromItems(List<Set<String>> items) {
    final counts = <String, int>{};
    for (final item in items) {
      for (final id in item) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
    }
    final marks = {
      for (final MapEntry(key: id, value: n) in counts.entries)
        id: n == items.length ? TagMark.all : TagMark.partial,
    };
    return TagSelection._(Map.unmodifiable(marks), marks);
  }

  final Map<String, TagMark> _initial;
  final Map<String, TagMark> _marks;

  TagMark markOf(String tagId) => _marks[tagId] ?? TagMark.none;

  /// Tags on at least one item: shown on the "Xong · n tag" button.
  int get count => _marks.values.where((m) => m != TagMark.none).length;

  /// Tap on [tagId] of [group]: a partial or unselected tag goes on every
  /// item; a tag on every item comes off. In a single-select group, putting
  /// a tag on clears the group's other tags, like a radio.
  TagSelection toggle(TagGroupWithTags group, String tagId) {
    final marks = Map.of(_marks);
    if (markOf(tagId) == TagMark.all) {
      marks.remove(tagId);
    } else {
      if (group.group.singleSelect) {
        for (final tag in group.tags) {
          marks.remove(tag.id);
        }
      }
      marks[tagId] = TagMark.all;
    }
    return TagSelection._(_initial, marks);
  }

  /// What to write: tags newly on every item and tags taken off.
  TagPickerResult get result => TagPickerResult(
    add: {
      for (final MapEntry(key: id, value: m) in _marks.entries)
        if (m == TagMark.all && _initial[id] != TagMark.all) id,
    },
    remove: {
      for (final id in _initial.keys)
        if (markOf(id) == TagMark.none) id,
    },
  );
}
