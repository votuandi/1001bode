// Ảnh phiếu tổng hợp cho unit test và bộ sinh ca test của bộ chấm (US-31).
// Chỉ dùng để kiểm luồng xử lý trên máy dev và CI; không bao giờ dùng để
// tuyên bố đạt Gate 1 hay Gate 2.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:qr/qr.dart';

import '../aruco_marker_bits.dart';
import '../sheet_layout/sheet_layout.dart';

/// Vết tô trên phiếu.
class SheetMarks {
  const SheetMarks({
    this.answers = const {},
    this.extraMarks = const {},
    this.studentId,
    this.variantGrid,
    this.gray = 35,
    this.faint = const {},
    this.faintGray = 175,
    this.named = const {},
    this.radiusFraction = 0.92,
  });

  /// Câu → lựa chọn tô (0 = A … 3 = D).
  final Map<int, int> answers;

  /// Câu → các lựa chọn tô thêm (tô nhiều).
  final Map<int, List<int>> extraMarks;

  /// Chuỗi chữ số tô vào lưới SBD.
  final String? studentId;

  /// Chuỗi chữ số tô vào lưới mã đề.
  final String? variantGrid;

  /// Mức xám của vết tô (0 đen, 255 trắng): bút bi ~35, bút chì ~120.
  final int gray;

  /// Câu → lựa chọn tô mờ (tẩy chưa sạch) với mức xám [faintGray].
  final Map<int, int> faint;
  final int faintGray;

  /// Tên ô ([Bubble.name]) → mức xám: vết tô ở phần II và III.
  final Map<String, int> named;

  /// Bán kính vết tô theo bán kính ô; trên 1 là tô tràn ra ngoài viền.
  final double radiusFraction;
}

/// Vẽ phiếu phẳng từ [layout] ở [ppm] px/mm, ảnh xám.
cv.Mat renderSheet({
  required SheetLayout layout,
  required String? qrText,
  SheetMarks marks = const SheetMarks(),
  double ppm = 8,
  List<int>? markerIds,
}) {
  final w = (layout.pageWidth * ppm).round();
  final h = (layout.pageHeight * ppm).round();
  final page = cv.Mat.fromScalar(h, w, cv.MatType.CV_8UC1, cv.Scalar.all(255));
  int px(double mm) => (mm * ppm).round();
  void fillRect(double l, double t, double r, double b, int gray) {
    cv.rectangle(
      page,
      cv.Rect(px(l), px(t), px(r) - px(l), px(b) - px(t)),
      cv.Scalar.all(gray.toDouble()),
      thickness: -1,
    );
  }

  // Marker ArUco.
  for (final (i, spec) in layout.markers.indexed) {
    final id = markerIds?[i] ?? spec.id;
    final cells = ArucoDict4x4.cells(id);
    final cell = spec.rect.width / ArucoDict4x4.gridSize;
    for (var r = 0; r < ArucoDict4x4.gridSize; r++) {
      for (var c = 0; c < ArucoDict4x4.gridSize; c++) {
        if (!cells[r][c]) continue;
        final l = spec.rect.left + c * cell;
        final t = spec.rect.top + r * cell;
        fillRect(l, t, l + cell, t + cell, 0);
      }
    }
  }

  // QR.
  if (qrText != null) {
    final qr = QrImage(
      QrCode.fromData(data: qrText, errorCorrectLevel: QrErrorCorrectLevel.M),
    );
    final m = layout.qr.width / qr.moduleCount;
    for (var r = 0; r < qr.moduleCount; r++) {
      for (var c = 0; c < qr.moduleCount; c++) {
        if (!qr.isDark(r, c)) continue;
        final l = layout.qr.left + c * m;
        final t = layout.qr.top + r * m;
        fillRect(l, t, l + m, t + m, 0);
      }
    }
  }

  // Ô tròn: viền mảnh, chữ xám nhạt bên trong.
  final stroke = math.max(1, (0.2 * ppm).round());
  for (final b in layout.allBubbles) {
    final center = cv.Point(px(b.center.x), px(b.center.y));
    cv.circle(
      page,
      center,
      px(b.radius),
      cv.Scalar.all(60),
      thickness: stroke,
      lineType: cv.LINE_AA,
    );
    final label = switch (b) {
      AnswerBubble(:final choiceLetter) => choiceLetter,
      DigitBubble(:final digit) => '$digit',
      // Phiếu in không có chữ trong ô phần II và III.
      TrueFalseBubble() || ShortAnswerBubble() => '',
    };
    final scale = b.radius * ppm / 22;
    cv.putText(
      page,
      label,
      cv.Point(
        px(b.center.x - b.radius * 0.35),
        px(b.center.y + b.radius * 0.4),
      ),
      cv.FONT_HERSHEY_SIMPLEX,
      scale,
      cv.Scalar.all(170),
      thickness: math.max(1, (scale * 1.5).round()),
      lineType: cv.LINE_AA,
    );
    center.dispose();
  }

  void mark(Bubble b, int gray) {
    final center = cv.Point(px(b.center.x), px(b.center.y));
    cv.circle(
      page,
      center,
      px(b.radius * marks.radiusFraction),
      cv.Scalar.all(gray.toDouble()),
      thickness: -1,
      lineType: cv.LINE_AA,
    );
    center.dispose();
  }

  for (final MapEntry(key: q, value: choice) in marks.answers.entries) {
    mark(layout.bubblesForQuestion(q)[choice], marks.gray);
  }
  for (final MapEntry(key: q, value: choices) in marks.extraMarks.entries) {
    for (final c in choices) {
      mark(layout.bubblesForQuestion(q)[c], marks.gray);
    }
  }
  for (final MapEntry(key: q, value: choice) in marks.faint.entries) {
    mark(layout.bubblesForQuestion(q)[choice], marks.faintGray);
  }
  if (marks.named.isNotEmpty) {
    final byName = {for (final b in layout.allBubbles) b.name: b};
    for (final MapEntry(key: name, value: gray) in marks.named.entries) {
      mark(byName[name]!, gray);
    }
  }
  void markDigits(DigitGrid grid, String? digits) {
    if (digits == null) return;
    for (var c = 0; c < digits.length; c++) {
      final d = int.parse(digits[c]);
      mark(
        grid.bubbles.firstWhere((b) => b.column == c && b.digit == d),
        marks.gray,
      );
    }
  }

  markDigits(layout.studentIdGrid, marks.studentId);
  markDigits(layout.variantCodeGrid, marks.variantGrid);
  return page;
}

