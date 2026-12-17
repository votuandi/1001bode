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

  @override
  String get tabExamSets => 'Bộ đề';

  @override
  String get tabGrading => 'Chấm bài';

  @override
  String get tabSettings => 'Cài đặt';

  @override
  String get examSetsEmptyTitle => 'Chưa có bộ đề nào';

  @override
  String get examSetsEmptyMessage =>
      'Tạo bộ đề đầu tiên để soạn câu hỏi, trộn mã đề và in phiếu trả lời.';

  @override
  String get comingSoonTitle => 'Sắp có';

  @override
  String get gradingComingSoonMessage =>
      'Chấm phiếu trả lời bằng camera sẽ có ở bản cập nhật tới.';

  @override
  String get settingsComingSoonMessage =>
      'Các tuỳ chọn cài đặt sẽ có ở bản cập nhật tới.';

  @override
  String get actionCancel => 'Huỷ';

  @override
  String get actionUndo => 'Hoàn tác';

  @override
  String get componentGalleryTitle => 'Component gallery';

  @override
  String get galleryDark => 'Nền tối';

  @override
  String get galleryButtons => 'Nút bấm';

  @override
  String get galleryCards => 'Thẻ';

  @override
  String get galleryInputs => 'Ô nhập';

  @override
  String get galleryFeedback => 'Hộp thoại và snackbar';

  @override
  String get galleryEmptyState => 'Trạng thái rỗng';

  @override
  String get galleryPrimaryButton => 'Lưu và soạn câu hỏi';

  @override
  String get galleryAccentButton => 'Tạo 4 mã đề';

  @override
  String get gallerySecondaryButton => 'Thêm câu';

  @override
  String get galleryTextButton => 'Bỏ qua';

  @override
  String get galleryDangerButton => 'Xoá bộ đề';

  @override
  String get galleryLoadingButton => 'Đang tạo…';

  @override
  String get galleryDisabledButton => 'Thêm mã đề';

  @override
  String get galleryCardTitle => 'Kiểm tra 15 phút – Chương 1';

  @override
  String get galleryCardSubtitle => 'Toán · 10A1 · 20/20 câu';

  @override
  String get galleryCardMeta => '38 bài đã chấm · sửa 2 giờ trước';

  @override
  String get galleryFieldLabel => 'Tên bài kiểm tra';

  @override
  String get galleryFieldHint => 'Ví dụ: Kiểm tra 15 phút';

  @override
  String get galleryFieldError => 'Vui lòng nhập tên bài kiểm tra';

  @override
  String get galleryFieldHelper => 'Từ 1 đến 60 câu';

  @override
  String get galleryFieldCountLabel => 'Số câu';

  @override
  String get galleryOpenDialog => 'Mở hộp thoại xác nhận';

  @override
  String get galleryShowSnackBar => 'Hiện thông báo có Hoàn tác';

  @override
  String get galleryDialogTitle => 'Xoá bộ đề?';

  @override
  String get galleryDialogMessage =>
      'Xoá “Kiểm tra 15 phút – Chương 1” cùng 4 mã đề và 38 bài đã chấm. Bạn có 5 giây để hoàn tác.';

  @override
  String get galleryDialogConfirm => 'Xoá';

  @override
  String get galleryDialogConfirmed => 'Đã chọn Xoá';

  @override
  String get galleryDialogCancelled => 'Đã chọn Huỷ';

  @override
  String get gallerySnackBarMessage => 'Đã xoá câu 12';

  @override
  String get gallerySnackBarUndone => 'Đã hoàn tác';

  @override
  String get galleryEmptyAction => 'Tạo bộ đề đầu tiên';

  @override
  String get galleryEmptySecondary => 'Dùng thử bộ đề mẫu';

  @override
  String fieldRequiredSemantics(String label) {
    return '$label, bắt buộc';
  }

  @override
  String get devCreateSampleData => 'Tạo dữ liệu mẫu';

  @override
  String get devSampleDataCreated => 'Đã tạo 2 bộ đề mẫu';

  @override
  String get devDeleteAllData => 'Xoá toàn bộ dữ liệu';

  @override
  String get devDeleteAllTitle => 'Xoá toàn bộ dữ liệu?';

  @override
  String get devDeleteAllMessage =>
      'Mọi bộ đề, câu hỏi, mã đề và bài đã chấm trên máy sẽ bị xoá. Không thể hoàn tác.';

  @override
  String get devDeleteAllConfirm => 'Xoá hết';

  @override
  String get devAllDataDeleted => 'Đã xoá toàn bộ dữ liệu';

  @override
  String get examSetsLoadError => 'Không đọc được danh sách bộ đề';

  @override
  String get examSetsLoadErrorMessage =>
      'Hãy đóng hẳn ứng dụng rồi mở lại. Dữ liệu trên máy không bị xoá.';
}
