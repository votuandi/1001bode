// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => '1001 bộ đề';

  @override
  String get welcomeSubtitle => 'Soạn đề, trộn mã đề và chấm phiếu bằng camera';

  @override
  String get devMenuTooltip => 'Menu dev';

  @override
  String get opencvCheckTitle => 'OpenCV check';

  @override
  String get opencvPickImage => 'Chọn ảnh';

  @override
  String get opencvEmptyHint =>
      'Chọn một ảnh chụp phiếu có 4 marker ArUco để kiểm tra nhận dạng.';

  @override
  String get opencvProcessing => 'Đang xử lý ảnh trong isolate…';

  @override
  String get opencvNoMarkersFound => 'Không tìm thấy marker';

  @override
  String get opencvProcessError =>
      'Không thể xử lý ảnh đã chọn. Hãy thử ảnh khác.';

  @override
  String opencvMarkersDetected(int count, String ids) {
    return 'Phát hiện $count marker: $ids';
  }

  @override
  String opencvStatsSummary(int elapsedMs, int width, int height) {
    return 'Thời gian xử lý: $elapsedMs ms · Kích thước: $width × $height px';
  }

  @override
  String get sheetLayoutPreviewTitle => 'Xem layout phiếu';

  @override
  String get sheetLayoutQuestionCountLabel => 'Số câu';

  @override
  String sheetLayoutTooManyQuestions(int max) {
    return 'Tối đa $max câu mỗi phiếu';
  }

  @override
  String sheetLayoutTooFewQuestions(int min) {
    return 'Phiếu cần ít nhất $min câu';
  }

  @override
  String sheetLayoutUnsupportedVersion(int version) {
    return 'Không hỗ trợ phiên bản phiếu $version';
  }

  @override
  String sheetLayoutSummary(int version, int blocks, int bubbles) {
    return 'Phiên bản $version · $blocks khối trả lời · $bubbles ô tròn';
  }

  @override
  String get sampleSheetTitle => 'In phiếu mẫu';

  @override
  String get sampleSheetShortIdLabel => 'Mã bộ đề (short_id)';

  @override
  String get sampleSheetVariantCodeLabel => 'Mã đề';

  @override
  String get sampleSheetShortIdError => 'Gồm đúng 6 ký tự A–Z hoặc 0–9';

  @override
  String sampleSheetVariantCodeError(int max) {
    return 'Mã đề gồm 1 đến $max chữ số';
  }

  @override
  String get sampleSheetGenerate => 'Tạo PDF';

  @override
  String get sampleSheetShare => 'Chia sẻ';

  @override
  String get sampleSheetGenerating => 'Đang tạo PDF…';

  @override
  String get sampleSheetGenerateError => 'Không tạo được PDF. Hãy thử lại.';

  @override
  String get sampleSheetEmptyHint =>
      'Nhập số câu, mã đề và mã bộ đề rồi chạm “Tạo PDF”.';

  @override
  String get sheetPdfTitle => 'PHIẾU TRẢ LỜI TRẮC NGHIỆM';

  @override
  String get sheetPdfName => 'Họ và tên:';

  @override
  String get sheetPdfClass => 'Lớp:';

  @override
  String get sheetPdfStudentId => 'Số báo danh';

  @override
  String get sheetPdfVariantCode => 'Mã đề';

  @override
  String get sheetPdfInstructions =>
      'Dùng bút chì 2B hoặc bút bi đen tô kín ô tròn.\nKhông gạch chéo, không tô ra ngoài ô; tẩy sạch nếu đổi ý.\nKhông viết, gấp hay làm bẩn 4 ô vuông đen ở góc phiếu.';

  @override
  String sheetPdfFileName(String shortId, String variantCode) {
    return 'phieu-tra-loi-$shortId-$variantCode.pdf';
  }

  @override
  String get staticScanTitle => 'Chấm ảnh tĩnh';

  @override
  String get staticScanPickImage => 'Chọn ảnh phiếu';

  @override
  String get staticScanEmptyHint =>
      'Chọn ảnh chụp phiếu trả lời đã tô để xem kết quả đọc từng câu.';

  @override
  String get staticScanProcessing => 'Đang chấm ảnh…';

  @override
  String get staticScanCrashed => 'Không chấm được ảnh này. Hãy thử ảnh khác.';

  @override
  String staticScanErrorCode(String code) {
    return 'Mã lỗi: $code';
  }

  @override
  String staticScanMarkerNotFound(String corners) {
    return 'Không thấy đủ 4 ô vuông đen ở góc phiếu (thiếu góc $corners). Chụp lại để cả 4 góc nằm trong ảnh.';
  }

  @override
  String get staticScanQrInvalid =>
      'Không đọc được mã QR của phiếu, hoặc QR không thuộc ứng dụng. Phiếu không được chấm.';

  @override
  String get staticScanLayoutUnknown => 'Phiếu dùng mẫu không được hỗ trợ.';

  @override
  String get staticScanImageTooBlurry =>
      'Ảnh bị mờ. Giữ chắc máy, lấy nét rồi chụp lại.';

  @override
  String get staticScanImageUnreadable => 'Không mở được tệp ảnh.';

  @override
  String get staticScanCornerTopLeft => 'trên trái';

  @override
  String get staticScanCornerTopRight => 'trên phải';

  @override
  String get staticScanCornerBottomRight => 'dưới phải';

  @override
  String get staticScanCornerBottomLeft => 'dưới trái';

  @override
  String staticScanVariantFromQr(String code) {
    return 'Mã đề: $code (từ QR)';
  }

  @override
  String staticScanVariantFromGrid(String code) {
    return 'Mã đề: $code (từ lưới tô tay, QR không đọc được)';
  }

  @override
  String staticScanStudentId(String value) {
    return 'SBD: $value';
  }

  @override
  String get staticScanStudentIdEmpty => 'SBD: chưa tô';

  @override
  String get staticScanStudentIdReview => 'SBD: cần xem lại';

  @override
  String staticScanElapsed(int elapsedMs, String threshold) {
    return 'Thời gian xử lý: $elapsedMs ms · Ngưỡng tô: $threshold';
  }

  @override
  String get staticScanNeedsReview => 'Có mục cần xem lại';

  @override
  String staticScanQuestion(int number) {
    return 'Câu $number';
  }

  @override
  String get staticScanBlank => 'Trống';

  @override
  String get staticScanMultiple => 'Tô nhiều';

  @override
  String get staticScanReview => 'Cần xem lại';
}
