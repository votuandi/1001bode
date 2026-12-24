import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dartcv4/dartcv.dart' as cv;

import '../aruco_detector.dart';
import '../sheet_layout/sheet_layout.dart';
import '../sheet_qr_payload.dart';
import 'fill_classifier.dart';
import 'part_reading.dart';
import 'qr_reader.dart';
import 'scan_result.dart';
import 'shadow_check.dart';
import 'sharpness.dart';

/// Tham số xử lý ảnh của bộ chấm. Không chứa toạ độ phiếu (toạ độ chỉ đến từ
/// [SheetLayout]) và không chứa ngưỡng tô (ngưỡng tô là Otsu theo từng phiếu).
abstract final class ScanTuning {
  /// Độ phân giải ảnh chuẩn sau khi nắn phối cảnh.
  static const double pxPerMm = 8;

  /// Các vòng đo độ tối sát quanh ô, theo bán kính ô.
  static const List<double> paperRing = [1.22, 1.3, 1.38];

  /// Phần vành tối tới mức này thì ô bị nghi nằm trong bóng. Dưới một nửa:
  /// dải bóng hẹp hơn ô phủ kín lòng ô nhưng chỉ phủ một phần vành.
  static const double paperRingDarkShare = 0.25;

  /// Cạnh dài tối đa của ảnh dùng để tìm marker; ảnh lớn hơn được thu nhỏ
  /// trước khi tìm, rồi toạ độ góc được nhân lại cho ảnh gốc.
  static const int detectionMaxSide = 2000;

  /// Đo độ tô trong vòng tròn co còn tỉ lệ này của bán kính (bỏ viền in).
  static const double fillRadiusFraction = 0.7;

  /// Sai số chiếu lại tối đa (mm) của 16 góc marker qua phép nắn. Lớn hơn thì
  /// marker không nhất quán (phiếu gập, marker giả) và ảnh bị từ chối.
  static const double maxReprojectionErrorMm = 1.5;

  /// Độ nét tối thiểu đo trên vùng marker của ảnh đã nắn (độ lệch chuẩn
  /// Laplacian chia độ lệch chuẩn độ sáng, xem [sharpnessOf]).
  static const double minMarkerSharpness = 0.25;

  /// Độ nét tối thiểu của cả ảnh (thu về [blurProbeMaxSide]) khi thiếu
  /// marker; thấp hơn thì báo ảnh mờ thay vì thiếu marker. Trên ảnh tổng hợp,
  /// mức này ứng với mờ Gauss ~0,35 mm trên phiếu, gần mức [minMarkerSharpness]
  /// và trước khi ArUco mất marker (~0,25–0,34). Hiệu chỉnh lại trên ảnh thật
  /// ở US-06.
  static const double minImageSharpness = 0.4;
  static const int blurProbeMaxSide = 1000;

  /// Ảnh nền để cân bằng sáng dựng ở độ phân giải này (px/mm).
  static const double backgroundPxPerMm = 2;

  /// Cửa sổ lọc max của ảnh nền, tính theo đường kính ô tròn: phải lớn hơn ô
  /// để vết tô không lọt vào nền.
  static const double backgroundKernelBubbles = 1.5;

  /// Lề trắng thêm quanh vùng QR trước khi giải mã (vùng yên tĩnh), tính
  /// theo cạnh QR.
  static const double qrQuietZoneFraction = 0.2;

  /// Chất lượng JPEG của ảnh đã nắn trả về cho giao diện.
  static const int warpedJpegQuality = 80;
}

