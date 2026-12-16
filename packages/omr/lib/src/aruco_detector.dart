import 'dart:typed_data';

import 'package:dartcv4/dartcv.dart' as cv;

/// A 2D point in pixel coordinates of the source image.
class MarkerPoint {
  const MarkerPoint(this.x, this.y);

  final double x;
  final double y;

  @override
  String toString() => 'MarkerPoint($x, $y)';
}

/// A single ArUco marker detected in an image.
class DetectedMarker {
  const DetectedMarker({required this.id, required this.corners});

  final int id;
  final List<MarkerPoint> corners;
}

/// Result of ArUco marker detection on an encoded image.
class ArucoDetectionResult {
  const ArucoDetectionResult({
    required this.markers,
    required this.imageWidth,
    required this.imageHeight,
    required this.elapsedMs,
  });

  final List<DetectedMarker> markers;
  final int imageWidth;
  final int imageHeight;
  final int elapsedMs;
}

/// Thrown when an image cannot be decoded or processed by OpenCV.
class ArucoDetectionException implements Exception {
  const ArucoDetectionException(this.message);

  final String message;

  @override
  String toString() => 'ArucoDetectionException: $message';
}

/// Detects ArUco markers from encoded image bytes (JPEG/PNG/WebP).
///
/// Designed to run inside a background isolate (`Isolate.run`).
ArucoDetectionResult detectArucoMarkers(
  Uint8List imageBytes, {
  cv.PredefinedDictionaryType dictionaryType =
      cv.PredefinedDictionaryType.DICT_4X4_50,
}) {
  if (imageBytes.isEmpty) {
    throw const ArucoDetectionException('Image bytes are empty.');
  }

  final stopwatch = Stopwatch()..start();
  late final cv.Mat mat;
  try {
    mat = cv.imdecode(imageBytes, cv.IMREAD_GRAYSCALE);
  } on cv.CvException catch (e) {
    throw ArucoDetectionException(e.msg);
  }
  try {
    if (mat.isEmpty) {
      throw const ArucoDetectionException('Failed to decode image bytes.');
    }

    final markers = detectArucoMarkersInMat(
      mat,
      dictionaryType: dictionaryType,
    );
    stopwatch.stop();
    return ArucoDetectionResult(
      markers: markers,
      imageWidth: mat.cols,
      imageHeight: mat.rows,
      elapsedMs: stopwatch.elapsedMilliseconds,
    );
  } finally {
    mat.dispose();
  }
}

/// Detects ArUco markers in an already decoded grayscale [mat].
///
/// Throws [ArucoDetectionException] when OpenCV fails.
List<DetectedMarker> detectArucoMarkersInMat(
  cv.Mat mat, {
  cv.PredefinedDictionaryType dictionaryType =
      cv.PredefinedDictionaryType.DICT_4X4_50,
}) {
  final dictionary = cv.ArucoDictionary.predefined(dictionaryType);
  final parameters = cv.ArucoDetectorParameters.empty();
  final detector = cv.ArucoDetector.create(dictionary, parameters);
  try {
    final (cornersVec, idsVec, rejectedVec) = detector.detectMarkers(mat);
    try {
      final markers = <DetectedMarker>[];
      for (var i = 0; i < idsVec.length; i++) {
        final pts = cornersVec[i];
        markers.add(
          DetectedMarker(
            id: idsVec[i],
            corners: [
              for (var j = 0; j < pts.length; j++)
                MarkerPoint(pts[j].x, pts[j].y),
            ],
          ),
        );
      }
      return markers;
    } finally {
      cornersVec.dispose();
      idsVec.dispose();
      rejectedVec.dispose();
    }
  } on cv.CvException catch (e) {
    throw ArucoDetectionException(e.msg);
  } finally {
    detector.dispose();
    parameters.dispose();
    dictionary.dispose();
  }
}

/// Generates a synthetic white sheet PNG with 4 corner ArUco markers for unit
/// tests and 12 MP benchmarks (never used for Gate 1/Gate 2 accuracy claims).
Uint8List generateSyntheticArucoSheet({
  int width = 1000,
  int height = 1400,
  List<int> markerIds = const [0, 1, 2, 3],
  int markerSize = 150,
  int margin = 60,
  cv.PredefinedDictionaryType dictionaryType =
      cv.PredefinedDictionaryType.DICT_4X4_50,
}) {
  if (markerIds.length != 4) {
    throw ArgumentError.value(markerIds, 'markerIds', 'Expected 4 marker IDs');
  }

  final canvas = cv.Mat.fromScalar(
    height,
    width,
    cv.MatType.CV_8UC1,
    cv.Scalar.all(255),
  );
  try {
    final positions = <(int x, int y)>[
      (margin, margin),
      (width - margin - markerSize, margin),
      (width - margin - markerSize, height - margin - markerSize),
      (margin, height - margin - markerSize),
    ];

    for (var i = 0; i < 4; i++) {
      final marker = cv.arucoGenerateImageMarker(
        dictionaryType,
        markerIds[i],
        markerSize,
        1,
      );
      try {
        final (x, y) = positions[i];
        final roi = canvas.region(cv.Rect(x, y, markerSize, markerSize));
        try {
          marker.copyTo(roi);
        } finally {
          roi.dispose();
        }
      } finally {
        marker.dispose();
      }
    }

    final (ok, encoded) = cv.imencode('.png', canvas);
    if (!ok) {
      throw const ArucoDetectionException('Failed to encode synthetic sheet.');
    }
    return encoded;
  } finally {
    canvas.dispose();
  }
}

/// Generates a blank white PNG image with no markers for testing.
Uint8List generateBlankImage({int width = 640, int height = 480}) {
  final canvas = cv.Mat.fromScalar(
    height,
    width,
    cv.MatType.CV_8UC1,
    cv.Scalar.all(255),
  );
  try {
    final (ok, encoded) = cv.imencode('.png', canvas);
    if (!ok) {
      throw const ArucoDetectionException('Failed to encode blank image.');
    }
    return encoded;
  } finally {
    canvas.dispose();
  }
}
