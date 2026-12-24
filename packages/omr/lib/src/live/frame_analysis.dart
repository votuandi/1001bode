import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dartcv4/dartcv.dart' as cv;

import '../aruco_detector.dart';
import '../scan/sharpness.dart';
import '../sheet_layout/sheet_layout.dart';

/// Tham số xem trước camera (US-23). Không chứa toạ độ phiếu: góc nào ứng
/// với marker nào lấy từ [SheetLayout]. Các ngưỡng đo trên ảnh tổng hợp;
/// hiệu chỉnh lại trên máy thật.
abstract final class LiveScanTuning {
  /// Khoảng tối thiểu giữa hai khung gửi đi phân tích: tối đa 8 khung/giây
  /// (story: 5–10 lần/giây). Khung đến khi isolate còn bận bị bỏ.
  static const Duration minFrameInterval = Duration(milliseconds: 125);

  /// Cạnh dài tối đa của khung khi tìm marker; khung lớn hơn được thu nhỏ.
  static const int analysisMaxSide = 1280;

  /// Cạnh dài của ảnh dùng đo độ nét.
  static const int sharpnessMaxSide = 640;

  /// Độ sáng trung bình (0–255) dưới mức này là quá tối.
  static const double minMeanLuma = 55;

  /// Độ nét dưới mức này là mờ (cùng thang đo với
  /// `ScanTuning.minImageSharpness` của bộ chấm).
  static const double minSharpness = 0.4;

  /// Tứ giác nối tâm 4 marker phủ ít hơn tỉ lệ này của khung: phiếu quá xa.
  static const double minSheetAreaFraction = 0.3;

  /// Tâm marker dịch nhanh hơn mức này (tính theo cạnh dài của khung mỗi
  /// giây) là máy đang rung.
  static const double maxMarkerSpeed = 0.08;

  /// Giữ yên đủ lâu thì tự chụp.
  static const Duration steadyBeforeCapture = Duration(milliseconds: 500);
}

/// Một khung xám (kênh Y) của camera. [rowStride] ≥ [width] khi mỗi hàng có
/// byte đệm.
class LumaFrame {
  const LumaFrame({
    required this.bytes,
    required this.width,
    required this.height,
    int? rowStride,
  }) : rowStride = rowStride ?? width;

  final Uint8List bytes;
  final int width;
  final int height;
  final int rowStride;
}

/// Một marker góc thấy trong khung: tâm và cạnh, tính theo tỉ lệ cạnh dài
/// của khung (0–1) để không phụ thuộc độ phân giải.
class LiveMarker {
  const LiveMarker({required this.x, required this.y, required this.side});

  final double x;
  final double y;
  final double side;
}

/// Kết quả phân tích nhanh một khung xem trước.
class FrameAnalysis {
  const FrameAnalysis({
    required this.markers,
    required this.meanLuma,
    required this.sharpness,
    required this.aspect,
    required this.elapsedMs,
  });

  /// Marker góc của phiếu thấy trong khung, theo góc của [SheetLayout].
  final Map<MarkerCorner, LiveMarker> markers;

  /// Độ sáng trung bình cả khung, 0–255.
  final double meanLuma;

  /// Độ nét cả khung (xem `sharpnessOf`).
  final double sharpness;

  /// Cạnh ngắn chia cạnh dài của khung.
  final double aspect;

  final int elapsedMs;

  /// Diện tích tứ giác nối tâm 4 marker chia diện tích khung; 0 khi chưa đủ.
  double get sheetAreaFraction {
    const order = [
      MarkerCorner.topLeft,
      MarkerCorner.topRight,
      MarkerCorner.bottomRight,
      MarkerCorner.bottomLeft,
    ];
    if (!order.every(markers.containsKey)) return 0;
    var twice = 0.0;
    for (var i = 0; i < 4; i++) {
      final a = markers[order[i]]!;
      final b = markers[order[(i + 1) % 4]]!;
      twice += a.x * b.y - b.x * a.y;
    }
    // Toạ độ tính theo cạnh dài nên khung có diện tích bằng [aspect].
    return twice.abs() / 2 / aspect;
  }
}