/// Chấm một ảnh phiếu (JPEG/PNG) đã chụp.
///
/// Đọc phiếu "4 đáp án" (v1) và phiếu 3 phần (v2). Phiên bản phiếu nhận ra từ
/// bộ ID marker và phải khớp QR; khi ảnh có marker của cả hai loại phiếu và
/// chưa đủ để biết phiếu nào, ưu tiên [sheetVersion] (loại phiếu của bộ đề
/// đang chấm).
///
/// Tìm 4 marker ArUco theo ID → nắn phối cảnh về ảnh chuẩn
/// [ScanTuning.pxPerMm] → kiểm độ nét → đọc QR (dự phòng bằng lưới mã đề) →
/// cân bằng sáng → đo độ tô từng ô → ngưỡng Otsu của phiếu → phân loại từng
/// câu, từng ý, từng cột đáp số → đọc SBD. Hàm đồng bộ, dùng nhiều CPU: gọi
/// trong isolate nền.
///
/// Không bao giờ ném lỗi do nội dung ảnh: mọi trường hợp không chấm được trả
/// về [ScanFailure] với mã lỗi.
ScanResult scanImage(
  Uint8List imageBytes, {
  bool includeWarpedImage = true,
  int? sheetVersion,
}) {
  final stopwatch = Stopwatch()..start();
  ScanFailure fail(ScanErrorCode code, String detail, [List<int>? missing]) =>
      ScanFailure(
        error: code,
        detail: detail,
        missingMarkerIds: missing ?? const [],
        elapsedMs: stopwatch.elapsedMilliseconds,
      );

  if (imageBytes.isEmpty) {
    return fail(ScanErrorCode.imageUnreadable, 'empty bytes');
  }
  final cv.Mat gray;
  try {
    gray = cv.imdecode(imageBytes, cv.IMREAD_GRAYSCALE);
  } on cv.CvException catch (e) {
    return fail(ScanErrorCode.imageUnreadable, e.msg);
  }
  final owned = <cv.Mat>[gray];
  try {
    if (gray.isEmpty) {
      return fail(ScanErrorCode.imageUnreadable, 'decode failed');
    }
    return _scanGray(
      gray,
      owned,
      stopwatch,
      fail,
      includeWarpedImage: includeWarpedImage,
      sheetVersion: sheetVersion,
    );
  } on cv.CvException catch (e) {
    return fail(ScanErrorCode.imageUnreadable, e.msg);
  } on ArucoDetectionException catch (e) {
    return fail(ScanErrorCode.imageUnreadable, e.message);
  } finally {
    for (final m in owned) {
      m.dispose();
    }
  }
}

