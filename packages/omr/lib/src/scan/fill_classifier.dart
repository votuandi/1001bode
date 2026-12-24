/// Phân loại độ tô của ô tròn. Thuần Dart, không phụ thuộc OpenCV.
///
/// Độ tô (fill) của một ô là độ tối trung bình trong vòng tròn co lại, từ 0
/// (giấy trắng) đến 1 (đen kín). Ngưỡng tô tính lại cho từng phiếu bằng Otsu
/// trên phân bố độ tô của mọi ô trên phiếu đó, vì bút chì nhạt và bút bi đậm
/// khác nhau rất nhiều.
library;

import 'dart:math' as math;

/// Tham số của bộ phân loại. Không có tham số nào là ngưỡng tô: ngưỡng tô
/// luôn đến từ Otsu trên phiếu đang chấm.
abstract final class FillTuning {
  /// Số bin của histogram Otsu trên khoảng [0, 1].
  static const int histogramBins = 256;

  /// Khoảng cách tối thiểu giữa trung bình nhóm "tô" và nhóm "trống" để coi
  /// là phiếu có ô được tô. Nhỏ hơn mức này thì Otsu chỉ đang chia nhiễu.
  static const double minClassSeparation = 0.15;

  /// Chỉ dùng khi phiếu không có tương phản (không có nhóm tô): ô tối hơn mức
  /// này không được coi là trống mà ra "cần xem lại". Không bao giờ dùng để
  /// coi một ô là đã tô.
  static const double blankSheetMaxFill = 0.25;

  /// Mức ô trống của phiếu là trung vị fill (đa số ô trên phiếu là trống:
  /// mỗi câu tô tối đa 1/4 ô, mỗi cột chữ số 1/10). Ô tối hơn mức này quá
  /// [blankNoiseSigmas] lần độ lệch chuẩn ước lượng (MAD × 1,4826) và ít nhất
  /// [minMarkDelta] thì không được coi là trống: chưa chắc là tô thì ra "cần
  /// xem lại". Không tham số nào ở đây quyết định một ô là đã tô.
  static const double blankNoiseSigmas = 5;
  static const double minMarkDelta = 0.08;

  /// Cột phần III được coi là trống mà ô tối nhất hơn mọi ô còn lại của cột ít
  /// nhất mức này thì "cần xem lại" ([hasFaintMark]).
  static const double minFaintMarkDelta = 0.04;

  /// Vùng "sát ngưỡng": ô nằm trong khoảng từ giữa (trung bình nhóm trống,
  /// ngưỡng) tới giữa (ngưỡng, trung bình nhóm tô) là không chắc. Tỉ lệ 0,5 là
  /// điểm giữa mỗi bên.
  static const double reviewBandFraction = 0.5;
}

/// Ngưỡng tô của một phiếu.
class FillThreshold {
  const FillThreshold({
    required this.threshold,
    required this.lowMean,
    required this.highMean,
    required this.hasMarks,
    required this.blankLevel,
    required this.blankSpread,
  });

  /// Ngưỡng Otsu; ô có fill ≥ ngưỡng thuộc nhóm tô.
  final double threshold;

  /// Trung bình fill của nhóm dưới ngưỡng.
  final double lowMean;

  /// Trung bình fill của nhóm từ ngưỡng trở lên.
  final double highMean;

  /// `false` khi hai nhóm không tách rõ: phiếu không có ô nào được tô (hoặc
  /// ảnh không đủ tương phản để biết).
  final bool hasMarks;

  /// Mức fill điển hình của ô trống trên phiếu này (trung vị).
  final double blankLevel;

  /// Độ lệch chuẩn ước lượng của fill ô trống (MAD × 1,4826).
  final double blankSpread;

  /// Trên mức này, ô rõ ràng tối hơn ô trống của phiếu.
  double get markEvidenceFrom =>
      blankLevel +
      math.max(
        FillTuning.blankNoiseSigmas * blankSpread,
        FillTuning.minMarkDelta,
      );

  /// Dưới mức này chắc chắn là trống. Không bao giờ cao hơn
  /// [markEvidenceFrom]: vết rõ hơn mức ô trống (nét X mảnh, chì rất nhạt)
  /// không bị coi là trống.
  double get emptyBelow => math.min(
    hasMarks
        ? lowMean + (threshold - lowMean) * FillTuning.reviewBandFraction
        : FillTuning.blankSheetMaxFill,
    markEvidenceFrom,
  );

