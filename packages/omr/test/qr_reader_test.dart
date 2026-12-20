// Mọi short_id phải đọc lại được từ QR của phiếu. Bộ đọc QR của OpenCV bỏ
// sót khoảng 1 % ký hiệu QR hợp lệ của phiếu (lỗi tìm QR, không phụ thuộc
// ảnh), nên một bộ đề có short_id rơi vào nhóm đó sẽ không chấm được bằng QR.

import 'dart:math' as math;

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:omr/omr.dart';
import 'package:qr/qr.dart';
import 'package:test/test.dart';

import 'support/synthetic_sheet.dart';

/// Bảng chữ của short_id trong app (`lib/data/ids.dart`).
const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// QR mà OpenCV 4 (dartcv4 2.3.3) không đọc được dù ảnh hoàn hảo.
const _openCvMisses = [
  '1001|v1|ZD2XV8|104|40|332E',
  '1001|v1|XCULBH|103|40|6122',
  '1001|v1|C98Y34|101|40|B579',
];

/// Payload phiếu theo seed: short_id ngẫu nhiên, mã đề 101–106, 40 câu.
List<String> _payloads(int seed, int count) {
  final rng = math.Random(seed);
  return [
    for (var i = 0; i < count; i++)
      SheetQrPayload(
        shortId: String.fromCharCodes([
          for (var k = 0; k < 6; k++)
            _alphabet.codeUnitAt(rng.nextInt(_alphabet.length)),
        ]),
        variantCode: '${101 + i % 6}',
        questionCount: 40,
      ).encode(),
  ];
}

/// QR in như trên phiếu (mức sửa lỗi M), [module] px mỗi ô, lề 4 ô.
cv.Mat _symbol(String text, {int module = 7}) {
  final qr = QrImage(
    QrCode.fromData(data: text, errorCorrectLevel: QrErrorCorrectLevel.M),
  );
  const quiet = 4;
  final size = (qr.moduleCount + 2 * quiet) * module;
  final image = cv.Mat.fromScalar(
    size,
    size,
    cv.MatType.CV_8UC1,
    cv.Scalar.all(255),
  );
  for (var r = 0; r < qr.moduleCount; r++) {
    for (var c = 0; c < qr.moduleCount; c++) {
      if (!qr.isDark(r, c)) continue;
      cv.rectangle(
        image,
        cv.Rect((c + quiet) * module, (r + quiet) * module, module, module),
        cv.Scalar.all(0),
        thickness: -1,
      );
    }
  }
  return image;
}

String _openCvOnly(cv.Mat image) {
  final detector = cv.QRCodeDetector.empty();
  final (text, points, straight) = detector.detectAndDecode(image);
  points.dispose();
  straight.dispose();
  detector.dispose();
  return text;
}

void main() {
  group('decodeQrText', () {
    test('đọc được QR mà OpenCV bỏ sót', () {
      for (final text in _openCvMisses) {
        final image = _symbol(text);
        addTearDown(image.dispose);
        // Nguyên nhân gốc: chỉ dùng OpenCV thì những phiếu này mất QR.
        expect(_openCvOnly(image), isEmpty, reason: text);
        expect(decodeQrText(image), text);
      }
    });

    test('đọc đúng 2.000 payload theo seed', () {
      final missed = <String>[];
      for (final text in _payloads(20261220, 2000)) {
        final image = _symbol(text);
        if (decodeQrText(image) != text) missed.add(text);
        image.dispose();
      }
      expect(missed, isEmpty);
    });

    test('ảnh không có QR trả về chuỗi rỗng, không ném lỗi', () {
      final blank = cv.Mat.fromScalar(
        300,
        300,
        cv.MatType.CV_8UC1,
        cv.Scalar.all(255),
      );
      addTearDown(blank.dispose);
      expect(decodeQrText(blank), isEmpty);
    });
  });

  group('scanImage đọc QR của mọi short_id', () {
    final layout = layoutFor(questionCount: 40);

    // 150 dpi là độ phân giải raster PDF mà integration test US-21 dùng.
    for (final (name, ppm) in [
      ('raster 150 dpi', 150 / 25.4),
      ('8 px/mm', 8.0),
    ]) {
      test(
        'phiếu phẳng $name: 150 payload theo seed và các ca OpenCV bỏ sót',
        () {
          final missed = <String>[];
          for (final text in [..._openCvMisses, ..._payloads(7, 150)]) {
            final page = renderSheet(layout: layout, qrText: text, ppm: ppm);
            final (_, png) = cv.imencode('.png', page);
            page.dispose();
            final r = scanImage(png, includeWarpedImage: false);
            final ok =
                r is ScanSuccess &&
                r.variantCodeSource == VariantCodeSource.qr &&
                r.payload?.encode() == text;
            if (!ok) missed.add('$text → $r');
          }
          expect(missed, isEmpty);
        },
      );
    }
  });
}