ScanResult _scanGray(
  cv.Mat gray,
  List<cv.Mat> owned,
  Stopwatch stopwatch,
  ScanFailure Function(ScanErrorCode, String, [List<int>?]) fail, {
  required bool includeWarpedImage,
  required int? sheetVersion,
}) {
  const ppm = ScanTuning.pxPerMm;

  // 1. Tìm marker trên ảnh thu nhỏ.
  final longSide = math.max(gray.cols, gray.rows);
  final scale = longSide > ScanTuning.detectionMaxSide
      ? ScanTuning.detectionMaxSide / longSide
      : 1.0;
  var probe = gray;
  if (scale < 1) {
    probe = cv.resize(gray, (
      (gray.cols * scale).round(),
      (gray.rows * scale).round(),
    ), interpolation: cv.INTER_AREA);
    owned.add(probe);
  }
  final detected = detectArucoMarkersInMat(probe);
  // Bố cục đủ câu nhất của phiên bản phiếu dùng để nắn ảnh trước khi biết số
  // câu.
  final (base, byId) = _chooseSheet(detected, sheetVersion);
  final missing = [
    for (final m in base.markers)
      if (!byId.containsKey(m.id)) m.id,
  ];
  if (missing.isNotEmpty) {
    if (byId.isEmpty && detected.isNotEmpty) {
      final ids = detected.map((m) => m.id).toSet().toList()..sort();
      return fail(
        ScanErrorCode.layoutUnknown,
        'markers $ids do not belong to a supported sheet',
      );
    }
    // Ảnh mờ làm ArUco mất marker: báo nguyên nhân thật để người dùng chụp
    // lại cho nét, thay vì bảo họ tìm marker.
    final sharpness = _imageSharpness(gray);
    if (sharpness < ScanTuning.minImageSharpness) {
      return fail(
        ScanErrorCode.imageTooBlurry,
        'missing markers $missing, image sharpness '
        '${sharpness.toStringAsFixed(3)}',
      );
    }
    return fail(
      ScanErrorCode.markerNotFound,
      'missing markers $missing',
      missing,
    );
  }

  // 2. Nắn phối cảnh bằng 16 góc marker (4 góc × 4 marker). Góc thứ k mà
  // ArUco trả về là góc thứ k của marker theo hướng của chính nó, nên phiếu
  // xoay 90°/180° vẫn khớp đúng góc.
  final src = <cv.Point2f>[];
  final dst = <cv.Point2f>[];
  for (final spec in base.markers) {
    final corners = byId[spec.id]!.corners;
    final r = spec.rect;
    final target = [
      (r.left, r.top),
      (r.right, r.top),
      (r.right, r.bottom),
      (r.left, r.bottom),
    ];
    for (var k = 0; k < 4; k++) {
      src.add(cv.Point2f(corners[k].x / scale, corners[k].y / scale));
      dst.add(cv.Point2f(target[k].$1 * ppm, target[k].$2 * ppm));
    }
  }
  final srcVec = cv.VecPoint2f.fromList(src);
  final dstVec = cv.VecPoint2f.fromList(dst);
  final srcMat = cv.Mat.fromVec(srcVec);
  final dstMat = cv.Mat.fromVec(dstVec);
  final homography = cv.findHomography(srcMat, dstMat);
  owned.addAll([srcMat, dstMat, homography]);
  srcVec.dispose();
  dstVec.dispose();
  for (final p in [...src, ...dst]) {
    p.dispose();
  }
  if (homography.isEmpty) {
    return fail(ScanErrorCode.markerNotFound, 'homography failed');
  }
  final h = [
    for (var r = 0; r < 3; r++)
      for (var c = 0; c < 3; c++) homography.at<double>(r, c),
  ];
  var maxErrorMm = 0.0;
  for (final spec in base.markers) {
    final corners = byId[spec.id]!.corners;
    final r = spec.rect;
    final target = [
      (r.left, r.top),
      (r.right, r.top),
      (r.right, r.bottom),
      (r.left, r.bottom),
    ];
    for (var k = 0; k < 4; k++) {
      final (x, y) = _apply(h, corners[k].x / scale, corners[k].y / scale);
      final err = math.sqrt(
        math.pow(x / ppm - target[k].$1, 2) +
            math.pow(y / ppm - target[k].$2, 2),
      );
      maxErrorMm = math.max(maxErrorMm, err);
    }
  }
  if (maxErrorMm > ScanTuning.maxReprojectionErrorMm) {
    return fail(
      ScanErrorCode.markerNotFound,
      'markers inconsistent, reprojection error '
      '${maxErrorMm.toStringAsFixed(2)} mm',
    );
  }

  final width = (base.pageWidth * ppm).round();
  final height = (base.pageHeight * ppm).round();
  final warped = cv.warpPerspective(gray, homography, (
    width,
    height,
  ), borderValue: cv.Scalar.all(255));
  owned.add(warped);

  // 3. Độ nét đo trên marker: nội dung in cố định, không phụ thuộc vết tô.
  final sharpness = _markerSharpness(warped, base);
  if (sharpness < ScanTuning.minMarkerSharpness) {
    return fail(
      ScanErrorCode.imageTooBlurry,
      'marker sharpness ${sharpness.toStringAsFixed(3)}',
    );
  }

  // 4. QR trong vùng đã biết.
  final qrText = _decodeQr(warped, base.qr, owned);
  SheetQrPayload? payload;
  if (qrText.isNotEmpty) {
    try {
      payload = SheetQrPayload.decode(qrText);
    } on SheetQrPayloadException catch (e) {
      final layoutProblem =
          e.kind == SheetQrErrorKind.unsupportedVersion ||
          e.kind == SheetQrErrorKind.invalidQuestionCount;
      return fail(
        layoutProblem ? ScanErrorCode.layoutUnknown : ScanErrorCode.qrInvalid,
        'qr ${e.kind.name}',
      );
    }
  }
  // QR và marker khác phiên bản là phiếu không nhất quán: không đọc.
  if (payload != null && payload.version != base.version) {
    return fail(
      ScanErrorCode.layoutUnknown,
      'qr says sheet version ${payload.version}, markers are '
      'v${base.version}',
    );
  }
  final layout = payload?.layout ?? base;

  // 5. Cân bằng sáng rồi đo độ tô.
  final normalized = _flattenIllumination(warped, layout, owned);
  final pixels = normalized.data;
  final bubbles = layout.allBubbles;
  final measured = [for (final b in bubbles) _fill(pixels, width, height, b)];
  final threshold = fillThresholdOtsu(measured);
  final fills = [
    for (final (i, b) in bubbles.indexed)
      _checkedFill(pixels, width, height, b, measured[i], threshold),
  ];
  final fillByName = {for (final (i, b) in bubbles.indexed) b.name: fills[i]};

  // 6. Phân loại.
  final questions = [
    for (var q = 1; q <= layout.multipleChoiceCount; q++)
      _readQuestion(q, layout, fillByName, threshold),
  ];
  final trueFalse = [
    for (final block in layout.trueFalseBlocks)
      _readTrueFalse(block, fillByName, threshold),
  ];
  final shortAnswers = [
    for (final block in layout.shortAnswerBlocks)
      readShortAnswer(block.question, [
        for (var c = 0; c < block.writeInBoxes.length; c++)
          [
            for (final b in block.bubbles)
              if (b.column == c) (b.symbol, fillByName[b.name]!),
          ],
      ], threshold),
  ];
  List<List<double>> gridFills(DigitGrid grid) => [
    for (var c = 0; c < grid.columns; c++)
      [
        for (final b in grid.bubbles)
          if (b.column == c) fillByName[b.name]!,
      ],
  ];
  final studentId = readDigitField(gridFills(layout.studentIdGrid), threshold);
  final variantGrid = readDigitField(
    gridFills(layout.variantCodeGrid),
    threshold,
    allowTrailingBlank: true,
  );

  final String variantCode;
  final VariantCodeSource source;
  if (payload != null && !payload.isShared) {
    variantCode = payload.variantCode;
    source = VariantCodeSource.qr;
  } else if (variantGrid.status == DigitFieldStatus.complete) {
    variantCode = variantGrid.value!;
    source = VariantCodeSource.grid;
  } else if (payload != null) {
    // A validated shared QR provides the layout even without a readable code.
    variantCode = '';
    source = VariantCodeSource.grid;
  } else {
    return fail(
      ScanErrorCode.qrInvalid,
      'qr unreadable, variant grid ${variantGrid.status.name}',
    );
  }

  Uint8List? jpeg;
  if (includeWarpedImage) {
    final params = cv.VecI32.fromList([
      cv.IMWRITE_JPEG_QUALITY,
      ScanTuning.warpedJpegQuality,
    ]);
    final (ok, bytes) = cv.imencode('.jpg', warped, params: params);
    params.dispose();
    if (ok) jpeg = bytes;
  }

  return ScanSuccess(
    payload: payload,
    variantCode: variantCode,
    variantCodeSource: source,
    layout: layout,
    questions: questions,
    trueFalse: trueFalse,
    shortAnswers: shortAnswers,
    studentId: studentId,
    variantCodeGrid: variantGrid,
    bubbles: [
      for (final (i, b) in bubbles.indexed)
        BubbleReading(
          bubble: b,
          fill: fills[i],
          fillClass: classifyFill(fills[i], threshold),
        ),
    ],
    threshold: threshold,
    pxPerMm: ppm,
    warpedWidth: width,
    warpedHeight: height,
    warpedImage: jpeg,
    elapsedMs: stopwatch.elapsedMilliseconds,
  );
}

