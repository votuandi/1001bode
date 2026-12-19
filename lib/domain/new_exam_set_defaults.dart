import 'scoring.dart';
import 'variant_plan.dart';

/// The exam paper font size until Cài đặt changes it; one of the sizes the
/// PDF screen offers (`examPaperFontSizes`, US-20).
const defaultExamPaperFontSize = 12.0;

/// "Mặc định cho bộ đề mới" (Cài đặt, US-34): copied into a set when it is
/// created, so changing them later leaves existing sets as they are
/// (US-34-AC2).
class NewExamSetDefaults {
  const NewExamSetDefaults({
    this.maxScore = 10,
    this.rounding = ScoreRounding.quarter,
    this.variantCount = defaultVariantCount,
    this.pdfFontSize = defaultExamPaperFontSize,
  });

  /// "Điểm tối đa".
  final double maxScore;

  /// "Làm tròn điểm".
  final ScoreRounding rounding;

  /// "Số mã đề" first offered by "Trộn đề" (1–[maxVariantCount]).
  final int variantCount;

  /// "Cỡ chữ trên đề", one of `examPaperFontSizes` (11/12/13 pt).
  final double pdfFontSize;

  NewExamSetDefaults copyWith({
    double? maxScore,
    ScoreRounding? rounding,
    int? variantCount,
    double? pdfFontSize,
  }) => NewExamSetDefaults(
    maxScore: maxScore ?? this.maxScore,
    rounding: rounding ?? this.rounding,
    variantCount: variantCount ?? this.variantCount,
    pdfFontSize: pdfFontSize ?? this.pdfFontSize,
  );

  @override
  bool operator ==(Object other) =>
      other is NewExamSetDefaults &&
      other.maxScore == maxScore &&
      other.rounding == rounding &&
      other.variantCount == variantCount &&
      other.pdfFontSize == pdfFontSize;

  @override
  int get hashCode =>
      Object.hash(maxScore, rounding, variantCount, pdfFontSize);

  @override
  String toString() =>
      'NewExamSetDefaults(maxScore: $maxScore, rounding: $rounding, '
      'variantCount: $variantCount, pdfFontSize: $pdfFontSize)';
}
