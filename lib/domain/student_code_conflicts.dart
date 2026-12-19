import 'submission.dart';

/// What to do with sheets whose student number already has a sheet (US-25
/// journey step 5, asked once at the end of a gallery batch in US-30).
enum DuplicateStudentChoice {
  /// "Thay bằng bài mới": keep only the newest sheet of the batch.
  replaceWithNew,

  /// "Giữ bài cũ": keep the sheet saved before; drop the new ones.
  keepOld,

  /// "Lưu cả hai": keep every sheet.
  keepBoth,
}

/// Sheets that share [studentCode] after a batch.
class StudentCodeConflict {
  const StudentCodeConflict({
    required this.studentCode,
    required this.earlier,
    required this.added,
  });

  final String studentCode;

  /// Sheets saved before the batch.
  final List<Submission> earlier;

  /// Sheets of the batch, in grading order; never empty.
  final List<Submission> added;
}

/// Student numbers used by a sheet of the batch ([batchIds], in grading
/// order) and by another sheet of the exam set ([all]). Sheets without a
/// student number never conflict; duplicates that existed before the batch
/// are not asked again.
List<StudentCodeConflict> findStudentCodeConflicts({
  required List<Submission> all,
  required List<String> batchIds,
}) {
  final byId = {for (final s in all) s.id: s};
  final batch = batchIds.toSet();
  final added = <String, List<Submission>>{};
  for (final id in batchIds) {
    final code = byId[id]?.studentCode;
    if (code == null) continue;
    (added[code] ??= []).add(byId[id]!);
  }
  return [
    for (final MapEntry(key: code, value: sheets) in added.entries)
      if (all.where((s) => s.studentCode == code).length > 1)
        StudentCodeConflict(
          studentCode: code,
          earlier: [
            for (final s in all)
              if (s.studentCode == code && !batch.contains(s.id)) s,
          ],
          added: sheets,
        ),
  ];
}

/// Ids of the sheets to delete for [choice].
Set<String> submissionsToDrop(
  List<StudentCodeConflict> conflicts,
  DuplicateStudentChoice choice,
) => {
  for (final c in conflicts)
    ...switch (choice) {
      DuplicateStudentChoice.replaceWithNew => [
        for (final s in c.earlier) s.id,
        for (final s in c.added.take(c.added.length - 1)) s.id,
      ],
      DuplicateStudentChoice.keepOld => [
        for (final s in c.earlier.isEmpty ? c.added.skip(1) : c.added) s.id,
      ],
      DuplicateStudentChoice.keepBoth => const <String>[],
    },
};
