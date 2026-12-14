import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:omr/omr.dart';

/// Function signature for running ArUco detection off the UI isolate.
typedef ArucoDetectorFn = Future<ArucoDetectionResult> Function(
  Uint8List imageBytes,
);

/// Function signature for selecting an image from the device gallery.
typedef ImageBytesPickerFn = Future<Uint8List?> Function();

/// Runs [detectArucoMarkers] in a background Dart isolate so the UI never blocks.
Future<ArucoDetectionResult> detectArucoInIsolate(Uint8List imageBytes) {
  return Isolate.run(() => detectArucoMarkers(imageBytes));
}

/// Default gallery picker using `image_picker`.
Future<Uint8List?> pickGalleryImageBytes() async {
  final picker = ImagePicker();
  final file = await picker.pickImage(source: ImageSource.gallery);
  if (file == null) return null;
  return file.readAsBytes();
}

/// Provider for ArUco detection (overridable in tests).
final arucoDetectorProvider = Provider<ArucoDetectorFn>(
  (ref) => detectArucoInIsolate,
);

/// Provider for gallery image selection (overridable in tests).
final imageBytesPickerProvider = Provider<ImageBytesPickerFn>(
  (ref) => pickGalleryImageBytes,
);
