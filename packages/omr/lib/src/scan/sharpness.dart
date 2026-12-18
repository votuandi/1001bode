import 'dart:math' as math;

import 'package:dartcv4/dartcv.dart' as cv;

/// Độ nét: độ lệch chuẩn Laplacian chia độ lệch chuẩn độ sáng. Chia cho độ
/// tương phản để ảnh tối hay nhạt không bị coi là mờ. Vùng phẳng (không có
/// nội dung) không đánh giá được độ nét: trả về vô cực để không bị coi là mờ.
double sharpnessOf(cv.Mat region) {
  final lap = cv.laplacian(region, cv.MatType.CV_64F, ksize: 3);
  try {
    final (_, lapStd) = cv.meanStdDev(lap);
    final (_, std) = cv.meanStdDev(region);
    if (std.val1 < 1) return double.infinity;
    return lapStd.val1 / std.val1;
  } finally {
    lap.dispose();
  }
}

/// [sharpnessOf] của cả ảnh xám [gray], thu nhỏ về cạnh dài [maxSide] trước
/// khi đo để số đo không phụ thuộc độ phân giải.
double imageSharpness(cv.Mat gray, int maxSide) {
  final longSide = math.max(gray.cols, gray.rows);
  final s = maxSide / longSide;
  if (s >= 1) return sharpnessOf(gray);
  final small = cv.resize(gray, (
    (gray.cols * s).round(),
    (gray.rows * s).round(),
  ), interpolation: cv.INTER_AREA);
  try {
    return sharpnessOf(small);
  } finally {
    small.dispose();
  }
}
