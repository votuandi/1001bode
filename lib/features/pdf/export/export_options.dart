import '../../../core/pdf/exam_package_pdf.dart';

/// Most copies of each variant in one combined file.
const exportMaxCopies = 200;

/// What the teacher picked in the S12 sheet (US-21).
class ExportOptions {
  const ExportOptions({
    required this.codes,
    this.kind = ExamPackageKind.combined,
    this.copies = 1,
    this.interleave = true,
    this.includeAnswerKey = true,
  });

  /// Variants to export, ascending.
  final List<int> codes;
  final ExamPackageKind kind;
  bool get withPaper =>
      kind == ExamPackageKind.combined || kind == ExamPackageKind.perVariant;

  /// Copies of each variant; or total sheets for a shared batch.
  final int copies;

  /// 101, 102, 103, 101… in a combined file.
  final bool interleave;
  final bool includeAnswerKey;
}
