import 'package:drift/drift.dart';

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

  Future<void> deleteSubmission(String id) => _db.transaction(() async {
    await (_db.delete(_db.submissions)..where((t) => t.id.equals(id))).go();
  });
}
