import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omr/omr.dart';
import 'package:permission_handler/permission_handler.dart' as permissions;
import 'package:wakelock_plus/wakelock_plus.dart';

/// Camera sau dùng để chấm phiếu (US-23). Màn hình dùng lớp này, không gọi
/// plugin trực tiếp, để widget test thay được thiết bị.
abstract interface class ScanCamera {
  /// Mở camera sau. Ném [ScanCameraException] khi máy không có camera hoặc
  /// camera bận.
  Future<void> open();

  /// Khung xem trước; chỉ gọi sau [open].
  Widget buildPreview();

  /// Nhận khung xám (kênh Y) liên tục cho tới [stopFrames].
  Future<void> startFrames(void Function(LumaFrame frame) onFrame);

  Future<void> stopFrames();

  /// Bật/tắt đèn flash (đèn pin liên tục).
  Future<void> setTorch(bool on);

  /// Chụp ảnh đủ độ phân giải để chấm; trả về JPEG.
  Future<Uint8List> takePicture();

  /// Giải phóng camera. Gọi lại [open] để dùng tiếp.
  Future<void> close();
}

class ScanCameraException implements Exception {
  const ScanCameraException(this.code);

  /// Mã lỗi của plugin, không chứa dữ liệu người dùng.
  final String code;

  @override
  String toString() => 'ScanCameraException($code)';
}

/// [ScanCamera] trên máy thật, qua plugin `camera`.
class DeviceScanCamera implements ScanCamera {
  CameraController? _controller;

  @override
  Future<void> open() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw const ScanCameraException('no_camera');
      final back = cameras.where(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      final controller = CameraController(
        back.isNotEmpty ? back.first : cameras.first,
        // 720p: marker 10 mm đủ lớn để tìm, khung đủ nhỏ để phân tích
        // 8 lần/giây mà máy không nóng. Ảnh chấm chụp riêng bằng takePicture.
        ResolutionPreset.high,
        enableAudio: false,
        // Kênh Y (plane 0) là ảnh xám trên cả Android và iOS.
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      _controller = controller;
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);
    } on CameraException catch (e) {
      await close();
      throw ScanCameraException(e.code);
    }
  }

  CameraController get _ready {
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      throw const ScanCameraException('not_open');
    }
    return c;
  }

  /// Xem trước phủ kín khung (cắt mép), giữ đúng tỉ lệ ảnh.
  @override
  Widget buildPreview() {
    final c = _ready;
    final size = c.value.previewSize;
    if (size == null) return CameraPreview(c);
    // previewSize theo chiều cảm biến (ngang); app chỉ chạy dọc.
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: size.shortestSide,
        height: size.longestSide,
        child: CameraPreview(c),
      ),
    );
  }

  @override
  Future<void> startFrames(void Function(LumaFrame frame) onFrame) async {
    final c = _ready;
    if (c.value.isStreamingImages) return;
    await c.startImageStream((image) {
      final y = image.planes.first;
      onFrame(
        LumaFrame(
          bytes: y.bytes,
          width: image.width,
          height: image.height,
          rowStride: y.bytesPerRow,
        ),
      );
    });
  }

  @override
  Future<void> stopFrames() async {
    final c = _controller;
    if (c != null && c.value.isStreamingImages) await c.stopImageStream();
  }

  @override
  Future<void> setTorch(bool on) async {
    try {
      await _ready.setFlashMode(on ? FlashMode.torch : FlashMode.off);
    } on CameraException catch (e) {
      throw ScanCameraException(e.code);
    }
  }

  @override
  Future<Uint8List> takePicture() async {
    try {
      final file = await _ready.takePicture();
      return await file.readAsBytes();
    } on CameraException catch (e) {
      throw ScanCameraException(e.code);
    }
  }

  @override
  Future<void> close() async {
    final c = _controller;
    _controller = null;
    if (c == null) return;
    try {
      if (c.value.isStreamingImages) await c.stopImageStream();
    } on CameraException {
      // Đang đóng: bỏ qua.
    }
    await c.dispose();
  }
}

/// Quyền dùng camera.
enum CameraAccess { granted, denied, permanentlyDenied }

/// Hỏi và kiểm quyền camera (ghi đè được trong test).
abstract interface class CameraPermission {
  /// Quyền hiện tại, không hỏi.
  Future<CameraAccess> status();

  /// Hỏi quyền (hộp thoại hệ thống) nếu còn hỏi được.
  Future<CameraAccess> request();

  /// Mở trang của app trong Cài đặt hệ thống.
  Future<void> openSettings();
}

class DeviceCameraPermission implements CameraPermission {
  const DeviceCameraPermission();

  static CameraAccess _map(permissions.PermissionStatus s) => switch (s) {
    permissions.PermissionStatus.granted ||
    permissions.PermissionStatus.limited => CameraAccess.granted,
    permissions.PermissionStatus.permanentlyDenied ||
    permissions.PermissionStatus.restricted => CameraAccess.permanentlyDenied,
    _ => CameraAccess.denied,
  };

  @override
  Future<CameraAccess> status() async =>
      _map(await permissions.Permission.camera.status);

  @override
  Future<CameraAccess> request() async =>
      _map(await permissions.Permission.camera.request());

  @override
  Future<void> openSettings() => permissions.openAppSettings();
}

/// Giữ màn hình sáng trong lúc chấm (US-23-AC3).
abstract interface class ScreenAwake {
  Future<void> keepOn(bool on);
}

class DeviceScreenAwake implements ScreenAwake {
  const DeviceScreenAwake();

  @override
  Future<void> keepOn(bool on) => WakelockPlus.toggle(enable: on);
}

final scanCameraFactoryProvider = Provider<ScanCamera Function()>(
  (ref) => DeviceScanCamera.new,
);

final cameraPermissionProvider = Provider<CameraPermission>(
  (ref) => const DeviceCameraPermission(),
);

final screenAwakeProvider = Provider<ScreenAwake>(
  (ref) => const DeviceScreenAwake(),
);

/// Ghi thời gian mở camera trong bản debug để đo AC1 trên máy thật; không
/// chứa dữ liệu người dùng.
void debugLogCameraTiming(String what, Duration elapsed) {
  if (kDebugMode) {
    debugPrint('scan camera: $what in ${elapsed.inMilliseconds} ms');
  }
}
