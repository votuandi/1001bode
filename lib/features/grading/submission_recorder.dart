import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omr/omr.dart';

import '../../data/providers.dart';
import '../../data/repositories/exam_set_repository.dart';
import '../../data/repositories/submission_repository.dart';
import '../../data/repositories/variant_repository.dart';
import '../../data/submission_images.dart';
import '../../domain/exam_set.dart';
import '../../domain/grading.dart';
import '../../domain/scoring.dart';
import '../../domain/submission.dart';
import 'live_scan_session.dart';

/// Grades a read sheet and saves it (US-25): answer key of the variant on
/// file (rule 4), score by the set's max score and rounding, straightened
/// picture compressed to at most 300 KB, then the `submission` row. Returns
/// only after the row is saved, so the result card never shows a sheet that
/// is not stored (US-25-AC2).
///
/// The same sheet (variant, student number, answers) read again within 3
/// seconds is not saved a second time (US-25-AC3).
class SubmissionRecorder {
  SubmissionRecorder({
    required this._examSets,
    required this._variants,
    required this._submissions,
    required this._images,
    required this._monotonic,
    required this._now,
  });

  final ExamSetRepository _examSets;
  final VariantRepository _variants;
  final SubmissionRepository _submissions;
  final SubmissionImageStore _images;
  final Duration Function() _monotonic;
  final DateTime Function() _now;
  final _guard = RepeatSheetGuard();

  /// Saves [read] for exam set [examSetId]. Throws [StateError] when the set
  /// or the variant is gone: the camera reports a failed capture.
  ///
  /// A "3 phần" set or sheet is refused before anything is stored: only
  /// Phần I could be graded (US-62 grades all three).
  Future<CaptureOutcome> record(String examSetId, ScanSuccess read) async {
    final examSet = await _examSets.getExamSet(examSetId);
    if (examSet?.kind == ExamSetKind.threeParts ||
        read.layout.version != SheetV1.version) {
      return const CaptureUnsupported();
    }
    final answers = [for (final q in read.questions) _answer(q)];
    final studentCode = read.studentId.status == DigitFieldStatus.complete
        ? read.studentId.value
        : null;
    final fingerprint = SheetFingerprint(
      variantCode:
          '$examSetId|${read.variantCode.isEmpty ? read.variantCodeGrid.value : read.variantCode}',
      studentCode: studentCode,
      choices: [for (final q in read.questions) _fingerprintChoice(q)],
    );
    if (_guard.isRepeat(fingerprint, _monotonic())) {
      return CaptureRepeated(read);
    }

    final code = int.tryParse(read.variantCode);
    final variant = examSet == null || code == null
        ? null
        : await _variants.findByCode(examSetId, code);
    if (examSet == null ||
        (read.payload != null && read.payload!.shortId != examSet.shortId)) {
      throw StateError('Wrong exam set');
    }
    if (variant == null && read.payload?.isShared == true) {
      final picture = read.warpedImage;
      final path = picture == null ? null : await _images.save(picture);
      final blank = read.variantCodeGrid.status == DigitFieldStatus.empty;
      try {
        await _submissions.queueForReview(
          setId: examSetId,
          studentCode: studentCode,
          rawMarks: read.rawMarks,
          answers: answers,
          imagePath: path,
          scannedAt: _now(),
          blankCode: blank,
        );
      } on Object {
        if (path != null) await _images.delete(path);
        rethrow;
      }
      _guard.remember(fingerprint, _monotonic());
      return CapturePending(blank);
    }
    if (variant == null) {
      throw StateError('exam set or variant not found');
    }
    final grade = gradeSheet(
      answers: answers,
      answerKey: variant.answerKey,
      maxScore: examSet.maxScore,
      rounding: ScoreRounding.fromStep(examSet.roundingStep),
    );
    final roster = await _examSets.roster(examSetId);
    final studentName = roster.names[studentCode];
    final outsideRoster =
        roster.linked && studentCode != null && studentName == null;
    final picture = read.warpedImage;
    final imagePath = picture == null ? null : await _images.save(picture);
    final Submission submission;
    try {
      submission = await _submissions.addSubmission(
        SubmissionDraft(
          variantId: variant.id,
          studentCode: studentCode,
          rawMarks: read.rawMarks,
          score: grade.score,
          correctCount: grade.correctCount,
          status: outsideRoster || read.needsReview || grade.reviewCount > 0
              ? SubmissionStatus.needsReview
              : SubmissionStatus.auto,
          imagePath: imagePath,
          scannedAt: _now(),
          machineAnswers: answers,
        ),
      );
    } on Object {
      if (imagePath != null) await _images.delete(imagePath);
      rethrow;
    }
    // Remembered from when the sheet is stored: a slow save must not open a
    // window for the same sheet to be saved again.
    _guard.remember(fingerprint, _monotonic());
    return CaptureGraded(
      studentName: studentName,
      outsideRoster: outsideRoster,
      read: read,
      grade: grade,
      submission: submission,
    );
  }

  static SheetAnswer _answer(QuestionReading q) => switch (q.status) {
    MarkStatus.marked => SheetAnswer(choice: q.choice),
    MarkStatus.blank => const SheetAnswer(),
    MarkStatus.multiple => const SheetAnswer(multiple: true),
    MarkStatus.needsReview => const SheetAnswer(needsReview: true),
  };

  /// The answer of [q] for telling sheets apart: the option, null for blank,
  /// -1 for several marks, -2 for unsure.
  static int? _fingerprintChoice(QuestionReading q) => switch (q.status) {
    MarkStatus.marked => q.choice,
    MarkStatus.blank => null,
    MarkStatus.multiple => -1,
    MarkStatus.needsReview => -2,
  };
}

/// Where graded sheet pictures are kept (tests override it).
final submissionImageStoreProvider = Provider<SubmissionImageStore>(
  (ref) => SubmissionImageStore(),
);

/// Saves a read sheet for an exam set (tests override it).
typedef RecordSheet = Future<CaptureOutcome> Function(
  String examSetId,
  ScanSuccess read,
);

/// One recorder for the app, so its 3-second memory spans camera sessions.
final recordSheetProvider = Provider<RecordSheet>((ref) {
  final monotonic = ref.watch(liveScanClockProvider);
  final stopwatch = Stopwatch()..start();
  return SubmissionRecorder(
    examSets: ref.watch(examSetRepositoryProvider),
    variants: ref.watch(variantRepositoryProvider),
    submissions: ref.watch(submissionRepositoryProvider),
    images: ref.watch(submissionImageStoreProvider),
    monotonic: monotonic ?? () => stopwatch.elapsed,
    now: ref.watch(clockProvider),
  ).record;
});
