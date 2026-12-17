/// Whether an exam set may still be edited. Once variants are generated the
/// set is `locked` (see docs/01-ke-hoach-san-pham.md, "Mô hình dữ liệu").
enum ExamSetStatus { draft, locked }

/// A test ("bộ đề"): the shared settings of every variant shuffled from it.
class ExamSet {
  const ExamSet({
    required this.id,
    required this.shortId,
    required this.title,
    this.subject,
    this.grade,
    this.durationMin,
    required this.maxScore,
    required this.roundingStep,
    required this.status,
    required this.createdAt,
  });

  /// UUID.
  final String id;

  /// Six characters, unique; printed in the answer-sheet QR.
  final String shortId;
  final String title;
  final String? subject;
  final int? grade;
  final int? durationMin;
  final double maxScore;
  final double roundingStep;
  final ExamSetStatus status;
  final DateTime createdAt;

  ExamSet copyWith({
    String? title,
    String? subject,
    int? grade,
    int? durationMin,
    double? maxScore,
    double? roundingStep,
    ExamSetStatus? status,
  }) => ExamSet(
    id: id,
    shortId: shortId,
    title: title ?? this.title,
    subject: subject ?? this.subject,
    grade: grade ?? this.grade,
    durationMin: durationMin ?? this.durationMin,
    maxScore: maxScore ?? this.maxScore,
    roundingStep: roundingStep ?? this.roundingStep,
    status: status ?? this.status,
    createdAt: createdAt,
  );
}