  /// Từ mức này trở lên chắc chắn là tô. Vô cực khi phiếu không có nhóm tô.
  double get filledFrom => hasMarks
      ? threshold + (highMean - threshold) * FillTuning.reviewBandFraction
      : double.infinity;

  Map<String, Object> toJson() => {
    'threshold': threshold,
    'lowMean': lowMean,
    'highMean': highMean,
    'hasMarks': hasMarks,
    'blankLevel': blankLevel,
    'blankSpread': blankSpread,
  };

  @override
  String toString() =>
      'FillThreshold(t=${threshold.toStringAsFixed(3)}, '
      'low=${lowMean.toStringAsFixed(3)}, high=${highMean.toStringAsFixed(3)}, '
      'hasMarks=$hasMarks)';
}

/// Ngưỡng Otsu trên [fills] (mỗi giá trị trong [0, 1]).
///
/// Ném [ArgumentError] khi [fills] rỗng.
FillThreshold fillThresholdOtsu(List<double> fills) {
  if (fills.isEmpty) {
    throw ArgumentError.value(fills, 'fills', 'cần ít nhất một ô');
  }
  const bins = FillTuning.histogramBins;
  final hist = List<int>.filled(bins, 0);
  final sums = List<double>.filled(bins, 0);
  for (final f in fills) {
    final v = f.clamp(0.0, 1.0);
    final b = (v * (bins - 1)).round();
    hist[b]++;
    sums[b] += v;
  }
  final total = fills.length;
  final totalSum = sums.fold<double>(0, (a, b) => a + b);

  // Otsu: chọn bin tách sao cho phương sai giữa hai nhóm lớn nhất. Nhóm dưới
  // gồm bin 0..k, nhóm trên gồm k+1..bins-1.
  // Mọi k trong khoảng trống giữa hai nhóm cho cùng phương sai; lấy điểm
  // giữa khoảng đó để ngưỡng không dính sát một nhóm.
  var bestK = -1;
  var bestKLast = -1;
  var bestVar = -1.0;
  var w0 = 0;
  var s0 = 0.0;
  for (var k = 0; k < bins - 1; k++) {
    w0 += hist[k];
    s0 += sums[k];
    final w1 = total - w0;
    if (w0 == 0 || w1 == 0) continue;
    final m0 = s0 / w0;
    final m1 = (totalSum - s0) / w1;
    final between = w0 * w1 * (m1 - m0) * (m1 - m0);
    if (between > bestVar * (1 + 1e-9)) {
      bestVar = between;
      bestK = k;
      bestKLast = k;
    } else if (between >= bestVar * (1 - 1e-9)) {
      bestKLast = k;
    }
  }

  final sorted = [for (final f in fills) f.clamp(0.0, 1.0)]..sort();
  final blankLevel = _median(sorted);
  final deviations = [for (final f in sorted) (f - blankLevel).abs()]..sort();
  final blankSpread = _median(deviations) * 1.4826;

  final mean = totalSum / total;
  if (bestK < 0) {
    // Mọi ô cùng một bin.
    return FillThreshold(
      threshold: 1,
      lowMean: mean,
      highMean: mean,
      hasMarks: false,
      blankLevel: blankLevel,
      blankSpread: blankSpread,
    );
  }

  var lowCount = 0;
  var lowSum = 0.0;
  for (var k = 0; k <= bestK; k++) {
    lowCount += hist[k];
    lowSum += sums[k];
  }
  final lowMean = lowSum / lowCount;
  final highMean = (totalSum - lowSum) / (total - lowCount);
  // Ngưỡng ở giữa dải tách tốt nhất.
  final threshold = ((bestK + bestKLast) / 2 + 0.5) / (bins - 1);
  return FillThreshold(
    threshold: threshold,
    lowMean: lowMean,
    highMean: highMean,
    hasMarks: highMean - lowMean >= FillTuning.minClassSeparation,
    blankLevel: blankLevel,
    blankSpread: blankSpread,
  );
}

