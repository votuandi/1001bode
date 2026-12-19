import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Largest stored picture of a graded sheet (US-25-AC2).
const maxSheetImageBytes = 300 * 1024;

/// Longest edge of a stored sheet picture: enough to see every bubble of an
/// A4 sheet when the teacher reviews it (US-27).
const maxSheetImageEdge = 1600;

const _qualities = [80, 70, 60, 50, 40];

/// The straightened sheet from the reader as a JPEG of at most
/// [maxSheetImageBytes]: kept as is when it already fits, otherwise grey,
/// the longest edge at most [maxSheetImageEdge], quality lowered first,
/// then the size.
///
/// Throws [FormatException] when [jpeg] is not an image. Pure Dart and slow:
/// call it off the UI isolate.
Uint8List compressSheetImage(Uint8List jpeg) {
  final decoded = img.decodeImage(jpeg);
  if (decoded == null) throw const FormatException('Not a supported image');
  final longest = math.max(decoded.width, decoded.height);
  if (jpeg.length <= maxSheetImageBytes && longest <= maxSheetImageEdge) {
    return jpeg;
  }
  final grey = img.grayscale(decoded);
  var edge = math.min(longest, maxSheetImageEdge);
  while (true) {
    final sized = edge >= longest
        ? grey
        : img.copyResize(
            grey,
            width: grey.width >= grey.height ? edge : null,
            height: grey.width >= grey.height ? null : edge,
            interpolation: img.Interpolation.average,
          );
    for (final quality in _qualities) {
      final bytes = img.encodeJpg(sized, quality: quality);
      if (bytes.length <= maxSheetImageBytes) return bytes;
    }
    // Only pure noise this large gets here.
    edge = (edge * 0.75).floor();
    if (edge < 16) throw StateError('Image cannot be made small enough');
  }
}
