/// How a submission's result was reached.
enum SubmissionStatus { auto, needsReview, edited }

/// One graded answer sheet.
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
  });

  final String id;
  final String variantId;
  final String? studentCode;

  /// Per question, the fill darkness (0–1) of each bubble, kept for review.
  final List<List<double>> rawMarks;
  final double? score;
  final int? correctCount;
  final SubmissionStatus status;
  final String? imagePath;
  final DateTime scannedAt;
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
  });

  final String variantId;
  final String? studentCode;
  final List<List<double>> rawMarks;
  final double? score;
  final int? correctCount;
  final SubmissionStatus status;
  final String? imagePath;
  final DateTime scannedAt;
}
