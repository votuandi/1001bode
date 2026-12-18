import 'dart:math' as math;

import '../sheet_layout/sheet_layout.dart';
import 'frame_analysis.dart';

/// Điều màn camera báo cho giáo viên (dòng trạng thái của C02).
enum LiveScanStatus {
  /// Không thấy marker nào: "Đưa phiếu vào khung".
  noSheet,

  /// Thấy 1–3 marker: "Đưa cả phiếu vào khung".
  partialSheet,

  /// Đủ 4 marker nhưng phiếu chiếm quá ít khung: "Đưa máy lại gần".
  tooFar,

  /// Khung quá tối: "Quá tối, bật đèn flash?".
  tooDark,

  /// Khung mờ (chưa lấy nét, chuyển động).
  blurry,

  /// Đủ 4 marker nhưng máy đang rung: "Giữ yên…".
  shaking,

  /// Đủ điều kiện, đang đếm thời gian giữ yên trước khi chụp: "Giữ yên…".
  steadying,

  /// Vừa chụp; chờ đưa phiếu ra khỏi khung trước khi nhận phiếu sau, để
  /// một phiếu không bị chụp hai lần.
  awaitingNextSheet,
}

/// Trạng thái sau một khung.
class LiveScanState {
  const LiveScanState({
    required this.status,
    required this.foundCorners,
    this.capture = false,
  });

  static const initial = LiveScanState(
    status: LiveScanStatus.noSheet,
    foundCorners: {},
  );

  final LiveScanStatus status;

  /// Góc khung hướng dẫn đổi màu: marker của góc đó đang thấy.
  final Set<MarkerCorner> foundCorners;

  /// Đúng một lần khi phiếu đã giữ yên đủ lâu: chụp ngay.
  final bool capture;
}

/// Gộp các khung xem trước liên tiếp thành trạng thái của màn camera: thiếu
/// marker, quá xa, tối, mờ, rung, và thời điểm tự chụp. Thuần Dart, không
/// đọc đồng hồ: thời điểm của khung do nơi gọi đưa vào.
class LiveScanTracker {
  FrameAnalysis? _previous;
  Duration? _previousAt;
  Duration? _steadySince;
  bool _awaitingRemoval = false;

  /// Đưa vào khung [frame] chụp lúc [at] (đồng hồ đơn điệu bất kỳ).
  LiveScanState update(FrameAnalysis frame, Duration at) {
    final found = frame.markers.keys.toSet();
    final speed = _speed(frame, at);
    _previous = frame;
    _previousAt = at;

    if (_awaitingRemoval) {
      // Phiếu vừa chụp đã ra khỏi khung khi chỉ còn thấy tối đa 1 marker.
      if (found.length <= 1) {
        _awaitingRemoval = false;
      } else {
        return LiveScanState(
          status: LiveScanStatus.awaitingNextSheet,
          foundCorners: found,
        );
      }
    }

    final status = _status(frame, found, speed);
    if (status != LiveScanStatus.steadying) {
      _steadySince = null;
      return LiveScanState(status: status, foundCorners: found);
    }
    final since = _steadySince ??= at;
    if (at - since >= LiveScanTuning.steadyBeforeCapture) {
      _steadySince = null;
      _awaitingRemoval = true;
      return LiveScanState(
        status: LiveScanStatus.steadying,
        foundCorners: found,
        capture: true,
      );
    }
    return LiveScanState(status: status, foundCorners: found);
  }

  /// Giáo viên chụp tay: phiếu này coi như đã chụp.
  void markCaptured() {
    _steadySince = null;
    _awaitingRemoval = true;
  }

  /// Bắt đầu lại (camera mở lại sau khi app quay về).
  void reset() {
    _previous = null;
    _previousAt = null;
    _steadySince = null;
    _awaitingRemoval = false;
  }

  LiveScanStatus _status(
    FrameAnalysis frame,
    Set<MarkerCorner> found,
    double? speed,
  ) {
    final dark = frame.meanLuma < LiveScanTuning.minMeanLuma;
    final blurry = frame.sharpness < LiveScanTuning.minSharpness;
    if (found.isEmpty) {
      if (dark) return LiveScanStatus.tooDark;
      if (blurry) return LiveScanStatus.blurry;
      return LiveScanStatus.noSheet;
    }
    if (found.length < 4) {
      return dark ? LiveScanStatus.tooDark : LiveScanStatus.partialSheet;
    }
    if (frame.sheetAreaFraction < LiveScanTuning.minSheetAreaFraction) {
      return LiveScanStatus.tooFar;
    }
    if (dark) return LiveScanStatus.tooDark;
    if (blurry) return LiveScanStatus.blurry;
    // Chưa có khung trước để đo chuyển động: chưa coi là yên.
    if (speed == null || speed > LiveScanTuning.maxMarkerSpeed) {
      return LiveScanStatus.shaking;
    }
    return LiveScanStatus.steadying;
  }

  /// Tốc độ dịch lớn nhất của các marker thấy ở cả hai khung, theo cạnh dài
  /// của khung mỗi giây; null khi không đo được.
  double? _speed(FrameAnalysis frame, Duration at) {
    final prev = _previous;
    final prevAt = _previousAt;
    if (prev == null || prevAt == null) return null;
    final dt = (at - prevAt).inMicroseconds / 1e6;
    if (dt <= 0) return null;
    double? fastest;
    for (final e in frame.markers.entries) {
      final p = prev.markers[e.key];
      if (p == null) continue;
      final d = math.sqrt(
        math.pow(e.value.x - p.x, 2) + math.pow(e.value.y - p.y, 2),
      );
      fastest = math.max(fastest ?? 0, d / dt);
    }
    return fastest;
  }
}
