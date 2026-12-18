import 'dart:math' as math;
import 'dart:typed_data';

import 'package:bode1001/core/images/illustration_codec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Random pixels: the worst case for JPEG, so the size limit really bites.
img.Image _noise(int width, int height, {int seed = 1, int channels = 3}) {
  final random = math.Random(seed);
  final image = img.Image(width: width, height: height, numChannels: channels);
  for (final p in image) {
    p
      ..r = random.nextInt(256)
      ..g = random.nextInt(256)
      ..b = random.nextInt(256);
    if (channels == 4) p.a = random.nextInt(256);
  }
  return image;
}

img.Image _decode(Uint8List bytes) => img.decodeJpg(bytes)!;

void main() {
  test('US-12-AC1 a large noisy photo is stored at most 500 KB, '
      'long edge at most 1600 px', () {
    final input = img.encodePng(_noise(2400, 1800), level: 1);
    expect(input.length, greaterThan(maxIllustrationBytes));

    final out = compressIllustration(input);

    expect(out.length, lessThanOrEqualTo(maxIllustrationBytes));
    final stored = _decode(out);
    expect(math.max(stored.width, stored.height), lessThanOrEqualTo(1600));
    // Aspect ratio kept (4:3).
    expect(stored.width / stored.height, closeTo(4 / 3, 0.01));
  });

  test('US-12-AC1 a portrait photo is limited by its height', () {
    final input = img.encodeJpg(_noise(900, 2000, seed: 2), quality: 95);

    final stored = _decode(compressIllustration(input));

    expect(stored.height, lessThanOrEqualTo(1600));
    expect(stored.width, lessThan(stored.height));
  });

  test('a small picture keeps its size and becomes a JPEG', () {
    final input = img.encodePng(_noise(320, 200, seed: 3, channels: 4));

    final out = compressIllustration(input);

    expect(out.length, lessThanOrEqualTo(maxIllustrationBytes));
    expect(img.findFormatForData(out), img.ImageFormat.jpg);
    final stored = _decode(out);
    expect((stored.width, stored.height), (320, 200));
  });

  test('transparent parts become white, not black', () {
    final clear = img.Image(width: 40, height: 40, numChannels: 4)
      ..clear(img.ColorRgba8(0, 0, 0, 0));

    final stored = _decode(compressIllustration(img.encodePng(clear)));

    final pixel = stored.getPixel(20, 20);
    expect(pixel.r, greaterThan(240));
    expect(pixel.g, greaterThan(240));
    expect(pixel.b, greaterThan(240));
  });

  test('bytes that are not an image are refused', () {
    expect(
      () => compressIllustration(Uint8List.fromList([1, 2, 3, 4])),
      throwsFormatException,
    );
  });
}
