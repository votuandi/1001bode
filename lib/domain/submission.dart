import 'grading.dart';

/// How a submission's result was reached.
enum SubmissionStatus { auto, needsReview, edited }

/// One graded answer sheet.
///
/// The reader's result ([rawMarks], [machineAnswers], [machineStudentCode],
/// [machineStatus]) is written once when the sheet is graded and never
/// changed. Fixes by hand go to [manualAnswers] and [studentCode], so
/// "Khôi phục kết quả máy" can always go back (US-27-AC1).
class Submission {
  const Submission({
    required this.id,
    required this.variantId,
    this.studentCode,
    required this.rawMarks,
    this.score,
    this.correctCount,
    required this.status,
    this.imagePath,
    required this.scannedAt,
    this.machineAnswers,
    this.machineStudentCode,
    this.machineStatus,
    this.manualAnswers,
  });

  final String id;
  final String variantId;

  /// Student number in use: the one read, or the one typed in review.
  final String? studentCode;

  /// Per question, the fill darkness (0–1) of each bubble, kept for review.
  final List<List<double>> rawMarks;
  final double? score;
  final int? correctCount;
  final SubmissionStatus status;
  final String? imagePath;
  final DateTime scannedAt;

  /// What the reader saw per question, in printed order. Null only for
  /// sheets whose database could not rebuild it.
  final List<SheetAnswer>? machineAnswers;

  /// Student number as read; null when it could not be read.
  final String? machineStudentCode;

  /// Status as graded (auto or needsReview).
  final SubmissionStatus? machineStatus;

  /// The teacher's answers per question; null when none was changed.
  final List<SheetAnswer>? manualAnswers;

  /// Answers the score is based on.
  List<SheetAnswer> get answers => manualAnswers ?? machineAnswers ?? const [];
}

/// Input for a new submission.
class SubmissionDraft {
  const SubmissionDraft({
    required this.variantId,
    this.studentCode,
    required this.rawMarks,
    this.score,
    this.correctCount,
    required this.status,
    this.imagePath,
    required this.scannedAt,
    this.machineAnswers,
  });

  final String variantId;
  final String? studentCode;
  final List<List<double>> rawMarks;
  final double? score;
  final int? correctCount;
  final SubmissionStatus status;
  final String? imagePath;
  final DateTime scannedAt;

  /// What the reader saw per question; stored with the student code and
  /// status as the machine result.
  final List<SheetAnswer>? machineAnswers;
}
