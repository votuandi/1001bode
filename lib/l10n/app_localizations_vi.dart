// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get passageTooLong =>
      'Đoạn dẫn và câu đầu không vừa một trang. Hãy nhân bản bộ đề và rút ngắn nội dung.';

  @override
  String get addQuestionGroup => 'Thêm nhóm câu';

  @override
  String get questionPassage => 'Đoạn dẫn';

  @override
  String groupCountHint(int limit) {
    return 'Từ 2 đến $limit câu';
  }

  @override
  String get groupCount => 'Số câu trong nhóm';

  @override
  String get shuffleWithinGroup => 'Trộn câu trong nhóm';

  @override
  String get createQuestionGroup => 'Tạo nhóm';

  @override
  String groupInstruction(int first, int last) {
    return 'Đọc đoạn văn sau và trả lời từ câu $first đến câu $last';
  }

  @override
  String get questionFormulaError => 'Sai công thức trong câu hỏi';

  @override
  String optionFormulaError(String letter) {
    return 'Sai công thức ở đáp án $letter';
  }

  @override
  String get formulaError => 'Công thức chưa đúng cú pháp';

  @override
  String get formulaFractionSymbol => '½';

  @override
  String get formulaFraction => 'Phân số';

  @override
  String get formulaRootSymbol => '√';

  @override
  String get formulaRoot => 'Căn bậc hai';

  @override
  String get formulaPowerSymbol => 'x²';

  @override
  String get formulaPower => 'Số mũ';

  @override
  String get formulaIndexSymbol => 'x₂';

  @override
  String get formulaIndex => 'Chỉ số dưới';

  @override
  String get formulaDegreeSymbol => '°';

  @override
  String get formulaDegree => 'Độ';

  @override
  String get formulaPiSymbol => 'π';

  @override
  String get formulaPi => 'Số pi';

  @override
  String get formulaVectorSymbol => '→';

  @override
  String get formulaVector => 'Vectơ';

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
  String get sheetKindFourOptions => '4 đáp án';

  @override
  String get sheetKindThreeParts => '3 phần';

  @override
  String sheetPartCountLabel(String numeral) {
    return 'Phần $numeral';
  }

  @override
  String sheetPartTooManyQuestions(String numeral, int max) {
    return 'Phần $numeral tối đa $max câu';
  }

  @override
  String sheetPartsSummary(int version, int parts, int bubbles) {
    return 'Phiên bản $version · $parts phần · $bubbles ô tròn';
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
  String get blankMenu => 'In phiếu trống';

  @override
  String get blankShared => 'Dùng chung, học sinh tự tô mã đề';

  @override
  String get blankCopies => 'Số bản';

  @override
  String get blankReminder => 'Nhớ tô mã đề';

  @override
  String get blankMissing => 'Chưa tô mã đề';

  @override
  String get blankInvalid => 'Mã đề không rõ hoặc không thuộc bộ đề';

  @override
  String get blankChoose => 'Chọn mã đề';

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
  String get sheetPdfPartOne => 'PHẦN I. Mỗi câu tô một ô A, B, C hoặc D';

  @override
  String get sheetPdfPartTwo =>
      'PHẦN II. Đúng/Sai: mỗi ý a, b, c, d tô một ô Đúng hoặc Sai';

  @override
  String get sheetPdfPartThree =>
      'PHẦN III. Trả lời ngắn: tô từ trái sang phải, bỏ trống cột không dùng';

  @override
  String get sheetPdfQuestion => 'Câu';

  @override
  String get sheetPdfTrue => 'Đúng';

  @override
  String get sheetPdfFalse => 'Sai';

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

  @override
  String get examSetNew => 'Bộ đề mới';

  @override
  String get examSetCreateFirst => 'Tạo bộ đề đầu tiên';

  @override
  String get examSetSearchHint => 'Tìm theo tên, môn, lớp';

  @override
  String examSetFilterAll(int count) {
    return 'Tất cả $count';
  }

  @override
  String examSetFilterDraft(int count) {
    return 'Nháp $count';
  }

  @override
  String examSetFilterShuffled(int count) {
    return 'Đã trộn $count';
  }

  @override
  String get examSetStatusDraft => 'Nháp';

  @override
  String examSetStatusShuffled(int count) {
    return 'Đã trộn $count mã';
  }

  @override
  String examSetProgress(int done, int total) {
    return '$done/$total câu';
  }

  @override
  String examSetQuestionTotal(int count) {
    return '$count câu';
  }

  @override
  String examSetGrade(int grade) {
    return 'Lớp $grade';
  }

  @override
  String examSetSubjectAndGrade(String subject, int grade) {
    return '$subject · Lớp $grade';
  }

  @override
  String examSetEdited(String when) {
    return 'Sửa $when';
  }

  @override
  String examSetGradedEdited(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bài đã chấm · sửa $when',
      zero: 'Chưa chấm bài nào · sửa $when',
    );
    return '$_temp0';
  }

  @override
  String get timeJustNow => 'vừa xong';

  @override
  String timeMinutesAgo(int count) {
    return '$count phút trước';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count giờ trước';
  }

  @override
  String get timeYesterday => 'hôm qua';

  @override
  String get examSetMoreActions => 'Thêm thao tác';

  @override
  String get examSetActionDuplicate => 'Nhân bản';

  @override
  String get examSetActionDelete => 'Xoá bộ đề';

  @override
  String examSetCopyTitle(String title) {
    return '$title (bản sao)';
  }

  @override
  String get examSetDuplicated => 'Đã tạo bản sao';

  @override
  String get examSetDeleteTitle => 'Xoá bộ đề?';

  @override
  String examSetDeleteMessage(String title) {
    return 'Xoá “$title”. Bạn có 5 giây để hoàn tác.';
  }

  @override
  String examSetDeleteMessageVariants(String title, int variants) {
    return 'Xoá “$title” cùng $variants mã đề. Bạn có 5 giây để hoàn tác.';
  }

  @override
  String examSetDeleteMessageGraded(String title, int variants, int graded) {
    return 'Xoá “$title” cùng $variants mã đề và $graded bài đã chấm. Bạn có 5 giây để hoàn tác.';
  }

  @override
  String get examSetDeleteConfirm => 'Xoá';

  @override
  String get examSetDeleted => 'Đã xoá bộ đề';

  @override
  String get examSetActionFailed => 'Không thực hiện được. Hãy thử lại.';

  @override
  String get examSetsNoMatchTitle => 'Không tìm thấy bộ đề';

  @override
  String get examSetsNoMatchMessage => 'Thử từ khoá khác hoặc chọn Tất cả.';

  @override
  String get examSetQuestionsTitle => 'Câu hỏi';

  @override
  String get actionSave => 'Lưu';

  @override
  String get actionDecrease => 'Giảm';

  @override
  String get actionIncrease => 'Tăng';

  @override
  String get actionAgree => 'Đồng ý';

  @override
  String get examSetActionEdit => 'Sửa thông tin';

  @override
  String get examSetEditTitle => 'Sửa thông tin bộ đề';

  @override
  String get examSetFieldTitle => 'Tên bài kiểm tra';

  @override
  String get examSetFieldTitleHint => 'Ví dụ: Kiểm tra 15 phút – Chương 1';

  @override
  String get examSetFieldSubject => 'Môn';

  @override
  String get examSetFieldSubjectHint => 'Chọn môn';

  @override
  String get examSetFieldGrade => 'Lớp';

  @override
  String get examSetGradeNone => 'Không chọn';

  @override
  String get examSetFieldDuration => 'Thời gian (phút)';

  @override
  String get examSetFieldQuestionCount => 'Số câu';

  @override
  String get examSetFieldMaxScore => 'Điểm tối đa';

  @override
  String get examSetFieldRounding => 'Làm tròn điểm';

  @override
  String get examSetRoundingQuarter => '0,25';

  @override
  String get examSetRoundingTenth => '0,1';

  @override
  String get examSetRoundingNone => 'Không';

  @override
  String get examSetRoundingNoneLong => 'không làm tròn';

  @override
  String get examSetQuestionCountHint => '1 – 60 câu';

  @override
  String examSetPointsPerQuestion(String points) {
    return '$points điểm mỗi câu';
  }

  @override
  String get examSetQuestionCountLocked =>
      'Bộ đề đã trộn, không đổi được số câu';

  @override
  String get examSetTitleRequired => 'Vui lòng nhập tên bài kiểm tra';

  @override
  String get examSetSubjectRequired => 'Vui lòng chọn môn';

  @override
  String get examSetQuestionCountRequired => 'Vui lòng nhập số câu';

  @override
  String get examSetQuestionCountTooFew => 'Ít nhất 1 câu';

  @override
  String get examSetQuestionCountTooMany => 'Tối đa 60 câu';

  @override
  String get examSetMaxScoreRequired => 'Vui lòng nhập điểm tối đa';

  @override
  String get examSetMaxScoreRange =>
      'Điểm tối đa phải lớn hơn 0 và không quá 100';

  @override
  String get examSetDurationRange => 'Thời gian từ 1 đến 300 phút';

  @override
  String get examSetSaveAndWrite => 'Lưu và soạn câu hỏi';

  @override
  String get examSetSaved => 'Đã lưu thông tin bộ đề';

  @override
  String get examSetSaveFailed => 'Không lưu được bộ đề. Hãy thử lại.';

  @override
  String get examSetLoadFailed => 'Không mở được bộ đề';

  @override
  String get examSetLoadFailedMessage =>
      'Bộ đề có thể đã bị xoá. Quay lại danh sách để xem.';

  @override
  String get discardChangesTitle => 'Bỏ thay đổi?';

  @override
  String get discardChangesMessage =>
      'Bạn chưa lưu thông tin bộ đề. Nếu thoát bây giờ, các thay đổi sẽ mất.';

  @override
  String get discardChangesStay => 'Ở lại';

  @override
  String get discardChangesConfirm => 'Bỏ thay đổi';

  @override
  String examSetTrimTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Xoá $count câu ở cuối?',
    );
    return '$_temp0';
  }

  @override
  String examSetTrimMessage(int written, int keep, int first) {
    return 'Bộ đề đã soạn $written câu. Giảm còn $keep câu sẽ xoá các câu từ câu $first đến câu $written.';
  }

  @override
  String get examSetTrimConfirm => 'Xoá câu thừa';

  @override
  String examSetRescoreTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tính lại điểm $count bài?',
    );
    return '$_temp0';
  }

  @override
  String examSetRescoreMaxScore(String from, String to) {
    return 'Điểm tối đa đổi từ $from thành $to. Điểm của mọi bài đã chấm sẽ được tính lại theo thang mới.';
  }

  @override
  String examSetRescoreRounding(String from, String to) {
    return 'Làm tròn điểm đổi từ $from thành $to. Điểm của mọi bài đã chấm sẽ được tính lại.';
  }

  @override
  String examSetRescoreBoth(
    String from,
    String to,
    String roundFrom,
    String roundTo,
  ) {
    return 'Điểm tối đa đổi từ $from thành $to, làm tròn điểm đổi từ $roundFrom thành $roundTo. Điểm của mọi bài đã chấm sẽ được tính lại theo thang mới.';
  }

  @override
  String get subjectMath => 'Toán';

  @override
  String get subjectLiterature => 'Ngữ văn';

  @override
  String get subjectEnglish => 'Tiếng Anh';

  @override
  String get subjectPhysics => 'Vật lý';

  @override
  String get subjectChemistry => 'Hoá học';

  @override
  String get subjectBiology => 'Sinh học';

  @override
  String get subjectScience => 'Khoa học tự nhiên';

  @override
  String get subjectHistory => 'Lịch sử';

  @override
  String get subjectGeography => 'Địa lý';

  @override
  String get subjectHistoryGeography => 'Lịch sử và Địa lý';

  @override
  String get subjectCivics => 'Giáo dục công dân';

  @override
  String get subjectEconomicsLaw => 'Giáo dục kinh tế và pháp luật';

  @override
  String get subjectInformatics => 'Tin học';

  @override
  String get subjectTechnology => 'Công nghệ';

  @override
  String questionEditorTitle(int index, int total) {
    return 'Câu $index/$total';
  }

  @override
  String get questionEditorSaved => 'Đã lưu';

  @override
  String get questionEditorSaving => 'Đang lưu…';

  @override
  String get questionEditorSaveFailed => 'Chưa lưu được';

  @override
  String get questionEditorContentLabel => 'Nội dung câu hỏi';

  @override
  String get questionEditorContentHint => 'Nhập nội dung câu hỏi';

  @override
  String get questionEditorAnswersLabel => 'Đáp án';

  @override
  String get questionEditorAnswersHelp => 'chạm vòng tròn để chọn đáp án đúng';

  @override
  String questionEditorOptionLabel(String letter) {
    return 'Đáp án $letter';
  }

  @override
  String questionEditorOptionHint(String letter) {
    return 'Nhập đáp án $letter';
  }

  @override
  String questionEditorChooseCorrect(String letter) {
    return 'Chọn $letter là đáp án đúng';
  }

  @override
  String get questionEditorCorrectChip => 'Đáp án đúng';

  @override
  String questionEditorDuplicate(String letter, String other) {
    return 'Đáp án $letter trùng với $other';
  }

  @override
  String get questionEditorMissingCorrect => 'Chưa chọn đáp án đúng';

  @override
  String get questionEditorMissingField => 'Còn thiếu';

  @override
  String get questionEditorPrevious => 'Câu trước';

  @override
  String get questionEditorNext => 'Câu tiếp';

  @override
  String get questionEditorFinish => 'Hoàn tất';

  @override
  String get questionEditorProgress => 'Tiến độ soạn câu hỏi';

  @override
  String questionEditorProgressDone(int index) {
    return 'Câu $index, hoàn chỉnh';
  }

  @override
  String questionEditorProgressIncomplete(int index) {
    return 'Câu $index, chưa hoàn chỉnh';
  }

  @override
  String questionEditorProgressCurrent(int index) {
    return 'Câu $index, đang soạn';
  }

  @override
  String questionEditorProgressEmpty(int index) {
    return 'Câu $index, chưa soạn';
  }

  @override
  String get questionEditorQuestionList => 'Danh sách câu hỏi';

  @override
  String get questionEditorLocked =>
      'Bộ đề đã trộn nên không sửa được câu hỏi.';

  @override
  String get illustrationAdd => 'Thêm ảnh minh hoạ';

  @override
  String illustrationAddForOption(String letter) {
    return 'Thêm ảnh cho đáp án $letter';
  }

  @override
  String get illustrationSheetTitle => 'Ảnh minh hoạ';

  @override
  String get illustrationTakePhoto => 'Chụp ảnh';

  @override
  String get illustrationChooseFromLibrary => 'Chọn từ thư viện';

  @override
  String get illustrationRemove => 'Xoá ảnh';

  @override
  String get illustrationReplace => 'Thay ảnh';

  @override
  String get illustrationOfQuestion => 'Ảnh minh hoạ câu hỏi';

  @override
  String illustrationOfOption(String letter) {
    return 'Ảnh minh hoạ đáp án $letter';
  }

  @override
  String get illustrationViewerClose => 'Đóng';

  @override
  String get illustrationProcessing => 'Đang xử lý ảnh…';

  @override
  String get illustrationFailed => 'Không dùng được ảnh này. Hãy thử ảnh khác.';

  @override
  String get illustrationCameraDeniedTitle => 'Chưa được dùng camera';

  @override
  String get illustrationCameraDeniedMessage =>
      'Để chụp ảnh minh hoạ, hãy mở Cài đặt và cho phép 1001 bộ đề dùng camera.';

  @override
  String get illustrationLibraryDeniedTitle => 'Chưa được xem thư viện ảnh';

  @override
  String get illustrationLibraryDeniedMessage =>
      'Để chọn ảnh minh hoạ, hãy mở Cài đặt và cho phép 1001 bộ đề xem ảnh.';

  @override
  String get illustrationOpenSettings => 'Mở Cài đặt';

  @override
  String get illustrationLater => 'Để sau';

  @override
  String get illustrationCropTitle => 'Cắt ảnh';

  @override
  String get illustrationCropDone => 'Xong';

  @override
  String questionListTabQuestions(int written, int planned) {
    return 'Câu hỏi $written/$planned';
  }

  @override
  String questionListTabQuestionsCount(int count) {
    return 'Câu hỏi $count';
  }

  @override
  String get questionListTabVariants => 'Mã đề';

  @override
  String get questionListTabResults => 'Kết quả';

  @override
  String questionListMeta(String meta, int count, String score) {
    return '$meta · $count câu · $score điểm';
  }

  @override
  String questionListMetaNoSubject(int count, String score) {
    return '$count câu · $score điểm';
  }

  @override
  String questionListWritten(int count) {
    return '$count câu đã soạn';
  }

  @override
  String get questionListAdd => 'Thêm câu';

  @override
  String get questionListShuffle => 'Trộn đề';

  @override
  String questionListNotReadyBoth(int unwritten, int incomplete) {
    return 'Còn $unwritten câu chưa soạn và $incomplete câu chưa hoàn chỉnh.';
  }

  @override
  String questionListNotReadyUnwritten(int count) {
    return 'Còn $count câu chưa soạn.';
  }

  @override
  String questionListNotReadyIncomplete(int count) {
    return 'Còn $count câu chưa hoàn chỉnh.';
  }

  @override
  String get questionListNotReadyEmpty => 'Chưa có câu hỏi nào để trộn.';

  @override
  String questionListOverPlanned(int written, int planned) {
    return 'Bộ đề có $written câu, nhiều hơn Số câu ($planned). Xoá bớt hoặc tăng Số câu.';
  }

  @override
  String questionListGoTo(int number) {
    return 'Câu $number';
  }

  @override
  String questionListGoToQuestion(int number) {
    return 'Đi tới câu $number';
  }

  @override
  String questionListFull(int count) {
    return 'Đã đủ $count câu. Muốn thêm câu, hãy tăng Số câu trong Sửa thông tin.';
  }

  @override
  String questionListCorrect(String letter) {
    return 'Đáp án $letter';
  }

  @override
  String get questionListMissingContent => 'Chưa có nội dung';

  @override
  String questionListMissingOptions(String letters) {
    return 'Thiếu đáp án $letters';
  }

  @override
  String get questionListMissingCorrect => 'Chưa chọn đáp án đúng';

  @override
  String get questionListLockOrder => 'Khoá thứ tự đáp án';

  @override
  String get questionListPictureOnly => 'Câu hỏi bằng ảnh';

  @override
  String questionListDragHandle(int number) {
    return 'Kéo để sắp xếp câu $number';
  }

  @override
  String questionListOpen(int number) {
    return 'Câu $number';
  }

  @override
  String get questionListDelete => 'Xoá';

  @override
  String questionListDeleteAction(int number) {
    return 'Xoá câu $number';
  }

  @override
  String questionListDeleted(int number) {
    return 'Đã xoá câu $number';
  }

  @override
  String get questionListLocked => 'Đã khoá';

  @override
  String get questionListLockedMessage =>
      'Bộ đề đã trộn nên không đổi được câu hỏi. Nhân bản để soạn bản mới.';

  @override
  String get questionListDuplicateToEdit => 'Nhân bản để sửa';

  @override
  String get questionListEmptyTitle => 'Chưa có câu hỏi';

  @override
  String get questionListEmptyMessage => 'Soạn câu đầu tiên của bộ đề.';

  @override
  String get questionListLoadFailed => 'Không tải được danh sách câu hỏi';

  @override
  String get questionEditorShuffleOptions => 'Tuỳ chọn trộn';

  @override
  String get questionEditorKeepPosition => 'Giữ nguyên vị trí câu';

  @override
  String get questionEditorLockOptionOrder => 'Không đảo thứ tự đáp án';

  @override
  String questionEditorLockHint(String letter) {
    return 'Đáp án $letter nhắc tới vị trí đáp án khác. Bật \'Không đảo thứ tự đáp án\'?';
  }

  @override
  String get questionEditorLockHintAccept => 'Bật';

  @override
  String get questionEditorLockHintDismiss => 'Bỏ qua';

  @override
  String get examSetActionPaste => 'Dán nhiều câu';

  @override
  String get pasteTitle => 'Dán nhiều câu';

  @override
  String get pasteSyntaxTitle => 'Cách viết để app tự nhận câu';

  @override
  String get pasteSyntaxExample =>
      'Câu 1. Nội dung câu hỏi\nA. Đáp án A\n*B. Đáp án đúng có dấu *\nC. Đáp án C\nD. Đáp án D';

  @override
  String get pasteSyntaxAnswerLine =>
      'Hoặc thêm dòng “Đáp án: B” ngay sau câu.';

  @override
  String get pasteShowFullExample => 'Xem ví dụ đầy đủ';

  @override
  String get pasteFullExampleTitle => 'Ví dụ đầy đủ';

  @override
  String get pasteFullExample =>
      'Câu 1. Tập xác định của hàm số y = √(x − 1) là:\nA. (−∞; 1]\n*B. [1; +∞)\nC. (1; +∞)\nD. ℝ\n\nCâu 2: Cho các mệnh đề sau:\n(1) 2 là số nguyên tố.\n(2) 9 là số chính phương.\nSố mệnh đề đúng là:\nA) 0\nB) 1\nC) 2\nD) 3\nĐáp án: C\n\n3. Số tập con của một tập có 3 phần tử là:\na. 3    b. 6    *c. 8    d. 9';

  @override
  String get pasteFullExampleNotes =>
      'Đầu câu viết “Câu 1.”, “Câu 1:”, “1.” hoặc “1)”. Đầu đáp án viết “A.”, “A)” hoặc “a.”; nhiều đáp án trên một dòng thì cách nhau bằng phím Tab. Câu hỏi được giữ nguyên xuống dòng. Câu không có đáp án đúng sẽ bị báo lỗi để bạn chọn.';

  @override
  String get pasteFieldLabel => 'Nội dung đã dán';

  @override
  String pasteFieldLabelCount(int count) {
    return 'Nội dung đã dán · $count câu';
  }

  @override
  String get pasteFieldHint => 'Dán câu hỏi copy từ Word hoặc Zalo vào đây';

  @override
  String get pasteAnalyze => 'Phân tích';

  @override
  String get pasteNothingFound =>
      'Không tìm thấy câu nào. Mỗi câu bắt đầu bằng “Câu 1.” và có các dòng “A.” đến “D.”.';

  @override
  String get pastePreviewTitle => 'Xem trước';

  @override
  String pastePreviewFound(int count) {
    return 'Tìm thấy $count câu';
  }

  @override
  String pasteValidCount(int count) {
    return '$count hợp lệ';
  }

  @override
  String pasteErrorCount(int count) {
    return '$count lỗi';
  }

  @override
  String pasteQuestionNumber(int number) {
    return 'Câu $number';
  }

  @override
  String get pasteValid => 'Hợp lệ';

  @override
  String get pasteFixHint =>
      'Sửa ngay tại đây. Chạm chữ cái để chọn đáp án đúng.';

  @override
  String get pasteContentHint => 'Nhập nội dung câu hỏi';

  @override
  String get pasteProblemMissingContent => 'Thiếu nội dung câu hỏi';

  @override
  String pasteProblemMissingOption(String letter) {
    return 'Thiếu đáp án $letter';
  }

  @override
  String get pasteProblemMissingCorrect => 'Chưa có đáp án đúng';

  @override
  String get pasteProblemMultipleCorrect => 'Nhiều đáp án có dấu *';

  @override
  String get pasteProblemConflictingAnswer =>
      'Dấu * và dòng “Đáp án” không khớp';

  @override
  String pasteProblemDuplicateOption(String letter) {
    return 'Có hai đáp án $letter, đã giữ dòng đầu';
  }

  @override
  String pasteProblemExtraOption(String letter) {
    return 'Có đáp án $letter, chỉ nhận A đến D';
  }

  @override
  String pasteAddAll(int count) {
    return 'Thêm $count câu';
  }

  @override
  String pasteAddValid(int count) {
    return 'Thêm $count câu hợp lệ';
  }

  @override
  String pasteAdded(int count) {
    return 'Đã thêm $count câu';
  }

  @override
  String get pasteNoRoomTitle => 'Bộ đề không đủ chỗ';

  @override
  String pasteNoRoomMessage(int room, int total) {
    return 'Bộ đề còn $room chỗ. Chỉ thêm $room câu đầu, hay tăng số câu của bộ đề lên $total?';
  }

  @override
  String pasteFullMessage(int planned, int total) {
    return 'Bộ đề đã đủ $planned câu. Tăng số câu của bộ đề lên $total để thêm?';
  }

  @override
  String pasteAddFirst(int room) {
    return 'Thêm $room câu đầu';
  }

  @override
  String pasteGrow(int total) {
    return 'Tăng lên $total câu';
  }

  @override
  String get pasteDiscardTitle => 'Bỏ nội dung đã dán?';

  @override
  String get pasteDiscardMessage => 'Các câu chưa được thêm vào bộ đề.';

  @override
  String get pasteDiscard => 'Bỏ';

  @override
  String get shuffleSheetTitle => 'Trộn đề';

  @override
  String get shuffleSheetAddTitle => 'Thêm mã đề';

  @override
  String get shuffleSheetReshuffleTitle => 'Trộn lại toàn bộ';

  @override
  String shuffleSheetSubtitle(int count, String score) {
    return '$count câu · $score điểm · tạo các mã đề khác nhau';
  }

  @override
  String get shuffleSheetCount => 'Số mã đề';

  @override
  String get shuffleSheetDecrease => 'Giảm';

  @override
  String get shuffleSheetIncrease => 'Tăng';

  @override
  String get shuffleSheetStartCode => 'Mã bắt đầu';

  @override
  String shuffleSheetPreview(String codes) {
    return 'Sẽ tạo: $codes';
  }

  @override
  String shuffleSheetPreviewRange(int first, int last) {
    return 'Sẽ tạo: $first đến $last';
  }

  @override
  String get shuffleSheetShuffleQuestions => 'Đảo thứ tự câu';

  @override
  String get shuffleSheetShuffleOptions => 'Đảo thứ tự đáp án';

  @override
  String get shuffleSheetShuffleOptionsHint => 'Trừ các câu đã khoá thứ tự';

  @override
  String get shuffleSheetLockNote =>
      'Sau khi trộn, bộ đề sẽ bị khoá để đáp án các mã luôn khớp. Muốn sửa câu hỏi, hãy nhân bản bộ đề.';

  @override
  String shuffleSheetCreate(int count) {
    return 'Tạo $count mã đề';
  }

  @override
  String shuffleSheetAdd(int count) {
    return 'Thêm $count mã đề';
  }

  @override
  String shuffleSheetErrorCount(int max) {
    return 'Số mã đề từ 1 đến $max';
  }

  @override
  String shuffleSheetErrorCodeRange(int min, int max) {
    return 'Mã đề gồm 3 chữ số, từ $min đến $max';
  }

  @override
  String get shuffleSheetErrorCodeTaken => 'Bộ đề đã có mã trong khoảng này';

  @override
  String get shuffleLockTitle => 'Trộn đề và khoá bộ đề?';

  @override
  String get shuffleLockMessage =>
      'Sau khi trộn, câu hỏi và đáp án không sửa được nữa để đáp án của các mã đề luôn khớp. Muốn sửa, hãy nhân bản bộ đề.';

  @override
  String get shuffleLockConfirm => 'Trộn đề';

  @override
  String get shuffleLowDiversityTitle => 'Đề hơi ngắn so với số mã';

  @override
  String shuffleLowDiversityMessage(int questions, int count, int suggested) {
    return 'Đề chỉ có $questions câu nên $count mã đề sẽ khá giống nhau. Nên giảm còn $suggested mã hoặc thêm câu hỏi.';
  }

  @override
  String get shuffleLowDiversityFix => 'Sửa lại';

  @override
  String get shuffleLowDiversityContinue => 'Vẫn tạo';

  @override
  String get shuffleReshuffleTitle => 'Trộn lại toàn bộ?';

  @override
  String shuffleReshuffleMessage(int count) {
    return '$count mã đề hiện có sẽ bị xoá và tạo lại. Các PDF đã xuất trước đó sẽ không dùng được nữa.';
  }

  @override
  String get shuffleReshuffleConfirm => 'Trộn lại';

  @override
  String shuffleCreated(int count) {
    return 'Đã tạo $count mã đề';
  }

  @override
  String get shuffleFailed => 'Chưa trộn được đề. Hãy thử lại.';

  @override
  String get examSetActionReshuffle => 'Trộn lại toàn bộ';

  @override
  String get examSetActionReshufflePending => 'Có phiếu đang chờ chọn mã đề';

  @override
  String examSetActionReshuffleGraded(int count) {
    return 'Đã có $count bài được chấm';
  }

  @override
  String get variantListEmptyTitle => 'Chưa có mã đề';

  @override
  String get variantListEmptyMessage =>
      'Soạn đủ câu hỏi rồi chạm “Trộn đề” để tạo các mã đề.';

  @override
  String variantListCount(int count) {
    return '$count mã đề';
  }

  @override
  String variantListCode(int code) {
    return 'Mã đề $code';
  }

  @override
  String variantListDistribution(int a, int b, int c, int d) {
    return 'A: $a · B: $b · C: $c · D: $d';
  }

  @override
  String get variantListAdd => 'Thêm mã đề';

  @override
  String get variantListLoadFailed => 'Không tải được mã đề';

  @override
  String get variantTabList => 'Danh sách mã';

  @override
  String get variantTabAnswerTable => 'Bảng đáp án';

  @override
  String get variantLockedBanner => 'Bộ đề đã khoá sau khi trộn.';

  @override
  String variantCardQuestions(int count) {
    return '$count câu';
  }

  @override
  String get variantCardPreview => 'Xem trước';

  @override
  String variantCardSemantics(int code, int count, int a, int b, int c, int d) {
    return 'Mã đề $code, $count câu. A: $a, B: $b, C: $c, D: $d. Xem trước';
  }

  @override
  String variantSimilarGood(int first, int second, int percent) {
    return 'Hai mã giống nhau nhiều nhất: $first và $second, trùng $percent% đáp án. Mức tốt.';
  }

  @override
  String variantSimilarHigh(int first, int second, int percent) {
    return 'Hai mã giống nhau nhiều nhất: $first và $second, trùng $percent% đáp án. Mức cao, nên trộn lại.';
  }

  @override
  String get answerTableQuestionHeader => 'Câu';

  @override
  String answerTableRow(int number) {
    return 'Câu $number';
  }

  @override
  String get answerTableShare => 'Chia sẻ bảng đáp án';

  @override
  String get answerTableShareFailed =>
      'Không tạo được ảnh bảng đáp án. Thử lại.';

  @override
  String answerTableImageTitle(String title) {
    return 'Bảng đáp án – $title';
  }

  @override
  String answerTableImagePage(int page, int total) {
    return 'Trang $page/$total';
  }

  @override
  String get answerTableFileName => 'bang-dap-an';

  @override
  String variantPreviewOf(int count) {
    return '/ $count mã';
  }

  @override
  String get variantPreviewPrevious => 'Mã trước';

  @override
  String get variantPreviewNext => 'Mã sau';

  @override
  String get variantPreviewShowOriginal => 'Hiện câu gốc';

  @override
  String variantPreviewQuestion(int number) {
    return 'Câu $number';
  }

  @override
  String variantPreviewOriginal(int number) {
    return 'Câu $number gốc';
  }

  @override
  String get variantPreviewCorrect => 'Đáp án đúng';

  @override
  String get variantPreviewNotFound => 'Không tìm thấy mã đề';

  @override
  String get variantPreviewMismatch => 'Mã đề không khớp bộ đề';

  @override
  String variantPreviewMismatchMessage(int code) {
    return 'Dữ liệu đã lưu của mã $code không khớp câu hỏi hiện có. Hãy trộn lại bộ đề.';
  }

  @override
  String get settingsSectionPrinting => 'IN ẤN VÀ PHÂN LOẠI';

  @override
  String get printHeaderTitle => 'Thông tin in trên đề';

  @override
  String get printHeaderPreviewLabel => 'Xem trước phần đầu đề';

  @override
  String get printHeaderFieldDepartment => 'Sở / Phòng GD&ĐT';

  @override
  String get printHeaderFieldDepartmentHint => 'Ví dụ: Sở GD&ĐT [Tỉnh]';

  @override
  String get printHeaderFieldSchool => 'Tên trường';

  @override
  String get printHeaderFieldSchoolHint => 'Ví dụ: Trường THPT [Tên trường]';

  @override
  String get printHeaderFieldGroup => 'Tổ chuyên môn';

  @override
  String get printHeaderFieldGroupHint => 'Ví dụ: Tổ Toán – Tin';

  @override
  String get printHeaderFieldSchoolYear => 'Năm học';

  @override
  String get printHeaderFieldSchoolYearHint => 'Ví dụ: 2026–2027';

  @override
  String get printHeaderNote =>
      'Ô để trống sẽ không in lên đề. Kỳ kiểm tra, môn và lớp lấy từ từng bộ đề.';

  @override
  String get printHeaderSaved => 'Đã lưu';

  @override
  String get printHeaderSaveFailed =>
      'Không lưu được thông tin in trên đề. Hãy thử lại.';

  @override
  String get printHeaderLoadFailed => 'Không mở được thông tin in trên đề';

  @override
  String get printHeaderLoadFailedMessage =>
      'Hãy quay lại rồi mở lại màn hình này.';

  @override
  String get printHeaderSampleExamPeriod => 'Kiểm tra 15 phút';

  @override
  String get printHeaderSampleSubject => 'Toán';

  @override
  String examHeaderSubjectGrade(String subject, int grade) {
    return 'Môn: $subject – Lớp $grade';
  }

  @override
  String examHeaderSubject(String subject) {
    return 'Môn: $subject';
  }

  @override
  String examHeaderGrade(int grade) {
    return 'Lớp $grade';
  }

  @override
  String examHeaderSchoolYear(String year) {
    return 'Năm học $year';
  }

  @override
  String examHeaderDuration(String minutes) {
    return 'Thời gian: $minutes phút';
  }

  @override
  String get examHeaderStudent => 'Họ tên: ……………………… SBD: ………';

  @override
  String examHeaderVariantCode(int code) {
    return 'Mã đề $code';
  }

  @override
  String get examSetFieldExamPeriod => 'Kỳ kiểm tra';

  @override
  String get examSetFieldExamPeriodHint => 'Ví dụ: Kiểm tra giữa kỳ I';

  @override
  String examPaperQuestionLabel(int number) {
    return 'Câu $number.';
  }

  @override
  String examPaperPageCount(int count) {
    return '(Đề có $count trang)';
  }

  @override
  String examPaperFooter(int code, int page, int pages) {
    return 'Mã đề $code – Trang $page/$pages';
  }

  @override
  String get examPaperPartOne =>
      'PHẦN I. Câu trắc nghiệm nhiều phương án lựa chọn.';

  @override
  String examPaperPartOneGuide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Thí sinh trả lời từ câu 1 đến câu $count.',
      one: 'Thí sinh trả lời câu 1.',
    );
    return '$_temp0 Mỗi câu chỉ chọn một phương án.';
  }

  @override
  String get examPaperPartTwo => 'PHẦN II. Câu trắc nghiệm đúng sai.';

  @override
  String examPaperPartTwoGuide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Thí sinh trả lời từ câu 1 đến câu $count.',
      one: 'Thí sinh trả lời câu 1.',
    );
    return '$_temp0 Ở mỗi ý a), b), c), d) của mỗi câu, chọn đúng hoặc sai.';
  }

  @override
  String get examPaperPartThree => 'PHẦN III. Câu trắc nghiệm trả lời ngắn.';

  @override
  String examPaperPartThreeGuide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Thí sinh trả lời từ câu 1 đến câu $count.',
      one: 'Thí sinh trả lời câu 1.',
    );
    return '$_temp0 Ghi và tô đáp số vào phiếu trả lời.';
  }

  @override
  String get examPaperEnd => '----- HẾT -----';

  @override
  String get examPdfOpen => 'Xem PDF';

  @override
  String get examPdfFontSize => 'Cỡ chữ';

  @override
  String examPdfFontSizeValue(int size) {
    return '$size pt';
  }

  @override
  String get examPdfBuilding => 'Đang tạo PDF…';

  @override
  String get examPdfFailed => 'Không tạo được PDF đề';

  @override
  String get examPdfFailedMessage =>
      'Có ảnh minh hoạ không mở được hoặc dữ liệu đề bị lỗi. Hãy quay lại rồi thử lại.';

  @override
  String get shuffleReshufflePublishedTitle =>
      'Đề đã phát hành. Trộn lại toàn bộ?';

  @override
  String shuffleReshufflePublishedMessage(int count, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$count mã đề hiện có sẽ bị xoá và tạo lại. Bộ đề đã xuất PDF từ ngày $dateString: các bản đã in sẽ không chấm được nữa.';
  }

  @override
  String get variantListExport => 'Xuất PDF';

  @override
  String get exportSheetTitle => 'Xuất PDF';

  @override
  String get exportSheetCodes => 'Mã đề';

  @override
  String get exportSheetKind => 'Kiểu xuất';

  @override
  String get exportKindPerVariant => 'Mỗi mã một file';

  @override
  String get exportKindPerVariantHint => 'Đề + 1 trang phiếu trả lời có QR';

  @override
  String get exportKindCombined => 'Gộp để in';

  @override
  String get exportKindCombinedHint => 'Một file, mỗi mã lặp theo số bản';

  @override
  String get exportKindSheets => 'Chỉ phiếu trả lời';

  @override
  String get exportKindSheetsHint => 'Khi đề đã in sẵn hoặc chiếu lên bảng';

  @override
  String get exportCopies => 'Số bản mỗi mã';

  @override
  String get exportCopiesDecrease => 'Giảm';

  @override
  String get exportCopiesIncrease => 'Tăng';

  @override
  String exportCopiesRange(int max) {
    return 'Từ 1 đến $max bản';
  }

  @override
  String get exportInterleave => 'Xếp xen kẽ mã đề';

  @override
  String exportInterleaveHint(String sample) {
    return '$sample… để em ngồi cạnh khác mã';
  }

  @override
  String get exportAnswerKey => 'Kèm file đáp án cho giáo viên';

  @override
  String get exportNoCode => 'Chọn ít nhất một mã đề';

  @override
  String get exportCreate => 'Tạo file PDF';

  @override
  String get exportScreenTitle => 'Xuất PDF';

  @override
  String exportBuilding(int done, int total) {
    return 'Đang tạo $done/$total mã…';
  }

  @override
  String get exportSaving => 'Đang lưu file…';

  @override
  String get exportFailed => 'Không tạo được file PDF';

  @override
  String get exportRetry => 'Thử lại';

  @override
  String exportDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã tạo xong $count file',
      one: 'Đã tạo xong 1 file',
    );
    return '$_temp0';
  }

  @override
  String exportSummaryPerVariant(int codes) {
    return '$codes mã đề, mỗi mã một file';
  }

  @override
  String exportSummaryCombined(int codes, int copies) {
    return '$codes mã đề × $copies bản';
  }

  @override
  String exportSummaryCombinedInterleaved(int codes, int copies) {
    return '$codes mã đề × $copies bản, xếp xen kẽ';
  }

  @override
  String exportSummarySheets(int codes) {
    return 'Phiếu trả lời của $codes mã đề';
  }

  @override
  String exportFileCombined(int copies, int pages, String size) {
    return '$copies bản · $pages trang · $size';
  }

  @override
  String exportFilePages(int pages, String size) {
    return '$pages trang · $size';
  }

  @override
  String exportFileAnswerKey(int pages, int codes) {
    return '$pages trang · bảng đáp án $codes mã';
  }

  @override
  String exportSizeKb(String size) {
    return '$size KB';
  }

  @override
  String exportSizeMb(String size) {
    return '$size MB';
  }

  @override
  String exportOpenFile(String name) {
    return 'Mở $name';
  }

  @override
  String get exportPrintNote =>
      'Khi in, chọn tỷ lệ 100% và tắt “Vừa trang” để app chấm phiếu chính xác.';

  @override
  String get exportPrint => 'In ngay';

  @override
  String get exportShare => 'Chia sẻ';

  @override
  String get exportSave => 'Lưu vào máy';

  @override
  String exportSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã lưu $count file vào Download',
      one: 'Đã lưu 1 file vào Download',
    );
    return '$_temp0';
  }

  @override
  String get exportActionFailed => 'Không thực hiện được. Hãy thử lại.';

  @override
  String exportAnswerKeyTitle(String title) {
    return 'Đáp án – $title';
  }

  @override
  String exportAnswerKeyGrade(int grade) {
    return 'Lớp $grade';
  }

  @override
  String exportAnswerKeyCodes(int count) {
    return '$count mã đề';
  }

  @override
  String get exportAnswerKeyQuestion => 'Câu';

  @override
  String exportAnswerKeyFooter(int page, int pages) {
    return 'Trang $page/$pages';
  }

  @override
  String get examSetActionGrade => 'Chấm bài';

  @override
  String get gradingContinueLabel => 'TIẾP TỤC CHẤM';

  @override
  String gradingHeroMeta(String meta, int variants, int graded) {
    return '$meta · $variants mã đề · $graded bài đã chấm';
  }

  @override
  String gradingHeroMetaPlain(int variants, int graded) {
    return '$variants mã đề · $graded bài đã chấm';
  }

  @override
  String get gradingOpenCamera => 'Mở camera';

  @override
  String get gradingShuffledSets => 'Bộ đề đã trộn';

  @override
  String gradingSetMeta(String meta, int variants) {
    return '$meta · $variants mã';
  }

  @override
  String gradingSetMetaPlain(int variants) {
    return '$variants mã';
  }

  @override
  String gradingSetGraded(int count) {
    return '$count bài';
  }

  @override
  String gradingGradeSet(String title) {
    return 'Chấm $title';
  }

  @override
  String get gradingDraftsHint =>
      'Bộ đề nháp không hiện ở đây. Trộn đề để bắt đầu chấm.';

  @override
  String get gradingEmptyTitle => 'Chưa có bộ đề để chấm';

  @override
  String get gradingEmptyMessage =>
      'Trộn đề trong tab Bộ đề và in phiếu trả lời, rồi quay lại đây để chấm.';

  @override
  String get gradingEmptyAction => 'Mở Bộ đề';

  @override
  String scanSubtitle(int variants, int questions) {
    return '$variants mã đề · $questions câu';
  }

  @override
  String get scanClose => 'Đóng';

  @override
  String get scanTorchOn => 'Bật đèn flash';

  @override
  String get scanTorchOff => 'Tắt đèn flash';

  @override
  String get scanTorchShort => 'Bật đèn';

  @override
  String get scanManualCapture => 'Chụp thủ công';

  @override
  String scanGradedCount(int count) {
    return 'Đã chấm: $count';
  }

  @override
  String get scanHint =>
      'Tự chấm khi thấy đủ 4 góc · giữ điện thoại song song mặt giấy';

  @override
  String get scanStatusNoSheet => 'Đưa phiếu vào khung';

  @override
  String get scanStatusPartial => 'Đưa cả phiếu vào khung';

  @override
  String get scanStatusTooFar => 'Đưa máy lại gần phiếu';

  @override
  String get scanStatusTooDark => 'Quá tối, bật đèn flash?';

  @override
  String get scanStatusBlurry => 'Ảnh mờ, giữ máy yên để camera lấy nét';

  @override
  String get scanStatusHoldStill => 'Giữ yên…';

  @override
  String get scanStatusNextSheet => 'Đưa phiếu tiếp theo vào khung';

  @override
  String get scanStatusCapturing => 'Đang chấm…';

  @override
  String scanResultRead(String code) {
    return 'Đã đọc phiếu mã đề $code';
  }

  @override
  String scanRejectWrongExamSet(String title) {
    return 'Phiếu thuộc bộ đề \'$title\', không phải bộ đề đang chấm';
  }

  @override
  String get scanRejectWrongExamSetUnknown =>
      'Phiếu thuộc một bộ đề khác, không phải bộ đề đang chấm';

  @override
  String get scanRejectVariantNotFound =>
      'Mã đề trên phiếu không có trong bộ đề này. Phiếu không được chấm.';

  @override
  String get scanRejectQuestionCountMismatch =>
      'Số câu trên phiếu không khớp mã đề của bộ đề này. Phiếu không được chấm.';

  @override
  String get scanNoteVariantFromGrid => 'Đọc mã đề từ ô tô';

  @override
  String get scanCaptureFailed => 'Không chụp được ảnh. Hãy thử lại.';

  @override
  String get scanStopTitle => 'Dừng chấm?';

  @override
  String scanStopMessage(int count) {
    return 'Đã lưu $count bài.';
  }

  @override
  String get scanStopConfirm => 'Dừng';

  @override
  String get scanStopCancel => 'Chấm tiếp';

  @override
  String get scanPermissionTitle => 'Cần quyền camera để chấm bài';

  @override
  String get scanPermissionMessage =>
      'App chỉ dùng camera để đọc phiếu trả lời. Ảnh phiếu được lưu trên máy của bạn, không gửi đi đâu.';

  @override
  String get scanPermissionLater => 'Để sau';

  @override
  String get scanOpenSettings => 'Mở Cài đặt';

  @override
  String get scanUnavailableTitle => 'Không mở được camera';

  @override
  String get scanUnavailableMessage =>
      'Camera đang được ứng dụng khác dùng hoặc máy không có camera sau. Đóng ứng dụng đó rồi thử lại.';

  @override
  String get scanRetry => 'Thử lại';

  @override
  String get gradingLoadError => 'Không đọc được danh sách bộ đề';

  @override
  String scanResultMaxScore(String max) {
    return '/$max';
  }

  @override
  String scanResultScoreLabel(String score, String max) {
    return '$score trên $max điểm';
  }

  @override
  String scanResultCorrect(int correct, int total) {
    return '$correct/$total câu đúng';
  }

  @override
  String scanResultVariant(String code) {
    return 'Mã $code';
  }

  @override
  String scanResultStudent(String code) {
    return 'SBD $code';
  }

  @override
  String get scanResultStudentUnread => 'SBD chưa đọc được';

  @override
  String scanResultReviewCount(int count) {
    return '$count câu cần xem lại';
  }

  @override
  String get scanResultReviewSheet => 'Bài cần xem lại';

  @override
  String get scanResultSaved => 'Đã lưu · tự chuyển phiếu tiếp sau 2 giây';

  @override
  String get scanResultContinue => 'Tiếp tục';

  @override
  String get scanResultRepeated => 'Phiếu này vừa chấm xong, không lưu lại';

  @override
  String scanResultQuestionCorrect(int number) {
    return 'Câu $number: đúng';
  }

  @override
  String scanResultQuestionWrong(int number) {
    return 'Câu $number: sai';
  }

  @override
  String scanResultQuestionBlank(int number) {
    return 'Câu $number: bỏ trống';
  }

  @override
  String scanResultQuestionReview(int number) {
    return 'Câu $number: cần xem lại';
  }

  @override
  String get settingsSectionGrading => 'CHẤM BÀI';

  @override
  String get settingsGradingSound => 'Âm báo khi chấm xong';

  @override
  String get settingsGradingVibration => 'Rung';

  @override
  String questionListTabResultsCount(int count) {
    return 'Kết quả $count';
  }

  @override
  String get resultsSummaryCount => 'bài';

  @override
  String get resultsSummaryAverage => 'trung bình';

  @override
  String get resultsSummaryHighest => 'cao nhất';

  @override
  String get resultsSummaryLowest => 'thấp nhất';

  @override
  String resultsSummarySemantics(
    int count,
    String average,
    String highest,
    String lowest,
    int review,
  ) {
    return '$count bài · TB $average · Cao nhất $highest · Thấp nhất $lowest · $review bài cần xem lại';
  }

  @override
  String get resultsNoScore => '–';

  @override
  String resultsReviewBanner(int count) {
    return '$count bài cần xem lại trước khi xuất điểm.';
  }

  @override
  String get resultsReviewBannerAction => 'Xem';

  @override
  String get resultsSearchHint => 'Tìm SBD';

  @override
  String get resultsSearchLabel => 'Tìm số báo danh';

  @override
  String get resultsSortTooltip => 'Sắp xếp';

  @override
  String get resultsSortShortNewest => 'Mới chấm';

  @override
  String get resultsSortShortStudent => 'SBD';

  @override
  String get resultsSortShortScoreHigh => 'Điểm cao';

  @override
  String get resultsSortShortScoreLow => 'Điểm thấp';

  @override
  String get resultsSortNewest => 'Mới chấm trước';

  @override
  String get resultsSortStudent => 'SBD tăng dần';

  @override
  String get resultsSortScoreHigh => 'Điểm cao → thấp';

  @override
  String get resultsSortScoreLow => 'Điểm thấp → cao';

  @override
  String resultsFilterAll(int count) {
    return 'Tất cả $count';
  }

  @override
  String resultsFilterReview(int count) {
    return 'Cần xem lại $count';
  }

  @override
  String resultsFilterVariant(int code) {
    return 'Mã $code';
  }

  @override
  String get resultsStatusAuto => 'Tự động';

  @override
  String get resultsStatusReview => 'Cần xem lại';

  @override
  String get resultsStatusEdited => 'Đã sửa';

  @override
  String resultsRowStudent(String code) {
    return 'SBD $code';
  }

  @override
  String get resultsRowNoStudent => 'Chưa rõ SBD';

  @override
  String resultsRowMeta(int code, String time) {
    return 'Mã $code · $time';
  }

  @override
  String resultsRowSemantics(
    String student,
    int code,
    String score,
    String status,
  ) {
    return '$student, mã $code, $score điểm, $status';
  }

  @override
  String get resultsDelete => 'Xoá';

  @override
  String get resultsDeleted => 'Đã xoá 1 bài';

  @override
  String get resultsEmptyTitle => 'Chưa có bài nào được chấm';

  @override
  String get resultsEmptyMessage =>
      'Chụp phiếu trả lời của học sinh để chấm và xem điểm ở đây.';

  @override
  String get resultsStartGrading => 'Bắt đầu chấm';

  @override
  String get resultsNoMatchTitle => 'Không có bài phù hợp';

  @override
  String get resultsNoMatchMessage =>
      'Thử bỏ bộ lọc hoặc đổi số báo danh cần tìm.';

  @override
  String get resultsClearFilters => 'Bỏ lọc';

  @override
  String get resultsLoadFailed => 'Không tải được kết quả';

  @override
  String get resultsGradeMore => 'Chấm tiếp';

  @override
  String reviewSubtitle(int code, String status) {
    return 'Mã đề $code · $status';
  }

  @override
  String get reviewScoreLabel => 'Điểm';

  @override
  String reviewMaxScore(String max) {
    return '/$max';
  }

  @override
  String reviewScoreSemantics(String score, String max) {
    return 'Điểm $score trên $max';
  }

  @override
  String reviewScoreChangedSemantics(String old, String score, String max) {
    return 'Điểm cũ $old, điểm mới $score trên $max';
  }

  @override
  String reviewCorrectCount(int correct, int total) {
    return '$correct/$total câu đúng';
  }

  @override
  String get reviewStudentCode => 'Số báo danh';

  @override
  String get reviewStudentCodeFormat => 'Số báo danh gồm 6 chữ số';

  @override
  String reviewStudentCodeTaken(String code) {
    return 'SBD $code đã có trong bộ đề này';
  }

  @override
  String reviewNeedsReviewTitle(int count) {
    return 'Cần xem lại · $count câu';
  }

  @override
  String get reviewNeedsReviewHint =>
      'Máy chưa chắc ô nào được tô. Xem ảnh phiếu rồi chạm để chọn; chạm lại để bỏ trống.';

  @override
  String get reviewAllQuestions => 'Tất cả câu';

  @override
  String get reviewOtherQuestions => 'Các câu còn lại';

  @override
  String reviewQuestion(int number) {
    return 'Câu $number';
  }

  @override
  String reviewOptionSemantics(int number, String option) {
    return 'Câu $number, đáp án $option';
  }

  @override
  String get reviewOutcomeCorrect => 'Đúng';

  @override
  String get reviewOutcomeWrong => 'Sai';

  @override
  String get reviewOutcomeBlank => 'Bỏ trống';

  @override
  String get reviewOutcomeReview => 'Cần xem lại';

  @override
  String get reviewRestore => 'Khôi phục';

  @override
  String get reviewRestoreFull => 'Khôi phục kết quả máy';

  @override
  String get reviewSave => 'Lưu thay đổi';

  @override
  String get reviewConfirm => 'Xác nhận đúng';

  @override
  String get reviewDiscardMessage =>
      'Các câu đã sửa chưa được lưu. Nếu thoát bây giờ, thay đổi sẽ mất.';

  @override
  String get reviewZoom => 'Phóng to ảnh phiếu';

  @override
  String get reviewImageTitle => 'Ảnh phiếu';

  @override
  String get reviewNoImage => 'Không có ảnh phiếu';

  @override
  String get reviewLoadFailed => 'Không mở được bài này';

  @override
  String get reviewGoneMessage => 'Bài đã bị xoá hoặc bộ đề không còn.';

  @override
  String get examSetActionFixAnswer => 'Sửa đáp án đúng';

  @override
  String get answerFixTitle => 'Sửa đáp án đúng';

  @override
  String get answerFixIntro =>
      'Câu đánh số theo đề gốc. Đáp án mới tự đổi ở mọi mã đề và mọi bài đã chấm được chấm lại.';

  @override
  String answerFixQuestion(int number) {
    return 'Câu $number';
  }

  @override
  String answerFixCurrent(String letter) {
    return 'Đáp án $letter';
  }

  @override
  String get answerFixScoreAllShort => 'Cho điểm mọi bài';

  @override
  String answerFixSheetTitle(int number) {
    return 'Câu $number: chọn đáp án đúng';
  }

  @override
  String get answerFixCurrentMark => 'Đang dùng';

  @override
  String get answerFixScoreAll => 'Cho điểm câu này với mọi bài';

  @override
  String get answerFixScoreAllHint =>
      'Mọi bài được tính đúng câu này, kể cả bài bỏ trống';

  @override
  String answerFixConfirmTitle(int number, String from, String to) {
    return 'Đổi đáp án câu $number từ $from sang $to?';
  }

  @override
  String answerFixConfirmScoreAllTitle(int number) {
    return 'Cho điểm câu $number với mọi bài?';
  }

  @override
  String answerFixConfirmFromAllTitle(int number, String to) {
    return 'Đổi câu $number sang đáp án $to?';
  }

  @override
  String answerFixConfirmMessage(int variants, int graded) {
    return 'Đáp án sẽ đổi ở cả $variants mã đề. $graded bài đã chấm sẽ được chấm lại tự động; bài đã sửa tay giữ nguyên lựa chọn.';
  }

  @override
  String answerFixConfirmMessageNoSheets(int variants) {
    return 'Đáp án sẽ đổi ở cả $variants mã đề. Chưa có bài nào được chấm.';
  }

  @override
  String get answerFixConfirmRegrade => 'Chấm lại';

  @override
  String get answerFixConfirmChange => 'Đổi đáp án';

  @override
  String get answerFixProgress => 'Đang chấm lại các bài đã chấm…';

  @override
  String answerFixDone(int regraded, int changed) {
    return 'Đã chấm lại $regraded bài, $changed bài thay đổi điểm';
  }

  @override
  String answerFixDoneNoSheets(int number) {
    return 'Đã đổi đáp án câu $number';
  }

  @override
  String get answerFixFailed => 'Không đổi được đáp án. Hãy thử lại.';

  @override
  String get answerFixLoadFailed => 'Không mở được danh sách câu';

  @override
  String get answerFixNotLocked =>
      'Bộ đề chưa trộn: sửa đáp án ngay trong câu hỏi.';

  @override
  String get answerChangeLogTitle => 'Nhật ký đổi đáp án';

  @override
  String answerChangeLogEntry(int number, String from, String to) {
    return 'Câu $number: $from → $to';
  }

  @override
  String answerChangeLogDetail(String time, int regraded, int changed) {
    return '$time · chấm lại $regraded bài, $changed bài đổi điểm';
  }

  @override
  String answerChangeLogDetailNoSheets(String time) {
    return '$time · chưa có bài chấm';
  }

  @override
  String answerKeyScoreAllNote(String mark) {
    return '$mark Câu cho điểm mọi bài';
  }

  @override
  String get resultsExport => 'Xuất Excel';

  @override
  String get scoreExportTitle => 'Xuất điểm';

  @override
  String get scoreExportFormat => 'Định dạng';

  @override
  String get scoreExportXlsx => 'Excel (.xlsx)';

  @override
  String get scoreExportXlsxHint => 'Mở bằng Excel, Google Sheets';

  @override
  String get scoreExportCsv => 'CSV';

  @override
  String get scoreExportCsvHint => 'Cho phần mềm sổ điểm khác';

  @override
  String get scoreExportWithAnswers => 'Kèm đáp án từng câu';

  @override
  String scoreExportWithAnswersHint(int count) {
    return 'Thêm $count cột A–D của học sinh';
  }

  @override
  String get scoreExportSubmit => 'Xuất file';

  @override
  String scoreExportReviewWarning(int count) {
    return 'Còn $count bài cần xem lại. Vẫn xuất?';
  }

  @override
  String get scoreExportReviewConfirm => 'Vẫn xuất';

  @override
  String get scoreExportFailed => 'Không xuất được bảng điểm. Hãy thử lại.';

  @override
  String get scoreExportColumnIndex => 'STT';

  @override
  String get scoreExportColumnStudent => 'SBD';

  @override
  String get scoreExportColumnName => 'Họ tên';

  @override
  String get scoreExportColumnVariant => 'Mã đề';

  @override
  String get scoreExportColumnCorrect => 'Số câu đúng';

  @override
  String get scoreExportColumnScore => 'Điểm';

  @override
  String get scoreExportColumnStatus => 'Trạng thái';

  @override
  String get scoreExportColumnTime => 'Thời gian chấm';

  @override
  String scoreExportColumnQuestion(int number) {
    return 'Câu $number';
  }

  @override
  String get scoreExportMultiple => 'Nhiều';

  @override
  String get scoreExportSheetName => 'Bảng điểm';

  @override
  String get scoreExportFileSuffix => 'diem';

  @override
  String get scanFromGallery => 'Chấm từ ảnh';

  @override
  String get gradingFromGallery => 'Chấm từ ảnh trong thư viện';

  @override
  String get gradingPickSetTitle => 'Chọn bộ đề để chấm';

  @override
  String get galleryTitle => 'Chấm từ ảnh';

  @override
  String galleryProgress(int done, int total) {
    return 'Đang chấm $done/$total';
  }

  @override
  String get galleryCancel => 'Huỷ';

  @override
  String get galleryCancelling => 'Đang dừng sau ảnh này…';

  @override
  String gallerySummary(int succeeded, int failed) {
    return '$succeeded thành công · $failed lỗi';
  }

  @override
  String galleryCancelledNote(int done, int total) {
    return 'Đã dừng sau $done/$total ảnh. Các bài đã chấm vẫn được lưu.';
  }

  @override
  String galleryOverLimit(int max, int count) {
    return 'Mỗi lần chấm tối đa $max ảnh. $count ảnh chọn thêm không được chấm.';
  }

  @override
  String galleryItemTitle(int number) {
    return 'Ảnh $number';
  }

  @override
  String galleryItemScore(String score) {
    return '$score điểm';
  }

  @override
  String get galleryItemRepeated => 'Trùng với ảnh trước, không lưu lại';

  @override
  String get galleryItemFailed => 'Không mở hoặc không chấm được ảnh này';

  @override
  String get galleryItemDropped => 'Đã bỏ, giữ bài khác cùng SBD';

  @override
  String get galleryShowResults => 'Xem kết quả';

  @override
  String get galleryPickFailed =>
      'Không mở được thư viện ảnh. Kiểm tra quyền truy cập ảnh trong Cài đặt.';

  @override
  String galleryDuplicateTitle(int count) {
    return '$count SBD đã có bài';
  }

  @override
  String get galleryDuplicateMessage =>
      'Mỗi SBD dưới đây có nhiều hơn một bài. Chọn một cách cho tất cả:';

  @override
  String galleryDuplicateLine(String code, String earlier, String added) {
    return 'SBD $code: bài cũ $earlier · bài mới $added';
  }

  @override
  String get galleryDuplicateNone => '–';

  @override
  String get duplicateReplace => 'Thay bằng bài mới';

  @override
  String get duplicateKeepOld => 'Giữ bài cũ';

  @override
  String get duplicateKeepBoth => 'Lưu cả hai';

  @override
  String duplicateOneTitle(String code) {
    return 'SBD $code đã có bài';
  }

  @override
  String duplicateOneEarlier(String scores) {
    return 'Bài cũ: $scores điểm';
  }

  @override
  String duplicateOneAdded(String score) {
    return 'Bài mới: $score điểm · vừa chấm';
  }

  @override
  String get settingsSectionData => 'DỮ LIỆU';

  @override
  String get backupTitle => 'Sao lưu và khôi phục';

  @override
  String get backupLastTitle => 'Lần sao lưu gần nhất';

  @override
  String get backupLastNone => 'Chưa có';

  @override
  String backupLastDetail(DateTime date, String size, int sets, int sheets) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString · $size · $sets bộ đề, $sheets bài';
  }

  @override
  String get backupNow => 'Sao lưu ngay';

  @override
  String get backupFailed => 'Không sao lưu được. Hãy thử lại.';

  @override
  String backupMissingImages(int count) {
    return 'Đã sao lưu, nhưng $count ảnh không còn trên máy nên không có trong bản sao lưu.';
  }

  @override
  String backupReminderDays(int days, int count) {
    return 'Đã $days ngày chưa sao lưu và có $count bài mới được chấm.';
  }

  @override
  String backupReminderNever(int count) {
    return 'Chưa sao lưu lần nào và có $count bài đã chấm.';
  }

  @override
  String get restoreTitle => 'Khôi phục từ file';

  @override
  String get restoreHint =>
      'Chọn file .zip đã sao lưu. Dữ liệu hiện tại trên máy sẽ được thay thế.';

  @override
  String get restorePick => 'Chọn file sao lưu';

  @override
  String get restorePickOther => 'Chọn file khác';

  @override
  String get restoreReading => 'Đang đọc file…';

  @override
  String restoreFileDetail(int sets, int variants, int sheets, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$sets bộ đề · $variants mã đề · $sheets bài · $dateString';
  }

  @override
  String get restoreAction => 'Khôi phục';

  @override
  String get restoreConfirmTitle => 'Khôi phục từ bản sao lưu?';

  @override
  String restoreConfirmMessage(int sets, int sheets, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Dữ liệu hiện tại trên máy này ($sets bộ đề, $sheets bài) sẽ bị thay thế bằng bản sao lưu ngày $dateString.';
  }

  @override
  String get restoreInvalid => 'File không hợp lệ hoặc bị hỏng.';

  @override
  String get restoreTooNew =>
      'File sao lưu được tạo từ phiên bản app mới hơn. Hãy cập nhật app rồi thử lại.';

  @override
  String get restoreFailed =>
      'Không khôi phục được. Dữ liệu trên máy vẫn giữ nguyên.';

  @override
  String get restoreDone => 'Đã khôi phục dữ liệu từ bản sao lưu.';

  @override
  String get backupRemind => 'Nhắc sao lưu mỗi 14 ngày';

  @override
  String get backupRemindHint => 'Khi có bài chấm mới';

  @override
  String get backupLoadFailed => 'Không đọc được thông tin sao lưu.';

  @override
  String get backupRetry => 'Thử lại';

  @override
  String onboardingProgress(int current, int total) {
    return '$current/$total';
  }

  @override
  String get onboardingSkip => 'Bỏ qua';

  @override
  String get onboardingNext => 'Tiếp tục';

  @override
  String get onboardingComposeTitle => 'Soạn và trộn đề trong vài phút';

  @override
  String get onboardingComposeBody =>
      'Gõ hoặc dán câu hỏi, chọn đáp án đúng. App trộn thành nhiều mã đề, mỗi mã có sẵn bảng đáp án.';

  @override
  String get onboardingPrintTitle => 'In đề kèm phiếu trả lời';

  @override
  String get onboardingPrintBody =>
      'Xuất PDF đề cho từng mã kèm phiếu trả lời có mã QR, in ngay trên máy in của trường.';

  @override
  String get onboardingGradeTitle => 'Chấm cả lớp bằng camera';

  @override
  String get onboardingGradeBody =>
      'Đưa lần lượt từng phiếu vào khung. App tự đọc mã đề, số báo danh và cho điểm chỉ trong 1–2 giây mỗi bài.';

  @override
  String get onboardingTrySample => 'Dùng thử với bộ đề mẫu';

  @override
  String get onboardingCreateOwn => 'Tạo bộ đề của tôi';

  @override
  String get onboardingSampleFailed => 'Chưa tạo được bộ đề mẫu. Hãy thử lại.';

  @override
  String get sampleExamSetTitle => 'Bộ đề mẫu – Toán 10';

  @override
  String get examSetSampleLabel => 'Mẫu';

  @override
  String get examSetTrySample => 'Dùng thử bộ đề mẫu';

  @override
  String get sampleHintTitle => 'In phiếu mẫu rồi thử chấm';

  @override
  String sampleHintBody(int correct, int total) {
    return 'Phiếu đã tô sẵn $correct/$total câu đúng. In ra hoặc mở trên máy tính, rồi chấm bằng camera.';
  }

  @override
  String get sampleSheetScreenTitle => 'Phiếu mẫu đã tô';

  @override
  String sampleSheetScreenHint(
    String title,
    int correct,
    int total,
    String studentCode,
  ) {
    return 'Mở phiếu này trên màn hình máy tính hoặc in ra, rồi vào Chấm bài › $title. Kết quả đúng là $correct/$total câu, SBD $studentCode.';
  }

  @override
  String get sampleSheetPrint => 'In';

  @override
  String get sampleSheetShareAction => 'Chia sẻ';

  @override
  String get sampleSheetLoadError => 'Không dựng được phiếu mẫu.';

  @override
  String get sampleSheetMissing => 'Bộ đề mẫu đã bị xoá.';

  @override
  String sampleSheetFileName(String shortId) {
    return 'phieu-mau-$shortId.pdf';
  }

  @override
  String get settingsSectionHelp => 'HỖ TRỢ';

  @override
  String get settingsViewGuide => 'Xem hướng dẫn';

  @override
  String get sampleSheetMissingMessage =>
      'Có thể tạo lại bộ đề mẫu ở Cài đặt › Xem hướng dẫn.';

  @override
  String get sampleSheetLoadErrorMessage => 'Hãy thử lại sau giây lát.';

  @override
  String get sampleSheetRetry => 'Thử lại';

  @override
  String get settingsSectionDefaults => 'MẶC ĐỊNH CHO BỘ ĐỀ MỚI';

  @override
  String get settingsSectionAbout => 'VỀ APP';

  @override
  String get settingsDefaultMaxScore => 'Điểm tối đa';

  @override
  String get settingsDefaultRounding => 'Làm tròn điểm';

  @override
  String get settingsDefaultVariantCount => 'Số mã đề';

  @override
  String get settingsDefaultFontSize => 'Cỡ chữ trên đề';

  @override
  String get settingsDefaultsHint => 'Chỉ áp dụng cho bộ đề tạo sau khi đổi.';

  @override
  String settingsVariantCountRange(int max) {
    return 'Số mã đề từ 1 đến $max';
  }

  @override
  String get settingsGradingAutoAdvance => 'Tự chuyển phiếu tiếp sau 2 giây';

  @override
  String get settingsSendFeedback => 'Gửi góp ý';

  @override
  String get settingsRateApp => 'Đánh giá app';

  @override
  String get settingsPrivacyPolicy => 'Chính sách quyền riêng tư';

  @override
  String get settingsTerms => 'Điều khoản sử dụng';

  @override
  String settingsVersion(String version) {
    return '1001 bộ đề · phiên bản $version';
  }

  @override
  String settingsFeedbackSubject(String version) {
    return 'Góp ý 1001 bộ đề v$version';
  }

  @override
  String get settingsOpenFailed =>
      'Không mở được. Kiểm tra trình duyệt hoặc ứng dụng email trên máy.';

  @override
  String get settingsCrashReports => 'Gửi báo lỗi tự động';

  @override
  String get settingsCrashReportsHint =>
      'Chỉ gửi loại lỗi và model máy, không gửi dữ liệu học sinh';

  @override
  String get feedbackAttachLogTitle =>
      'Đính kèm nhật ký kỹ thuật (không chứa dữ liệu học sinh)?';

  @override
  String get feedbackAttachLogMessage =>
      'Nhật ký 7 ngày gần nhất chỉ có mã lỗi khi chấm phiếu, thời gian xử lý và model máy.';

  @override
  String get feedbackAttachLogYes => 'Có';

  @override
  String get feedbackAttachLogNo => 'Không';

  @override
  String feedbackLogBody(String email) {
    return 'Gửi tới: $email\n\nNội dung góp ý:\n';
  }

  @override
  String get devCrashDart => 'Gây crash thử (Dart)';

  @override
  String get devCrashNative => 'Gây crash thử (native)';

  @override
  String get devCrashUnavailable =>
      'Bản build chưa có SENTRY_DSN nên không gây crash native được.';

  @override
  String get settingsTagGroups => 'Nhóm tag và tag';

  @override
  String settingsTagGroupCount(int count) {
    return '$count nhóm';
  }

  @override
  String get tagGroupsTitle => 'Nhóm tag và tag';

  @override
  String get tagGroupsIntro =>
      'Gắn tag cho câu hỏi và bộ đề để lọc, sắp xếp và nhóm. Kéo thẻ để đổi thứ tự nhóm.';

  @override
  String get tagGroupAdd => 'Thêm nhóm tag';

  @override
  String get tagGroupNew => 'Nhóm tag mới';

  @override
  String tagGroupSummarySingle(int count) {
    return 'Chọn 1 tag · $count tag';
  }

  @override
  String tagGroupSummaryMultiple(int count) {
    return 'Chọn nhiều · $count tag';
  }

  @override
  String tagGroupEditTooltip(String name) {
    return 'Sửa nhóm $name';
  }

  @override
  String get tagGroupsEmptyTitle => 'Chưa có nhóm tag';

  @override
  String get tagGroupsEmptyMessage =>
      'Tạo nhóm như Khối lớp, Môn học, Chương để phân loại câu hỏi và bộ đề.';

  @override
  String get tagGroupsLoadFailed => 'Không tải được nhóm tag.';

  @override
  String get tagNewChip => 'Tag mới';

  @override
  String tagNewDialogTitle(String group) {
    return 'Tag mới trong $group';
  }

  @override
  String get tagNameLabel => 'Tên tag';

  @override
  String tagAdded(String name) {
    return 'Đã thêm tag $name';
  }

  @override
  String get tagGroupEditTitle => 'Sửa nhóm tag';

  @override
  String get tagGroupDelete => 'Xoá nhóm tag';

  @override
  String get tagGroupNameLabel => 'Tên nhóm';

  @override
  String get tagGroupColorLabel => 'Màu';

  @override
  String get tagColorBlue => 'Xanh dương';

  @override
  String get tagColorTeal => 'Xanh ngọc';

  @override
  String get tagColorPurple => 'Tím';

  @override
  String get tagColorAmber => 'Vàng đất';

  @override
  String get tagColorRose => 'Hồng';

  @override
  String get tagColorSlate => 'Xám';

  @override
  String get tagGroupSelectLabel => 'Mỗi câu hỏi / bộ đề được gắn';

  @override
  String get tagGroupSingle => 'Chỉ 1 tag';

  @override
  String get tagGroupMultiple => 'Nhiều tag';

  @override
  String get tagGroupUsedForLabel => 'Dùng cho';

  @override
  String get tagGroupForQuestions => 'Câu hỏi';

  @override
  String get tagGroupForExamSets => 'Bộ đề';

  @override
  String tagGroupTagsLabel(int count) {
    return 'Tag trong nhóm · $count';
  }

  @override
  String tagQuestionCount(int count) {
    return '$count câu';
  }

  @override
  String tagDragHandle(String name) {
    return 'Kéo $name';
  }

  @override
  String tagDelete(String name) {
    return 'Xoá tag $name';
  }

  @override
  String get tagAdd => 'Thêm tag';

  @override
  String get tagGroupNameRequired => 'Nhập tên nhóm';

  @override
  String get tagGroupNameTaken => 'Đã có nhóm tên này';

  @override
  String get tagNameRequired => 'Nhập tên tag';

  @override
  String get tagNameTaken => 'Nhóm đã có tag tên này';

  @override
  String tagGroupLimitReached(int max) {
    return 'Đã đủ $max nhóm tag. Xoá bớt nhóm không dùng để thêm nhóm mới.';
  }

  @override
  String tagLimitReached(int max) {
    return 'Mỗi nhóm có tối đa $max tag.';
  }

  @override
  String tagDeleteTitle(String name) {
    return 'Xoá tag $name?';
  }

  @override
  String tagDeleteMessageUsed(int questions, int examSets) {
    return '$questions câu hỏi và $examSets bộ đề đang dùng tag này sẽ mất tag. Câu hỏi và bộ đề vẫn được giữ nguyên.';
  }

  @override
  String get tagDeleteMessageUnused =>
      'Chưa có câu hỏi hay bộ đề nào dùng tag này (0 câu hỏi, 0 bộ đề).';

  @override
  String tagGroupDeleteTitle(String name) {
    return 'Xoá nhóm $name?';
  }

  @override
  String tagGroupDeleteMessageUsed(int tags, int questions, int examSets) {
    return '$tags tag của nhóm sẽ bị xoá và bỏ khỏi $questions câu hỏi và $examSets bộ đề. Câu hỏi và bộ đề vẫn được giữ nguyên.';
  }

  @override
  String tagGroupDeleteMessageUnused(int tags) {
    return '$tags tag của nhóm sẽ bị xoá. Chưa có câu hỏi hay bộ đề nào dùng các tag này (0 câu hỏi, 0 bộ đề).';
  }

  @override
  String get actionDelete => 'Xoá';

  @override
  String get tagGroupSingleWarningTitle => 'Đổi sang Chỉ 1 tag?';

  @override
  String tagGroupSingleWarningMessage(int questions, int examSets) {
    return '$questions câu hỏi và $examSets bộ đề đang có hơn 1 tag trong nhóm này. Giữ nguyên các mục đó, chỉ áp dụng cho lần gắn sau?';
  }

  @override
  String get tagGroupSingleWarningConfirm => 'Giữ nguyên, áp dụng sau';

  @override
  String tagGroupScopeInUseQuestions(int count) {
    return 'Tag của nhóm đang gắn trên $count câu hỏi. Bỏ tag khỏi các câu đó trước khi tắt.';
  }

  @override
  String tagGroupScopeInUseExamSets(int count) {
    return 'Tag của nhóm đang gắn trên $count bộ đề. Bỏ tag khỏi các bộ đề đó trước khi tắt.';
  }

  @override
  String get tagGroupDiscardMessage =>
      'Bạn chưa lưu nhóm tag. Nếu thoát bây giờ, các thay đổi sẽ mất.';

  @override
  String get tagGroupSaveFailed => 'Không lưu được nhóm tag. Hãy thử lại.';

  @override
  String tagGroupDeleted(String name) {
    return 'Đã xoá nhóm $name';
  }

  @override
  String get tagGroupsLoadFailedMessage => 'Hãy quay lại và mở lại màn hình.';

  @override
  String get tagGroupsRetry => 'Thử lại';

  @override
  String get tagPickerTitle => 'Gắn tag';

  @override
  String get tagPickerManage => 'Quản lý tag';

  @override
  String get tagPickerSearchHint => 'Tìm hoặc tạo tag mới';

  @override
  String get tagPickerSingle => 'Chọn 1 tag';

  @override
  String get tagPickerMultiple => 'Chọn nhiều';

  @override
  String tagPickerDone(int count) {
    return 'Xong · $count tag';
  }

  @override
  String tagPickerCreate(String name) {
    return 'Tạo tag ‘$name’ trong nhóm…';
  }

  @override
  String tagPickerChooseGroup(String name) {
    return 'Tạo tag ‘$name’ trong nhóm';
  }

  @override
  String tagPickerPartial(String name) {
    return '$name, có ở một số mục';
  }

  @override
  String tagPickerSelected(String name) {
    return '$name, đã chọn';
  }

  @override
  String get tagPickerNoMatch => 'Không có tag nào khớp';

  @override
  String get tagPickerEmpty =>
      'Chưa có nhóm tag nào dùng cho mục này. Mở Quản lý tag để tạo nhóm.';

  @override
  String get tagPickerCreateFailed => 'Không tạo được tag. Hãy thử lại.';

  @override
  String get tabQuestionBank => 'Kho câu hỏi';

  @override
  String get bankAddTooltip => 'Thêm câu hỏi';

  @override
  String get bankAddQuestion => 'Câu hỏi';

  @override
  String bankSearchHint(int count) {
    return 'Tìm trong $count câu hỏi';
  }

  @override
  String get bankFilter => 'Lọc';

  @override
  String bankFilterActive(int count) {
    return '$count bộ lọc đang bật';
  }

  @override
  String bankGroupChip(String name) {
    return 'Nhóm: $name';
  }

  @override
  String get bankGroupChipNone => 'Nhóm';

  @override
  String bankRemoveTag(String name) {
    return 'Bỏ tag $name';
  }

  @override
  String bankCount(int count) {
    return '$count câu';
  }

  @override
  String bankCountOfTotal(int total) {
    return '/ $total câu';
  }

  @override
  String get bankSortTooltip => 'Sắp xếp';

  @override
  String get bankSortRecent => 'Mới sửa';

  @override
  String get bankSortOldest => 'Cũ nhất';

  @override
  String get bankSortAz => 'A → Z';

  @override
  String get bankSortMostUsed => 'Dùng nhiều nhất';

  @override
  String get bankUntagged => 'Chưa gắn tag';

  @override
  String bankSectionCount(String name, int count) {
    return '$name, $count câu';
  }

  @override
  String bankAnswer(String letter) {
    return 'Đáp án $letter';
  }

  @override
  String get bankNoAnswer => 'Chưa chọn đáp án đúng';

  @override
  String bankUsedIn(int count) {
    return 'dùng trong $count bộ đề';
  }

  @override
  String get bankUnused => 'chưa dùng';

  @override
  String get bankEmptyTitle => 'Kho câu hỏi đang trống';

  @override
  String get bankEmptyMessage =>
      'Soạn câu hỏi để dùng lại cho nhiều đề, hoặc lưu câu từ các bộ đề bạn đã có.';

  @override
  String get bankCreateQuestion => 'Tạo câu hỏi';

  @override
  String get bankSaveFromExamSets => 'Lưu từ bộ đề có sẵn';

  @override
  String get bankComingSoon => 'Tính năng này có trong bản cập nhật tới.';

  @override
  String get bankNoMatchTitle => 'Không có câu nào khớp bộ lọc';

  @override
  String bankNoMatchFilters(String tags) {
    return 'Đang lọc: $tags';
  }

  @override
  String bankNoMatchSearch(String query) {
    return 'Không có câu nào chứa “$query”.';
  }

  @override
  String get bankClearFilters => 'Xoá bộ lọc';

  @override
  String get bankLoadError => 'Không mở được kho câu hỏi';

  @override
  String get bankLoadErrorMessage => 'Hãy đóng app rồi mở lại.';

  @override
  String get bankFilterTitle => 'Lọc, sắp xếp, nhóm';

  @override
  String get bankFilterClear => 'Xoá lọc';

  @override
  String get bankFilterRule =>
      'Trong một nhóm: câu có một trong các tag đã chọn. Giữa các nhóm: câu phải khớp tất cả nhóm.';

  @override
  String get bankSortLabel => 'Sắp xếp';

  @override
  String get bankGroupLabel => 'Nhóm theo';

  @override
  String get bankGroupNone => 'Không nhóm';

  @override
  String bankFilterApply(int count) {
    return 'Xem $count câu';
  }

  @override
  String bankSelectedCount(int count) {
    return 'Đã chọn $count câu';
  }

  @override
  String get bankSelectAll => 'Chọn tất cả';

  @override
  String get bankTagSelected => 'Gắn tag';

  @override
  String get bankDeleteSelected => 'Xoá';

  @override
  String bankDeleteTitle(int count) {
    return 'Xoá $count câu hỏi khỏi kho?';
  }

  @override
  String get bankDeleteMessage =>
      'Bộ đề đã dùng các câu này vẫn giữ nguyên bản sao của mình.';

  @override
  String get bankDeleteConfirm => 'Xoá';

  @override
  String bankDeleted(int count) {
    return 'Đã xoá $count câu hỏi';
  }

  @override
  String get bankActionFailed => 'Không lưu được thay đổi. Hãy thử lại.';

  @override
  String get bankSelectedLabel => 'Đã chọn';

  @override
  String get bankEditorNewTitle => 'Câu hỏi mới';

  @override
  String get bankEditorEditTitle => 'Sửa câu hỏi';

  @override
  String get bankEditorSave => 'Lưu';

  @override
  String get bankEditorSaveAndNext => 'Lưu, soạn tiếp';

  @override
  String get bankEditorSaveToBank => 'Lưu vào kho';

  @override
  String get bankEditorTags => 'Tag';

  @override
  String get bankEditorAddTag => 'Thêm tag';

  @override
  String get bankEditorSaved => 'Đã lưu vào kho';

  @override
  String get bankEditorIncomplete => 'Câu chưa hoàn chỉnh';

  @override
  String get bankEditorDuplicateTitle => 'Câu này đã có trong kho';

  @override
  String get bankEditorDuplicateMessage =>
      'Kho đã có một câu cùng nội dung và đáp án.';

  @override
  String get bankEditorDuplicateView => 'Xem câu đó';

  @override
  String get bankEditorDuplicateSaveAnyway => 'Vẫn lưu';

  @override
  String get bankEditorDuplicate => 'Nhân bản';

  @override
  String get bankEditorDuplicated => 'Đã nhân bản câu hỏi';

  @override
  String get bankEditorSaveBeforeDuplicate =>
      'Hãy lưu thay đổi trước khi nhân bản.';

  @override
  String get bankEditorMore => 'Thêm thao tác';

  @override
  String get bankEditorDiscardTitle => 'Bỏ thay đổi chưa lưu?';

  @override
  String get bankEditorDiscardMessage =>
      'Nội dung vừa nhập sẽ không được lưu vào kho.';

  @override
  String get bankEditorDiscardConfirm => 'Bỏ thay đổi';

  @override
  String get bankEditorKeepEditing => 'Soạn tiếp';

  @override
  String get bankEditorLoadFailed => 'Không mở được câu hỏi';

  @override
  String get bankEditorLoadFailedMessage =>
      'Câu này có thể đã bị xoá. Hãy quay lại kho câu hỏi.';

  @override
  String bankEditorUsedIn(int count) {
    return 'Đã dùng trong $count bộ đề – sửa ở đây không làm đổi các đề đó';
  }

  @override
  String get pickWrite => 'Soạn từng câu';

  @override
  String get pickTitle => 'Chọn từ kho câu hỏi';

  @override
  String get pickPaste => 'Dán nhiều câu cùng lúc';

  @override
  String get pickAlreadyAdded => 'Đã có trong đề này';

  @override
  String pickMatched(int count) {
    return '$count câu phù hợp';
  }

  @override
  String get pickRandom => 'Chọn ngẫu nhiên';

  @override
  String pickSelected(int count) {
    return 'Đã chọn $count';
  }

  @override
  String pickRemaining(int count) {
    return 'Còn $count chỗ trống';
  }

  @override
  String pickAdd(int count) {
    return 'Thêm $count câu vào đề';
  }

  @override
  String pickFull(int count) {
    return 'Bộ đề chỉ còn $count chỗ. Tăng số câu?';
  }

  @override
  String pickAdded(int count) {
    return 'Đã thêm $count câu từ kho';
  }

  @override
  String get pickRetry => 'Thử lại';

  @override
  String pickCapacity(int count) {
    return 'còn $count chỗ';
  }

  @override
  String get saveAllToBank => 'Lưu cả bộ đề vào kho';

  @override
  String saveBankTitle(int count) {
    return 'Lưu $count câu vào kho';
  }

  @override
  String saveBankFrom(String title) {
    return 'Từ bộ đề “$title”';
  }

  @override
  String saveBankTags(int count) {
    return 'Gắn tag cho cả $count câu';
  }

  @override
  String get saveBankHint =>
      'Lấy sẵn từ tag của bộ đề. Có thể sửa tag từng câu sau trong kho.';

  @override
  String saveBankDuplicates(int count) {
    return '$count câu đã có trong kho';
  }

  @override
  String get saveBankSkip => 'Bỏ qua câu trùng';

  @override
  String saveBankOnly(int count) {
    return 'Chỉ lưu $count câu mới';
  }

  @override
  String get saveBankAgain => 'Vẫn lưu thành câu mới';

  @override
  String saveBankButton(int count) {
    return 'Lưu $count câu';
  }

  @override
  String saveBankDone(int count) {
    return 'Đã lưu $count câu vào kho';
  }

  @override
  String get saveBankView => 'Xem';

  @override
  String get saveBankRecent => 'Vừa lưu vào kho';

  @override
  String get examTagHint => 'Dùng để lọc, sắp xếp và nhóm danh sách bộ đề';

  @override
  String examSuggestTag(String name) {
    return 'Gắn tag $name?';
  }

  @override
  String get examSortNewest => 'Mới tạo';

  @override
  String get examSortGraded => 'Nhiều bài chấm nhất';

  @override
  String examUntagged(String name) {
    return 'Chưa gắn $name';
  }

  @override
  String examMoreTags(int count) {
    return '+$count';
  }

  @override
  String examFilterApply(int count) {
    return 'Xem $count bộ đề';
  }

  @override
  String get examFilterRule =>
      'Trong một nhóm, bộ đề cần có một trong các tag đã chọn. Giữa các nhóm, bộ đề phải khớp tất cả nhóm.';

  @override
  String get examSubjectGroup => 'Môn học';

  @override
  String examSectionCount(String name, int count) {
    return '$name, $count bộ đề';
  }

  @override
  String get wordImportTitle => 'Nhập từ file Word';

  @override
  String get wordChoose => 'Chọn file Word';

  @override
  String get wordChooseHint =>
      'Chọn file .docx có câu hỏi và 4 đáp án A–D. App nhận dấu *, gạch chân, chữ đỏ, in đậm, dòng Đáp án hoặc bảng đáp án cuối file.';

  @override
  String get wordReading => 'Đang đọc file Word…';

  @override
  String get wordWrongType =>
      'File không phải tài liệu Word .docx. Hãy lưu lại dưới dạng .docx rồi chọn lại.';

  @override
  String get wordDamaged =>
      'File Word bị lỗi hoặc không đọc được. Hãy mở và lưu lại bằng Word rồi thử lại.';

  @override
  String get wordTooLarge =>
      'File Word quá lớn. Hãy chia thành file nhỏ hơn (tối đa 32 MB).';

  @override
  String get wordReadFailed =>
      'Chưa đọc được file Word. Hãy kiểm tra file rồi chọn lại.';

  @override
  String get wordNothingFound =>
      'Không tìm thấy câu hỏi. Hãy kiểm tra cách viết Câu 1, A., B., C., D. trong file.';

  @override
  String get wordUnsupportedEquation => 'Chứa công thức Equation — chưa hỗ trợ';

  @override
  String get wordUnsupportedImage =>
      'Ảnh nhúng chưa đọc được đầy đủ — cần kiểm tra file gốc';

  @override
  String get classesTitle => 'Lớp học';

  @override
  String get classNew => 'Lớp mới';

  @override
  String get className => 'Tên lớp';

  @override
  String get classAdd => 'Thêm học sinh';

  @override
  String get classImport => 'Nhập từ Excel';

  @override
  String get classEmpty => 'Chưa có lớp học';

  @override
  String get classImportFailed =>
      'Không đọc được danh sách. Chọn tệp .xlsx có cột SBD và Họ tên.';

  @override
  String get classDuplicate => 'Trùng SBD';

  @override
  String get classInvalid => 'Kiểm tra SBD và họ tên';

  @override
  String get classReassignTitle => 'Gán lại điểm?';

  @override
  String classReassignMessage(int count) {
    return 'Thay đổi danh sách sẽ đổi hoặc bỏ liên kết học sinh của $count bài đã chấm theo SBD. Điểm cũ có thể được gán cho học sinh khác. Bạn có chắc muốn tiếp tục?';
  }

  @override
  String get classReassignConfirm => 'Gán lại';

  @override
  String get classConflict =>
      'Các lớp cùng bộ đề có SBD trùng nhau. Hãy kiểm tra lại danh sách.';

  @override
  String get classOutside => 'SBD không có trong danh sách lớp';

  @override
  String get classAbsent => 'Chưa có bài';

  @override
  String get classDone => 'Xong';

  @override
  String classSize(int count) {
    return '$count học sinh';
  }

  @override
  String classMissing(int count) {
    return 'Chưa có bài: $count em';
  }

  @override
  String get statsTitle => 'Thống kê';

  @override
  String get statsList => 'Danh sách';

  @override
  String statsDistribution(int count) {
    return 'Phân bố điểm · $count bài';
  }

  @override
  String statsReview(int count) {
    return 'Chưa tính $count bài cần xem lại.';
  }

  @override
  String statsIncomplete(int count) {
    return 'Chưa tính $count bài thiếu dữ liệu.';
  }

  @override
  String get statsEmpty => 'Chưa có bài đủ dữ liệu để thống kê.';

  @override
  String get statsHardest => 'Câu khó nhất';

  @override
  String get statsOriginal => 'Theo thứ tự đề gốc';

  @override
  String get statsAverage => 'Điểm trung bình theo mã đề';

  @override
  String statsCode(int code, String score) {
    return 'Mã đề $code · TB $score';
  }

  @override
  String statsRate(int number, int percent) {
    return 'Câu $number (đề gốc) · $percent% đúng';
  }

  @override
  String statsMissingOption(String letter) {
    return 'Thiếu nội dung phương án $letter';
  }

  @override
  String statsWrong(String letter, String content) {
    return 'Đáp án sai được chọn nhiều nhất · $letter. $content';
  }

  @override
  String statsChoice(String letter, int percent) {
    return '$letter · $percent%';
  }

  @override
  String statsBar(String score, int count) {
    return '$score điểm · $count bài';
  }

  @override
  String get statsShareError =>
      'Không chia sẻ được ảnh thống kê. Vui lòng thử lại.';

  @override
  String get questionTypeLabel => 'Loại câu hỏi';

  @override
  String get questionTypeMcq4 => '4 đáp án';

  @override
  String get questionTypeTrueFalse => 'Đúng/Sai';

  @override
  String get statementTrue => 'Đúng';

  @override
  String get statementFalse => 'Sai';

  @override
  String get statementsLabel => 'Các ý';

  @override
  String get statementsHelp => 'chọn Đúng hoặc Sai cho từng ý';

  @override
  String statementLabel(String letter) {
    return 'Ý $letter';
  }

  @override
  String statementHint(String letter) {
    return 'Nhập ý $letter';
  }

  @override
  String statementVerdictLabel(String letter) {
    return 'Ý $letter đúng hay sai';
  }

  @override
  String get statementMissingVerdict => 'Chưa chọn Đúng hoặc Sai';

  @override
  String statementDuplicate(String letter, String other) {
    return 'Ý $letter trùng với ý $other';
  }

  @override
  String statementAddImage(String letter) {
    return 'Thêm ảnh cho ý $letter';
  }

  @override
  String statementImage(String letter) {
    return 'Ảnh minh hoạ ý $letter';
  }

  @override
  String statementFormulaError(String letter) {
    return 'Sai công thức ở ý $letter';
  }

  @override
  String get statementLockOrder => 'Giữ thứ tự các ý';

  @override
  String statementsMissing(String letters) {
    return 'Thiếu ý $letters';
  }

  @override
  String statementsUndecided(String letters) {
    return 'Chưa chọn Đúng/Sai ở ý $letters';
  }

  @override
  String get bankDraftRestored => 'Đã mở lại câu đang soạn dở';

  @override
  String get pickWrongType => 'Bộ đề 4 đáp án không dùng được loại câu này';

  @override
  String get bankDraftUnreadableTitle => 'Không đọc được câu đang soạn dở';

  @override
  String get bankDraftUnreadableMessage =>
      'Phần soạn dở vẫn còn trong máy nhưng không mở được. Bỏ phần này để soạn tiếp. Các câu đã lưu trong kho không đổi.';

  @override
  String get bankDraftDiscard => 'Bỏ phần soạn dở';

  @override
  String get questionTypeShortAnswer => 'Trả lời ngắn';

  @override
  String get questionTypeChangeTitle => 'Đổi loại câu hỏi?';

  @override
  String get questionTypeChangeLosesOptions =>
      'Các đáp án (hoặc ý) đã nhập và ảnh của chúng sẽ bị bỏ. Nội dung câu hỏi vẫn giữ.';

  @override
  String get questionTypeChangeLosesShort =>
      'Các đáp số đã nhập sẽ bị bỏ. Nội dung câu hỏi vẫn giữ.';

  @override
  String get questionTypeChangeConfirm => 'Đổi loại';

  @override
  String get shortAnswerLabel => 'Đáp số';

  @override
  String get shortAnswerHelp => 'Mỗi ô là một cách viết được chấm đúng.';

  @override
  String get shortAnswerHint => 'Ví dụ 0,5';

  @override
  String shortAnswerField(int number) {
    return 'Đáp số, cách viết $number';
  }

  @override
  String get shortAnswerInvalid =>
      'Đáp số tối đa 4 ký tự: chữ số, có thể có dấu trừ ở đầu và một dấu phẩy giữa hai chữ số. Ví dụ: 12; 0,5; -1,5';

  @override
  String get shortAnswerRepeated => 'Cách viết này đã có ở trên';

  @override
  String get shortAnswerSuggestions =>
      'Cách viết khác cùng giá trị, chạm để chấp nhận:';

  @override
  String shortAnswerAccept(String answer) {
    return 'Chấp nhận $answer';
  }

  @override
  String get shortAnswerAdd => 'Thêm cách viết';

  @override
  String shortAnswerRemove(int number) {
    return 'Xoá cách viết $number';
  }

  @override
  String get shortAnswerOr => ' hoặc ';

  @override
  String shortAnswerSummary(String answers) {
    return 'Đáp số: $answers';
  }

  @override
  String get shortAnswerMissing => 'Chưa có đáp số';

  @override
  String get shortAnswerNotAccepted => 'Đáp số chưa hợp lệ';

  @override
  String get threePartsNotGraded =>
      'Chưa chấm được bộ đề 3 phần. Bài này chưa được lưu.';

  @override
  String get threePartsNotYetTitle => 'Chưa chấm được bộ đề 3 phần';

  @override
  String get threePartsNotYetMessage =>
      'Phiên bản này soạn, trộn và in được bộ đề 3 phần. Chấm bài sẽ có ở bản cập nhật sau.';

  @override
  String get examSetFieldKind => 'Loại bộ đề';

  @override
  String get examSetKindLocked =>
      'Chỉ đổi được loại khi bộ đề chưa có câu hỏi.';

  @override
  String examPartTitle(String numeral, String type) {
    return 'Phần $numeral · $type';
  }

  @override
  String get examPartCountField => 'Số câu';

  @override
  String get examPartPointsField => 'Điểm mỗi câu';

  @override
  String get examPartMaxPointsField => 'Điểm tối đa mỗi câu';

  @override
  String examPartCountHint(int max) {
    return 'Tối đa $max câu';
  }

  @override
  String get examPartCountRequired => 'Nhập số câu, 0 nếu không dùng phần này';

  @override
  String get examPartPointsInvalid =>
      'Nhập từ 0,01 đến 100, tối đa 2 chữ số sau dấu phẩy';

  @override
  String get examPartsEmpty => 'Bộ đề phải có ít nhất 1 câu.';

  @override
  String get examPartsTooManyPoints => 'Tổng điểm không được quá 100.';

  @override
  String examPartsTotal(int count, String score) {
    return 'Tổng: $count câu · $score điểm';
  }

  @override
  String get examPartsTotalUnknown => 'Tổng: sửa các ô báo lỗi để tính';

  @override
  String examPartsTrimTitle(int count) {
    return 'Xoá $count câu thừa?';
  }

  @override
  String examPartsTrimLine(
    String numeral,
    int written,
    int keep,
    String removed,
  ) {
    return 'Phần $numeral: đã soạn $written câu, giảm còn $keep sẽ xoá $removed.';
  }

  @override
  String examPartsTrimOne(int number) {
    return 'câu $number';
  }

  @override
  String examPartsTrimRange(int first, int last) {
    return 'câu $first đến câu $last';
  }

  @override
  String examPartProgress(int written, int planned, String points) {
    return '$written/$planned câu · $points điểm mỗi câu';
  }

  @override
  String examPartProgressMax(int written, int planned, String points) {
    return '$written/$planned câu · tối đa $points điểm mỗi câu';
  }

  @override
  String examPartWritten(int written) {
    return '$written câu đã soạn';
  }

  @override
  String get examPartUnused => 'Không dùng phần này';

  @override
  String examPartAdd(String numeral) {
    return 'Thêm câu Phần $numeral';
  }

  @override
  String examPartQuestion(String numeral, int number) {
    return 'Phần $numeral, câu $number';
  }

  @override
  String examPartGoToQuestion(String numeral, int number) {
    return 'Đi tới Phần $numeral, câu $number';
  }

  @override
  String examPartDragHandle(String numeral, int number) {
    return 'Kéo để sắp xếp Phần $numeral, câu $number';
  }

  @override
  String examPartDeleteAction(String numeral, int number) {
    return 'Xoá Phần $numeral, câu $number';
  }

  @override
  String examPartDeleted(String numeral, int number) {
    return 'Đã xoá câu $number Phần $numeral';
  }

  @override
  String examPartOverPlanned(String numeral, int written, int planned) {
    return 'Phần $numeral có $written câu, nhiều hơn số câu đã đặt ($planned). Xoá bớt hoặc tăng số câu.';
  }

  @override
  String examPartFull(String numeral, int count) {
    return 'Phần $numeral đã đủ $count câu.';
  }

  @override
  String examPartNotUsed(String numeral) {
    return 'Bộ đề này không dùng Phần $numeral.';
  }

  @override
  String examPartRoom(String numeral, int count) {
    return 'Phần $numeral còn $count';
  }

  @override
  String pastePartNoRoomMessage(int room) {
    return 'Phần I còn $room chỗ. Chỉ thêm $room câu đầu? Muốn thêm hết, hãy tăng số câu Phần I trong Sửa thông tin.';
  }

  @override
  String get pastePartFullMessage =>
      'Phần I đã đủ câu. Muốn thêm, hãy tăng số câu Phần I trong Sửa thông tin.';

  @override
  String examSetProgressThreeParts(String progress) {
    return '3 phần · $progress';
  }

  @override
  String pickPartFull(String numeral, int count) {
    return 'Phần $numeral chỉ còn $count chỗ. Tăng số câu trong Sửa thông tin nếu cần thêm.';
  }

  @override
  String get threePartsNotFixedTitle => 'Chưa sửa được đáp án bộ đề 3 phần';

  @override
  String get threePartsNotFixedMessage =>
      'Sửa đáp án đúng của bộ đề 3 phần đã trộn sẽ có ở bản cập nhật sau. Muốn sửa ngay, hãy nhân bản bộ đề rồi trộn lại.';

  @override
  String get gradingThreePartsHint =>
      'Bộ đề 3 phần chưa chấm được ở phiên bản này nên không có trong danh sách.';

  @override
  String examPartsMissing(String parts) {
    return 'Còn thiếu: $parts.';
  }

  @override
  String examPartQuestions(String numeral, int count) {
    return 'Phần $numeral $count câu';
  }

  @override
  String examPartsMissingAndIncomplete(String parts, int incomplete) {
    return 'Còn thiếu: $parts. Ngoài ra còn $incomplete câu chưa hoàn chỉnh.';
  }

  @override
  String examPartName(String numeral) {
    return 'Phần $numeral';
  }

  @override
  String get shuffleSheetShuffleStatements => 'Đảo thứ tự đáp án và các ý';

  @override
  String get statementTrueShort => 'Đ';

  @override
  String get statementFalseShort => 'S';

  @override
  String get answerTableVerdictsNote =>
      'Phần II: Đ là Đúng, S là Sai, theo thứ tự ý a, b, c, d đã in ở từng mã.';

  @override
  String variantCardPartCount(String numeral, int count) {
    return '$numeral: $count';
  }

  @override
  String variantCardPartsSemantics(int code, int count, String parts) {
    return 'Mã đề $code, $count câu. $parts. Xem trước';
  }
}
