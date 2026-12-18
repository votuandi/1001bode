import 'dart:async';
import 'dart:typed_data';

import 'package:bode1001/core/camera/scan_camera.dart';
import 'package:bode1001/core/vision/live_frame_analyzer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

/// Camera giả: ghi lại mọi lệnh, khung do test đẩy vào qua [emit].
class FakeScanCamera implements ScanCamera {
  FakeScanCamera({this.openError, Uint8List? picture})
    : picture = picture ?? Uint8List.fromList([1, 2, 3]);

  final String? openError;
  final Uint8List picture;
  final log = <String>[];
  void Function(LumaFrame frame)? _onFrame;
  bool torch = false;
  bool get streaming => _onFrame != null;
  int pictures = 0;

  void emit([LumaFrame? frame]) => _onFrame?.call(
    frame ?? LumaFrame(bytes: Uint8List(4), width: 2, height: 2),
  );

  @override
  Future<void> open() async {
    log.add('open');
    if (openError != null) throw ScanCameraException(openError!);
  }

  @override
  Widget buildPreview() =>
      const ColoredBox(key: Key('fakePreview'), color: Color(0xFF223344));

  @override
  Future<void> startFrames(void Function(LumaFrame frame) onFrame) async {
    log.add('startFrames');
    _onFrame = onFrame;
  }

  @override
  Future<void> stopFrames() async {
    log.add('stopFrames');
    _onFrame = null;
  }

  @override
  Future<void> setTorch(bool on) async {
    log.add('torch:$on');
    torch = on;
  }

  @override
  Future<Uint8List> takePicture() async {
    log.add('takePicture');
    pictures++;
    return picture;
  }

  @override
  Future<void> close() async {
    log.add('close');
    _onFrame = null;
  }
}

/// Bộ phân tích giả: trả kết quả theo [next]; giữ yêu cầu chưa trả lời khi
/// [hold] bật để kiểm việc bỏ khung lúc isolate bận.
class FakeFrameAnalyzer implements LiveFrameAnalyzer {
  FrameAnalysis next = frameWith(const {});
  bool hold = false;
  int calls = 0;
  bool closed = false;
  final _held = <Completer<FrameAnalysis?>>[];

  void release() {
    for (final c in _held) {
      c.complete(next);
    }
    _held.clear();
  }

  @override
  Future<FrameAnalysis?> analyze(LumaFrame frame) {
    calls++;
    if (hold) {
      final c = Completer<FrameAnalysis?>();
      _held.add(c);
      return c.future;
    }
    return Future.value(next);
  }

  @override
  Future<void> close() async => closed = true;
}

class FakeCameraPermission implements CameraPermission {
  FakeCameraPermission(this.current, {this.onRequest});

  CameraAccess current;
  CameraAccess? onRequest;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<CameraAccess> status() async => current;

  @override
  Future<CameraAccess> request() async {
    requests++;
    return current = onRequest ?? current;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

class FakeScreenAwake implements ScreenAwake {
  bool on = false;
  final history = <bool>[];

  @override
  Future<void> keepOn(bool on) async {
    this.on = on;
    history.add(on);
  }
}

const allCorners = {
  MarkerCorner.topLeft,
  MarkerCorner.topRight,
  MarkerCorner.bottomRight,
  MarkerCorner.bottomLeft,
};

/// Kết quả phân tích với các góc [corners] của một phiếu chiếm [spread] cạnh
/// dài khung dọc 9:16.
FrameAnalysis frameWith(
  Set<MarkerCorner> corners, {
  double spread = 0.6,
  double meanLuma = 150,
  double sharpness = 1,
  double dx = 0,
}) {
  const cx = 0.28;
  const cy = 0.5;
  final half = spread / 2;
  final pos = {
    MarkerCorner.topLeft: (cx - half * 0.7, cy - half),
    MarkerCorner.topRight: (cx + half * 0.7, cy - half),
    MarkerCorner.bottomRight: (cx + half * 0.7, cy + half),
    MarkerCorner.bottomLeft: (cx - half * 0.7, cy + half),
  };
  return FrameAnalysis(
    markers: {
      for (final c in corners)
        c: LiveMarker(x: pos[c]!.$1 + dx, y: pos[c]!.$2, side: 0.03),
    },
    meanLuma: meanLuma,
    sharpness: sharpness,
    aspect: 9 / 16,
    elapsedMs: 5,
  );
}