/// Giả lập chụp ảnh [page]: phiếu nghiêng [tiltDeg] quanh trục ngang (phối
/// cảnh), xoay [rotationDeg] trong mặt phẳng ảnh, nằm trên nền bàn, ánh sáng
/// lệch một phía, nhiễu cảm biến, mờ tuỳ chọn; trả về JPEG.
Uint8List photograph(
  cv.Mat page, {
  double rotationDeg = 0,
  double tiltDeg = 0,
  double yawDeg = 0,
  int width = 1500,
  int height = 2000,
  double fillFraction = 0.85,
  double lightFalloff = 0.3,
  double noiseSigma = 4,
  double blurSigma = 0,
  int background = 90,
  int jpegQuality = 92,
  String ext = '.jpg',
  int? seed,
  Shadow? shadow,
}) {
  final pw = page.cols.toDouble();
  final ph = page.rows.toDouble();
  final tilt = tiltDeg * math.pi / 180;
  final yaw = yawDeg * math.pi / 180;
  final rot = rotationDeg * math.pi / 180;
  // Toạ độ 3D các góc phiếu, tâm phiếu ở gốc; xoay quanh trục x (nghiêng)
  // và trục y; chiếu với tiêu cự bằng 1,2 lần cạnh dài.
  final focal = 1.2 * math.max(pw, ph);
  final corners = [(0.0, 0.0), (pw, 0.0), (pw, ph), (0.0, ph)];
  final projected = <(double, double)>[];
  for (final (x0, y0) in corners) {
    final x = x0 - pw / 2;
    final y = y0 - ph / 2;
    // Nghiêng quanh trục x.
    var yy = y * math.cos(tilt);
    var z = y * math.sin(tilt);
    // Quay quanh trục y.
    final xx = x * math.cos(yaw) + z * math.sin(yaw);
    z = -x * math.sin(yaw) + z * math.cos(yaw);
    final d = focal + z;
    final u = xx * focal / d;
    yy = yy * focal / d;
    // Xoay trong mặt phẳng ảnh.
    projected.add((
      u * math.cos(rot) - yy * math.sin(rot),
      u * math.sin(rot) + yy * math.cos(rot),
    ));
  }
  final xs = projected.map((p) => p.$1);
  final ys = projected.map((p) => p.$2);
  final spanX = xs.reduce(math.max) - xs.reduce(math.min);
  final spanY = ys.reduce(math.max) - ys.reduce(math.min);
  final s = fillFraction * math.min(width / spanX, height / spanY);
  final cx = (xs.reduce(math.max) + xs.reduce(math.min)) / 2;
  final cy = (ys.reduce(math.max) + ys.reduce(math.min)) / 2;
  final dstPts = [
    for (final (x, y) in projected)
      cv.Point2f(width / 2 + (x - cx) * s, height / 2 + (y - cy) * s),
  ];
  final srcPts = [for (final (x, y) in corners) cv.Point2f(x, y)];
  final srcVec = cv.VecPoint2f.fromList(srcPts);
  final dstVec = cv.VecPoint2f.fromList(dstPts);
  final m = cv.getPerspectiveTransform2f(srcVec, dstVec);
  final photo = cv.warpPerspective(page, m, (
    width,
    height,
  ), borderValue: cv.Scalar.all(background.toDouble()));

  // Ánh sáng giảm dần từ góc trên trái tới góc dưới phải, nhiễu Gauss.
  final f = photo.convertTo(cv.MatType.CV_32FC1);
  final grad = cv.Mat.fromList(2, 2, cv.MatType.CV_32FC1, [
    1.0,
    1.0 - lightFalloff / 2,
    1.0 - lightFalloff / 2,
    1.0 - lightFalloff,
  ]);
  final gradFull = cv.resize(grad, (width, height));
  final lit = cv.multiply(f, gradFull);
  if (shadow != null) _castShadow(lit, shadow);
  final noise = cv.Mat.zeros(height, width, cv.MatType.CV_32FC1);
  if (seed == null) {
    cv.randn(noise, cv.Scalar.all(0), cv.Scalar.all(noiseSigma));
  } else {
    // RNG riêng có seed: cùng seed cho cùng ảnh trên mọi máy.
    final rng = cv.Rng.fromSeed(seed);
    // distType 1 = cv::RNG::NORMAL (dartcv4 không có hằng số).
    rng.fill(noise, 1, 0, noiseSigma, inplace: true);
    rng.dispose();
  }
  final noisy = cv.add(lit, noise);
  var out = noisy.convertTo(cv.MatType.CV_8UC1);
  if (blurSigma > 0) {
    final blurred = cv.gaussianBlur(out, (0, 0), blurSigma);
    out.dispose();
    out = blurred;
  }
  final params = cv.VecI32.fromList([cv.IMWRITE_JPEG_QUALITY, jpegQuality]);
  final (ok, bytes) = ext == '.jpg'
      ? cv.imencode(ext, out, params: params)
      : cv.imencode(ext, out);
  for (final mat in [m, photo, f, grad, gradFull, lit, noise, noisy, out]) {
    mat.dispose();
  }
  params.dispose();
  srcVec.dispose();
  dstVec.dispose();
  if (!ok) throw StateError('encode failed');
  return bytes;
}

