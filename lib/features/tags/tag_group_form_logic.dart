/// Input rules of the tag group form (K08, US-46), kept out of the widget so
/// they can be tested without a screen. The repository checks the same
/// rules again when saving.
library;

import '../../domain/tag.dart';

enum TagNameError { required, taken }

/// One tag row of the form: [id] is null for a tag not saved yet.
typedef TagRow = ({String? id, String name});

/// Error of the group name field: blank, or used by another group (case
/// ignored, US-46-AC1).
TagNameError? groupNameError(String name, Iterable<String> otherGroupNames) {
  if (name.trim().isEmpty) return TagNameError.required;
  final key = tagNameKey(name);
  if (otherGroupNames.any((other) => tagNameKey(other) == key)) {
    return TagNameError.taken;
  }
  return null;
}

/// Error of each tag row, by index. A new row left blank is no error: it is
/// dropped on save. A saved tag cannot be blanked, and a name repeated in
/// the group (case ignored) marks every row after the first.
List<TagNameError?> tagRowErrors(List<TagRow> rows) {
  final seen = <String>{};
  return [
    for (final row in rows)
      if (row.name.trim().isEmpty)
        row.id == null ? null : TagNameError.required
      else if (!seen.add(tagNameKey(row.name)))
        TagNameError.taken
      else
        null,
  ];
}

/// Rows to save, in order: blank new rows dropped, names trimmed.
List<TagEdit> tagEditsToSave(List<TagRow> rows) => [
  for (final row in rows)
    if (row.name.trim().isNotEmpty || row.id != null)
      TagEdit(id: row.id, name: row.name.trim()),
];

/// Whether another tag row may be added (US-46-AC2).
bool canAddTagRow(List<TagRow> rows) => rows.length < maxTagsPerGroup;
