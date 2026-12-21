import 'tag.dart';

/// Common controls for K01 and K09, with separate sort options and storage.
abstract class TagListPrefs<S extends Enum, P> {
  const TagListPrefs({
    required this.sort,
    this.tagIds = const {},
    this.groupById,
  });
  final Set<String> tagIds;
  final S sort;
  final String? groupById;

  P copyWith({Set<String>? tagIds, S? sort, String? Function()? groupById});

  P pruneGroups(Iterable<TagGroupWithTags> groups) {
    final known = {
      for (final g in groups)
        for (final t in g.tags) t.id,
    };
    return copyWith(
      tagIds: tagIds.intersection(known),
      groupById: () =>
          groups.any((g) => g.group.id == groupById) ? groupById : null,
    );
  }
}

/// Alternatives within a group, intersection between groups.
bool Function(Set<String>) tagMatcher(
  List<TagGroupWithTags> groups,
  Set<String> selected,
) {
  final groupOf = {
    for (final g in groups)
      for (final t in g.tags) t.id: g.group.id,
  };
  final wanted = <String, Set<String>>{};
  for (final id in selected) {
    wanted.putIfAbsent(groupOf[id] ?? 'unknown:$id', () => {}).add(id);
  }

  return (tags) => wanted.values.every((ids) => ids.any(tags.contains));
}

class TagSection<T> {
  const TagSection(this.tag, this.items);
  final Tag? tag;
  final List<T> items;
}

/// Keep group order, show multi-tag items in each section and untagged last.
List<TagSection<T>> tagSections<T>(
  List<T> matched,
  TagGroupWithTags? groupBy,
  Set<String> Function(T) tagsOf,
) {
  if (groupBy == null) {
    return [if (matched.isNotEmpty) TagSection(null, matched)];
  }
  final byTag = {for (final t in groupBy.tags) t.id: <T>[]};
  final untagged = <T>[];
  for (final q in matched) {
    var placed = false;
    for (final id in tagsOf(q)) {
      if (byTag[id] case final list?) {
        list.add(q);
        placed = true;
      }
    }
    if (!placed) untagged.add(q);
  }

  return [
    for (final t in groupBy.tags)
      if (byTag[t.id]!.isNotEmpty) TagSection(t, byTag[t.id]!),
    if (untagged.isNotEmpty) TagSection(null, untagged),
  ];
}
