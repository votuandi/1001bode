import 'dart:math' as math;
import 'dart:typed_data';

import 'package:bode1001/core/images/sheet_image_codec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Random grey pixels: the worst case for JPEG, so the limit really bites.
img.Image _noise(int width, int height) {
  final random = math.Random(7);
  final image = img.Image(width: width, height: height);
  for (final p in image) {
    final v = random.nextInt(256);
    p
      ..r = v
      ..g = v
      ..b = v;
  }
  return image;
}

void main() {
  test('US-25-AC2 a large straightened sheet is stored at most 300 KB', () {
    // About an A4 sheet at 8 px/mm, as the reader straightens it.
    final input = img.encodeJpg(_noise(1680, 2376), quality: 95);
    expect(input.length, greaterThan(maxSheetImageBytes));

    final out = compressSheetImage(input);

    expect(out.length, lessThanOrEqualTo(maxSheetImageBytes));
    final stored = img.decodeJpg(out)!;
    expect(
      math.max(stored.width, stored.height),
      lessThanOrEqualTo(maxSheetImageEdge),
    );
    expect(stored.width / stored.height, closeTo(1680 / 2376, 0.01));
  });

  test('a picture that already fits is kept byte for byte', () {
    final input = img.encodeJpg(img.Image(width: 840, height: 1188));
    expect(compressSheetImage(input), same(input));
  });

  test('bytes that are no image are refused', () {
    expect(
      () => compressSheetImage(Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
  });
}
