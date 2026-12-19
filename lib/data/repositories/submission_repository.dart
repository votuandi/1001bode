import 'package:drift/drift.dart';

import '../../domain/results.dart';
import '../../domain/submission.dart';
import '../database.dart';
import '../ids.dart';

/// Graded answer sheets.
class SubmissionRepository {
  SubmissionRepository(this._db);

  final AppDatabase _db;

  /// Submissions of every variant of an exam set, newest scan first.
  Stream<List<Submission>> watchForExamSet(String examSetId) {
    final query =
        _db.select(_db.submissions).join([
            innerJoin(
              _db.variants,
              _db.variants.id.equalsExp(_db.submissions.variantId),
              useColumns: false,
            ),
          ])
          ..where(_db.variants.examSetId.equals(examSetId))
          ..orderBy([OrderingTerm.desc(_db.submissions.scannedAt)]);
    return query.watch().map(
      (rows) => [for (final row in rows) row.readTable(_db.submissions)],
    );
  }

  /// Graded sheets of an exam set with their variant code, newest scan
  /// first (C04, US-26). Emits again on every new, fixed or deleted sheet.
  Stream<List<GradedSubmission>> watchResults(String examSetId) {
    final query =
        _db.select(_db.submissions).join([
            innerJoin(
              _db.variants,
              _db.variants.id.equalsExp(_db.submissions.variantId),
              useColumns: false,
            ),
          ])
          ..addColumns([_db.variants.code])
          ..where(_db.variants.examSetId.equals(examSetId))
          ..orderBy([OrderingTerm.desc(_db.submissions.scannedAt)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          GradedSubmission(
            submission: row.readTable(_db.submissions),
            variantCode: row.read(_db.variants.code)!,
          ),
      ],
    );
  }

  Future<Submission> addSubmission(SubmissionDraft draft) =>
      _db.transaction(() async {
        final submission = Submission(
          id: newId(),
          variantId: draft.variantId,
          studentCode: draft.studentCode,
          rawMarks: draft.rawMarks,
          score: draft.score,
          correctCount: draft.correctCount,
          status: draft.status,
          imagePath: draft.imagePath,
          scannedAt: draft.scannedAt,
        );
        await _db
            .into(_db.submissions)
            .insert(
              SubmissionsCompanion.insert(
                id: submission.id,
                variantId: submission.variantId,
                studentCode: Value(submission.studentCode),
                rawMarks: submission.rawMarks,
                score: Value(submission.score),
                correctCount: Value(submission.correctCount),
                status: submission.status,
                imagePath: Value(submission.imagePath),
                scannedAt: submission.scannedAt,
              ),
            );
        return submission;
      });

  /// Saves a corrected result (student code, score, status).
  Future<void> updateSubmission(Submission submission) =>
      _db.transaction(() async {
        final updated =
            await (_db.update(
              _db.submissions,
            )..where((t) => t.id.equals(submission.id))).write(
              SubmissionsCompanion(
                studentCode: Value(submission.studentCode),
                rawMarks: Value(submission.rawMarks),
                score: Value(submission.score),
                correctCount: Value(submission.correctCount),
                status: Value(submission.status),
                imagePath: Value(submission.imagePath),
              ),
            );
        if (updated == 0) {
          throw StateError('Submission ${submission.id} not found');
        }
      });

  /// Deletes a sheet and returns it for an undo; null when it was gone.
  /// Its picture stays on disk: the caller deletes it once undo is no longer
  /// possible (US-26-AC3).
  Future<Submission?> deleteSubmission(String id) => _db.transaction(() async {
    final row = await (_db.select(
      _db.submissions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    await (_db.delete(_db.submissions)..where((t) => t.id.equals(id))).go();
    return row;
  });

  /// Puts back a sheet removed by [deleteSubmission] (undo).
  Future<void> restoreSubmission(Submission submission) =>
      _db.transaction(() async {
        await _db
            .into(_db.submissions)
            .insert(
              SubmissionsCompanion.insert(
                id: submission.id,
                variantId: submission.variantId,
                studentCode: Value(submission.studentCode),
                rawMarks: submission.rawMarks,
                score: Value(submission.score),
                correctCount: Value(submission.correctCount),
                status: submission.status,
                imagePath: Value(submission.imagePath),
                scannedAt: submission.scannedAt,
              ),
            );
      });

  /// The [paths] some sheet still refers to.
  Future<Set<String>> usedImagePaths(Set<String> paths) async {
    final used = <String>{};
    final list = paths.toList();
    // SQLite caps bound variables; 500 per query is far below the limit.
    for (var i = 0; i < list.length; i += 500) {
      final chunk = list.sublist(i, (i + 500).clamp(0, list.length));
      final rows =
          await (_db.selectOnly(_db.submissions)
                ..addColumns([_db.submissions.imagePath])
                ..where(_db.submissions.imagePath.isIn(chunk)))
              .get();
      used.addAll(rows.map((r) => r.read(_db.submissions.imagePath)!));
    }
    return used;
  }
}
