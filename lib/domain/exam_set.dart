import 'new_exam_set_defaults.dart';
import 'question.dart';
import 'variant_plan.dart';

/// Whether an exam set may still be edited. Once variants are generated the
/// set is `locked` (see docs/01-ke-hoach-san-pham.md, "Mô hình dữ liệu").
enum ExamSetStatus { draft, locked }

/// The structure of an exam set, chosen when it is made.
enum ExamSetKind {
  /// "4 đáp án": every question has answers A–D.
  mcq4,

  /// "3 phần": Phần I four answers, II true/false, III short answers. A
  /// question belongs to the part of its type.
  threeParts,
}

/// Points of one question in each part of a "3 phần" set; for Phần II, of a
/// question with all four statements right.
class PartPoints {
  const PartPoints({
    required this.part1,
    required this.part2,
    required this.part3,
  });

  final double part1;
  final double part2;
  final double part3;

  bool get isValid => [part1, part2, part3].every((p) => p.isFinite && p >= 0);

  @override
  bool operator ==(Object other) =>
      other is PartPoints &&
      other.part1 == part1 &&
      other.part2 == part2 &&
      other.part3 == part3;

  @override
  int get hashCode => Object.hash(part1, part2, part3);

  @override
  String toString() => 'PartPoints($part1, $part2, $part3)';
}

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
    this.questionCount,
    required this.updatedAt,
    this.examPeriod,
    this.publishedAt,
    this.isSample = false,
    this.variantCount,
    this.pdfFontSize,
    this.kind = ExamSetKind.mcq4,
    this.partPoints,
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

  /// Planned number of questions ("Số câu"); null until the form sets it.
  final int? questionCount;

  /// Last change to the set or to one of its questions.
  final DateTime updatedAt;

  /// "Kỳ kiểm tra" printed in the header (US-19); null when not set.
  final String? examPeriod;

  /// First export of the variants as PDF (US-21-AC4); null while nothing
  /// was handed out. "Trộn lại toàn bộ" warns harder once it is set.
  final DateTime? publishedAt;

  bool get published => publishedAt != null;

  /// "Bộ đề mẫu" made by onboarding (US-33): labelled "Mẫu", deleted like
  /// any set, not counted in the free-tier limit (US-43).
  final bool isSample;

  /// "Số mã đề" from the defaults in Cài đặt when the set was made (US-34);
  /// null for sets made before.
  final int? variantCount;

  /// Exam paper font size from the defaults in Cài đặt when the set was made
  /// (US-34); null for sets made before.
  final double? pdfFontSize;

  final ExamSetKind kind;

  /// Whether questions of [type] can be in this set: a "4 đáp án" set takes
  /// four-answer questions only (US-56-AC2).
  bool accepts(QuestionType type) =>
      kind == ExamSetKind.threeParts || type == QuestionType.mcq4;

  /// Set for a [ExamSetKind.threeParts] set only.
  final PartPoints? partPoints;

  /// How many variants "Trộn đề" offers first.
  int get firstVariantCount => variantCount ?? defaultVariantCount;

  /// Font size the exam paper is printed at unless the PDF screen picks
  /// another.
  double get paperFontSize => pdfFontSize ?? defaultExamPaperFontSize;

  ExamSet copyWith({
    String? title,
    String? subject,
    int? grade,
    int? durationMin,
    double? maxScore,
    double? roundingStep,
    ExamSetStatus? status,
    int? questionCount,
    String? examPeriod,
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
    questionCount: questionCount ?? this.questionCount,
    updatedAt: updatedAt,
    examPeriod: examPeriod ?? this.examPeriod,
    publishedAt: publishedAt,
    isSample: isSample,
    variantCount: variantCount,
    pdfFontSize: pdfFontSize,
    kind: kind,
    partPoints: partPoints,
  );
}

/// One row of the exam-set list (S02): the set and what the card shows.
class ExamSetSummary {
  const ExamSetSummary({
    required this.examSet,
    required this.questionTotal,
    required this.variantTotal,
    required this.submissionTotal,
    this.tagIds = const {},
    this.classIds = const {},
  });

  final ExamSet examSet;

  /// Questions written so far.
  final int questionTotal;

  /// Stored variants ("mã đề"); more than zero once shuffled.
  final int variantTotal;

  /// Graded answer sheets over all variants.
  final int submissionTotal;
  final Set<String> tagIds;
  final Set<String> classIds;
}