/// Chọn loại phiếu trong ảnh theo bộ ID marker: phiếu thấy nhiều góc nhất,
/// rồi [preferredVersion], rồi phiếu lớn hơn. Trả về bố cục đủ câu nhất và
/// marker của đúng phiếu đó (mỗi ID giữ marker lớn nhất), không trộn góc của
/// hai loại phiếu.
(SheetLayout, Map<int, DetectedMarker>) _chooseSheet(
  List<DetectedMarker> detected,
  int? preferredVersion,
) {
  final candidates = [
    for (final layout in fullLayouts) (layout, <int, DetectedMarker>{}),
  ];
  for (final (layout, byId) in candidates) {
    final ids = {for (final m in layout.markers) m.id};
    for (final m in detected) {
      if (!ids.contains(m.id) || m.corners.length != 4) continue;
      final prev = byId[m.id];
      if (prev == null || _perimeter(m) > _perimeter(prev)) byId[m.id] = m;
    }
  }
  double size(Map<int, DetectedMarker> byId) =>
      byId.values.fold(0, (sum, m) => sum + _perimeter(m));
  return candidates.reduce((a, b) {
    if (a.$2.length != b.$2.length) return a.$2.length > b.$2.length ? a : b;
    if (a.$1.version == preferredVersion) return a;
    if (b.$1.version == preferredVersion) return b;
    return size(b.$2) > size(a.$2) ? b : a;
  });
}

