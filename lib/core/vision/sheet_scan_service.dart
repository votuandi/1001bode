import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omr/omr.dart';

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

/// Pipeline chấm theo bộ đề của màn camera (ghi đè được trong test).
final examSetScannerProvider = Provider<ExamSetScannerFn>(
  (ref) => scanForExamSetInIsolate,
);
