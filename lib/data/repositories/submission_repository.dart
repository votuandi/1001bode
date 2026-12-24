import 'package:drift/drift.dart';

import '../../domain/exam_set.dart';
import '../../domain/grading.dart';
import '../../domain/scoring.dart';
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

  Stream<List<PendingSheet>> watchPending(String setId) =>
      (_db.select(_db.pendingSheets)
            ..where((s) => s.examSetId.equals(setId))
            ..orderBy([(s) => OrderingTerm.desc(s.scannedAt)]))
          .watch();

  Future<void> queueForReview({
    required String setId,
    required String? studentCode,
    required List<List<double>> rawMarks,
    required List<SheetAnswer> answers,
    required String? imagePath,
    required DateTime scannedAt,
    required bool blankCode,
    SheetPartMarks? partMarks,
    SheetPartAnswers? machinePartAnswers,
  }) async {
    await _db
        .into(_db.pendingSheets)
        .insert(
          PendingSheet(
            id: newId(),
            examSetId: setId,
            studentCode: studentCode,
            rawMarks: rawMarks,
            machineAnswers: answers,
            imagePath: imagePath,
            scannedAt: scannedAt,
            blankCode: blankCode,
            partMarks: partMarks,
            machinePartAnswers: machinePartAnswers,
          ),
        );
  }

  /// Only the teacher's explicit choice supplies an answer key. Move the
  /// sheet atomically so a failed assignment never loses the original.
  Future<Submission> assignVariant(
    String id,
    int code,
  ) => _db.transaction(() async {
    final sheet = await (_db.select(
      _db.pendingSheets,
    )..where((s) => s.id.equals(id))).getSingle();
    final set = await (_db.select(
      _db.examSets,
    )..where((s) => s.id.equals(sheet.examSetId))).getSingle();
    if (set.kind == ExamSetKind.threeParts) {
      throw ThreePartGradingUnsupported(set.id);
    }
    final variant =
        await (_db.select(_db.variants)
              ..where((v) => v.examSetId.equals(set.id) & v.code.equals(code)))
            .getSingle();
    if (variant.answerKey.length != sheet.machineAnswers.length) {
      throw StateError('Question count mismatch');
    }
    final grade = gradeSheet(
      answers: sheet.machineAnswers,
      answerKey: variant.answerKey,
      maxScore: set.maxScore,
      rounding: ScoreRounding.fromStep(set.roundingStep),
    );
    final saved = await addSubmission(
      SubmissionDraft(
        variantId: variant.id,
        studentCode: sheet.studentCode,
        rawMarks: sheet.rawMarks,
        score: grade.score,
        correctCount: grade.correctCount,
        status: SubmissionStatus.needsReview,
        imagePath: sheet.imagePath,
        scannedAt: sheet.scannedAt,
        machineAnswers: sheet.machineAnswers,
      ),
    );
    await (_db.delete(_db.pendingSheets)..where((s) => s.id.equals(id))).go();
    return saved;
  });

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

  /// Throws [ThreePartGradingUnsupported] when [variantId] is of a "3 phần"
  /// set: a Phần I-only score must never be stored.
  Future<void> _refuseThreeParts(String variantId) async {
    final row = await (_db.select(_db.examSets).join([
      innerJoin(
        _db.variants,
        _db.variants.examSetId.equalsExp(_db.examSets.id),
        useColumns: false,
      ),
    ])..where(_db.variants.id.equals(variantId))).getSingleOrNull();
    final set = row?.readTable(_db.examSets);
    if (set?.kind == ExamSetKind.threeParts) {
      throw ThreePartGradingUnsupported(set!.id);
    }
  }

  /// Stores a graded sheet; [ThreePartGradingUnsupported] for a "3 phần" set.
  Future<Submission> addSubmission(SubmissionDraft draft) =>
      _db.transaction(() async {
        await _refuseThreeParts(draft.variantId);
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
          partMarks: draft.partMarks,
          machinePartAnswers: draft.machinePartAnswers,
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
        partMarks: Value(s.partMarks),
        machinePartAnswers: Value(s.machinePartAnswers),
        manualPartAnswers: Value(s.manualPartAnswers),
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
  /// written here (US-27-AC1). [ThreePartGradingUnsupported] for a "3 phần"
  /// set.
  Future<void> saveReview(String id, SheetReviewSave review) => _db.transaction(
    () async {
      final stored = await (_db.select(
        _db.submissions,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (stored == null) throw StateError('Submission $id not found');
      await _refuseThreeParts(stored.variantId);
      await (_db.update(_db.submissions)..where((t) => t.id.equals(id))).write(
        SubmissionsCompanion(
          studentCode: Value(review.studentCode),
          manualAnswers: Value(review.manualAnswers),
          score: Value(review.score),
          correctCount: Value(review.correctCount),
          status: Value(review.status),
        ),
      );
    },
  );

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
      final queued = await (_db.select(
        _db.pendingSheets,
      )..where((s) => s.imagePath.isIn(chunk))).get();
      used.addAll(queued.map((s) => s.imagePath!));
      used.addAll(rows.map((r) => r.read(_db.submissions.imagePath)!));
    }
    return used;
  }
}