double _median(List<double> sorted) {
  final n = sorted.length;
  return n.isOdd ? sorted[n ~/ 2] : (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2;
}

enum FillClass { empty, uncertain, filled }

/// Vết tô phải tối hơn giấy quanh nó ít nhất mức này: giữa mức trống và
/// ngưỡng tô của phiếu. Bóng đậm mà bước cân bằng sáng không bù hết làm ô
/// trống tối như bút chì nhạt, vượt cả [FillThreshold.filledFrom] (US-61).
double paperContrast(FillThreshold t) => (t.emptyBelow + t.threshold) / 2;

FillClass classifyFill(double fill, FillThreshold t) {
  if (fill < t.emptyBelow) return FillClass.empty;
  if (fill >= t.filledFrom) return FillClass.filled;
  return FillClass.uncertain;
}

/// Trạng thái đọc của một nhóm ô (một câu, hoặc một cột chữ số).
enum MarkStatus {
  /// Đúng một ô tô rõ, các ô khác trống rõ.
  marked,

  /// Không ô nào tô.
  blank,

  /// Từ hai ô tô rõ trở lên.
  multiple,

  /// Có ô nằm sát ngưỡng: không chọn hộ, giáo viên xem lại.
  needsReview,
}

class MarkGroupReading {
  const MarkGroupReading(this.status, [this.index]);

  final MarkStatus status;

  /// Chỉ số ô được tô khi [status] là [MarkStatus.marked].
  final int? index;
}

/// Có đúng một ô của cột nổi hẳn lên so với các ô khác, dù chưa đủ tối để
/// không còn là trống: có thể là vết tô rất nhạt.
///
/// So với ô tối thứ nhì của chính cột nên bóng và giấy ngả màu, vốn làm tối
/// nhiều ô cùng lúc, không bị nhầm. Chỉ dùng cho cột có nhiều ô không in chữ
/// bên trong (phần III), nơi ô trống gần như giống hệt nhau.
bool hasFaintMark(List<double> fills, FillThreshold t) {
  if (fills.length < 3) return false;
  final sorted = [...fills]..sort();
  final delta = sorted[sorted.length - 1] - sorted[sorted.length - 2];
  return delta >=
      math.max(
        FillTuning.minFaintMarkDelta,
        FillTuning.blankNoiseSigmas * t.blankSpread,
      );
}

/// Đọc một nhóm ô loại trừ nhau.
MarkGroupReading readMarkGroup(List<double> fills, FillThreshold t) {
  final classes = [for (final f in fills) classifyFill(f, t)];
  final filled = [
    for (final (i, c) in classes.indexed)
      if (c == FillClass.filled) i,
  ];
  if (filled.length >= 2) return const MarkGroupReading(MarkStatus.multiple);
  if (classes.contains(FillClass.uncertain)) {
    return const MarkGroupReading(MarkStatus.needsReview);
  }
  if (filled.isEmpty) return const MarkGroupReading(MarkStatus.blank);
  return MarkGroupReading(MarkStatus.marked, filled.single);
}

enum DigitFieldStatus {
  /// Đọc đủ chữ số.
  complete,

  /// Không cột nào tô.
  empty,

  /// Thiếu chữ số, cột tô nhiều hoặc có ô sát ngưỡng.
  needsReview,
}

class DigitFieldReading {
  const DigitFieldReading({
    required this.status,
    required this.value,
    required this.columns,
  });

  final DigitFieldStatus status;

  /// Chuỗi chữ số khi [status] là [DigitFieldStatus.complete].
  final String? value;

  /// Kết quả từng cột, chỉ số ô là chữ số.
  final List<MarkGroupReading> columns;

  Map<String, Object?> toJson() => {
    'status': status.name,
    'value': value,
    'columns': [
      for (final c in columns) {'status': c.status.name, 'digit': c.index},
    ],
  };
}

/// Đọc lưới chữ số; [columns] là fill của từng cột theo chữ số 0–9.
///
/// Với [allowTrailingBlank], các cột trống ở cuối được bỏ qua (mã đề 1–3 chữ
/// số); cột trống nằm giữa hai cột đã tô luôn là "cần xem lại".
DigitFieldReading readDigitField(
  List<List<double>> columns,
  FillThreshold t, {
  bool allowTrailingBlank = false,
}) {
  final readings = [for (final c in columns) readMarkGroup(c, t)];
  if (readings.every((r) => r.status == MarkStatus.blank)) {
    return DigitFieldReading(
      status: DigitFieldStatus.empty,
      value: null,
      columns: readings,
    );
  }
  var used = readings;
  if (allowTrailingBlank) {
    var end = readings.length;
    while (end > 0 && readings[end - 1].status == MarkStatus.blank) {
      end--;
    }
    used = readings.sublist(0, end);
  }
  if (used.any((r) => r.status != MarkStatus.marked)) {
    return DigitFieldReading(
      status: DigitFieldStatus.needsReview,
      value: null,
      columns: readings,
    );
  }
  return DigitFieldReading(
    status: DigitFieldStatus.complete,
    value: used.map((r) => r.index!).join(),
    columns: readings,
  );
}
