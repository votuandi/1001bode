import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omr/omr.dart';

import '../diagnostics/crash_reporting.dart';
import '../diagnostics/tech_log.dart';

/// Chấm một ảnh phiếu ngoài isolate giao diện.
typedef SheetScannerFn = Future<ScanResult> Function(Uint8List imageBytes);

/// Chạy [scanImage] trong isolate nền: OpenCV không bao giờ chạy trên isolate
/// giao diện.
Future<ScanResult> scanImageInIsolate(Uint8List imageBytes) {
  return Isolate.run(() => scanImage(imageBytes));
}

/// Bộ chấm ảnh (ghi đè được trong test).
final sheetScannerProvider = Provider<SheetScannerFn>(
  (ref) => scanImageInIsolate,
);

/// Chấm một ảnh phiếu theo bộ đề đang chấm, ngoài isolate giao diện (US-24).
typedef ExamSetScannerFn = Future<ScanResult> Function(
  ExamSetTarget target,
  Uint8List imageBytes,
);

/// Chạy [ScanPipeline] trong isolate nền.
Future<ScanResult> scanForExamSetInIsolate(
  ExamSetTarget target,
  Uint8List imageBytes,
) {
  return Isolate.run(() => ScanPipeline(target).process(imageBytes));
}

/// Pipeline chấm theo bộ đề của màn camera (ghi đè được trong test). Mỗi
/// lần chấm ghi mã lỗi và thời gian vào nhật ký kỹ thuật (US-35).
final examSetScannerProvider = Provider<ExamSetScannerFn>((ref) {
  final log = ref.watch(techLogProvider);
  return (target, imageBytes) =>
      scanLogged(log, () => scanForExamSetInIsolate(target, imageBytes));
});

/// Runs [scan] and notes its outcome in [log]; a failed write never
/// changes the result.
Future<ScanResult> scanLogged(
  TechLog log,
  Future<ScanResult> Function() scan,
) async {
  void keep(Future<void> write) =>
      unawaited(write.then((_) {}, onError: (Object _) {}));
  try {
    final result = await scan();
    keep(log.recordScan(result));
    return result;
  } catch (error) {
    keep(log.recordError(error, source: ErrorSource.scan));
    rethrow;
  }
}