/// Bóng đổ lên ảnh chụp (bóng tay, bóng điện thoại): nửa mặt phẳng phía sau
/// đường thẳng qua [anchor] (toạ độ ảnh 0..1) với pháp tuyến góc [angleDeg],
/// tối đi còn `1 - strength`, mép mềm rộng [softness] (tỉ lệ cạnh ngắn).
class Shadow {
  const Shadow({
    required this.anchor,
    required this.angleDeg,
    this.strength = 0.35,
    this.softness = 0.04,
  });

  final (double, double) anchor;
  final double angleDeg;
  final double strength;
  final double softness;
}

void _castShadow(cv.Mat lit, Shadow shadow) {
  final w = lit.cols;
  final h = lit.rows;
  // Mặt nạ nhỏ rồi phóng to: rẻ và mép tự mềm.
  const sw = 64;
  final sh = math.max(2, (sw * h / w).round());
  final a = shadow.angleDeg * math.pi / 180;
  final nx = math.cos(a);
  final ny = math.sin(a);
  final soft = math.max(1e-3, shadow.softness);
  final values = <double>[];
  for (var r = 0; r < sh; r++) {
    for (var c = 0; c < sw; c++) {
      final x = (c + 0.5) / sw - shadow.anchor.$1;
      final y = ((r + 0.5) / sh - shadow.anchor.$2) * h / w;
      final d = x * nx + y * ny;
      final t = (d / soft).clamp(-1.0, 1.0) * 0.5 + 0.5;
      values.add(1 - shadow.strength * t);
    }
  }
  final small = cv.Mat.fromList(sh, sw, cv.MatType.CV_32FC1, values);
  final mask = cv.resize(small, (w, h));
  final out = cv.multiply(lit, mask);
  out.copyTo(lit);
  for (final m in [small, mask, out]) {
    m.dispose();
  }
}

/// Che một vùng mm của phiếu bằng màu [gray] (giả lập ngón tay che marker).
void coverRect(cv.Mat page, MmRect rect, {double ppm = 8, int gray = 255}) {
  cv.rectangle(
    page,
    cv.Rect(
      (rect.left * ppm).round(),
      (rect.top * ppm).round(),
      (rect.width * ppm).round(),
      (rect.height * ppm).round(),
    ),
    cv.Scalar.all(gray.toDouble()),
    thickness: -1,
  );
}