TrueFalseReading _readTrueFalse(
  TrueFalseBlock block,
  Map<String, double> fillByName,
  FillThreshold threshold,
) => TrueFalseReading(
  question: block.question,
  statements: [
    for (var s = 0; s < block.statementLabels.length; s++)
      readStatement(s, [
        // Bố cục xếp ô Đúng trước ô Sai.
        for (final b in block.bubbles)
          if (b.statement == s) fillByName[b.name]!,
      ], threshold),
  ],
);

QuestionReading _readQuestion(
  int question,
  SheetLayout layout,
  Map<String, double> fillByName,
  FillThreshold threshold,
) {
  final fills = [
    for (final b in layout.bubblesForQuestion(question)) fillByName[b.name]!,
  ];
  final group = readMarkGroup(fills, threshold);
  return QuestionReading(
    question: question,
    status: group.status,
    choice: group.index,
    fills: fills,
  );
}

double _perimeter(DetectedMarker m) {
  var p = 0.0;
  for (var i = 0; i < m.corners.length; i++) {
    final a = m.corners[i];
    final b = m.corners[(i + 1) % m.corners.length];
    p += math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));
  }
  return p;
}

(double, double) _apply(List<double> h, double x, double y) {
  final w = h[6] * x + h[7] * y + h[8];
  return ((h[0] * x + h[1] * y + h[2]) / w, (h[3] * x + h[4] * y + h[5]) / w);
}

double _markerSharpness(cv.Mat warped, SheetLayout layout) {
  const ppm = ScanTuning.pxPerMm;
  final values = <double>[];
  for (final spec in layout.markers) {
    final r = spec.rect;
    final rect = cv.Rect(
      (r.left * ppm).round(),
      (r.top * ppm).round(),
      (r.width * ppm).round(),
      (r.height * ppm).round(),
    );
    final region = warped.region(rect);
    try {
      values.add(sharpnessOf(region));
    } finally {
      region.dispose();
    }
  }
  values.sort();
  // Trung vị: một góc bị bóng hay loá không quyết định cả ảnh.
  return (values[1] + values[2]) / 2;
}

double _imageSharpness(cv.Mat gray) =>
    imageSharpness(gray, ScanTuning.blurProbeMaxSide);

String _decodeQr(cv.Mat warped, MmRect qr, List<cv.Mat> owned) {
  const ppm = ScanTuning.pxPerMm;
  final quiet = (qr.width * ScanTuning.qrQuietZoneFraction * ppm).round();
  final rect = cv.Rect(
    (qr.left * ppm).round(),
    (qr.top * ppm).round(),
    (qr.width * ppm).round(),
    (qr.height * ppm).round(),
  );
  final region = warped.region(rect);
  final padded = cv.copyMakeBorder(
    region,
    quiet,
    quiet,
    quiet,
    quiet,
    cv.BORDER_CONSTANT,
    value: cv.Scalar.all(255),
  );
  region.dispose();
  owned.add(padded);
  // Vùng QR theo SheetLayout đọc bằng cả OpenCV lẫn ZXing; cả trang đã nắn
  // chỉ là phương án dự phòng của OpenCV khi phép nắn lệch khỏi vùng QR.
  final text = decodeQrText(padded);
  return text.isNotEmpty ? text : decodeQrText(warped, zxing: false);
}

/// Chia ảnh cho ảnh nền (lọc max ở độ phân giải thấp) để bóng tay, đèn lệch
/// và giấy ngả màu không làm đổi độ tô đo được.
cv.Mat _flattenIllumination(
  cv.Mat warped,
  SheetLayout layout,
  List<cv.Mat> owned,
) {
  const factor = ScanTuning.backgroundPxPerMm / ScanTuning.pxPerMm;
  final small = cv.resize(warped, (
    (warped.cols * factor).round(),
    (warped.rows * factor).round(),
  ), interpolation: cv.INTER_AREA);
  owned.add(small);
  final diameterMm = layout.allBubbles.first.radius * 2;
  var k =
      (diameterMm *
              ScanTuning.backgroundKernelBubbles *
              ScanTuning.backgroundPxPerMm)
          .ceil();
  if (k.isEven) k++;
  final kernel = cv.getStructuringElement(cv.MORPH_RECT, (k, k));
  owned.add(kernel);
  final background = cv.dilate(small, kernel, borderType: cv.BORDER_REPLICATE);
  owned.add(background);
  final smooth = cv.blur(background, (k, k));
  owned.add(smooth);
  final full = cv.resize(smooth, (warped.cols, warped.rows));
  owned.add(full);
  final normalized = cv.divide(warped, full, scale: 255);
  owned.add(normalized);
  return normalized;
}

