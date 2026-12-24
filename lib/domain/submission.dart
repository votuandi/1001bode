import 'grading.dart';

/// How a submission's result was reached.
enum SubmissionStatus { auto, needsReview, edited }

/// Fill darkness (0–1) of the bubbles of Phần II and III of a "3 phần" sheet.
class SheetPartMarks {
  const SheetPartMarks({required this.trueFalse, required this.shortAnswer});

  /// Per printed question, per printed statement: the Đúng and Sai bubbles.
  final List<List<List<double>>> trueFalse;

  /// Per printed question, per column: the bubbles from top to bottom.
  final List<List<List<double>>> shortAnswer;
}

/// What was read, or set by the teacher, in Phần II and III of a sheet.
class SheetPartAnswers {
  const SheetPartAnswers({required this.trueFalse, required this.shortAnswer});

  /// Per printed question, per printed statement; [SheetAnswer.choice] is 0
  /// for Đúng and 1 for Sai.
  final List<List<SheetAnswer>> trueFalse;

  /// Per printed question, per column from the left; [SheetAnswer.choice] is
  /// an index into `shortAnswerSymbols`.
  final List<List<SheetAnswer>> shortAnswer;
}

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
    this.partMarks,
    this.machinePartAnswers,
    this.manualPartAnswers,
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

  /// Phần II and III of a "3 phần" sheet, null on other sheets: the marks,
  /// what the reader saw, and the teacher's answers (null when none was
  /// changed). [rawMarks] and the answers above are then Phần I.
  final SheetPartMarks? partMarks;
  final SheetPartAnswers? machinePartAnswers;
  final SheetPartAnswers? manualPartAnswers;

  /// Answers the score is based on.
  List<SheetAnswer> get answers => manualAnswers ?? machineAnswers ?? const [];

  /// Phần II and III answers the score is based on; null on other sheets.
  SheetPartAnswers? get partAnswers => manualPartAnswers ?? machinePartAnswers;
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
    this.partMarks,
    this.machinePartAnswers,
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

  /// Phần II and III of a "3 phần" sheet.
  final SheetPartMarks? partMarks;
  final SheetPartAnswers? machinePartAnswers;
}