/// Giả lập in "Vừa trang" (US-22): co [page] theo [scaleX], [scaleY] (ví dụ
/// 0,95 là co 5%) rồi đặt giữa một tờ cùng khổ, phần còn lại trắng.
cv.Mat shrinkOnPage(cv.Mat page, {double scaleX = 0.95, double? scaleY}) {
  final sy = scaleY ?? scaleX;
  final w = page.cols;
  final h = page.rows;
  final m = cv.Mat.fromList(2, 3, cv.MatType.CV_64FC1, [
    scaleX,
    0.0,
    w * (1 - scaleX) / 2,
    0.0,
    sy,
    h * (1 - sy) / 2,
  ]);
  final out = cv.warpAffine(
    page,
    m,
    (w, h),
    flags: cv.INTER_AREA,
    borderValue: cv.Scalar.all(255),
  );
  m.dispose();
  return out;
}

/// Giả lập một lần photocopy (US-22): máy photo phóng to/thu nhỏ lệch
/// [scale], đặt giấy lệch [rotationDeg] và [shiftMm], làm mờ, tăng tương phản
/// (nét mảnh xám nhạt bị bạc), nền giấy xám, hạt mực rải rác. Trả về ảnh
/// mới cùng khổ; [page] giữ nguyên.
cv.Mat photocopy(
  cv.Mat page, {
  required int seed,
  double ppm = 8,
  double scale = 0.99,
  double rotationDeg = 0.4,
  (double, double) shiftMm = (1.0, -0.8),
  double blurSigmaMm = 0.12,
  double gain = 1.25,
  int paperGray = 238,
  double tonerNoise = 6,
  double speckleDensity = 4e-4,
}) {
  final w = page.cols;
  final h = page.rows;
  final rng = math.Random(seed);
  final center = cv.Point2f(w / 2, h / 2);
  final rot = cv.getRotationMatrix2D(center, rotationDeg, scale);
  rot.set<double>(0, 2, rot.at<double>(0, 2) + shiftMm.$1 * ppm);
  rot.set<double>(1, 2, rot.at<double>(1, 2) + shiftMm.$2 * ppm);
  final moved = cv.warpAffine(
    page,
    rot,
    (w, h),
    flags: cv.INTER_LINEAR,
    borderValue: cv.Scalar.all(255),
  );
  final sigma = blurSigmaMm * ppm;
  final blurred = sigma > 0 ? cv.gaussianBlur(moved, (0, 0), sigma) : moved;

  // Đường tông có tự cân sáng như máy photo thật: mức giấy của bản gốc
  // (phân vị 90 của độ sáng) thành [paperGray], nét đậm tối hơn theo [gain].
  // out = paperGray - gain * (paperIn - x), cắt về 0..255.
  final paperIn = _percentile(blurred, 0.9);
  final f = blurred.convertTo(cv.MatType.CV_32FC1);
  final toned = f.convertTo(
    cv.MatType.CV_32FC1,
    alpha: gain,
    beta: paperGray - paperIn * gain,
  );
  final noise = cv.Mat.zeros(h, w, cv.MatType.CV_32FC1);
  cv.randn(noise, cv.Scalar.all(0), cv.Scalar.all(tonerNoise));
  final noisy = cv.add(toned, noise);
  final out = noisy.convertTo(cv.MatType.CV_8UC1);

  // Hạt mực: chấm đen bán kính ~0,1–0,25 mm.
  final speckles = (w * h * speckleDensity / (ppm * ppm)).round();
  for (var i = 0; i < speckles; i++) {
    final p = cv.Point(rng.nextInt(w), rng.nextInt(h));
    cv.circle(
      out,
      p,
      math.max(1, ((0.1 + rng.nextDouble() * 0.15) * ppm).round()),
      cv.Scalar.all(rng.nextInt(60).toDouble()),
      thickness: -1,
    );
    p.dispose();
  }

  for (final mat in [rot, moved, f, toned, noise, noisy]) {
    mat.dispose();
  }
  if (!identical(blurred, moved)) blurred.dispose();
  center.dispose();
  return out;
}

/// Phân vị [q] của độ sáng ảnh xám 8 bit, lấy mẫu theo lưới.
double _percentile(cv.Mat gray, double q) {
  final values = <int>[];
  final step = math.max(1, math.sqrt(gray.rows * gray.cols / 20000).floor());
  for (var r = 0; r < gray.rows; r += step) {
    for (var c = 0; c < gray.cols; c += step) {
      values.add(gray.at<int>(r, c));
    }
  }
  values.sort();
  return values[((values.length - 1) * q).round()].toDouble();
}
