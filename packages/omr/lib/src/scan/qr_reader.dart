import 'dart:typed_data';

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:zxing2/qrcode.dart' as zx;

/// Đọc chữ trong QR của ảnh xám [gray]; trả về chuỗi rỗng khi không đọc
/// được. Không kiểm định dạng: người gọi kiểm bằng `SheetQrPayload.decode`
/// (có checksum), nên một kết quả đọc nhầm không bao giờ lọt qua im lặng.
///
/// Bộ đọc QR của OpenCV không tìm ra khoảng 0,4–4 % ký hiệu QR hợp lệ (tuỳ
/// mặt nạ), kể cả khi ảnh sạch, thẳng và có đủ vùng yên tĩnh; ZXing đọc
/// được chính những ký hiệu đó. Vì vậy OpenCV đọc trước, ZXing đọc lại khi
/// OpenCV trả về rỗng. [zxing] = `false` bỏ bước ZXing (ảnh lớn, nơi ZXing
/// thuần Dart chậm mà không giúp gì thêm).
String decodeQrText(cv.Mat gray, {bool zxing = true}) {
  final detector = cv.QRCodeDetector.empty();
  try {
    final (text, points, straight) = detector.detectAndDecode(gray);
    points.dispose();
    straight.dispose();
    if (text.isNotEmpty) return text;
  } on cv.CvException {
    // Bộ dò của OpenCV thỉnh thoảng ném lỗi nội bộ (convexHull) trên trang
    // không có QR: là không đọc được QR, không phải ảnh hỏng.
  } finally {
    detector.dispose();
  }
  return zxing ? _decodeWithZxing(gray) : '';
}

String _decodeWithZxing(cv.Mat gray) {
  if (gray.type != cv.MatType.CV_8UC1 || !gray.isContinuous) return '';
  final source = _GrayLuminanceSource(gray.cols, gray.rows, gray.data);
  final reader = zx.QRCodeReader();
  // Lần cuối coi ảnh là QR thuần (chỉ QR trên nền trắng, như vùng QR đã cắt
  // theo SheetLayout): lấy mẫu lưới ô trực tiếp, không cần tìm mẫu định vị.
  final pure = zx.DecodeHints()..put(zx.DecodeHintType.pureBarcode);
  for (final hints in [null, pure]) {
    for (final binarizer in [
      zx.HybridBinarizer(source),
      zx.GlobalHistogramBinarizer(source),
    ]) {
      try {
        return reader.decode(zx.BinaryBitmap(binarizer), hints: hints).text;
      } on zx.ReaderException {
        reader.reset();
      } on ArgumentError {
        // Bản port Dart có thể ném RangeError với ảnh lạ; coi như không đọc
        // được, giống ReaderException.
        reader.reset();
      }
    }
  }
  return '';
}

/// Ảnh xám 8 bit liền mạch (mỗi hàng đúng [width] byte) cho ZXing.
class _GrayLuminanceSource extends zx.LuminanceSource {
  _GrayLuminanceSource(super.width, super.height, Uint8List pixels)
    : _luminances = Int8List.fromList(pixels);

  final Int8List _luminances;

  @override
  Int8List getRow(int y, Int8List? row) {
    if (row == null || row.length < width) row = Int8List(width);
    row.setRange(0, width, _luminances, y * width);
    return row;
  }

  @override
  Int8List getMatrix() => _luminances;
}