/// Tìm marker góc, đo độ sáng và độ nét của một khung xem trước. Hàm đồng
/// bộ dùng OpenCV: gọi trong isolate nền. Lỗi OpenCV được ném ra (`CvException`)
/// để nơi gọi bỏ khung đó, không đoán trạng thái từ một khung lỗi.
FrameAnalysis analyzeLumaFrame(LumaFrame frame) {
  final stopwatch = Stopwatch()..start();
  final w = frame.width;
  final h = frame.height;
  if (w <= 0 || h <= 0 || frame.rowStride < w) {
    throw ArgumentError('invalid frame ${w}x$h stride ${frame.rowStride}');
  }
  if (frame.bytes.length < frame.rowStride * (h - 1) + w) {
    throw ArgumentError('frame bytes too short');
  }
  final Uint8List packed;
  if (frame.rowStride == w) {
    packed = Uint8List.sublistView(frame.bytes, 0, w * h);
  } else {
    packed = Uint8List(w * h);
    for (var y = 0; y < h; y++) {
      packed.setRange(y * w, (y + 1) * w, frame.bytes, y * frame.rowStride);
    }
  }
  final owned = <cv.Mat>[];
  try {
    final full = cv.Mat.fromList(h, w, cv.MatType.CV_8UC1, packed);
    owned.add(full);
    final longSide = math.max(w, h);
    var gray = full;
    if (longSide > LiveScanTuning.analysisMaxSide) {
      final s = LiveScanTuning.analysisMaxSide / longSide;
      gray = cv.resize(full, (
        (w * s).round(),
        (h * s).round(),
      ), interpolation: cv.INTER_AREA);
      owned.add(gray);
    }
    final mean = cv.mean(gray).val1;
    final sharp = imageSharpness(gray, LiveScanTuning.sharpnessMaxSide);
    final grayLong = math.max(gray.cols, gray.rows).toDouble();

    // Mỗi loại phiếu một nhóm: góc của hai loại không bao giờ ghép thành một
    // phiếu.
    final sheets = [
      for (final layout in fullLayouts)
        (
          {for (final m in layout.markers) m.id: m.corner},
          <MarkerCorner, (double, LiveMarker)>{},
        ),
    ];
    List<DetectedMarker> detected;
    try {
      detected = detectArucoMarkersInMat(gray);
    } on ArucoDetectionException {
      detected = const [];
    }
    for (final m in detected) {
      final sheet = sheets.where((s) => s.$1.containsKey(m.id)).firstOrNull;
      if (sheet == null || m.corners.length != 4) continue;
      final corner = sheet.$1[m.id]!;
      final best = sheet.$2;
      var perimeter = 0.0;
      var cx = 0.0;
      var cy = 0.0;
      for (var k = 0; k < 4; k++) {
        final a = m.corners[k];
        final b = m.corners[(k + 1) % 4];
        perimeter += math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));
        cx += a.x / 4;
        cy += a.y / 4;
      }
      final prev = best[corner];
      if (prev != null && prev.$1 >= perimeter) continue;
      best[corner] = (
        perimeter,
        LiveMarker(
          x: cx / grayLong,
          y: cy / grayLong,
          side: perimeter / 4 / grayLong,
        ),
      );
    }
    // Phiếu thấy nhiều góc nhất; bằng nhau thì phiếu có marker lớn hơn.
    double size(Map<MarkerCorner, (double, LiveMarker)> best) =>
        best.values.fold(0, (sum, m) => sum + m.$1);
    final best = sheets.map((s) => s.$2).reduce((a, b) {
      if (a.length != b.length) return a.length > b.length ? a : b;
      return size(b) > size(a) ? b : a;
    });
    return FrameAnalysis(
      markers: {for (final e in best.entries) e.key: e.value.$2},
      meanLuma: mean,
      sharpness: sharp,
      aspect: math.min(w, h) / longSide,
      elapsedMs: stopwatch.elapsedMilliseconds,
    );
  } finally {
    for (final m in owned) {
      m.dispose();
    }
  }
}