/// Độ tối trung bình (0 = trắng, 1 = đen) trong vòng tròn co lại của [b].
double _fill(Uint8List pixels, int width, int height, Bubble b) {
  const ppm = ScanTuning.pxPerMm;
  final cx = b.center.x * ppm;
  final cy = b.center.y * ppm;
  final rr = b.radius * ScanTuning.fillRadiusFraction * ppm;
  final r2 = rr * rr;
  final x0 = math.max(0, (cx - rr).floor());
  final x1 = math.min(width - 1, (cx + rr).ceil());
  final y0 = math.max(0, (cy - rr).floor());
  final y1 = math.min(height - 1, (cy + rr).ceil());
  var sum = 0;
  var n = 0;
  for (var y = y0; y <= y1; y++) {
    final dy = y - cy;
    for (var x = x0; x <= x1; x++) {
      final dx = x - cx;
      if (dx * dx + dy * dy > r2) continue;
      sum += pixels[y * width + x];
      n++;
    }
  }
  if (n == 0) return 0;
  return 1 - sum / (n * 255);
}

/// Độ tô của [b] sau khi so với quanh nó: ô đủ tối để là đã tô nhưng có thể
/// chỉ nằm trong bóng ([mayBeShadow]) thì trả về đúng ngưỡng, tức là "cần xem
/// lại". Chỉ bớt chắc chắn, không bao giờ biến một ô thành tô hoặc trống.
double _checkedFill(
  Uint8List pixels,
  int width,
  int height,
  Bubble b,
  double fill,
  FillThreshold threshold,
) {
  if (fill < threshold.filledFrom) return fill;
  final contrast = paperContrast(threshold);
  final shadow =
      fill - _ringDarkness(pixels, width, height, b) < contrast &&
      mayBeShadow(
        fill,
        contrast,
        (dx, dy, patch) =>
            _patchDarkness(pixels, width, height, b, dx, dy, patch),
      );
  return shadow ? threshold.threshold : fill;
}

/// Độ tối trung vị trong vòng tròn bán kính [patch], tâm lệch khỏi tâm [b]
/// một đoạn ([dx], [dy]); mọi số theo bán kính ô. Trung vị bỏ qua nét chữ in.
double _patchDarkness(
  Uint8List pixels,
  int width,
  int height,
  Bubble b,
  double dx,
  double dy,
  double patch,
) {
  final unit = b.radius * ScanTuning.pxPerMm;
  final cx = b.center.x * ScanTuning.pxPerMm + dx * unit;
  final cy = b.center.y * ScanTuning.pxPerMm + dy * unit;
  final r = patch * unit;
  final values = <int>[];
  for (var y = (cy - r).ceil(); y <= cy + r; y++) {
    for (var x = (cx - r).ceil(); x <= cx + r; x++) {
      if ((x - cx) * (x - cx) + (y - cy) * (y - cy) > r * r) continue;
      if (x < 0 || y < 0 || x >= width || y >= height) continue;
      values.add(pixels[y * width + x]);
    }
  }
  // Ngoài trang: không biết là giấy hay không.
  if (values.isEmpty) return 1;
  values.sort();
  return 1 - values[values.length ~/ 2] / 255;
}

/// Độ tối của vành sát ngoài viền ô, cùng thang với [_fill]: phần tối nhất
/// chiếm [ScanTuning.paperRingDarkShare] vành tối ít nhất mức này. Nét in và
/// vết tô lem một góc không đủ dài để tính.
double _ringDarkness(Uint8List pixels, int width, int height, Bubble b) {
  const ppm = ScanTuning.pxPerMm;
  final values = <int>[];
  for (var i = 0; i < 72; i++) {
    final angle = i * math.pi / 36;
    for (final ring in ScanTuning.paperRing) {
      final r = b.radius * ring;
      final x = ((b.center.x + r * math.cos(angle)) * ppm).round();
      final y = ((b.center.y + r * math.sin(angle)) * ppm).round();
      if (x < 0 || y < 0 || x >= width || y >= height) continue;
      values.add(pixels[y * width + x]);
    }
  }
  values.sort();
  return 1 -
      values[(values.length * ScanTuning.paperRingDarkShare).floor()] / 255;
}
