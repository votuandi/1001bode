import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Longest edge of a stored illustration, in pixels (US-12).
const maxIllustrationEdge = 1600;

/// Largest stored illustration file (US-12-AC1).
const maxIllustrationBytes = 500 * 1024;

const _qualities = [85, 75, 65, 55, 45];

/// Re-encodes a picked photo or picture as a JPEG for the question editor:
/// turned upright (EXIF orientation), transparent parts made white, the
/// longest edge at most [maxIllustrationEdge] and the file at most
/// [maxIllustrationBytes]. Lowers the quality first, then the size.
///
/// Throws [FormatException] when [input] is not an image. Pure Dart and slow
/// on large photos: call it off the UI isolate.
Uint8List compressIllustration(Uint8List input) {
  final decoded = img.decodeImage(input);
  if (decoded == null) throw const FormatException('Not a supported image');
  var image = img.bakeOrientation(decoded);
  if (image.hasAlpha) {
    final white = img.Image(width: image.width, height: image.height)
      ..clear(img.ColorRgb8(255, 255, 255));
    image = img.compositeImage(white, image);
  }
  final longest = math.max(image.width, image.height);
  var edge = math.min(longest, maxIllustrationEdge);
  while (true) {
    final sized = edge >= longest ? image : _fit(image, edge);
    for (final quality in _qualities) {
      final bytes = img.encodeJpg(
        sized,
        quality: quality,
        chroma: img.JpegChroma.yuv420,
      );
      if (bytes.length <= maxIllustrationBytes) return bytes;
    }
    // Only pure noise this large gets here; a smaller picture always fits.
    edge = (edge * 0.75).floor();
    if (edge < 16) throw StateError('Image cannot be made small enough');
  }
}

img.Image _fit(img.Image image, int edge) => image.width >= image.height
    ? img.copyResize(
        image,
        width: edge,
        interpolation: img.Interpolation.average,
      )
    : img.copyResize(
        image,
        height: edge,
        interpolation: img.Interpolation.average,
      );
