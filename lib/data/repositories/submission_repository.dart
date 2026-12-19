import 'package:drift/drift.dart';

import '../../domain/results.dart';
import '../../domain/sheet_review.dart';
import '../../domain/submission.dart';
import '../../domain/variant.dart';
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
          machineAnswers: draft.machineAnswers,
          machineStudentCode: draft.studentCode,
          machineStatus: draft.status,
        );
        await _db.into(_db.submissions).insert(companionOf(submission));
        return submission;
      });

  /// Insert row for [s], machine result and fixes included.
  static SubmissionsCompanion companionOf(Submission s) =>
      SubmissionsCompanion.insert(
        id: s.id,
        variantId: s.variantId,
        studentCode: Value(s.studentCode),
        rawMarks: s.rawMarks,
        score: Value(s.score),
        correctCount: Value(s.correctCount),
        status: s.status,
        imagePath: Value(s.imagePath),
        scannedAt: s.scannedAt,
        machineAnswers: Value(s.machineAnswers),
        machineStudentCode: Value(s.machineStudentCode),
        machineStatus: Value(s.machineStatus),
        manualAnswers: Value(s.manualAnswers),
      );

  /// One sheet with its variant, for review (C05); null when it is gone.
  Future<({Submission submission, Variant variant})?> getForReview(
    String id,
  ) async {
    final row = await (_db.select(_db.submissions).join([
      innerJoin(
        _db.variants,
        _db.variants.id.equalsExp(_db.submissions.variantId),
      ),
    ])..where(_db.submissions.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    return (
      submission: row.readTable(_db.submissions),
      variant: row.readTable(_db.variants),
    );
  }

  /// Writes a review (US-27): student number, the teacher's answers, score
  /// and status. The machine result (`raw_marks`, `machine_*`) is never
  /// written here (US-27-AC1).
  Future<void> saveReview(String id, SheetReviewSave review) =>
      _db.transaction(() async {
        final updated =
            await (_db.update(
              _db.submissions,
            )..where((t) => t.id.equals(id))).write(
              SubmissionsCompanion(
                studentCode: Value(review.studentCode),
                manualAnswers: Value(review.manualAnswers),
                score: Value(review.score),
                correctCount: Value(review.correctCount),
                status: Value(review.status),
              ),
            );
        if (updated == 0) throw StateError('Submission $id not found');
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
  Future<void> restoreSubmission(Submission submission) => _db.transaction(
    () => _db.into(_db.submissions).insert(companionOf(submission)),
  );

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
