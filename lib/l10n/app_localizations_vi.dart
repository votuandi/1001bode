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
}
