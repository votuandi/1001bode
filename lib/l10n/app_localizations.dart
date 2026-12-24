import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('vi')];

  /// No description provided for @passageTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Đoạn dẫn và câu đầu không vừa một trang. Hãy nhân bản bộ đề và rút ngắn nội dung.'**
  String get passageTooLong;

  /// No description provided for @addQuestionGroup.
  ///
  /// In vi, this message translates to:
  /// **'Thêm nhóm câu'**
  String get addQuestionGroup;

  /// No description provided for @questionPassage.
  ///
  /// In vi, this message translates to:
  /// **'Đoạn dẫn'**
  String get questionPassage;

  /// No description provided for @groupCountHint.
  ///
  /// In vi, this message translates to:
  /// **'Từ 2 đến {limit} câu'**
  String groupCountHint(int limit);

  /// No description provided for @groupCount.
  ///
  /// In vi, this message translates to:
  /// **'Số câu trong nhóm'**
  String get groupCount;

  /// No description provided for @shuffleWithinGroup.
  ///
  /// In vi, this message translates to:
  /// **'Trộn câu trong nhóm'**
  String get shuffleWithinGroup;

  /// No description provided for @createQuestionGroup.
  ///
  /// In vi, this message translates to:
  /// **'Tạo nhóm'**
  String get createQuestionGroup;

  /// No description provided for @groupInstruction.
  ///
  /// In vi, this message translates to:
  /// **'Đọc đoạn văn sau và trả lời từ câu {first} đến câu {last}'**
  String groupInstruction(int first, int last);

  /// No description provided for @questionFormulaError.
  ///
  /// In vi, this message translates to:
  /// **'Sai công thức trong câu hỏi'**
  String get questionFormulaError;

  /// No description provided for @optionFormulaError.
  ///
  /// In vi, this message translates to:
  /// **'Sai công thức ở đáp án {letter}'**
  String optionFormulaError(String letter);

  /// No description provided for @formulaError.
  ///
  /// In vi, this message translates to:
  /// **'Công thức chưa đúng cú pháp'**
  String get formulaError;

  /// No description provided for @formulaFractionSymbol.
  ///
  /// In vi, this message translates to:
  /// **'½'**
  String get formulaFractionSymbol;

  /// No description provided for @formulaFraction.
  ///
  /// In vi, this message translates to:
  /// **'Phân số'**
  String get formulaFraction;

  /// No description provided for @formulaRootSymbol.
  ///
  /// In vi, this message translates to:
  /// **'√'**
  String get formulaRootSymbol;

  /// No description provided for @formulaRoot.
  ///
  /// In vi, this message translates to:
  /// **'Căn bậc hai'**
  String get formulaRoot;

  /// No description provided for @formulaPowerSymbol.
  ///
  /// In vi, this message translates to:
  /// **'x²'**
  String get formulaPowerSymbol;

  /// No description provided for @formulaPower.
  ///
  /// In vi, this message translates to:
  /// **'Số mũ'**
  String get formulaPower;

  /// No description provided for @formulaIndexSymbol.
  ///
  /// In vi, this message translates to:
  /// **'x₂'**
  String get formulaIndexSymbol;

  /// No description provided for @formulaIndex.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ số dưới'**
  String get formulaIndex;

  /// No description provided for @formulaDegreeSymbol.
  ///
  /// In vi, this message translates to:
  /// **'°'**
  String get formulaDegreeSymbol;

  /// No description provided for @formulaDegree.
  ///
  /// In vi, this message translates to:
  /// **'Độ'**
  String get formulaDegree;

  /// No description provided for @formulaPiSymbol.
  ///
  /// In vi, this message translates to:
  /// **'π'**
  String get formulaPiSymbol;

  /// No description provided for @formulaPi.
  ///
  /// In vi, this message translates to:
  /// **'Số pi'**
  String get formulaPi;

  /// No description provided for @formulaVectorSymbol.
  ///
  /// In vi, this message translates to:
  /// **'→'**
  String get formulaVectorSymbol;

  /// No description provided for @formulaVector.
  ///
  /// In vi, this message translates to:
  /// **'Vectơ'**
  String get formulaVector;

  /// Tên ứng dụng hiển thị trên màn hình chào và thanh tiêu đề
  ///
  /// In vi, this message translates to:
  /// **'1001 bộ đề'**
  String get appTitle;

  /// Chú thích nút mở menu dev ở bản debug
  ///
  /// In vi, this message translates to:
  /// **'Menu dev'**
  String get devMenuTooltip;

  /// Tiêu đề màn hình dev kiểm tra phát hiện marker ArUco
  ///
  /// In vi, this message translates to:
  /// **'OpenCV check'**
  String get opencvCheckTitle;

  /// Nhãn nút chọn ảnh từ thư viện để kiểm tra ArUco
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh'**
  String get opencvPickImage;

  /// Gợi ý khi chưa chọn ảnh trên màn hình OpenCV check
  ///
  /// In vi, this message translates to:
  /// **'Chọn một ảnh chụp phiếu có 4 marker ArUco để kiểm tra nhận dạng.'**
  String get opencvEmptyHint;

  /// Thông báo trạng thái đang chạy OpenCV trong isolate
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý ảnh trong isolate…'**
  String get opencvProcessing;

  /// Thông báo khi ảnh không chứa marker ArUco nào
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy marker'**
  String get opencvNoMarkersFound;

  /// Thông báo lỗi khi giải mã hoặc xử lý ảnh thất bại
  ///
  /// In vi, this message translates to:
  /// **'Không thể xử lý ảnh đã chọn. Hãy thử ảnh khác.'**
  String get opencvProcessError;

  /// Tóm tắt số lượng và danh sách ID marker phát hiện được
  ///
  /// In vi, this message translates to:
  /// **'Phát hiện {count} marker: {ids}'**
  String opencvMarkersDetected(int count, String ids);

  /// Dòng thống kê thời gian xử lý và kích thước ảnh dưới ảnh kết quả
  ///
  /// In vi, this message translates to:
  /// **'Thời gian xử lý: {elapsedMs} ms · Kích thước: {width} × {height} px'**
  String opencvStatsSummary(int elapsedMs, int width, int height);

  /// Tiêu đề màn hình dev vẽ SheetLayout và mục trong menu dev
  ///
  /// In vi, this message translates to:
  /// **'Xem layout phiếu'**
  String get sheetLayoutPreviewTitle;

  /// Nhãn ô nhập số câu trên màn hình xem layout phiếu
  ///
  /// In vi, this message translates to:
  /// **'Số câu'**
  String get sheetLayoutQuestionCountLabel;

  /// Lỗi khi nhập số câu vượt giới hạn một phiếu
  ///
  /// In vi, this message translates to:
  /// **'Tối đa {max} câu mỗi phiếu'**
  String sheetLayoutTooManyQuestions(int max);

  /// Lỗi khi nhập số câu nhỏ hơn giới hạn dưới hoặc không phải số
  ///
  /// In vi, this message translates to:
  /// **'Phiếu cần ít nhất {min} câu'**
  String sheetLayoutTooFewQuestions(int min);

  /// Lỗi khi phiên bản layout phiếu không được hỗ trợ
  ///
  /// In vi, this message translates to:
  /// **'Không hỗ trợ phiên bản phiếu {version}'**
  String sheetLayoutUnsupportedVersion(int version);

  /// Tóm tắt layout đang xem
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản {version} · {blocks} khối trả lời · {bubbles} ô tròn'**
  String sheetLayoutSummary(int version, int blocks, int bubbles);

  /// Màn dev xem layout, in phiếu mẫu: phiếu chỉ có câu A–D
  ///
  /// In vi, this message translates to:
  /// **'4 đáp án'**
  String get sheetKindFourOptions;

  /// Màn dev xem layout, in phiếu mẫu: phiếu phần I, II, III
  ///
  /// In vi, this message translates to:
  /// **'3 phần'**
  String get sheetKindThreeParts;

  /// Nhãn ô nhập số câu của một phần trên phiếu 3 phần
  ///
  /// In vi, this message translates to:
  /// **'Phần {numeral}'**
  String sheetPartCountLabel(String numeral);

  /// Lỗi khi một phần của phiếu 3 phần vượt giới hạn
  ///
  /// In vi, this message translates to:
  /// **'Phần {numeral} tối đa {max} câu'**
  String sheetPartTooManyQuestions(String numeral, int max);

  /// Tóm tắt layout 3 phần đang xem
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản {version} · {parts} phần · {bubbles} ô tròn'**
  String sheetPartsSummary(int version, int parts, int bubbles);

  /// Tiêu đề màn hình dev tạo PDF phiếu trả lời mẫu và mục trong menu dev
  ///
  /// In vi, this message translates to:
  /// **'In phiếu mẫu'**
  String get sampleSheetTitle;

  /// Nhãn ô nhập short_id 6 ký tự
  ///
  /// In vi, this message translates to:
  /// **'Mã bộ đề (short_id)'**
  String get sampleSheetShortIdLabel;

  /// Nhãn ô nhập mã đề trên màn hình in phiếu mẫu
  ///
  /// In vi, this message translates to:
  /// **'Mã đề'**
  String get sampleSheetVariantCodeLabel;

  /// Lỗi khi short_id không hợp lệ
  ///
  /// In vi, this message translates to:
  /// **'Gồm đúng 6 ký tự A–Z hoặc 0–9'**
  String get sampleSheetShortIdError;

  /// Lỗi khi mã đề không hợp lệ
  ///
  /// In vi, this message translates to:
  /// **'Mã đề gồm 1 đến {max} chữ số'**
  String sampleSheetVariantCodeError(int max);

  /// Nút tạo PDF phiếu mẫu
  ///
  /// In vi, this message translates to:
  /// **'Tạo PDF'**
  String get sampleSheetGenerate;

  /// Nút mở bảng chia sẻ hệ thống cho PDF
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get sampleSheetShare;

  /// Trạng thái đang dựng PDF
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo PDF…'**
  String get sampleSheetGenerating;

  /// Lỗi khi dựng PDF thất bại
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được PDF. Hãy thử lại.'**
  String get sampleSheetGenerateError;

  /// Gợi ý khi chưa tạo PDF
  ///
  /// In vi, this message translates to:
  /// **'Nhập số câu, mã đề và mã bộ đề rồi chạm “Tạo PDF”.'**
  String get sampleSheetEmptyHint;

  /// No description provided for @blankMenu.
  ///
  /// In vi, this message translates to:
  /// **'In phiếu trống'**
  String get blankMenu;

  /// No description provided for @blankShared.
  ///
  /// In vi, this message translates to:
  /// **'Dùng chung, học sinh tự tô mã đề'**
  String get blankShared;

  /// No description provided for @blankCopies.
  ///
  /// In vi, this message translates to:
  /// **'Số bản'**
  String get blankCopies;

  /// No description provided for @blankReminder.
  ///
  /// In vi, this message translates to:
  /// **'Nhớ tô mã đề'**
  String get blankReminder;

  /// No description provided for @blankMissing.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tô mã đề'**
  String get blankMissing;

  /// No description provided for @blankInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Mã đề không rõ hoặc không thuộc bộ đề'**
  String get blankInvalid;

  /// No description provided for @blankChoose.
  ///
  /// In vi, this message translates to:
  /// **'Chọn mã đề'**
  String get blankChoose;

  /// Tiêu đề in trên phiếu trả lời (PDF)
  ///
  /// In vi, this message translates to:
  /// **'PHIẾU TRẢ LỜI TRẮC NGHIỆM'**
  String get sheetPdfTitle;

  /// Nhãn dòng họ tên trên phiếu trả lời (PDF)
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên:'**
  String get sheetPdfName;

  /// Nhãn dòng lớp trên phiếu trả lời (PDF)
  ///
  /// In vi, this message translates to:
  /// **'Lớp:'**
  String get sheetPdfClass;

  /// Tiêu đề lưới SBD trên phiếu trả lời (PDF)
  ///
  /// In vi, this message translates to:
  /// **'Số báo danh'**
  String get sheetPdfStudentId;

  /// Tiêu đề lưới mã đề và ô mã đề trên phiếu trả lời (PDF)
  ///
  /// In vi, this message translates to:
  /// **'Mã đề'**
  String get sheetPdfVariantCode;

  /// Hướng dẫn tô in trên phiếu trả lời (PDF), mỗi dòng một ý
  ///
  /// In vi, this message translates to:
  /// **'Dùng bút chì 2B hoặc bút bi đen tô kín ô tròn.\nKhông gạch chéo, không tô ra ngoài ô; tẩy sạch nếu đổi ý.\nKhông viết, gấp hay làm bẩn 4 ô vuông đen ở góc phiếu.'**
  String get sheetPdfInstructions;

  /// Tiêu đề phần I in trên phiếu 3 phần (PDF)
  ///
  /// In vi, this message translates to:
  /// **'PHẦN I. Mỗi câu tô một ô A, B, C hoặc D'**
  String get sheetPdfPartOne;

  /// Tiêu đề phần II in trên phiếu 3 phần (PDF)
  ///
  /// In vi, this message translates to:
  /// **'PHẦN II. Đúng/Sai: mỗi ý a, b, c, d tô một ô Đúng hoặc Sai'**
  String get sheetPdfPartTwo;

  /// Tiêu đề phần III in trên phiếu 3 phần (PDF)
  ///
  /// In vi, this message translates to:
  /// **'PHẦN III. Trả lời ngắn: tô từ trái sang phải, bỏ trống cột không dùng'**
  String get sheetPdfPartThree;

  /// Chữ đứng trước số câu ở phần II, III trên phiếu (PDF)
  ///
  /// In vi, this message translates to:
  /// **'Câu'**
  String get sheetPdfQuestion;

  /// Nhãn cột Đúng của phần II trên phiếu (PDF)
  ///
  /// In vi, this message translates to:
  /// **'Đúng'**
  String get sheetPdfTrue;

  /// Nhãn cột Sai của phần II trên phiếu (PDF)
  ///
  /// In vi, this message translates to:
  /// **'Sai'**
  String get sheetPdfFalse;

  /// Tên tệp PDF phiếu mẫu khi chia sẻ
  ///
  /// In vi, this message translates to:
  /// **'phieu-tra-loi-{shortId}-{variantCode}.pdf'**
  String sheetPdfFileName(String shortId, String variantCode);

  /// Tiêu đề màn hình dev chấm phiếu từ ảnh thư viện và mục trong menu dev
  ///
  /// In vi, this message translates to:
  /// **'Chấm ảnh tĩnh'**
  String get staticScanTitle;

  /// Nút chọn ảnh phiếu từ thư viện để chấm
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh phiếu'**
  String get staticScanPickImage;

  /// Trạng thái rỗng màn hình chấm ảnh tĩnh
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh chụp phiếu trả lời đã tô để xem kết quả đọc từng câu.'**
  String get staticScanEmptyHint;

  /// Trạng thái đang chấm ảnh trong isolate
  ///
  /// In vi, this message translates to:
  /// **'Đang chấm ảnh…'**
  String get staticScanProcessing;

  /// Lỗi không mong đợi khi chấm ảnh
  ///
  /// In vi, this message translates to:
  /// **'Không chấm được ảnh này. Hãy thử ảnh khác.'**
  String get staticScanCrashed;

  /// Dòng hiện mã lỗi kỹ thuật của bộ chấm
  ///
  /// In vi, this message translates to:
  /// **'Mã lỗi: {code}'**
  String staticScanErrorCode(String code);

  /// Lỗi MARKER_NOT_FOUND
  ///
  /// In vi, this message translates to:
  /// **'Không thấy đủ 4 ô vuông đen ở góc phiếu (thiếu góc {corners}). Chụp lại để cả 4 góc nằm trong ảnh.'**
  String staticScanMarkerNotFound(String corners);

  /// Lỗi QR_INVALID
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được mã QR của phiếu, hoặc QR không thuộc ứng dụng. Phiếu không được chấm.'**
  String get staticScanQrInvalid;

  /// Lỗi LAYOUT_UNKNOWN
  ///
  /// In vi, this message translates to:
  /// **'Phiếu dùng mẫu không được hỗ trợ.'**
  String get staticScanLayoutUnknown;

  /// Lỗi IMAGE_TOO_BLURRY
  ///
  /// In vi, this message translates to:
  /// **'Ảnh bị mờ. Giữ chắc máy, lấy nét rồi chụp lại.'**
  String get staticScanImageTooBlurry;

  /// Lỗi IMAGE_UNREADABLE
  ///
  /// In vi, this message translates to:
  /// **'Không mở được tệp ảnh.'**
  String get staticScanImageUnreadable;

  /// Tên góc phiếu trong lỗi thiếu marker
  ///
  /// In vi, this message translates to:
  /// **'trên trái'**
  String get staticScanCornerTopLeft;

  /// Tên góc phiếu trong lỗi thiếu marker
  ///
  /// In vi, this message translates to:
  /// **'trên phải'**
  String get staticScanCornerTopRight;

  /// Tên góc phiếu trong lỗi thiếu marker
  ///
  /// In vi, this message translates to:
  /// **'dưới phải'**
  String get staticScanCornerBottomRight;

  /// Tên góc phiếu trong lỗi thiếu marker
  ///
  /// In vi, this message translates to:
  /// **'dưới trái'**
  String get staticScanCornerBottomLeft;

  /// Mã đề đọc từ QR
  ///
  /// In vi, this message translates to:
  /// **'Mã đề: {code} (từ QR)'**
  String staticScanVariantFromQr(String code);

  /// Mã đề đọc từ lưới dự phòng
  ///
  /// In vi, this message translates to:
  /// **'Mã đề: {code} (từ lưới tô tay, QR không đọc được)'**
  String staticScanVariantFromGrid(String code);

  /// SBD đọc được
  ///
  /// In vi, this message translates to:
  /// **'SBD: {value}'**
  String staticScanStudentId(String value);

  /// SBD không tô
  ///
  /// In vi, this message translates to:
  /// **'SBD: chưa tô'**
  String get staticScanStudentIdEmpty;

  /// SBD thiếu chữ số hoặc mơ hồ
  ///
  /// In vi, this message translates to:
  /// **'SBD: cần xem lại'**
  String get staticScanStudentIdReview;

  /// Thời gian chấm và ngưỡng Otsu của phiếu
  ///
  /// In vi, this message translates to:
  /// **'Thời gian xử lý: {elapsedMs} ms · Ngưỡng tô: {threshold}'**
  String staticScanElapsed(int elapsedMs, String threshold);

  /// Nhãn khi phiếu có câu hoặc SBD cần xem lại
  ///
  /// In vi, this message translates to:
  /// **'Có mục cần xem lại'**
  String get staticScanNeedsReview;

  /// Nhãn câu trong danh sách kết quả
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}'**
  String staticScanQuestion(int number);

  /// Câu không tô
  ///
  /// In vi, this message translates to:
  /// **'Trống'**
  String get staticScanBlank;

  /// Câu tô từ hai ô trở lên
  ///
  /// In vi, this message translates to:
  /// **'Tô nhiều'**
  String get staticScanMultiple;

  /// Câu có ô sát ngưỡng
  ///
  /// In vi, this message translates to:
  /// **'Cần xem lại'**
  String get staticScanReview;

  /// Nhãn tab Bộ đề ở thanh điều hướng dưới và tiêu đề màn gốc
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề'**
  String get tabExamSets;

  /// Nhãn tab Chấm bài ở thanh điều hướng dưới và tiêu đề màn gốc
  ///
  /// In vi, this message translates to:
  /// **'Chấm bài'**
  String get tabGrading;

  /// Nhãn tab Cài đặt ở thanh điều hướng dưới và tiêu đề màn gốc
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get tabSettings;

  /// Tiêu đề trạng thái rỗng tab Bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bộ đề nào'**
  String get examSetsEmptyTitle;

  /// Mô tả trạng thái rỗng tab Bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Tạo bộ đề đầu tiên để soạn câu hỏi, trộn mã đề và in phiếu trả lời.'**
  String get examSetsEmptyMessage;

  /// Tiêu đề màn hình tạm của tính năng chưa làm
  ///
  /// In vi, this message translates to:
  /// **'Sắp có'**
  String get comingSoonTitle;

  /// Nút huỷ trong hộp thoại
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get actionCancel;

  /// Nút hoàn tác trên snackbar
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get actionUndo;

  /// Tiêu đề màn hình dev xem component dùng chung và mục trong menu dev
  ///
  /// In vi, this message translates to:
  /// **'Component gallery'**
  String get componentGalleryTitle;

  /// Công tắc xem component trên nền tối trong component gallery
  ///
  /// In vi, this message translates to:
  /// **'Nền tối'**
  String get galleryDark;

  /// Tiêu đề nhóm nút trong component gallery
  ///
  /// In vi, this message translates to:
  /// **'Nút bấm'**
  String get galleryButtons;

  /// Tiêu đề nhóm thẻ trong component gallery
  ///
  /// In vi, this message translates to:
  /// **'Thẻ'**
  String get galleryCards;

  /// Tiêu đề nhóm ô nhập trong component gallery
  ///
  /// In vi, this message translates to:
  /// **'Ô nhập'**
  String get galleryInputs;

  /// Tiêu đề nhóm hộp thoại, snackbar trong component gallery
  ///
  /// In vi, this message translates to:
  /// **'Hộp thoại và snackbar'**
  String get galleryFeedback;

  /// Tiêu đề nhóm trạng thái rỗng trong component gallery
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái rỗng'**
  String get galleryEmptyState;

  /// Nút chính mẫu (DS-02)
  ///
  /// In vi, this message translates to:
  /// **'Lưu và soạn câu hỏi'**
  String get galleryPrimaryButton;

  /// Nút nổi bật vàng mẫu (DS-02)
  ///
  /// In vi, this message translates to:
  /// **'Tạo 4 mã đề'**
  String get galleryAccentButton;

  /// Nút viền mẫu (DS-02)
  ///
  /// In vi, this message translates to:
  /// **'Thêm câu'**
  String get gallerySecondaryButton;

  /// Nút chữ mẫu (DS-02)
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get galleryTextButton;

  /// Nút nguy hiểm mẫu (DS-02)
  ///
  /// In vi, this message translates to:
  /// **'Xoá bộ đề'**
  String get galleryDangerButton;

  /// Nút đang xử lý mẫu (DS-02)
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo…'**
  String get galleryLoadingButton;

  /// Nút tắt mẫu (DS-02)
  ///
  /// In vi, this message translates to:
  /// **'Thêm mã đề'**
  String get galleryDisabledButton;

  /// Tiêu đề thẻ bộ đề mẫu (DS-04)
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra 15 phút – Chương 1'**
  String get galleryCardTitle;

  /// Phụ đề thẻ bộ đề mẫu (DS-04)
  ///
  /// In vi, this message translates to:
  /// **'Toán · 10A1 · 20/20 câu'**
  String get galleryCardSubtitle;

  /// Dòng phụ thẻ bộ đề mẫu (DS-04)
  ///
  /// In vi, this message translates to:
  /// **'38 bài đã chấm · sửa 2 giờ trước'**
  String get galleryCardMeta;

  /// Nhãn ô nhập mẫu (DS-03)
  ///
  /// In vi, this message translates to:
  /// **'Tên bài kiểm tra'**
  String get galleryFieldLabel;

  /// Gợi ý ô nhập mẫu (DS-03)
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Kiểm tra 15 phút'**
  String get galleryFieldHint;

  /// Lỗi ô nhập mẫu (DS-03)
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên bài kiểm tra'**
  String get galleryFieldError;

  /// Dòng trợ giúp ô nhập mẫu (DS-03)
  ///
  /// In vi, this message translates to:
  /// **'Từ 1 đến 60 câu'**
  String get galleryFieldHelper;

  /// Nhãn ô nhập số mẫu (DS-03)
  ///
  /// In vi, this message translates to:
  /// **'Số câu'**
  String get galleryFieldCountLabel;

  /// Nút mở hộp thoại mẫu trong gallery
  ///
  /// In vi, this message translates to:
  /// **'Mở hộp thoại xác nhận'**
  String get galleryOpenDialog;

  /// Nút hiện snackbar mẫu trong gallery
  ///
  /// In vi, this message translates to:
  /// **'Hiện thông báo có Hoàn tác'**
  String get galleryShowSnackBar;

  /// Tiêu đề hộp thoại mẫu (DS-06)
  ///
  /// In vi, this message translates to:
  /// **'Xoá bộ đề?'**
  String get galleryDialogTitle;

  /// Nội dung hộp thoại mẫu (DS-06)
  ///
  /// In vi, this message translates to:
  /// **'Xoá “Kiểm tra 15 phút – Chương 1” cùng 4 mã đề và 38 bài đã chấm. Bạn có 5 giây để hoàn tác.'**
  String get galleryDialogMessage;

  /// Nút xác nhận xoá trong hộp thoại mẫu (DS-06)
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get galleryDialogConfirm;

  /// Kết quả khi xác nhận hộp thoại mẫu
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn Xoá'**
  String get galleryDialogConfirmed;

  /// Kết quả khi huỷ hộp thoại mẫu
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn Huỷ'**
  String get galleryDialogCancelled;

  /// Nội dung snackbar mẫu (DS-04)
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá câu 12'**
  String get gallerySnackBarMessage;

  /// Kết quả khi bấm Hoàn tác trên snackbar mẫu
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tác'**
  String get gallerySnackBarUndone;

  /// Nút chính của trạng thái rỗng mẫu (DS-04)
  ///
  /// In vi, this message translates to:
  /// **'Tạo bộ đề đầu tiên'**
  String get galleryEmptyAction;

  /// Nút phụ của trạng thái rỗng mẫu (DS-04)
  ///
  /// In vi, this message translates to:
  /// **'Dùng thử bộ đề mẫu'**
  String get galleryEmptySecondary;

  /// Tên ô nhập bắt buộc mà trình đọc màn hình đọc (thay cho dấu *)
  ///
  /// In vi, this message translates to:
  /// **'{label}, bắt buộc'**
  String fieldRequiredSemantics(String label);

  /// Mục menu dev: thêm 2 bộ đề mẫu vào CSDL (US-08)
  ///
  /// In vi, this message translates to:
  /// **'Tạo dữ liệu mẫu'**
  String get devCreateSampleData;

  /// Thông báo sau khi tạo dữ liệu mẫu
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo 2 bộ đề mẫu'**
  String get devSampleDataCreated;

  /// Mục menu dev: xoá mọi dữ liệu trên máy (US-08)
  ///
  /// In vi, this message translates to:
  /// **'Xoá toàn bộ dữ liệu'**
  String get devDeleteAllData;

  /// Tiêu đề hộp thoại xác nhận xoá toàn bộ dữ liệu
  ///
  /// In vi, this message translates to:
  /// **'Xoá toàn bộ dữ liệu?'**
  String get devDeleteAllTitle;

  /// Nội dung hộp thoại xác nhận xoá toàn bộ dữ liệu
  ///
  /// In vi, this message translates to:
  /// **'Mọi bộ đề, câu hỏi, mã đề và bài đã chấm trên máy sẽ bị xoá. Không thể hoàn tác.'**
  String get devDeleteAllMessage;

  /// Nút xác nhận xoá toàn bộ dữ liệu
  ///
  /// In vi, this message translates to:
  /// **'Xoá hết'**
  String get devDeleteAllConfirm;

  /// Thông báo sau khi xoá toàn bộ dữ liệu
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá toàn bộ dữ liệu'**
  String get devAllDataDeleted;

  /// Tiêu đề trạng thái lỗi khi không đọc được bộ đề từ CSDL
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được danh sách bộ đề'**
  String get examSetsLoadError;

  /// Hướng dẫn khi không đọc được bộ đề từ CSDL
  ///
  /// In vi, this message translates to:
  /// **'Hãy đóng hẳn ứng dụng rồi mở lại. Dữ liệu trên máy không bị xoá.'**
  String get examSetsLoadErrorMessage;

  /// Nút nổi tạo bộ đề ở danh sách bộ đề (S02)
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề mới'**
  String get examSetNew;

  /// Nút ở trạng thái rỗng tab Bộ đề (S01)
  ///
  /// In vi, this message translates to:
  /// **'Tạo bộ đề đầu tiên'**
  String get examSetCreateFirst;

  /// Gợi ý trong ô tìm bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên, môn, lớp'**
  String get examSetSearchHint;

  /// Chip lọc mọi bộ đề, kèm số lượng
  ///
  /// In vi, this message translates to:
  /// **'Tất cả {count}'**
  String examSetFilterAll(int count);

  /// Chip lọc bộ đề nháp, kèm số lượng
  ///
  /// In vi, this message translates to:
  /// **'Nháp {count}'**
  String examSetFilterDraft(int count);

  /// Chip lọc bộ đề đã trộn, kèm số lượng
  ///
  /// In vi, this message translates to:
  /// **'Đã trộn {count}'**
  String examSetFilterShuffled(int count);

  /// Nhãn trạng thái bộ đề chưa trộn
  ///
  /// In vi, this message translates to:
  /// **'Nháp'**
  String get examSetStatusDraft;

  /// Nhãn trạng thái bộ đề đã trộn, kèm số mã đề
  ///
  /// In vi, this message translates to:
  /// **'Đã trộn {count} mã'**
  String examSetStatusShuffled(int count);

  /// Tiến độ soạn: số câu đã soạn trên số câu dự kiến
  ///
  /// In vi, this message translates to:
  /// **'{done}/{total} câu'**
  String examSetProgress(int done, int total);

  /// Số câu đã soạn khi chưa đặt số câu dự kiến
  ///
  /// In vi, this message translates to:
  /// **'{count} câu'**
  String examSetQuestionTotal(int count);

  /// Khối lớp của bộ đề trên thẻ
  ///
  /// In vi, this message translates to:
  /// **'Lớp {grade}'**
  String examSetGrade(int grade);

  /// Môn và khối lớp trên thẻ bộ đề
  ///
  /// In vi, this message translates to:
  /// **'{subject} · Lớp {grade}'**
  String examSetSubjectAndGrade(String subject, int grade);

  /// Dòng cuối thẻ bộ đề nháp: thời điểm sửa gần nhất
  ///
  /// In vi, this message translates to:
  /// **'Sửa {when}'**
  String examSetEdited(String when);

  /// Dòng cuối thẻ bộ đề đã trộn: số bài đã chấm và thời điểm sửa
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Chưa chấm bài nào · sửa {when}} other{{count} bài đã chấm · sửa {when}}}'**
  String examSetGradedEdited(int count, String when);

  /// Thời điểm sửa: dưới một phút trước
  ///
  /// In vi, this message translates to:
  /// **'vừa xong'**
  String get timeJustNow;

  /// Thời điểm sửa: số phút trước
  ///
  /// In vi, this message translates to:
  /// **'{count} phút trước'**
  String timeMinutesAgo(int count);

  /// Thời điểm sửa: số giờ trước, trong cùng ngày
  ///
  /// In vi, this message translates to:
  /// **'{count} giờ trước'**
  String timeHoursAgo(int count);

  /// Thời điểm sửa: hôm qua
  ///
  /// In vi, this message translates to:
  /// **'hôm qua'**
  String get timeYesterday;

  /// Nhãn trợ năng của nút ⋮ trên thẻ bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Thêm thao tác'**
  String get examSetMoreActions;

  /// Mục nhân bản trong bảng thao tác bộ đề (DS-07)
  ///
  /// In vi, this message translates to:
  /// **'Nhân bản'**
  String get examSetActionDuplicate;

  /// Mục xoá trong bảng thao tác bộ đề (DS-07)
  ///
  /// In vi, this message translates to:
  /// **'Xoá bộ đề'**
  String get examSetActionDelete;

  /// Tên bộ đề nhân bản
  ///
  /// In vi, this message translates to:
  /// **'{title} (bản sao)'**
  String examSetCopyTitle(String title);

  /// Snackbar sau khi nhân bản bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo bản sao'**
  String get examSetDuplicated;

  /// Tiêu đề hộp thoại xoá bộ đề (DS-06)
  ///
  /// In vi, this message translates to:
  /// **'Xoá bộ đề?'**
  String get examSetDeleteTitle;

  /// Nội dung hộp thoại xoá bộ đề chưa trộn
  ///
  /// In vi, this message translates to:
  /// **'Xoá “{title}”. Bạn có 5 giây để hoàn tác.'**
  String examSetDeleteMessage(String title);

  /// Nội dung hộp thoại xoá bộ đề đã trộn, chưa chấm bài
  ///
  /// In vi, this message translates to:
  /// **'Xoá “{title}” cùng {variants} mã đề. Bạn có 5 giây để hoàn tác.'**
  String examSetDeleteMessageVariants(String title, int variants);

  /// Nội dung hộp thoại xoá bộ đề đã trộn và đã chấm (DS-06)
  ///
  /// In vi, this message translates to:
  /// **'Xoá “{title}” cùng {variants} mã đề và {graded} bài đã chấm. Bạn có 5 giây để hoàn tác.'**
  String examSetDeleteMessageGraded(String title, int variants, int graded);

  /// Nút xác nhận xoá bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get examSetDeleteConfirm;

  /// Snackbar sau khi xoá bộ đề, kèm Hoàn tác
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá bộ đề'**
  String get examSetDeleted;

  /// Snackbar khi nhân bản, xoá hoặc hoàn tác bộ đề bị lỗi
  ///
  /// In vi, this message translates to:
  /// **'Không thực hiện được. Hãy thử lại.'**
  String get examSetActionFailed;

  /// Tiêu đề khi tìm hoặc lọc không ra bộ đề nào
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy bộ đề'**
  String get examSetsNoMatchTitle;

  /// Gợi ý khi tìm hoặc lọc không ra bộ đề nào
  ///
  /// In vi, this message translates to:
  /// **'Thử từ khoá khác hoặc chọn Tất cả.'**
  String get examSetsNoMatchMessage;

  /// Tiêu đề màn danh sách câu hỏi của bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi'**
  String get examSetQuestionsTitle;

  /// Nút lưu chung
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get actionSave;

  /// Nhãn đọc màn hình của nút trừ trong ô số
  ///
  /// In vi, this message translates to:
  /// **'Giảm'**
  String get actionDecrease;

  /// Nhãn đọc màn hình của nút cộng trong ô số
  ///
  /// In vi, this message translates to:
  /// **'Tăng'**
  String get actionIncrease;

  /// Nút đồng ý của hộp thoại xác nhận
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý'**
  String get actionAgree;

  /// Mục sửa thông tin trong bảng thao tác của bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Sửa thông tin'**
  String get examSetActionEdit;

  /// Tiêu đề form sửa bộ đề (S03)
  ///
  /// In vi, this message translates to:
  /// **'Sửa thông tin bộ đề'**
  String get examSetEditTitle;

  /// Nhãn ô tên bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Tên bài kiểm tra'**
  String get examSetFieldTitle;

  /// Gợi ý ô tên bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Kiểm tra 15 phút – Chương 1'**
  String get examSetFieldTitleHint;

  /// Nhãn ô chọn môn
  ///
  /// In vi, this message translates to:
  /// **'Môn'**
  String get examSetFieldSubject;

  /// Gợi ý ô chọn môn khi chưa chọn
  ///
  /// In vi, this message translates to:
  /// **'Chọn môn'**
  String get examSetFieldSubjectHint;

  /// Nhãn ô chọn lớp
  ///
  /// In vi, this message translates to:
  /// **'Lớp'**
  String get examSetFieldGrade;

  /// Mục bỏ chọn lớp
  ///
  /// In vi, this message translates to:
  /// **'Không chọn'**
  String get examSetGradeNone;

  /// Nhãn ô thời gian làm bài
  ///
  /// In vi, this message translates to:
  /// **'Thời gian (phút)'**
  String get examSetFieldDuration;

  /// Nhãn ô số câu
  ///
  /// In vi, this message translates to:
  /// **'Số câu'**
  String get examSetFieldQuestionCount;

  /// Nhãn ô điểm tối đa
  ///
  /// In vi, this message translates to:
  /// **'Điểm tối đa'**
  String get examSetFieldMaxScore;

  /// Nhãn chọn cách làm tròn điểm
  ///
  /// In vi, this message translates to:
  /// **'Làm tròn điểm'**
  String get examSetFieldRounding;

  /// Làm tròn tới 0,25 điểm
  ///
  /// In vi, this message translates to:
  /// **'0,25'**
  String get examSetRoundingQuarter;

  /// Làm tròn tới 0,1 điểm
  ///
  /// In vi, this message translates to:
  /// **'0,1'**
  String get examSetRoundingTenth;

  /// Không làm tròn điểm (nút phân đoạn)
  ///
  /// In vi, this message translates to:
  /// **'Không'**
  String get examSetRoundingNone;

  /// Không làm tròn, dùng trong câu của hộp thoại tính lại điểm
  ///
  /// In vi, this message translates to:
  /// **'không làm tròn'**
  String get examSetRoundingNoneLong;

  /// Gợi ý dưới ô số câu
  ///
  /// In vi, this message translates to:
  /// **'1 – 60 câu'**
  String get examSetQuestionCountHint;

  /// Điểm mỗi câu dưới ô điểm tối đa
  ///
  /// In vi, this message translates to:
  /// **'{points} điểm mỗi câu'**
  String examSetPointsPerQuestion(String points);

  /// Chú thích khi ô số câu bị khoá
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề đã trộn, không đổi được số câu'**
  String get examSetQuestionCountLocked;

  /// Lỗi khi bỏ trống tên
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên bài kiểm tra'**
  String get examSetTitleRequired;

  /// Lỗi khi chưa chọn môn
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn môn'**
  String get examSetSubjectRequired;

  /// Lỗi khi bỏ trống số câu
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập số câu'**
  String get examSetQuestionCountRequired;

  /// Lỗi khi số câu nhỏ hơn 1
  ///
  /// In vi, this message translates to:
  /// **'Ít nhất 1 câu'**
  String get examSetQuestionCountTooFew;

  /// Lỗi khi số câu lớn hơn 60
  ///
  /// In vi, this message translates to:
  /// **'Tối đa 60 câu'**
  String get examSetQuestionCountTooMany;

  /// Lỗi khi bỏ trống điểm tối đa
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập điểm tối đa'**
  String get examSetMaxScoreRequired;

  /// Lỗi điểm tối đa ngoài khoảng
  ///
  /// In vi, this message translates to:
  /// **'Điểm tối đa phải lớn hơn 0 và không quá 100'**
  String get examSetMaxScoreRange;

  /// Lỗi thời gian ngoài khoảng
  ///
  /// In vi, this message translates to:
  /// **'Thời gian từ 1 đến 300 phút'**
  String get examSetDurationRange;

  /// Nút lưu bộ đề mới rồi soạn câu
  ///
  /// In vi, this message translates to:
  /// **'Lưu và soạn câu hỏi'**
  String get examSetSaveAndWrite;

  /// Thông báo sau khi sửa bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu thông tin bộ đề'**
  String get examSetSaved;

  /// Thông báo khi lưu bộ đề lỗi
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được bộ đề. Hãy thử lại.'**
  String get examSetSaveFailed;

  /// Tiêu đề khi không đọc được bộ đề để sửa
  ///
  /// In vi, this message translates to:
  /// **'Không mở được bộ đề'**
  String get examSetLoadFailed;

  /// Gợi ý khi không đọc được bộ đề để sửa
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề có thể đã bị xoá. Quay lại danh sách để xem.'**
  String get examSetLoadFailedMessage;

  /// Tiêu đề hộp thoại thoát form chưa lưu (DS-06)
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi?'**
  String get discardChangesTitle;

  /// Nội dung hộp thoại thoát form chưa lưu
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa lưu thông tin bộ đề. Nếu thoát bây giờ, các thay đổi sẽ mất.'**
  String get discardChangesMessage;

  /// Nút ở lại form
  ///
  /// In vi, this message translates to:
  /// **'Ở lại'**
  String get discardChangesStay;

  /// Nút bỏ thay đổi và thoát
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi'**
  String get discardChangesConfirm;

  /// Tiêu đề hộp thoại khi giảm số câu dưới số câu đã soạn
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, other{Xoá {count} câu ở cuối?}}'**
  String examSetTrimTitle(int count);

  /// Nội dung hộp thoại xoá câu thừa
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề đã soạn {written} câu. Giảm còn {keep} câu sẽ xoá các câu từ câu {first} đến câu {written}.'**
  String examSetTrimMessage(int written, int keep, int first);

  /// Nút xác nhận xoá câu thừa
  ///
  /// In vi, this message translates to:
  /// **'Xoá câu thừa'**
  String get examSetTrimConfirm;

  /// Tiêu đề hộp thoại tính lại điểm (DS-06)
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, other{Tính lại điểm {count} bài?}}'**
  String examSetRescoreTitle(int count);

  /// Khi đổi điểm tối đa
  ///
  /// In vi, this message translates to:
  /// **'Điểm tối đa đổi từ {from} thành {to}. Điểm của mọi bài đã chấm sẽ được tính lại theo thang mới.'**
  String examSetRescoreMaxScore(String from, String to);

  /// Khi đổi cách làm tròn
  ///
  /// In vi, this message translates to:
  /// **'Làm tròn điểm đổi từ {from} thành {to}. Điểm của mọi bài đã chấm sẽ được tính lại.'**
  String examSetRescoreRounding(String from, String to);

  /// Khi đổi cả điểm tối đa và cách làm tròn
  ///
  /// In vi, this message translates to:
  /// **'Điểm tối đa đổi từ {from} thành {to}, làm tròn điểm đổi từ {roundFrom} thành {roundTo}. Điểm của mọi bài đã chấm sẽ được tính lại theo thang mới.'**
  String examSetRescoreBoth(
    String from,
    String to,
    String roundFrom,
    String roundTo,
  );

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Toán'**
  String get subjectMath;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Ngữ văn'**
  String get subjectLiterature;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Anh'**
  String get subjectEnglish;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Vật lý'**
  String get subjectPhysics;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Hoá học'**
  String get subjectChemistry;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Sinh học'**
  String get subjectBiology;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Khoa học tự nhiên'**
  String get subjectScience;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get subjectHistory;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Địa lý'**
  String get subjectGeography;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử và Địa lý'**
  String get subjectHistoryGeography;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Giáo dục công dân'**
  String get subjectCivics;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Giáo dục kinh tế và pháp luật'**
  String get subjectEconomicsLaw;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Tin học'**
  String get subjectInformatics;

  /// Môn học trong ô chọn môn của form bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Công nghệ'**
  String get subjectTechnology;

  /// Tiêu đề màn soạn câu hỏi (S04): câu đang soạn trên tổng số câu
  ///
  /// In vi, this message translates to:
  /// **'Câu {index}/{total}'**
  String questionEditorTitle(int index, int total);

  /// Chip trên thanh tiêu đề S04 khi câu đã được tự lưu
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get questionEditorSaved;

  /// Chip trên thanh tiêu đề S04 khi đang chờ tự lưu
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu…'**
  String get questionEditorSaving;

  /// Chip trên thanh tiêu đề S04 khi tự lưu thất bại; chạm để lưu lại
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được'**
  String get questionEditorSaveFailed;

  /// Nhãn ô nội dung câu hỏi (S04)
  ///
  /// In vi, this message translates to:
  /// **'Nội dung câu hỏi'**
  String get questionEditorContentLabel;

  /// Gợi ý trong ô nội dung câu hỏi (S04)
  ///
  /// In vi, this message translates to:
  /// **'Nhập nội dung câu hỏi'**
  String get questionEditorContentHint;

  /// Nhãn nhóm 4 đáp án (S04)
  ///
  /// In vi, this message translates to:
  /// **'Đáp án'**
  String get questionEditorAnswersLabel;

  /// Hướng dẫn cạnh nhãn Đáp án (S04)
  ///
  /// In vi, this message translates to:
  /// **'chạm vòng tròn để chọn đáp án đúng'**
  String get questionEditorAnswersHelp;

  /// Tên ô nhập một đáp án cho trình đọc màn hình (S04)
  ///
  /// In vi, this message translates to:
  /// **'Đáp án {letter}'**
  String questionEditorOptionLabel(String letter);

  /// Gợi ý trong ô nhập một đáp án (S04)
  ///
  /// In vi, this message translates to:
  /// **'Nhập đáp án {letter}'**
  String questionEditorOptionHint(String letter);

  /// Nhãn nút tròn chọn đáp án đúng (S04)
  ///
  /// In vi, this message translates to:
  /// **'Chọn {letter} là đáp án đúng'**
  String questionEditorChooseCorrect(String letter);

  /// Chip trên dòng đáp án đúng (S04)
  ///
  /// In vi, this message translates to:
  /// **'Đáp án đúng'**
  String get questionEditorCorrectChip;

  /// Cảnh báo hai đáp án giống hệt nhau (S04)
  ///
  /// In vi, this message translates to:
  /// **'Đáp án {letter} trùng với {other}'**
  String questionEditorDuplicate(String letter, String other);

  /// Nhắc khi câu chưa hoàn chỉnh vì chưa chọn đáp án đúng (S04)
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn đáp án đúng'**
  String get questionEditorMissingCorrect;

  /// Nhắc dưới ô còn trống của câu chưa hoàn chỉnh (S04)
  ///
  /// In vi, this message translates to:
  /// **'Còn thiếu'**
  String get questionEditorMissingField;

  /// Nút về câu trước (S04)
  ///
  /// In vi, this message translates to:
  /// **'Câu trước'**
  String get questionEditorPrevious;

  /// Nút sang câu tiếp (S04)
  ///
  /// In vi, this message translates to:
  /// **'Câu tiếp'**
  String get questionEditorNext;

  /// Nút ở câu cuối, về danh sách câu hỏi (S04)
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất'**
  String get questionEditorFinish;

  /// Tên thanh tiến độ cho trình đọc màn hình (S04)
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ soạn câu hỏi'**
  String get questionEditorProgress;

  /// Một chấm trên thanh tiến độ: câu đã hoàn chỉnh
  ///
  /// In vi, this message translates to:
  /// **'Câu {index}, hoàn chỉnh'**
  String questionEditorProgressDone(int index);

  /// Một chấm trên thanh tiến độ: câu đã lưu nhưng thiếu thông tin
  ///
  /// In vi, this message translates to:
  /// **'Câu {index}, chưa hoàn chỉnh'**
  String questionEditorProgressIncomplete(int index);

  /// Một chấm trên thanh tiến độ: câu đang mở
  ///
  /// In vi, this message translates to:
  /// **'Câu {index}, đang soạn'**
  String questionEditorProgressCurrent(int index);

  /// Một chấm trên thanh tiến độ: câu chưa có
  ///
  /// In vi, this message translates to:
  /// **'Câu {index}, chưa soạn'**
  String questionEditorProgressEmpty(int index);

  /// Nút mở danh sách câu hỏi trên thanh tiêu đề S04
  ///
  /// In vi, this message translates to:
  /// **'Danh sách câu hỏi'**
  String get questionEditorQuestionList;

  /// Thông báo khi mở màn soạn câu của bộ đề đã khoá
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề đã trộn nên không sửa được câu hỏi.'**
  String get questionEditorLocked;

  /// Nút dưới ô nội dung câu hỏi mở bảng chọn ảnh
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh minh hoạ'**
  String get illustrationAdd;

  /// Nhãn trợ năng của nút ảnh cạnh một đáp án
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh cho đáp án {letter}'**
  String illustrationAddForOption(String letter);

  /// Tiêu đề bảng trượt chọn ảnh (DS-07)
  ///
  /// In vi, this message translates to:
  /// **'Ảnh minh hoạ'**
  String get illustrationSheetTitle;

  /// Mục bảng trượt: mở camera
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get illustrationTakePhoto;

  /// Mục bảng trượt: mở thư viện ảnh
  ///
  /// In vi, this message translates to:
  /// **'Chọn từ thư viện'**
  String get illustrationChooseFromLibrary;

  /// Mục bảng trượt và nút ở màn xem ảnh: bỏ ảnh
  ///
  /// In vi, this message translates to:
  /// **'Xoá ảnh'**
  String get illustrationRemove;

  /// Nút ở màn xem ảnh: chọn ảnh khác
  ///
  /// In vi, this message translates to:
  /// **'Thay ảnh'**
  String get illustrationReplace;

  /// Nhãn trợ năng ảnh nhỏ của câu hỏi; chạm để xem
  ///
  /// In vi, this message translates to:
  /// **'Ảnh minh hoạ câu hỏi'**
  String get illustrationOfQuestion;

  /// Nhãn trợ năng ảnh nhỏ của một đáp án; chạm để xem
  ///
  /// In vi, this message translates to:
  /// **'Ảnh minh hoạ đáp án {letter}'**
  String illustrationOfOption(String letter);

  /// Nút đóng màn xem ảnh toàn màn hình
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get illustrationViewerClose;

  /// Thông báo trong lúc nén ảnh vừa chọn
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý ảnh…'**
  String get illustrationProcessing;

  /// Báo lỗi khi ảnh không đọc hoặc lưu được
  ///
  /// In vi, this message translates to:
  /// **'Không dùng được ảnh này. Hãy thử ảnh khác.'**
  String get illustrationFailed;

  /// Tiêu đề hộp thoại khi quyền camera bị từ chối
  ///
  /// In vi, this message translates to:
  /// **'Chưa được dùng camera'**
  String get illustrationCameraDeniedTitle;

  /// Hướng dẫn mở Cài đặt khi quyền camera bị từ chối
  ///
  /// In vi, this message translates to:
  /// **'Để chụp ảnh minh hoạ, hãy mở Cài đặt và cho phép 1001 bộ đề dùng camera.'**
  String get illustrationCameraDeniedMessage;

  /// Tiêu đề hộp thoại khi quyền thư viện ảnh bị từ chối
  ///
  /// In vi, this message translates to:
  /// **'Chưa được xem thư viện ảnh'**
  String get illustrationLibraryDeniedTitle;

  /// Hướng dẫn mở Cài đặt khi quyền thư viện ảnh bị từ chối
  ///
  /// In vi, this message translates to:
  /// **'Để chọn ảnh minh hoạ, hãy mở Cài đặt và cho phép 1001 bộ đề xem ảnh.'**
  String get illustrationLibraryDeniedMessage;

  /// Nút mở trang Cài đặt của app
  ///
  /// In vi, this message translates to:
  /// **'Mở Cài đặt'**
  String get illustrationOpenSettings;

  /// Nút đóng hộp thoại xin quyền
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get illustrationLater;

  /// Tiêu đề màn cắt ảnh minh hoạ sau khi chụp hoặc chọn ảnh
  ///
  /// In vi, this message translates to:
  /// **'Cắt ảnh'**
  String get illustrationCropTitle;

  /// Nút lưu ảnh đã cắt trên màn cắt ảnh (iOS)
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get illustrationCropDone;

  /// Tab câu hỏi của S05: số câu đã soạn trên Số câu
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi {written}/{planned}'**
  String questionListTabQuestions(int written, int planned);

  /// Tab câu hỏi của S05 khi bộ đề chưa đặt Số câu
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi {count}'**
  String questionListTabQuestionsCount(int count);

  /// Tab mã đề của S05
  ///
  /// In vi, this message translates to:
  /// **'Mã đề'**
  String get questionListTabVariants;

  /// Tab kết quả của S05
  ///
  /// In vi, this message translates to:
  /// **'Kết quả'**
  String get questionListTabResults;

  /// Dòng phụ trên thanh tiêu đề S05: môn và lớp, Số câu, điểm tối đa
  ///
  /// In vi, this message translates to:
  /// **'{meta} · {count} câu · {score} điểm'**
  String questionListMeta(String meta, int count, String score);

  /// Dòng phụ trên thanh tiêu đề S05 khi chưa có môn và lớp
  ///
  /// In vi, this message translates to:
  /// **'{count} câu · {score} điểm'**
  String questionListMetaNoSubject(int count, String score);

  /// Tiêu đề nhóm danh sách câu hỏi S05
  ///
  /// In vi, this message translates to:
  /// **'{count} câu đã soạn'**
  String questionListWritten(int count);

  /// Nút thêm câu hỏi ở chân S05
  ///
  /// In vi, this message translates to:
  /// **'Thêm câu'**
  String get questionListAdd;

  /// Nút trộn đề ở chân S05
  ///
  /// In vi, this message translates to:
  /// **'Trộn đề'**
  String get questionListShuffle;

  /// Lý do chưa trộn được: thiếu câu và có câu chưa hoàn chỉnh
  ///
  /// In vi, this message translates to:
  /// **'Còn {unwritten} câu chưa soạn và {incomplete} câu chưa hoàn chỉnh.'**
  String questionListNotReadyBoth(int unwritten, int incomplete);

  /// Lý do chưa trộn được: thiếu câu
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} câu chưa soạn.'**
  String questionListNotReadyUnwritten(int count);

  /// Lý do chưa trộn được: có câu chưa hoàn chỉnh
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} câu chưa hoàn chỉnh.'**
  String questionListNotReadyIncomplete(int count);

  /// Lý do chưa trộn được: bộ đề chưa có câu
  ///
  /// In vi, this message translates to:
  /// **'Chưa có câu hỏi nào để trộn.'**
  String get questionListNotReadyEmpty;

  /// Lý do chưa trộn được: nhiều câu hơn Số câu
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề có {written} câu, nhiều hơn Số câu ({planned}). Xoá bớt hoặc tăng Số câu.'**
  String questionListOverPlanned(int written, int planned);

  /// Liên kết tới câu cần soạn hoặc sửa trên dải cảnh báo S05
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}'**
  String questionListGoTo(int number);

  /// Nút trên thông báo khi chạm Trộn đề lúc chưa đủ câu
  ///
  /// In vi, this message translates to:
  /// **'Đi tới câu {number}'**
  String questionListGoToQuestion(int number);

  /// Thông báo khi chạm Thêm câu lúc đã đủ Số câu
  ///
  /// In vi, this message translates to:
  /// **'Đã đủ {count} câu. Muốn thêm câu, hãy tăng Số câu trong Sửa thông tin.'**
  String questionListFull(int count);

  /// Chip đáp án đúng của một câu trên S05
  ///
  /// In vi, this message translates to:
  /// **'Đáp án {letter}'**
  String questionListCorrect(String letter);

  /// Chip cảnh báo: câu chưa có nội dung
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nội dung'**
  String get questionListMissingContent;

  /// Chip cảnh báo: các đáp án còn trống, ví dụ "C, D"
  ///
  /// In vi, this message translates to:
  /// **'Thiếu đáp án {letters}'**
  String questionListMissingOptions(String letters);

  /// Chip cảnh báo: câu chưa chọn đáp án đúng
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn đáp án đúng'**
  String get questionListMissingCorrect;

  /// Chip: câu giữ nguyên thứ tự A–D khi trộn
  ///
  /// In vi, this message translates to:
  /// **'Khoá thứ tự đáp án'**
  String get questionListLockOrder;

  /// Dòng thay nội dung khi câu chỉ có ảnh minh hoạ
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi bằng ảnh'**
  String get questionListPictureOnly;

  /// Nhãn đọc màn hình của tay nắm kéo thả
  ///
  /// In vi, this message translates to:
  /// **'Kéo để sắp xếp câu {number}'**
  String questionListDragHandle(int number);

  /// Nhãn đọc màn hình của một dòng câu hỏi
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}'**
  String questionListOpen(int number);

  /// Nhãn nền đỏ khi vuốt trái để xoá câu
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get questionListDelete;

  /// Thao tác đọc màn hình để xoá một câu
  ///
  /// In vi, this message translates to:
  /// **'Xoá câu {number}'**
  String questionListDeleteAction(int number);

  /// Thông báo sau khi xoá câu, kèm Hoàn tác
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá câu {number}'**
  String questionListDeleted(int number);

  /// Nhãn của bộ đề đã trộn trên S05
  ///
  /// In vi, this message translates to:
  /// **'Đã khoá'**
  String get questionListLocked;

  /// Giải thích bên cạnh nhãn Đã khoá
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề đã trộn nên không đổi được câu hỏi. Nhân bản để soạn bản mới.'**
  String get questionListLockedMessage;

  /// Nút tạo bản sao của bộ đề đã khoá để sửa
  ///
  /// In vi, this message translates to:
  /// **'Nhân bản để sửa'**
  String get questionListDuplicateToEdit;

  /// Trạng thái rỗng của S05
  ///
  /// In vi, this message translates to:
  /// **'Chưa có câu hỏi'**
  String get questionListEmptyTitle;

  /// Gợi ý của trạng thái rỗng S05
  ///
  /// In vi, this message translates to:
  /// **'Soạn câu đầu tiên của bộ đề.'**
  String get questionListEmptyMessage;

  /// Lỗi khi đọc câu hỏi trên S05
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách câu hỏi'**
  String get questionListLoadFailed;

  /// S04, US-14: title of the card with the two shuffle switches.
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chọn trộn'**
  String get questionEditorShuffleOptions;

  /// S04, US-14: switch, the question keeps its place in every variant.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nguyên vị trí câu'**
  String get questionEditorKeepPosition;

  /// S04, US-14: switch, answers A–D are not shuffled.
  ///
  /// In vi, this message translates to:
  /// **'Không đảo thứ tự đáp án'**
  String get questionEditorLockOptionOrder;

  /// S04, US-14: yellow hint when an answer names other answers.
  ///
  /// In vi, this message translates to:
  /// **'Đáp án {letter} nhắc tới vị trí đáp án khác. Bật \'Không đảo thứ tự đáp án\'?'**
  String questionEditorLockHint(String letter);

  /// S04, US-14: hint button that turns on the answer-order lock.
  ///
  /// In vi, this message translates to:
  /// **'Bật'**
  String get questionEditorLockHintAccept;

  /// S04, US-14: hint button that closes the hint for good.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get questionEditorLockHintDismiss;

  /// Mục trong bảng ⋮ của S05 mở S06 (US-15)
  ///
  /// In vi, this message translates to:
  /// **'Dán nhiều câu'**
  String get examSetActionPaste;

  /// Tiêu đề S06 (US-15)
  ///
  /// In vi, this message translates to:
  /// **'Dán nhiều câu'**
  String get pasteTitle;

  /// Tiêu đề khung hướng dẫn cú pháp ở S06
  ///
  /// In vi, this message translates to:
  /// **'Cách viết để app tự nhận câu'**
  String get pasteSyntaxTitle;

  /// Ví dụ cú pháp ngắn ở S06
  ///
  /// In vi, this message translates to:
  /// **'Câu 1. Nội dung câu hỏi\nA. Đáp án A\n*B. Đáp án đúng có dấu *\nC. Đáp án C\nD. Đáp án D'**
  String get pasteSyntaxExample;

  /// Ghi chú dưới ví dụ cú pháp ở S06
  ///
  /// In vi, this message translates to:
  /// **'Hoặc thêm dòng “Đáp án: B” ngay sau câu.'**
  String get pasteSyntaxAnswerLine;

  /// Nút mở ví dụ đầy đủ ở S06
  ///
  /// In vi, this message translates to:
  /// **'Xem ví dụ đầy đủ'**
  String get pasteShowFullExample;

  /// Tiêu đề bảng ví dụ đầy đủ ở S06
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ đầy đủ'**
  String get pasteFullExampleTitle;

  /// Ví dụ đầy đủ ở S06: nhiều dòng, các kiểu đánh số
  ///
  /// In vi, this message translates to:
  /// **'Câu 1. Tập xác định của hàm số y = √(x − 1) là:\nA. (−∞; 1]\n*B. [1; +∞)\nC. (1; +∞)\nD. ℝ\n\nCâu 2: Cho các mệnh đề sau:\n(1) 2 là số nguyên tố.\n(2) 9 là số chính phương.\nSố mệnh đề đúng là:\nA) 0\nB) 1\nC) 2\nD) 3\nĐáp án: C\n\n3. Số tập con của một tập có 3 phần tử là:\na. 3    b. 6    *c. 8    d. 9'**
  String get pasteFullExample;

  /// Giải thích cú pháp trong bảng ví dụ đầy đủ
  ///
  /// In vi, this message translates to:
  /// **'Đầu câu viết “Câu 1.”, “Câu 1:”, “1.” hoặc “1)”. Đầu đáp án viết “A.”, “A)” hoặc “a.”; nhiều đáp án trên một dòng thì cách nhau bằng phím Tab. Câu hỏi được giữ nguyên xuống dòng. Câu không có đáp án đúng sẽ bị báo lỗi để bạn chọn.'**
  String get pasteFullExampleNotes;

  /// Nhãn ô văn bản S06
  ///
  /// In vi, this message translates to:
  /// **'Nội dung đã dán'**
  String get pasteFieldLabel;

  /// Nhãn ô văn bản S06 khi đã nhận ra câu
  ///
  /// In vi, this message translates to:
  /// **'Nội dung đã dán · {count} câu'**
  String pasteFieldLabelCount(int count);

  /// Gợi ý trong ô văn bản S06
  ///
  /// In vi, this message translates to:
  /// **'Dán câu hỏi copy từ Word hoặc Zalo vào đây'**
  String get pasteFieldHint;

  /// Nút chính S06
  ///
  /// In vi, this message translates to:
  /// **'Phân tích'**
  String get pasteAnalyze;

  /// Snackbar khi Phân tích không ra câu nào
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy câu nào. Mỗi câu bắt đầu bằng “Câu 1.” và có các dòng “A.” đến “D.”.'**
  String get pasteNothingFound;

  /// Tiêu đề S07
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get pastePreviewTitle;

  /// Dòng phụ của tiêu đề S07
  ///
  /// In vi, this message translates to:
  /// **'Tìm thấy {count} câu'**
  String pastePreviewFound(int count);

  /// Chip đếm câu hợp lệ ở S07
  ///
  /// In vi, this message translates to:
  /// **'{count} hợp lệ'**
  String pasteValidCount(int count);

  /// Chip đếm câu lỗi ở S07
  ///
  /// In vi, this message translates to:
  /// **'{count} lỗi'**
  String pasteErrorCount(int count);

  /// Tiêu đề thẻ câu ở S07
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}'**
  String pasteQuestionNumber(int number);

  /// Chip trên thẻ câu hợp lệ ở S07
  ///
  /// In vi, this message translates to:
  /// **'Hợp lệ'**
  String get pasteValid;

  /// Hướng dẫn trên thẻ câu lỗi ở S07
  ///
  /// In vi, this message translates to:
  /// **'Sửa ngay tại đây. Chạm chữ cái để chọn đáp án đúng.'**
  String get pasteFixHint;

  /// Gợi ý ô nội dung trên thẻ câu lỗi
  ///
  /// In vi, this message translates to:
  /// **'Nhập nội dung câu hỏi'**
  String get pasteContentHint;

  /// Lỗi câu dán: không có nội dung
  ///
  /// In vi, this message translates to:
  /// **'Thiếu nội dung câu hỏi'**
  String get pasteProblemMissingContent;

  /// Lỗi câu dán: thiếu một đáp án
  ///
  /// In vi, this message translates to:
  /// **'Thiếu đáp án {letter}'**
  String pasteProblemMissingOption(String letter);

  /// Lỗi câu dán: không có * hay dòng Đáp án
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đáp án đúng'**
  String get pasteProblemMissingCorrect;

  /// Lỗi câu dán: nhiều dấu *
  ///
  /// In vi, this message translates to:
  /// **'Nhiều đáp án có dấu *'**
  String get pasteProblemMultipleCorrect;

  /// Lỗi câu dán: * và Đáp án chỉ hai đáp án khác nhau
  ///
  /// In vi, this message translates to:
  /// **'Dấu * và dòng “Đáp án” không khớp'**
  String get pasteProblemConflictingAnswer;

  /// Lỗi câu dán: một chữ cái đáp án lặp lại
  ///
  /// In vi, this message translates to:
  /// **'Có hai đáp án {letter}, đã giữ dòng đầu'**
  String pasteProblemDuplicateOption(String letter);

  /// Lỗi câu dán: đáp án E trở đi
  ///
  /// In vi, this message translates to:
  /// **'Có đáp án {letter}, chỉ nhận A đến D'**
  String pasteProblemExtraOption(String letter);

  /// Nút chính S07 khi mọi câu hợp lệ
  ///
  /// In vi, this message translates to:
  /// **'Thêm {count} câu'**
  String pasteAddAll(int count);

  /// Nút chính S07 khi còn câu lỗi (câu lỗi không được thêm)
  ///
  /// In vi, this message translates to:
  /// **'Thêm {count} câu hợp lệ'**
  String pasteAddValid(int count);

  /// Snackbar ở S05 sau khi thêm
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm {count} câu'**
  String pasteAdded(int count);

  /// Tiêu đề hộp thoại khi số câu dán vượt Số câu
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề không đủ chỗ'**
  String get pasteNoRoomTitle;

  /// Hộp thoại khi số câu dán vượt chỗ còn lại
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề còn {room} chỗ. Chỉ thêm {room} câu đầu, hay tăng số câu của bộ đề lên {total}?'**
  String pasteNoRoomMessage(int room, int total);

  /// Hộp thoại khi bộ đề đã đủ câu
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề đã đủ {planned} câu. Tăng số câu của bộ đề lên {total} để thêm?'**
  String pasteFullMessage(int planned, int total);

  /// Nút trong hộp thoại hết chỗ
  ///
  /// In vi, this message translates to:
  /// **'Thêm {room} câu đầu'**
  String pasteAddFirst(int room);

  /// Nút trong hộp thoại hết chỗ
  ///
  /// In vi, this message translates to:
  /// **'Tăng lên {total} câu'**
  String pasteGrow(int total);

  /// Hộp thoại khi rời S06/S07 lúc còn nội dung
  ///
  /// In vi, this message translates to:
  /// **'Bỏ nội dung đã dán?'**
  String get pasteDiscardTitle;

  /// Nội dung hộp thoại rời S06/S07
  ///
  /// In vi, this message translates to:
  /// **'Các câu chưa được thêm vào bộ đề.'**
  String get pasteDiscardMessage;

  /// Nút xác nhận rời S06/S07
  ///
  /// In vi, this message translates to:
  /// **'Bỏ'**
  String get pasteDiscard;

  /// S08, US-17: tiêu đề bảng trộn đề
  ///
  /// In vi, this message translates to:
  /// **'Trộn đề'**
  String get shuffleSheetTitle;

  /// S08, US-17: tiêu đề bảng khi thêm mã đề vào bộ đề đã trộn
  ///
  /// In vi, this message translates to:
  /// **'Thêm mã đề'**
  String get shuffleSheetAddTitle;

  /// S08, US-17: tiêu đề bảng khi trộn lại toàn bộ
  ///
  /// In vi, this message translates to:
  /// **'Trộn lại toàn bộ'**
  String get shuffleSheetReshuffleTitle;

  /// S08: dòng phụ dưới tiêu đề
  ///
  /// In vi, this message translates to:
  /// **'{count} câu · {score} điểm · tạo các mã đề khác nhau'**
  String shuffleSheetSubtitle(int count, String score);

  /// S08: nhãn ô số mã đề
  ///
  /// In vi, this message translates to:
  /// **'Số mã đề'**
  String get shuffleSheetCount;

  /// S08: nút giảm số mã đề (trợ năng)
  ///
  /// In vi, this message translates to:
  /// **'Giảm'**
  String get shuffleSheetDecrease;

  /// S08: nút tăng số mã đề (trợ năng)
  ///
  /// In vi, this message translates to:
  /// **'Tăng'**
  String get shuffleSheetIncrease;

  /// S08: nhãn ô mã đề đầu tiên
  ///
  /// In vi, this message translates to:
  /// **'Mã bắt đầu'**
  String get shuffleSheetStartCode;

  /// S08: các mã sẽ tạo
  ///
  /// In vi, this message translates to:
  /// **'Sẽ tạo: {codes}'**
  String shuffleSheetPreview(String codes);

  /// S08: các mã sẽ tạo khi nhiều mã
  ///
  /// In vi, this message translates to:
  /// **'Sẽ tạo: {first} đến {last}'**
  String shuffleSheetPreviewRange(int first, int last);

  /// S08: công tắc đảo thứ tự câu
  ///
  /// In vi, this message translates to:
  /// **'Đảo thứ tự câu'**
  String get shuffleSheetShuffleQuestions;

  /// S08: công tắc đảo thứ tự đáp án
  ///
  /// In vi, this message translates to:
  /// **'Đảo thứ tự đáp án'**
  String get shuffleSheetShuffleOptions;

  /// S08: dòng phụ của công tắc đảo đáp án
  ///
  /// In vi, this message translates to:
  /// **'Trừ các câu đã khoá thứ tự'**
  String get shuffleSheetShuffleOptionsHint;

  /// S08: ghi chú khoá bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Sau khi trộn, bộ đề sẽ bị khoá để đáp án các mã luôn khớp. Muốn sửa câu hỏi, hãy nhân bản bộ đề.'**
  String get shuffleSheetLockNote;

  /// S08: nút tạo mã đề
  ///
  /// In vi, this message translates to:
  /// **'Tạo {count} mã đề'**
  String shuffleSheetCreate(int count);

  /// S08: nút thêm mã đề
  ///
  /// In vi, this message translates to:
  /// **'Thêm {count} mã đề'**
  String shuffleSheetAdd(int count);

  /// S08: lỗi số mã đề
  ///
  /// In vi, this message translates to:
  /// **'Số mã đề từ 1 đến {max}'**
  String shuffleSheetErrorCount(int max);

  /// S08: lỗi mã đề ngoài 100–999
  ///
  /// In vi, this message translates to:
  /// **'Mã đề gồm 3 chữ số, từ {min} đến {max}'**
  String shuffleSheetErrorCodeRange(int min, int max);

  /// S08: lỗi trùng mã đề
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề đã có mã trong khoảng này'**
  String get shuffleSheetErrorCodeTaken;

  /// DS-06: hộp thoại xác nhận khoá khi trộn lần đầu
  ///
  /// In vi, this message translates to:
  /// **'Trộn đề và khoá bộ đề?'**
  String get shuffleLockTitle;

  /// DS-06: nội dung hộp thoại khoá
  ///
  /// In vi, this message translates to:
  /// **'Sau khi trộn, câu hỏi và đáp án không sửa được nữa để đáp án của các mã đề luôn khớp. Muốn sửa, hãy nhân bản bộ đề.'**
  String get shuffleLockMessage;

  /// DS-06: nút xác nhận trộn và khoá
  ///
  /// In vi, this message translates to:
  /// **'Trộn đề'**
  String get shuffleLockConfirm;

  /// DS-06: cảnh báo LOW_DIVERSITY
  ///
  /// In vi, this message translates to:
  /// **'Đề hơi ngắn so với số mã'**
  String get shuffleLowDiversityTitle;

  /// DS-06: nội dung cảnh báo LOW_DIVERSITY
  ///
  /// In vi, this message translates to:
  /// **'Đề chỉ có {questions} câu nên {count} mã đề sẽ khá giống nhau. Nên giảm còn {suggested} mã hoặc thêm câu hỏi.'**
  String shuffleLowDiversityMessage(int questions, int count, int suggested);

  /// DS-06: quay lại bảng trộn
  ///
  /// In vi, this message translates to:
  /// **'Sửa lại'**
  String get shuffleLowDiversityFix;

  /// DS-06: vẫn tạo mã đề
  ///
  /// In vi, this message translates to:
  /// **'Vẫn tạo'**
  String get shuffleLowDiversityContinue;

  /// US-17-AC4: xác nhận trộn lại
  ///
  /// In vi, this message translates to:
  /// **'Trộn lại toàn bộ?'**
  String get shuffleReshuffleTitle;

  /// US-17-AC4: cảnh báo PDF cũ không dùng được
  ///
  /// In vi, this message translates to:
  /// **'{count} mã đề hiện có sẽ bị xoá và tạo lại. Các PDF đã xuất trước đó sẽ không dùng được nữa.'**
  String shuffleReshuffleMessage(int count);

  /// US-17-AC4: nút xác nhận trộn lại
  ///
  /// In vi, this message translates to:
  /// **'Trộn lại'**
  String get shuffleReshuffleConfirm;

  /// Thông báo sau khi tạo mã đề
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo {count} mã đề'**
  String shuffleCreated(int count);

  /// Thông báo khi trộn hoặc lưu mã đề lỗi
  ///
  /// In vi, this message translates to:
  /// **'Chưa trộn được đề. Hãy thử lại.'**
  String get shuffleFailed;

  /// Mục bảng ⋮: trộn lại toàn bộ mã đề
  ///
  /// In vi, this message translates to:
  /// **'Trộn lại toàn bộ'**
  String get examSetActionReshuffle;

  /// No description provided for @examSetActionReshufflePending.
  ///
  /// In vi, this message translates to:
  /// **'Có phiếu đang chờ chọn mã đề'**
  String get examSetActionReshufflePending;

  /// Mục bảng ⋮: lý do không trộn lại được
  ///
  /// In vi, this message translates to:
  /// **'Đã có {count} bài được chấm'**
  String examSetActionReshuffleGraded(int count);

  /// Tab Mã đề: trạng thái rỗng
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mã đề'**
  String get variantListEmptyTitle;

  /// Tab Mã đề: hướng dẫn khi rỗng
  ///
  /// In vi, this message translates to:
  /// **'Soạn đủ câu hỏi rồi chạm “Trộn đề” để tạo các mã đề.'**
  String get variantListEmptyMessage;

  /// Tab Mã đề: số mã đề
  ///
  /// In vi, this message translates to:
  /// **'{count} mã đề'**
  String variantListCount(int count);

  /// Tab Mã đề: tên một mã đề
  ///
  /// In vi, this message translates to:
  /// **'Mã đề {code}'**
  String variantListCode(int code);

  /// Tab Mã đề: số câu đáp án A/B/C/D
  ///
  /// In vi, this message translates to:
  /// **'A: {a} · B: {b} · C: {c} · D: {d}'**
  String variantListDistribution(int a, int b, int c, int d);

  /// Tab Mã đề: nút thêm mã đề
  ///
  /// In vi, this message translates to:
  /// **'Thêm mã đề'**
  String get variantListAdd;

  /// Tab Mã đề: lỗi tải
  ///
  /// In vi, this message translates to:
  /// **'Không tải được mã đề'**
  String get variantListLoadFailed;

  /// Tab Mã đề: phân đoạn danh sách mã
  ///
  /// In vi, this message translates to:
  /// **'Danh sách mã'**
  String get variantTabList;

  /// Tab Mã đề: phân đoạn bảng đáp án
  ///
  /// In vi, this message translates to:
  /// **'Bảng đáp án'**
  String get variantTabAnswerTable;

  /// Tab Mã đề: dải báo bộ đề đã khoá
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề đã khoá sau khi trộn.'**
  String get variantLockedBanner;

  /// Thẻ mã đề: số câu
  ///
  /// In vi, this message translates to:
  /// **'{count} câu'**
  String variantCardQuestions(int count);

  /// Thẻ mã đề: liên kết xem trước
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get variantCardPreview;

  /// Thẻ mã đề: nhãn trợ năng
  ///
  /// In vi, this message translates to:
  /// **'Mã đề {code}, {count} câu. A: {a}, B: {b}, C: {c}, D: {d}. Xem trước'**
  String variantCardSemantics(int code, int count, int a, int b, int c, int d);

  /// Tóm tắt độ giống khi trong ngưỡng
  ///
  /// In vi, this message translates to:
  /// **'Hai mã giống nhau nhiều nhất: {first} và {second}, trùng {percent}% đáp án. Mức tốt.'**
  String variantSimilarGood(int first, int second, int percent);

  /// Tóm tắt độ giống khi vượt ngưỡng
  ///
  /// In vi, this message translates to:
  /// **'Hai mã giống nhau nhiều nhất: {first} và {second}, trùng {percent}% đáp án. Mức cao, nên trộn lại.'**
  String variantSimilarHigh(int first, int second, int percent);

  /// Bảng đáp án: tiêu đề cột câu
  ///
  /// In vi, this message translates to:
  /// **'Câu'**
  String get answerTableQuestionHeader;

  /// Bảng đáp án: nhãn hàng
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}'**
  String answerTableRow(int number);

  /// Bảng đáp án: nút chia sẻ ảnh
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ bảng đáp án'**
  String get answerTableShare;

  /// Bảng đáp án: lỗi tạo hoặc chia sẻ ảnh
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được ảnh bảng đáp án. Thử lại.'**
  String get answerTableShareFailed;

  /// Ảnh bảng đáp án: tiêu đề
  ///
  /// In vi, this message translates to:
  /// **'Bảng đáp án – {title}'**
  String answerTableImageTitle(String title);

  /// Ảnh bảng đáp án: số trang
  ///
  /// In vi, this message translates to:
  /// **'Trang {page}/{total}'**
  String answerTableImagePage(int page, int total);

  /// Tên tệp ảnh bảng đáp án (không dấu, không khoảng trắng)
  ///
  /// In vi, this message translates to:
  /// **'bang-dap-an'**
  String get answerTableFileName;

  /// Xem trước mã đề: vị trí trong số mã
  ///
  /// In vi, this message translates to:
  /// **'/ {count} mã'**
  String variantPreviewOf(int count);

  /// Xem trước mã đề: nút mã trước
  ///
  /// In vi, this message translates to:
  /// **'Mã trước'**
  String get variantPreviewPrevious;

  /// Xem trước mã đề: nút mã sau
  ///
  /// In vi, this message translates to:
  /// **'Mã sau'**
  String get variantPreviewNext;

  /// Xem trước mã đề: công tắc hiện số câu gốc
  ///
  /// In vi, this message translates to:
  /// **'Hiện câu gốc'**
  String get variantPreviewShowOriginal;

  /// Xem trước mã đề: số câu trong mã
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}'**
  String variantPreviewQuestion(int number);

  /// Xem trước mã đề: số câu trong đề gốc
  ///
  /// In vi, this message translates to:
  /// **'Câu {number} gốc'**
  String variantPreviewOriginal(int number);

  /// Xem trước mã đề: nhãn trợ năng của dấu đáp án đúng
  ///
  /// In vi, this message translates to:
  /// **'Đáp án đúng'**
  String get variantPreviewCorrect;

  /// Xem trước mã đề: mã đã bị xoá
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy mã đề'**
  String get variantPreviewNotFound;

  /// Xem trước mã đề: dữ liệu lưu không khớp câu hỏi
  ///
  /// In vi, this message translates to:
  /// **'Mã đề không khớp bộ đề'**
  String get variantPreviewMismatch;

  /// Xem trước mã đề: hướng dẫn khi không khớp
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã lưu của mã {code} không khớp câu hỏi hiện có. Hãy trộn lại bộ đề.'**
  String variantPreviewMismatchMessage(int code);

  /// Tiêu đề nhóm trong tab Cài đặt (T01)
  ///
  /// In vi, this message translates to:
  /// **'IN ẤN VÀ PHÂN LOẠI'**
  String get settingsSectionPrinting;

  /// Mục trong Cài đặt và tiêu đề màn hình T02 (US-19)
  ///
  /// In vi, this message translates to:
  /// **'Thông tin in trên đề'**
  String get printHeaderTitle;

  /// Nhãn khung xem trước đầu đề (T02)
  ///
  /// In vi, this message translates to:
  /// **'Xem trước phần đầu đề'**
  String get printHeaderPreviewLabel;

  /// Nhãn ô Sở/Phòng (T02)
  ///
  /// In vi, this message translates to:
  /// **'Sở / Phòng GD&ĐT'**
  String get printHeaderFieldDepartment;

  /// Gợi ý ô Sở/Phòng (T02)
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Sở GD&ĐT [Tỉnh]'**
  String get printHeaderFieldDepartmentHint;

  /// Nhãn ô tên trường (T02)
  ///
  /// In vi, this message translates to:
  /// **'Tên trường'**
  String get printHeaderFieldSchool;

  /// Gợi ý ô tên trường (T02)
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Trường THPT [Tên trường]'**
  String get printHeaderFieldSchoolHint;

  /// Nhãn ô tổ chuyên môn (T02)
  ///
  /// In vi, this message translates to:
  /// **'Tổ chuyên môn'**
  String get printHeaderFieldGroup;

  /// Gợi ý ô tổ chuyên môn (T02)
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Tổ Toán – Tin'**
  String get printHeaderFieldGroupHint;

  /// Nhãn ô năm học (T02)
  ///
  /// In vi, this message translates to:
  /// **'Năm học'**
  String get printHeaderFieldSchoolYear;

  /// Gợi ý ô năm học (T02)
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: 2026–2027'**
  String get printHeaderFieldSchoolYearHint;

  /// Ghi chú dưới form T02
  ///
  /// In vi, this message translates to:
  /// **'Ô để trống sẽ không in lên đề. Kỳ kiểm tra, môn và lớp lấy từ từng bộ đề.'**
  String get printHeaderNote;

  /// Snackbar sau khi lưu thông tin in trên đề
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get printHeaderSaved;

  /// Snackbar khi lưu thất bại (T02)
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được thông tin in trên đề. Hãy thử lại.'**
  String get printHeaderSaveFailed;

  /// Tiêu đề lỗi khi đọc cài đặt (T02)
  ///
  /// In vi, this message translates to:
  /// **'Không mở được thông tin in trên đề'**
  String get printHeaderLoadFailed;

  /// Mô tả lỗi khi đọc cài đặt (T02)
  ///
  /// In vi, this message translates to:
  /// **'Hãy quay lại rồi mở lại màn hình này.'**
  String get printHeaderLoadFailedMessage;

  /// Kỳ kiểm tra mẫu trong khung xem trước (T02)
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra 15 phút'**
  String get printHeaderSampleExamPeriod;

  /// Môn mẫu trong khung xem trước (T02)
  ///
  /// In vi, this message translates to:
  /// **'Toán'**
  String get printHeaderSampleSubject;

  /// Dòng môn và lớp trên đầu đề
  ///
  /// In vi, this message translates to:
  /// **'Môn: {subject} – Lớp {grade}'**
  String examHeaderSubjectGrade(String subject, int grade);

  /// Dòng môn trên đầu đề khi bộ đề chưa có lớp
  ///
  /// In vi, this message translates to:
  /// **'Môn: {subject}'**
  String examHeaderSubject(String subject);

  /// Dòng lớp trên đầu đề khi không có môn
  ///
  /// In vi, this message translates to:
  /// **'Lớp {grade}'**
  String examHeaderGrade(int grade);

  /// Dòng năm học trên đầu đề
  ///
  /// In vi, this message translates to:
  /// **'Năm học {year}'**
  String examHeaderSchoolYear(String year);

  /// Dòng thời gian làm bài trên đầu đề
  ///
  /// In vi, this message translates to:
  /// **'Thời gian: {minutes} phút'**
  String examHeaderDuration(String minutes);

  /// Dòng điền họ tên và số báo danh dưới đầu đề
  ///
  /// In vi, this message translates to:
  /// **'Họ tên: ……………………… SBD: ………'**
  String get examHeaderStudent;

  /// Ô mã đề ở đầu đề
  ///
  /// In vi, this message translates to:
  /// **'Mã đề {code}'**
  String examHeaderVariantCode(int code);

  /// Nhãn ô kỳ kiểm tra trong form bộ đề (S03, US-19)
  ///
  /// In vi, this message translates to:
  /// **'Kỳ kiểm tra'**
  String get examSetFieldExamPeriod;

  /// Gợi ý ô kỳ kiểm tra (S03)
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Kiểm tra giữa kỳ I'**
  String get examSetFieldExamPeriodHint;

  /// Số câu in đậm đầu mỗi câu trên đề thi (PDF)
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}.'**
  String examPaperQuestionLabel(int number);

  /// Dòng số trang dưới cột phải đầu đề thi (PDF)
  ///
  /// In vi, this message translates to:
  /// **'(Đề có {count} trang)'**
  String examPaperPageCount(int count);

  /// Chân mỗi trang đề thi (PDF)
  ///
  /// In vi, this message translates to:
  /// **'Mã đề {code} – Trang {page}/{pages}'**
  String examPaperFooter(int code, int page, int pages);

  /// Tiêu đề phần I trên đề thi 3 phần (PDF), in đậm
  ///
  /// In vi, this message translates to:
  /// **'PHẦN I. Câu trắc nghiệm nhiều phương án lựa chọn.'**
  String get examPaperPartOne;

  /// Dòng hướng dẫn sau tiêu đề phần I trên đề thi 3 phần (PDF)
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =1{Thí sinh trả lời câu 1.} other{Thí sinh trả lời từ câu 1 đến câu {count}.}} Mỗi câu chỉ chọn một phương án.'**
  String examPaperPartOneGuide(int count);

  /// Tiêu đề phần II trên đề thi 3 phần (PDF), in đậm
  ///
  /// In vi, this message translates to:
  /// **'PHẦN II. Câu trắc nghiệm đúng sai.'**
  String get examPaperPartTwo;

  /// Dòng hướng dẫn sau tiêu đề phần II trên đề thi 3 phần (PDF)
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =1{Thí sinh trả lời câu 1.} other{Thí sinh trả lời từ câu 1 đến câu {count}.}} Ở mỗi ý a), b), c), d) của mỗi câu, chọn đúng hoặc sai.'**
  String examPaperPartTwoGuide(int count);

  /// Tiêu đề phần III trên đề thi 3 phần (PDF), in đậm
  ///
  /// In vi, this message translates to:
  /// **'PHẦN III. Câu trắc nghiệm trả lời ngắn.'**
  String get examPaperPartThree;

  /// Dòng hướng dẫn sau tiêu đề phần III trên đề thi 3 phần (PDF)
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =1{Thí sinh trả lời câu 1.} other{Thí sinh trả lời từ câu 1 đến câu {count}.}} Ghi và tô đáp số vào phiếu trả lời.'**
  String examPaperPartThreeGuide(int count);

  /// Dòng cuối đề thi (PDF)
  ///
  /// In vi, this message translates to:
  /// **'----- HẾT -----'**
  String get examPaperEnd;

  /// Nút mở PDF đề của mã đề ở màn xem trước mã đề (S10)
  ///
  /// In vi, this message translates to:
  /// **'Xem PDF'**
  String get examPdfOpen;

  /// Nhãn bộ chọn cỡ chữ của đề ở màn xem PDF
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ'**
  String get examPdfFontSize;

  /// Một lựa chọn cỡ chữ của đề (11/12/13)
  ///
  /// In vi, this message translates to:
  /// **'{size} pt'**
  String examPdfFontSizeValue(int size);

  /// Trạng thái đang dựng PDF đề
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo PDF…'**
  String get examPdfBuilding;

  /// Tiêu đề lỗi khi dựng PDF đề thất bại
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được PDF đề'**
  String get examPdfFailed;

  /// Giải thích lỗi dựng PDF đề
  ///
  /// In vi, this message translates to:
  /// **'Có ảnh minh hoạ không mở được hoặc dữ liệu đề bị lỗi. Hãy quay lại rồi thử lại.'**
  String get examPdfFailedMessage;

  /// US-21-AC4: tiêu đề xác nhận trộn lại khi đã xuất PDF
  ///
  /// In vi, this message translates to:
  /// **'Đề đã phát hành. Trộn lại toàn bộ?'**
  String get shuffleReshufflePublishedTitle;

  /// US-21-AC4: cảnh báo trộn lại khi đã xuất PDF
  ///
  /// In vi, this message translates to:
  /// **'{count} mã đề hiện có sẽ bị xoá và tạo lại. Bộ đề đã xuất PDF từ ngày {date}: các bản đã in sẽ không chấm được nữa.'**
  String shuffleReshufflePublishedMessage(int count, DateTime date);

  /// S09: nút mở bảng xuất PDF
  ///
  /// In vi, this message translates to:
  /// **'Xuất PDF'**
  String get variantListExport;

  /// S12: tiêu đề bảng
  ///
  /// In vi, this message translates to:
  /// **'Xuất PDF'**
  String get exportSheetTitle;

  /// S12: nhãn danh sách mã
  ///
  /// In vi, this message translates to:
  /// **'Mã đề'**
  String get exportSheetCodes;

  /// S12: nhãn nhóm kiểu xuất
  ///
  /// In vi, this message translates to:
  /// **'Kiểu xuất'**
  String get exportSheetKind;

  /// S12: kiểu xuất 1
  ///
  /// In vi, this message translates to:
  /// **'Mỗi mã một file'**
  String get exportKindPerVariant;

  /// S12: mô tả kiểu xuất 1
  ///
  /// In vi, this message translates to:
  /// **'Đề + 1 trang phiếu trả lời có QR'**
  String get exportKindPerVariantHint;

  /// S12: kiểu xuất 2
  ///
  /// In vi, this message translates to:
  /// **'Gộp để in'**
  String get exportKindCombined;

  /// S12: mô tả kiểu xuất 2
  ///
  /// In vi, this message translates to:
  /// **'Một file, mỗi mã lặp theo số bản'**
  String get exportKindCombinedHint;

  /// S12: kiểu xuất 3
  ///
  /// In vi, this message translates to:
  /// **'Chỉ phiếu trả lời'**
  String get exportKindSheets;

  /// S12: mô tả kiểu xuất 3
  ///
  /// In vi, this message translates to:
  /// **'Khi đề đã in sẵn hoặc chiếu lên bảng'**
  String get exportKindSheetsHint;

  /// S12: ô số bản
  ///
  /// In vi, this message translates to:
  /// **'Số bản mỗi mã'**
  String get exportCopies;

  /// S12: nút giảm số bản
  ///
  /// In vi, this message translates to:
  /// **'Giảm'**
  String get exportCopiesDecrease;

  /// S12: nút tăng số bản
  ///
  /// In vi, this message translates to:
  /// **'Tăng'**
  String get exportCopiesIncrease;

  /// S12: lỗi số bản
  ///
  /// In vi, this message translates to:
  /// **'Từ 1 đến {max} bản'**
  String exportCopiesRange(int max);

  /// S12: công tắc xen kẽ
  ///
  /// In vi, this message translates to:
  /// **'Xếp xen kẽ mã đề'**
  String get exportInterleave;

  /// S12: mô tả xen kẽ, ví dụ 101, 102, 101
  ///
  /// In vi, this message translates to:
  /// **'{sample}… để em ngồi cạnh khác mã'**
  String exportInterleaveHint(String sample);

  /// S12: ô kèm đáp án
  ///
  /// In vi, this message translates to:
  /// **'Kèm file đáp án cho giáo viên'**
  String get exportAnswerKey;

  /// S12: lỗi chưa chọn mã
  ///
  /// In vi, this message translates to:
  /// **'Chọn ít nhất một mã đề'**
  String get exportNoCode;

  /// S12: nút tạo file
  ///
  /// In vi, this message translates to:
  /// **'Tạo file PDF'**
  String get exportCreate;

  /// S13: tiêu đề màn
  ///
  /// In vi, this message translates to:
  /// **'Xuất PDF'**
  String get exportScreenTitle;

  /// S13: tiến trình
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo {done}/{total} mã…'**
  String exportBuilding(int done, int total);

  /// S13: ghi file sau khi dựng xong
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu file…'**
  String get exportSaving;

  /// S13: lỗi
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được file PDF'**
  String get exportFailed;

  /// S13: nút thử lại
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get exportRetry;

  /// S13: tiêu đề hoàn tất
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =1{Đã tạo xong 1 file} other{Đã tạo xong {count} file}}'**
  String exportDoneTitle(int count);

  /// S13: tóm tắt kiểu 1
  ///
  /// In vi, this message translates to:
  /// **'{codes} mã đề, mỗi mã một file'**
  String exportSummaryPerVariant(int codes);

  /// S13: tóm tắt kiểu 2
  ///
  /// In vi, this message translates to:
  /// **'{codes} mã đề × {copies} bản'**
  String exportSummaryCombined(int codes, int copies);

  /// S13: tóm tắt kiểu 2 xen kẽ
  ///
  /// In vi, this message translates to:
  /// **'{codes} mã đề × {copies} bản, xếp xen kẽ'**
  String exportSummaryCombinedInterleaved(int codes, int copies);

  /// S13: tóm tắt kiểu 3
  ///
  /// In vi, this message translates to:
  /// **'Phiếu trả lời của {codes} mã đề'**
  String exportSummarySheets(int codes);

  /// S13: dòng phụ file gộp
  ///
  /// In vi, this message translates to:
  /// **'{copies} bản · {pages} trang · {size}'**
  String exportFileCombined(int copies, int pages, String size);

  /// S13: dòng phụ một file
  ///
  /// In vi, this message translates to:
  /// **'{pages} trang · {size}'**
  String exportFilePages(int pages, String size);

  /// S13: dòng phụ file đáp án
  ///
  /// In vi, this message translates to:
  /// **'{pages} trang · bảng đáp án {codes} mã'**
  String exportFileAnswerKey(int pages, int codes);

  /// Cỡ file
  ///
  /// In vi, this message translates to:
  /// **'{size} KB'**
  String exportSizeKb(String size);

  /// Cỡ file
  ///
  /// In vi, this message translates to:
  /// **'{size} MB'**
  String exportSizeMb(String size);

  /// S13: nút xem file
  ///
  /// In vi, this message translates to:
  /// **'Mở {name}'**
  String exportOpenFile(String name);

  /// S13: lưu ý khi in
  ///
  /// In vi, this message translates to:
  /// **'Khi in, chọn tỷ lệ 100% và tắt “Vừa trang” để app chấm phiếu chính xác.'**
  String get exportPrintNote;

  /// S13: nút in
  ///
  /// In vi, this message translates to:
  /// **'In ngay'**
  String get exportPrint;

  /// S13: nút chia sẻ
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get exportShare;

  /// S13: nút lưu
  ///
  /// In vi, this message translates to:
  /// **'Lưu vào máy'**
  String get exportSave;

  /// S13: đã lưu
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =1{Đã lưu 1 file vào Download} other{Đã lưu {count} file vào Download}}'**
  String exportSaved(int count);

  /// S13: in, chia sẻ hoặc lưu lỗi
  ///
  /// In vi, this message translates to:
  /// **'Không thực hiện được. Hãy thử lại.'**
  String get exportActionFailed;

  /// File đáp án: tiêu đề
  ///
  /// In vi, this message translates to:
  /// **'Đáp án – {title}'**
  String exportAnswerKeyTitle(String title);

  /// File đáp án: lớp
  ///
  /// In vi, this message translates to:
  /// **'Lớp {grade}'**
  String exportAnswerKeyGrade(int grade);

  /// File đáp án: số mã
  ///
  /// In vi, this message translates to:
  /// **'{count} mã đề'**
  String exportAnswerKeyCodes(int count);

  /// File đáp án: cột câu
  ///
  /// In vi, this message translates to:
  /// **'Câu'**
  String get exportAnswerKeyQuestion;

  /// File đáp án: chân trang
  ///
  /// In vi, this message translates to:
  /// **'Trang {page}/{pages}'**
  String exportAnswerKeyFooter(int page, int pages);

  /// Mục bảng thao tác bộ đề: mở camera chấm bài
  ///
  /// In vi, this message translates to:
  /// **'Chấm bài'**
  String get examSetActionGrade;

  /// Nhãn thẻ bộ đề chấm gần nhất (C01)
  ///
  /// In vi, this message translates to:
  /// **'TIẾP TỤC CHẤM'**
  String get gradingContinueLabel;

  /// Dòng phụ thẻ tiếp tục chấm
  ///
  /// In vi, this message translates to:
  /// **'{meta} · {variants} mã đề · {graded} bài đã chấm'**
  String gradingHeroMeta(String meta, int variants, int graded);

  /// Dòng phụ thẻ tiếp tục chấm khi bộ đề chưa có môn, lớp
  ///
  /// In vi, this message translates to:
  /// **'{variants} mã đề · {graded} bài đã chấm'**
  String gradingHeroMetaPlain(int variants, int graded);

  /// Nút mở camera chấm bài
  ///
  /// In vi, this message translates to:
  /// **'Mở camera'**
  String get gradingOpenCamera;

  /// Tiêu đề danh sách bộ đề chấm được
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề đã trộn'**
  String get gradingShuffledSets;

  /// Dòng phụ một bộ đề trong danh sách chấm
  ///
  /// In vi, this message translates to:
  /// **'{meta} · {variants} mã'**
  String gradingSetMeta(String meta, int variants);

  /// Dòng phụ bộ đề chưa có môn, lớp
  ///
  /// In vi, this message translates to:
  /// **'{variants} mã'**
  String gradingSetMetaPlain(int variants);

  /// Số bài đã chấm của bộ đề
  ///
  /// In vi, this message translates to:
  /// **'{count} bài'**
  String gradingSetGraded(int count);

  /// Nhãn trợ năng nút camera của một bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Chấm {title}'**
  String gradingGradeSet(String title);

  /// Ghi chú cuối danh sách chấm
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề nháp không hiện ở đây. Trộn đề để bắt đầu chấm.'**
  String get gradingDraftsHint;

  /// Tiêu đề trạng thái rỗng tab Chấm bài
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bộ đề để chấm'**
  String get gradingEmptyTitle;

  /// Hướng dẫn trạng thái rỗng tab Chấm bài
  ///
  /// In vi, this message translates to:
  /// **'Trộn đề trong tab Bộ đề và in phiếu trả lời, rồi quay lại đây để chấm.'**
  String get gradingEmptyMessage;

  /// Nút trạng thái rỗng tab Chấm bài
  ///
  /// In vi, this message translates to:
  /// **'Mở Bộ đề'**
  String get gradingEmptyAction;

  /// Dòng phụ thanh trên màn camera
  ///
  /// In vi, this message translates to:
  /// **'{variants} mã đề · {questions} câu'**
  String scanSubtitle(int variants, int questions);

  /// Nhãn trợ năng nút đóng màn camera
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get scanClose;

  /// Nhãn nút bật đèn
  ///
  /// In vi, this message translates to:
  /// **'Bật đèn flash'**
  String get scanTorchOn;

  /// Nhãn nút tắt đèn
  ///
  /// In vi, this message translates to:
  /// **'Tắt đèn flash'**
  String get scanTorchOff;

  /// Nút bật đèn trong dòng trạng thái quá tối
  ///
  /// In vi, this message translates to:
  /// **'Bật đèn'**
  String get scanTorchShort;

  /// Nhãn trợ năng nút chụp
  ///
  /// In vi, this message translates to:
  /// **'Chụp thủ công'**
  String get scanManualCapture;

  /// Bộ đếm số bài đã chấm
  ///
  /// In vi, this message translates to:
  /// **'Đã chấm: {count}'**
  String scanGradedCount(int count);

  /// Gợi ý dưới màn camera
  ///
  /// In vi, this message translates to:
  /// **'Tự chấm khi thấy đủ 4 góc · giữ điện thoại song song mặt giấy'**
  String get scanHint;

  /// Trạng thái: chưa thấy phiếu
  ///
  /// In vi, this message translates to:
  /// **'Đưa phiếu vào khung'**
  String get scanStatusNoSheet;

  /// Trạng thái: thiếu marker góc
  ///
  /// In vi, this message translates to:
  /// **'Đưa cả phiếu vào khung'**
  String get scanStatusPartial;

  /// Trạng thái: phiếu quá xa
  ///
  /// In vi, this message translates to:
  /// **'Đưa máy lại gần phiếu'**
  String get scanStatusTooFar;

  /// Trạng thái: quá tối
  ///
  /// In vi, this message translates to:
  /// **'Quá tối, bật đèn flash?'**
  String get scanStatusTooDark;

  /// Trạng thái: ảnh mờ
  ///
  /// In vi, this message translates to:
  /// **'Ảnh mờ, giữ máy yên để camera lấy nét'**
  String get scanStatusBlurry;

  /// Trạng thái: đang rung hoặc đang chờ chụp
  ///
  /// In vi, this message translates to:
  /// **'Giữ yên…'**
  String get scanStatusHoldStill;

  /// Trạng thái: vừa chụp, chờ phiếu sau
  ///
  /// In vi, this message translates to:
  /// **'Đưa phiếu tiếp theo vào khung'**
  String get scanStatusNextSheet;

  /// Trạng thái: đang chụp và chấm
  ///
  /// In vi, this message translates to:
  /// **'Đang chấm…'**
  String get scanStatusCapturing;

  /// Kết quả phiếu vừa chụp
  ///
  /// In vi, this message translates to:
  /// **'Đã đọc phiếu mã đề {code}'**
  String scanResultRead(String code);

  /// Phiếu của bộ đề khác (WRONG_EXAM_SET)
  ///
  /// In vi, this message translates to:
  /// **'Phiếu thuộc bộ đề \'{title}\', không phải bộ đề đang chấm'**
  String scanRejectWrongExamSet(String title);

  /// Phiếu của bộ đề khác không có trên máy (WRONG_EXAM_SET)
  ///
  /// In vi, this message translates to:
  /// **'Phiếu thuộc một bộ đề khác, không phải bộ đề đang chấm'**
  String get scanRejectWrongExamSetUnknown;

  /// VARIANT_NOT_FOUND
  ///
  /// In vi, this message translates to:
  /// **'Mã đề trên phiếu không có trong bộ đề này. Phiếu không được chấm.'**
  String get scanRejectVariantNotFound;

  /// QUESTION_COUNT_MISMATCH
  ///
  /// In vi, this message translates to:
  /// **'Số câu trên phiếu không khớp mã đề của bộ đề này. Phiếu không được chấm.'**
  String get scanRejectQuestionCountMismatch;

  /// Ghi chú khi QR không đọc được, mã đề lấy từ lưới tô tay
  ///
  /// In vi, this message translates to:
  /// **'Đọc mã đề từ ô tô'**
  String get scanNoteVariantFromGrid;

  /// Lỗi khi chụp phiếu
  ///
  /// In vi, this message translates to:
  /// **'Không chụp được ảnh. Hãy thử lại.'**
  String get scanCaptureFailed;

  /// Tiêu đề hộp thoại rời màn camera
  ///
  /// In vi, this message translates to:
  /// **'Dừng chấm?'**
  String get scanStopTitle;

  /// Nội dung hộp thoại rời màn camera
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu {count} bài.'**
  String scanStopMessage(int count);

  /// Nút dừng chấm
  ///
  /// In vi, this message translates to:
  /// **'Dừng'**
  String get scanStopConfirm;

  /// Nút ở lại màn camera
  ///
  /// In vi, this message translates to:
  /// **'Chấm tiếp'**
  String get scanStopCancel;

  /// Tiêu đề khi chưa có quyền camera
  ///
  /// In vi, this message translates to:
  /// **'Cần quyền camera để chấm bài'**
  String get scanPermissionTitle;

  /// Giải thích quyền camera
  ///
  /// In vi, this message translates to:
  /// **'App chỉ dùng camera để đọc phiếu trả lời. Ảnh phiếu được lưu trên máy của bạn, không gửi đi đâu.'**
  String get scanPermissionMessage;

  /// Nút rời màn khi chưa có quyền
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get scanPermissionLater;

  /// Nút mở Cài đặt hệ thống
  ///
  /// In vi, this message translates to:
  /// **'Mở Cài đặt'**
  String get scanOpenSettings;

  /// Tiêu đề khi camera lỗi
  ///
  /// In vi, this message translates to:
  /// **'Không mở được camera'**
  String get scanUnavailableTitle;

  /// Giải thích khi camera lỗi
  ///
  /// In vi, this message translates to:
  /// **'Camera đang được ứng dụng khác dùng hoặc máy không có camera sau. Đóng ứng dụng đó rồi thử lại.'**
  String get scanUnavailableMessage;

  /// Nút mở lại camera
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get scanRetry;

  /// Lỗi tải danh sách chấm
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được danh sách bộ đề'**
  String get gradingLoadError;

  /// Điểm tối đa cạnh điểm lớn trên thẻ kết quả (C03)
  ///
  /// In vi, this message translates to:
  /// **'/{max}'**
  String scanResultMaxScore(String max);

  /// Đọc màn hình cho điểm trên thẻ kết quả
  ///
  /// In vi, this message translates to:
  /// **'{score} trên {max} điểm'**
  String scanResultScoreLabel(String score, String max);

  /// Số câu đúng trên thẻ kết quả
  ///
  /// In vi, this message translates to:
  /// **'{correct}/{total} câu đúng'**
  String scanResultCorrect(int correct, int total);

  /// Chip mã đề trên thẻ kết quả
  ///
  /// In vi, this message translates to:
  /// **'Mã {code}'**
  String scanResultVariant(String code);

  /// Chip SBD trên thẻ kết quả
  ///
  /// In vi, this message translates to:
  /// **'SBD {code}'**
  String scanResultStudent(String code);

  /// Chip khi SBD thiếu hoặc mơ hồ
  ///
  /// In vi, this message translates to:
  /// **'SBD chưa đọc được'**
  String get scanResultStudentUnread;

  /// Dòng cảnh báo khi có câu cần xem lại
  ///
  /// In vi, this message translates to:
  /// **'{count} câu cần xem lại'**
  String scanResultReviewCount(int count);

  /// Dòng cảnh báo khi mã đề hoặc SBD cần xem lại
  ///
  /// In vi, this message translates to:
  /// **'Bài cần xem lại'**
  String get scanResultReviewSheet;

  /// Dòng xác nhận đã lưu trên thẻ kết quả
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu · tự chuyển phiếu tiếp sau 2 giây'**
  String get scanResultSaved;

  /// Nút thu thẻ kết quả để chấm phiếu tiếp
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get scanResultContinue;

  /// Khi đọc lại đúng phiếu vừa lưu trong 3 giây
  ///
  /// In vi, this message translates to:
  /// **'Phiếu này vừa chấm xong, không lưu lại'**
  String get scanResultRepeated;

  /// Đọc màn hình cho ô câu đúng
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}: đúng'**
  String scanResultQuestionCorrect(int number);

  /// Đọc màn hình cho ô câu sai
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}: sai'**
  String scanResultQuestionWrong(int number);

  /// Đọc màn hình cho ô câu bỏ trống
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}: bỏ trống'**
  String scanResultQuestionBlank(int number);

  /// Đọc màn hình cho ô câu cần xem lại
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}: cần xem lại'**
  String scanResultQuestionReview(int number);

  /// Tiêu đề nhóm Chấm bài trong tab Cài đặt (T01)
  ///
  /// In vi, this message translates to:
  /// **'CHẤM BÀI'**
  String get settingsSectionGrading;

  /// Công tắc âm báo khi chấm xong một phiếu
  ///
  /// In vi, this message translates to:
  /// **'Âm báo khi chấm xong'**
  String get settingsGradingSound;

  /// Công tắc rung khi chấm xong một phiếu
  ///
  /// In vi, this message translates to:
  /// **'Rung'**
  String get settingsGradingVibration;

  /// Tab kết quả của S05 khi đã có bài chấm
  ///
  /// In vi, this message translates to:
  /// **'Kết quả {count}'**
  String questionListTabResultsCount(int count);

  /// Nhãn ô số bài của C04
  ///
  /// In vi, this message translates to:
  /// **'bài'**
  String get resultsSummaryCount;

  /// Nhãn ô điểm trung bình của C04
  ///
  /// In vi, this message translates to:
  /// **'trung bình'**
  String get resultsSummaryAverage;

  /// Nhãn ô điểm cao nhất của C04
  ///
  /// In vi, this message translates to:
  /// **'cao nhất'**
  String get resultsSummaryHighest;

  /// Nhãn ô điểm thấp nhất của C04
  ///
  /// In vi, this message translates to:
  /// **'thấp nhất'**
  String get resultsSummaryLowest;

  /// Đọc màn hình cho dòng tổng hợp C04
  ///
  /// In vi, this message translates to:
  /// **'{count} bài · TB {average} · Cao nhất {highest} · Thấp nhất {lowest} · {review} bài cần xem lại'**
  String resultsSummarySemantics(
    int count,
    String average,
    String highest,
    String lowest,
    int review,
  );

  /// Ô điểm khi chưa có điểm (C04)
  ///
  /// In vi, this message translates to:
  /// **'–'**
  String get resultsNoScore;

  /// Thông báo số bài cần xem lại trên C04
  ///
  /// In vi, this message translates to:
  /// **'{count} bài cần xem lại trước khi xuất điểm.'**
  String resultsReviewBanner(int count);

  /// Nút lọc bài cần xem lại trên thông báo C04
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get resultsReviewBannerAction;

  /// Gợi ý ô tìm của C04
  ///
  /// In vi, this message translates to:
  /// **'Tìm SBD'**
  String get resultsSearchHint;

  /// Đọc màn hình cho ô tìm của C04
  ///
  /// In vi, this message translates to:
  /// **'Tìm số báo danh'**
  String get resultsSearchLabel;

  /// Chú thích nút sắp xếp của C04
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp'**
  String get resultsSortTooltip;

  /// Nút sắp xếp C04 khi xếp mới chấm trước
  ///
  /// In vi, this message translates to:
  /// **'Mới chấm'**
  String get resultsSortShortNewest;

  /// Nút sắp xếp C04 khi xếp theo SBD
  ///
  /// In vi, this message translates to:
  /// **'SBD'**
  String get resultsSortShortStudent;

  /// Nút sắp xếp C04 khi xếp điểm cao trước
  ///
  /// In vi, this message translates to:
  /// **'Điểm cao'**
  String get resultsSortShortScoreHigh;

  /// Nút sắp xếp C04 khi xếp điểm thấp trước
  ///
  /// In vi, this message translates to:
  /// **'Điểm thấp'**
  String get resultsSortShortScoreLow;

  /// Mục menu sắp xếp (DS-07)
  ///
  /// In vi, this message translates to:
  /// **'Mới chấm trước'**
  String get resultsSortNewest;

  /// Mục menu sắp xếp (DS-07)
  ///
  /// In vi, this message translates to:
  /// **'SBD tăng dần'**
  String get resultsSortStudent;

  /// Mục menu sắp xếp (DS-07)
  ///
  /// In vi, this message translates to:
  /// **'Điểm cao → thấp'**
  String get resultsSortScoreHigh;

  /// Mục menu sắp xếp (DS-07)
  ///
  /// In vi, this message translates to:
  /// **'Điểm thấp → cao'**
  String get resultsSortScoreLow;

  /// Chip bỏ lọc của C04
  ///
  /// In vi, this message translates to:
  /// **'Tất cả {count}'**
  String resultsFilterAll(int count);

  /// Chip lọc bài cần xem lại của C04
  ///
  /// In vi, this message translates to:
  /// **'Cần xem lại {count}'**
  String resultsFilterReview(int count);

  /// Chip lọc theo mã đề của C04
  ///
  /// In vi, this message translates to:
  /// **'Mã {code}'**
  String resultsFilterVariant(int code);

  /// Nhãn bài chấm tự động
  ///
  /// In vi, this message translates to:
  /// **'Tự động'**
  String get resultsStatusAuto;

  /// Nhãn bài cần xem lại
  ///
  /// In vi, this message translates to:
  /// **'Cần xem lại'**
  String get resultsStatusReview;

  /// Nhãn bài đã được sửa tay
  ///
  /// In vi, this message translates to:
  /// **'Đã sửa'**
  String get resultsStatusEdited;

  /// Dòng chính của một bài trong C04
  ///
  /// In vi, this message translates to:
  /// **'SBD {code}'**
  String resultsRowStudent(String code);

  /// Dòng chính khi không đọc được SBD
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ SBD'**
  String get resultsRowNoStudent;

  /// Dòng phụ của một bài: mã đề và giờ chấm
  ///
  /// In vi, this message translates to:
  /// **'Mã {code} · {time}'**
  String resultsRowMeta(int code, String time);

  /// Đọc màn hình cho một bài trong C04
  ///
  /// In vi, this message translates to:
  /// **'{student}, mã {code}, {score} điểm, {status}'**
  String resultsRowSemantics(
    String student,
    int code,
    String score,
    String status,
  );

  /// Nền khi vuốt trái để xoá một bài
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get resultsDelete;

  /// Snackbar sau khi xoá một bài (DS-07)
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá 1 bài'**
  String get resultsDeleted;

  /// Trạng thái rỗng của C04
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bài nào được chấm'**
  String get resultsEmptyTitle;

  /// Giải thích trạng thái rỗng của C04
  ///
  /// In vi, this message translates to:
  /// **'Chụp phiếu trả lời của học sinh để chấm và xem điểm ở đây.'**
  String get resultsEmptyMessage;

  /// Nút mở camera khi chưa có bài
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu chấm'**
  String get resultsStartGrading;

  /// Danh sách C04 rỗng sau khi lọc
  ///
  /// In vi, this message translates to:
  /// **'Không có bài phù hợp'**
  String get resultsNoMatchTitle;

  /// Giải thích khi lọc không còn bài
  ///
  /// In vi, this message translates to:
  /// **'Thử bỏ bộ lọc hoặc đổi số báo danh cần tìm.'**
  String get resultsNoMatchMessage;

  /// Nút bỏ lọc và tìm của C04
  ///
  /// In vi, this message translates to:
  /// **'Bỏ lọc'**
  String get resultsClearFilters;

  /// Lỗi tải danh sách C04
  ///
  /// In vi, this message translates to:
  /// **'Không tải được kết quả'**
  String get resultsLoadFailed;

  /// Nút mở camera ở cuối C04
  ///
  /// In vi, this message translates to:
  /// **'Chấm tiếp'**
  String get resultsGradeMore;

  /// Dòng phụ của C05
  ///
  /// In vi, this message translates to:
  /// **'Mã đề {code} · {status}'**
  String reviewSubtitle(int code, String status);

  /// Nhãn điểm của C05
  ///
  /// In vi, this message translates to:
  /// **'Điểm'**
  String get reviewScoreLabel;

  /// Điểm tối đa cạnh điểm C05
  ///
  /// In vi, this message translates to:
  /// **'/{max}'**
  String reviewMaxScore(String max);

  /// Đọc điểm C05
  ///
  /// In vi, this message translates to:
  /// **'Điểm {score} trên {max}'**
  String reviewScoreSemantics(String score, String max);

  /// Đọc điểm C05 sau khi sửa
  ///
  /// In vi, this message translates to:
  /// **'Điểm cũ {old}, điểm mới {score} trên {max}'**
  String reviewScoreChangedSemantics(String old, String score, String max);

  /// Số câu đúng C05
  ///
  /// In vi, this message translates to:
  /// **'{correct}/{total} câu đúng'**
  String reviewCorrectCount(int correct, int total);

  /// Nhãn ô SBD C05
  ///
  /// In vi, this message translates to:
  /// **'Số báo danh'**
  String get reviewStudentCode;

  /// Lỗi SBD sai định dạng
  ///
  /// In vi, this message translates to:
  /// **'Số báo danh gồm 6 chữ số'**
  String get reviewStudentCodeFormat;

  /// Lỗi SBD trùng
  ///
  /// In vi, this message translates to:
  /// **'SBD {code} đã có trong bộ đề này'**
  String reviewStudentCodeTaken(String code);

  /// Tiêu đề khối câu cần xem lại
  ///
  /// In vi, this message translates to:
  /// **'Cần xem lại · {count} câu'**
  String reviewNeedsReviewTitle(int count);

  /// Hướng dẫn khối cần xem lại
  ///
  /// In vi, this message translates to:
  /// **'Máy chưa chắc ô nào được tô. Xem ảnh phiếu rồi chạm để chọn; chạm lại để bỏ trống.'**
  String get reviewNeedsReviewHint;

  /// Tiêu đề lưới câu khi không có câu cần xem lại
  ///
  /// In vi, this message translates to:
  /// **'Tất cả câu'**
  String get reviewAllQuestions;

  /// Tiêu đề lưới câu dưới khối cần xem lại
  ///
  /// In vi, this message translates to:
  /// **'Các câu còn lại'**
  String get reviewOtherQuestions;

  /// Nhãn hàng câu C05
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}'**
  String reviewQuestion(int number);

  /// Đọc chip đáp án C05
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}, đáp án {option}'**
  String reviewOptionSemantics(int number, String option);

  /// Kết quả câu đúng
  ///
  /// In vi, this message translates to:
  /// **'Đúng'**
  String get reviewOutcomeCorrect;

  /// Kết quả câu sai
  ///
  /// In vi, this message translates to:
  /// **'Sai'**
  String get reviewOutcomeWrong;

  /// Kết quả câu bỏ trống
  ///
  /// In vi, this message translates to:
  /// **'Bỏ trống'**
  String get reviewOutcomeBlank;

  /// Kết quả câu máy chưa chắc
  ///
  /// In vi, this message translates to:
  /// **'Cần xem lại'**
  String get reviewOutcomeReview;

  /// Nút khôi phục kết quả máy (nhãn ngắn)
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục'**
  String get reviewRestore;

  /// Tên đầy đủ của nút khôi phục
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục kết quả máy'**
  String get reviewRestoreFull;

  /// Nút lưu C05
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get reviewSave;

  /// Nút xác nhận máy đọc đúng
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đúng'**
  String get reviewConfirm;

  /// Hỏi khi rời C05 chưa lưu
  ///
  /// In vi, this message translates to:
  /// **'Các câu đã sửa chưa được lưu. Nếu thoát bây giờ, thay đổi sẽ mất.'**
  String get reviewDiscardMessage;

  /// Nút phóng to ảnh phiếu
  ///
  /// In vi, this message translates to:
  /// **'Phóng to ảnh phiếu'**
  String get reviewZoom;

  /// Tiêu đề màn xem ảnh phiếu
  ///
  /// In vi, this message translates to:
  /// **'Ảnh phiếu'**
  String get reviewImageTitle;

  /// Khi bài không lưu ảnh
  ///
  /// In vi, this message translates to:
  /// **'Không có ảnh phiếu'**
  String get reviewNoImage;

  /// Lỗi tải C05
  ///
  /// In vi, this message translates to:
  /// **'Không mở được bài này'**
  String get reviewLoadFailed;

  /// Giải thích khi bài không còn
  ///
  /// In vi, this message translates to:
  /// **'Bài đã bị xoá hoặc bộ đề không còn.'**
  String get reviewGoneMessage;

  /// US-28: mục trong bảng ⋮ của bộ đề đã khoá
  ///
  /// In vi, this message translates to:
  /// **'Sửa đáp án đúng'**
  String get examSetActionFixAnswer;

  /// US-28: tiêu đề màn chọn câu cần sửa đáp án
  ///
  /// In vi, this message translates to:
  /// **'Sửa đáp án đúng'**
  String get answerFixTitle;

  /// US-28: dòng giải thích đầu màn
  ///
  /// In vi, this message translates to:
  /// **'Câu đánh số theo đề gốc. Đáp án mới tự đổi ở mọi mã đề và mọi bài đã chấm được chấm lại.'**
  String get answerFixIntro;

  /// US-28: số câu theo đề gốc
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}'**
  String answerFixQuestion(int number);

  /// US-28: đáp án đúng hiện tại của câu
  ///
  /// In vi, this message translates to:
  /// **'Đáp án {letter}'**
  String answerFixCurrent(String letter);

  /// US-28: nhãn ngắn của câu cho điểm mọi bài
  ///
  /// In vi, this message translates to:
  /// **'Cho điểm mọi bài'**
  String get answerFixScoreAllShort;

  /// US-28: tiêu đề bảng chọn đáp án
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}: chọn đáp án đúng'**
  String answerFixSheetTitle(int number);

  /// US-28: nhãn cạnh lựa chọn hiện tại
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng'**
  String get answerFixCurrentMark;

  /// US-28: lựa chọn thay cho đổi đáp án
  ///
  /// In vi, this message translates to:
  /// **'Cho điểm câu này với mọi bài'**
  String get answerFixScoreAll;

  /// US-28: giải thích lựa chọn cho điểm mọi bài
  ///
  /// In vi, this message translates to:
  /// **'Mọi bài được tính đúng câu này, kể cả bài bỏ trống'**
  String get answerFixScoreAllHint;

  /// US-28: tiêu đề hộp thoại xác nhận (DS-06)
  ///
  /// In vi, this message translates to:
  /// **'Đổi đáp án câu {number} từ {from} sang {to}?'**
  String answerFixConfirmTitle(int number, String from, String to);

  /// US-28: tiêu đề hộp thoại khi cho điểm mọi bài
  ///
  /// In vi, this message translates to:
  /// **'Cho điểm câu {number} với mọi bài?'**
  String answerFixConfirmScoreAllTitle(int number);

  /// US-28: tiêu đề hộp thoại khi bỏ cho điểm mọi bài
  ///
  /// In vi, this message translates to:
  /// **'Đổi câu {number} sang đáp án {to}?'**
  String answerFixConfirmFromAllTitle(int number, String to);

  /// US-28: nội dung hộp thoại xác nhận (DS-06)
  ///
  /// In vi, this message translates to:
  /// **'Đáp án sẽ đổi ở cả {variants} mã đề. {graded} bài đã chấm sẽ được chấm lại tự động; bài đã sửa tay giữ nguyên lựa chọn.'**
  String answerFixConfirmMessage(int variants, int graded);

  /// US-28: nội dung hộp thoại khi chưa có bài chấm
  ///
  /// In vi, this message translates to:
  /// **'Đáp án sẽ đổi ở cả {variants} mã đề. Chưa có bài nào được chấm.'**
  String answerFixConfirmMessageNoSheets(int variants);

  /// US-28: nút xác nhận khi có bài đã chấm
  ///
  /// In vi, this message translates to:
  /// **'Chấm lại'**
  String get answerFixConfirmRegrade;

  /// US-28: nút xác nhận khi chưa có bài chấm
  ///
  /// In vi, this message translates to:
  /// **'Đổi đáp án'**
  String get answerFixConfirmChange;

  /// US-28: hộp tiến trình khi chấm lại
  ///
  /// In vi, this message translates to:
  /// **'Đang chấm lại các bài đã chấm…'**
  String get answerFixProgress;

  /// US-28: snackbar sau khi chấm lại
  ///
  /// In vi, this message translates to:
  /// **'Đã chấm lại {regraded} bài, {changed} bài thay đổi điểm'**
  String answerFixDone(int regraded, int changed);

  /// US-28: snackbar khi chưa có bài chấm
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi đáp án câu {number}'**
  String answerFixDoneNoSheets(int number);

  /// US-28: snackbar khi lưu thất bại
  ///
  /// In vi, this message translates to:
  /// **'Không đổi được đáp án. Hãy thử lại.'**
  String get answerFixFailed;

  /// US-28: lỗi khi tải câu hỏi
  ///
  /// In vi, this message translates to:
  /// **'Không mở được danh sách câu'**
  String get answerFixLoadFailed;

  /// US-28: bộ đề chưa khoá
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề chưa trộn: sửa đáp án ngay trong câu hỏi.'**
  String get answerFixNotLocked;

  /// US-28-AC3: tiêu đề nhật ký trong màn bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký đổi đáp án'**
  String get answerChangeLogTitle;

  /// US-28-AC3: một dòng nhật ký
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}: {from} → {to}'**
  String answerChangeLogEntry(int number, String from, String to);

  /// US-28-AC3: thời điểm và số bài chấm lại
  ///
  /// In vi, this message translates to:
  /// **'{time} · chấm lại {regraded} bài, {changed} bài đổi điểm'**
  String answerChangeLogDetail(String time, int regraded, int changed);

  /// US-28-AC3: thời điểm khi chưa có bài chấm
  ///
  /// In vi, this message translates to:
  /// **'{time} · chưa có bài chấm'**
  String answerChangeLogDetailNoSheets(String time);

  /// US-28-AC4: chú thích dấu trong bảng đáp án và PDF đáp án
  ///
  /// In vi, this message translates to:
  /// **'{mark} Câu cho điểm mọi bài'**
  String answerKeyScoreAllNote(String mark);

  /// Nút mở bảng Xuất điểm ở cuối C04
  ///
  /// In vi, this message translates to:
  /// **'Xuất Excel'**
  String get resultsExport;

  /// Tiêu đề bảng trượt Xuất điểm (DS-07)
  ///
  /// In vi, this message translates to:
  /// **'Xuất điểm'**
  String get scoreExportTitle;

  /// Nhãn trợ năng của nhóm chọn định dạng
  ///
  /// In vi, this message translates to:
  /// **'Định dạng'**
  String get scoreExportFormat;

  /// Lựa chọn định dạng Excel
  ///
  /// In vi, this message translates to:
  /// **'Excel (.xlsx)'**
  String get scoreExportXlsx;

  /// Mô tả định dạng Excel
  ///
  /// In vi, this message translates to:
  /// **'Mở bằng Excel, Google Sheets'**
  String get scoreExportXlsxHint;

  /// Lựa chọn định dạng CSV
  ///
  /// In vi, this message translates to:
  /// **'CSV'**
  String get scoreExportCsv;

  /// Mô tả định dạng CSV
  ///
  /// In vi, this message translates to:
  /// **'Cho phần mềm sổ điểm khác'**
  String get scoreExportCsvHint;

  /// Công tắc thêm cột đáp án từng câu
  ///
  /// In vi, this message translates to:
  /// **'Kèm đáp án từng câu'**
  String get scoreExportWithAnswers;

  /// Mô tả công tắc đáp án từng câu
  ///
  /// In vi, this message translates to:
  /// **'Thêm {count} cột A–D của học sinh'**
  String scoreExportWithAnswersHint(int count);

  /// Nút xuất trong bảng Xuất điểm
  ///
  /// In vi, this message translates to:
  /// **'Xuất file'**
  String get scoreExportSubmit;

  /// Cảnh báo trước khi xuất khi còn bài cần xem lại (US-29-AC3)
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} bài cần xem lại. Vẫn xuất?'**
  String scoreExportReviewWarning(int count);

  /// Nút xác nhận xuất dù còn bài cần xem lại
  ///
  /// In vi, this message translates to:
  /// **'Vẫn xuất'**
  String get scoreExportReviewConfirm;

  /// Thông báo khi xuất điểm lỗi
  ///
  /// In vi, this message translates to:
  /// **'Không xuất được bảng điểm. Hãy thử lại.'**
  String get scoreExportFailed;

  /// Cột số thứ tự trong file điểm
  ///
  /// In vi, this message translates to:
  /// **'STT'**
  String get scoreExportColumnIndex;

  /// Cột số báo danh trong file điểm
  ///
  /// In vi, this message translates to:
  /// **'SBD'**
  String get scoreExportColumnStudent;

  /// Cột họ tên trong file điểm (trống đến US-41)
  ///
  /// In vi, this message translates to:
  /// **'Họ tên'**
  String get scoreExportColumnName;

  /// Cột mã đề trong file điểm
  ///
  /// In vi, this message translates to:
  /// **'Mã đề'**
  String get scoreExportColumnVariant;

  /// Cột số câu đúng trong file điểm
  ///
  /// In vi, this message translates to:
  /// **'Số câu đúng'**
  String get scoreExportColumnCorrect;

  /// Cột điểm trong file điểm
  ///
  /// In vi, this message translates to:
  /// **'Điểm'**
  String get scoreExportColumnScore;

  /// Cột trạng thái trong file điểm
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái'**
  String get scoreExportColumnStatus;

  /// Cột thời gian chấm trong file điểm
  ///
  /// In vi, this message translates to:
  /// **'Thời gian chấm'**
  String get scoreExportColumnTime;

  /// Cột đáp án học sinh chọn ở câu thứ number
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}'**
  String scoreExportColumnQuestion(int number);

  /// Ô của câu tô từ hai đáp án trở lên
  ///
  /// In vi, this message translates to:
  /// **'Nhiều'**
  String get scoreExportMultiple;

  /// Tên trang tính trong file Excel
  ///
  /// In vi, this message translates to:
  /// **'Bảng điểm'**
  String get scoreExportSheetName;

  /// Đuôi tên file điểm, chữ không dấu, ví dụ KT15p_Toan_10A1_diem.xlsx
  ///
  /// In vi, this message translates to:
  /// **'diem'**
  String get scoreExportFileSuffix;

  /// Nút thư viện ảnh trên màn camera (C02, US-30)
  ///
  /// In vi, this message translates to:
  /// **'Chấm từ ảnh'**
  String get scanFromGallery;

  /// Nút dưới danh sách bộ đề ở tab Chấm bài (C01, US-30)
  ///
  /// In vi, this message translates to:
  /// **'Chấm từ ảnh trong thư viện'**
  String get gradingFromGallery;

  /// Tiêu đề bảng chọn bộ đề trước khi chấm từ ảnh (US-30)
  ///
  /// In vi, this message translates to:
  /// **'Chọn bộ đề để chấm'**
  String get gradingPickSetTitle;

  /// Tiêu đề màn chấm nhiều ảnh từ thư viện (US-30)
  ///
  /// In vi, this message translates to:
  /// **'Chấm từ ảnh'**
  String get galleryTitle;

  /// Tiến trình chấm ảnh thư viện
  ///
  /// In vi, this message translates to:
  /// **'Đang chấm {done}/{total}'**
  String galleryProgress(int done, int total);

  /// Nút dừng chấm ảnh thư viện giữa chừng
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get galleryCancel;

  /// Đã chạm Huỷ, chờ ảnh đang chấm xong
  ///
  /// In vi, this message translates to:
  /// **'Đang dừng sau ảnh này…'**
  String get galleryCancelling;

  /// Tổng kết chấm ảnh thư viện
  ///
  /// In vi, this message translates to:
  /// **'{succeeded} thành công · {failed} lỗi'**
  String gallerySummary(int succeeded, int failed);

  /// Ghi chú khi giáo viên huỷ giữa chừng
  ///
  /// In vi, this message translates to:
  /// **'Đã dừng sau {done}/{total} ảnh. Các bài đã chấm vẫn được lưu.'**
  String galleryCancelledNote(int done, int total);

  /// Đã chọn quá số ảnh cho phép
  ///
  /// In vi, this message translates to:
  /// **'Mỗi lần chấm tối đa {max} ảnh. {count} ảnh chọn thêm không được chấm.'**
  String galleryOverLimit(int max, int count);

  /// Tên dòng của một ảnh trong danh sách tổng kết
  ///
  /// In vi, this message translates to:
  /// **'Ảnh {number}'**
  String galleryItemTitle(int number);

  /// Điểm của bài chấm từ ảnh
  ///
  /// In vi, this message translates to:
  /// **'{score} điểm'**
  String galleryItemScore(String score);

  /// Ảnh là cùng phiếu với ảnh vừa chấm
  ///
  /// In vi, this message translates to:
  /// **'Trùng với ảnh trước, không lưu lại'**
  String get galleryItemRepeated;

  /// Ảnh không đọc được hoặc lỗi khi chấm
  ///
  /// In vi, this message translates to:
  /// **'Không mở hoặc không chấm được ảnh này'**
  String get galleryItemFailed;

  /// Bài bị xoá theo lựa chọn khi trùng SBD
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ, giữ bài khác cùng SBD'**
  String get galleryItemDropped;

  /// Nút về tab Kết quả sau khi chấm ảnh thư viện
  ///
  /// In vi, this message translates to:
  /// **'Xem kết quả'**
  String get galleryShowResults;

  /// Lỗi khi mở thư viện ảnh
  ///
  /// In vi, this message translates to:
  /// **'Không mở được thư viện ảnh. Kiểm tra quyền truy cập ảnh trong Cài đặt.'**
  String get galleryPickFailed;

  /// Tiêu đề hộp thoại trùng SBD sau khi chấm ảnh thư viện (DS-06)
  ///
  /// In vi, this message translates to:
  /// **'{count} SBD đã có bài'**
  String galleryDuplicateTitle(int count);

  /// Lời dẫn hộp thoại trùng SBD
  ///
  /// In vi, this message translates to:
  /// **'Mỗi SBD dưới đây có nhiều hơn một bài. Chọn một cách cho tất cả:'**
  String get galleryDuplicateMessage;

  /// Một SBD trùng; điểm các bài cũ và mới, cách nhau dấu phẩy
  ///
  /// In vi, this message translates to:
  /// **'SBD {code}: bài cũ {earlier} · bài mới {added}'**
  String galleryDuplicateLine(String code, String earlier, String added);

  /// Không có bài cũ trước lần chấm này
  ///
  /// In vi, this message translates to:
  /// **'–'**
  String get galleryDuplicateNone;

  /// Trùng SBD: giữ bài mới nhất
  ///
  /// In vi, this message translates to:
  /// **'Thay bằng bài mới'**
  String get duplicateReplace;

  /// Trùng SBD: bỏ bài mới
  ///
  /// In vi, this message translates to:
  /// **'Giữ bài cũ'**
  String get duplicateKeepOld;

  /// Trùng SBD: giữ mọi bài
  ///
  /// In vi, this message translates to:
  /// **'Lưu cả hai'**
  String get duplicateKeepBoth;

  /// Tiêu đề hộp thoại trùng SBD ngay sau khi camera chấm một phiếu (DS-06, US-53)
  ///
  /// In vi, this message translates to:
  /// **'SBD {code} đã có bài'**
  String duplicateOneTitle(String code);

  /// Điểm các bài đã có của SBD trùng, cách nhau dấu phẩy
  ///
  /// In vi, this message translates to:
  /// **'Bài cũ: {scores} điểm'**
  String duplicateOneEarlier(String scores);

  /// Điểm của bài camera vừa chấm có SBD trùng
  ///
  /// In vi, this message translates to:
  /// **'Bài mới: {score} điểm · vừa chấm'**
  String duplicateOneAdded(String score);

  /// T01: tiêu đề nhóm Dữ liệu
  ///
  /// In vi, this message translates to:
  /// **'DỮ LIỆU'**
  String get settingsSectionData;

  /// T01/T03: mục và tiêu đề màn sao lưu (US-32)
  ///
  /// In vi, this message translates to:
  /// **'Sao lưu và khôi phục'**
  String get backupTitle;

  /// T03: tiêu đề thẻ lần sao lưu gần nhất
  ///
  /// In vi, this message translates to:
  /// **'Lần sao lưu gần nhất'**
  String get backupLastTitle;

  /// T03: chưa sao lưu lần nào
  ///
  /// In vi, this message translates to:
  /// **'Chưa có'**
  String get backupLastNone;

  /// T03: ngày, dung lượng và nội dung lần sao lưu gần nhất
  ///
  /// In vi, this message translates to:
  /// **'{date} · {size} · {sets} bộ đề, {sheets} bài'**
  String backupLastDetail(DateTime date, String size, int sets, int sheets);

  /// T03: nút tạo file sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Sao lưu ngay'**
  String get backupNow;

  /// T03: lỗi khi tạo file sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Không sao lưu được. Hãy thử lại.'**
  String get backupFailed;

  /// T03: sau khi sao lưu, số ảnh mà dữ liệu trỏ tới nhưng file đã mất
  ///
  /// In vi, this message translates to:
  /// **'Đã sao lưu, nhưng {count} ảnh không còn trên máy nên không có trong bản sao lưu.'**
  String backupMissingImages(int count);

  /// T03: lời nhắc sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Đã {days} ngày chưa sao lưu và có {count} bài mới được chấm.'**
  String backupReminderDays(int days, int count);

  /// T03: lời nhắc khi chưa từng sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Chưa sao lưu lần nào và có {count} bài đã chấm.'**
  String backupReminderNever(int count);

  /// T03: tiêu đề thẻ khôi phục
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục từ file'**
  String get restoreTitle;

  /// T03: mô tả khôi phục
  ///
  /// In vi, this message translates to:
  /// **'Chọn file .zip đã sao lưu. Dữ liệu hiện tại trên máy sẽ được thay thế.'**
  String get restoreHint;

  /// T03: nút chọn file zip
  ///
  /// In vi, this message translates to:
  /// **'Chọn file sao lưu'**
  String get restorePick;

  /// T03: nút chọn lại file
  ///
  /// In vi, this message translates to:
  /// **'Chọn file khác'**
  String get restorePickOther;

  /// T03: đang kiểm tra file sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Đang đọc file…'**
  String get restoreReading;

  /// T03: nội dung file sao lưu đã chọn
  ///
  /// In vi, this message translates to:
  /// **'{sets} bộ đề · {variants} mã đề · {sheets} bài · {date}'**
  String restoreFileDetail(int sets, int variants, int sheets, DateTime date);

  /// T03/DS-06: nút khôi phục
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục'**
  String get restoreAction;

  /// DS-06: tiêu đề xác nhận khôi phục
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục từ bản sao lưu?'**
  String get restoreConfirmTitle;

  /// DS-06: nội dung xác nhận khôi phục
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu hiện tại trên máy này ({sets} bộ đề, {sheets} bài) sẽ bị thay thế bằng bản sao lưu ngày {date}.'**
  String restoreConfirmMessage(int sets, int sheets, DateTime date);

  /// US-32: file chọn không phải bản sao lưu
  ///
  /// In vi, this message translates to:
  /// **'File không hợp lệ hoặc bị hỏng.'**
  String get restoreInvalid;

  /// US-32-AC3: bản sao lưu từ app mới hơn
  ///
  /// In vi, this message translates to:
  /// **'File sao lưu được tạo từ phiên bản app mới hơn. Hãy cập nhật app rồi thử lại.'**
  String get restoreTooNew;

  /// US-32-AC2: khôi phục thất bại giữa chừng
  ///
  /// In vi, this message translates to:
  /// **'Không khôi phục được. Dữ liệu trên máy vẫn giữ nguyên.'**
  String get restoreFailed;

  /// US-32: khôi phục xong
  ///
  /// In vi, this message translates to:
  /// **'Đã khôi phục dữ liệu từ bản sao lưu.'**
  String get restoreDone;

  /// T03: công tắc nhắc sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Nhắc sao lưu mỗi 14 ngày'**
  String get backupRemind;

  /// T03: mô tả công tắc nhắc sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Khi có bài chấm mới'**
  String get backupRemindHint;

  /// T03: lỗi tải màn sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được thông tin sao lưu.'**
  String get backupLoadFailed;

  /// T03: thử tải lại màn sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get backupRetry;

  /// O01: vị trí màn giới thiệu, ví dụ 1/3
  ///
  /// In vi, this message translates to:
  /// **'{current}/{total}'**
  String onboardingProgress(int current, int total);

  /// O01: bỏ qua giới thiệu
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get onboardingSkip;

  /// O01: sang màn giới thiệu kế tiếp
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get onboardingNext;

  /// O01 màn 1/3: tiêu đề
  ///
  /// In vi, this message translates to:
  /// **'Soạn và trộn đề trong vài phút'**
  String get onboardingComposeTitle;

  /// O01 màn 1/3: mô tả
  ///
  /// In vi, this message translates to:
  /// **'Gõ hoặc dán câu hỏi, chọn đáp án đúng. App trộn thành nhiều mã đề, mỗi mã có sẵn bảng đáp án.'**
  String get onboardingComposeBody;

  /// O01 màn 2/3: tiêu đề
  ///
  /// In vi, this message translates to:
  /// **'In đề kèm phiếu trả lời'**
  String get onboardingPrintTitle;

  /// O01 màn 2/3: mô tả
  ///
  /// In vi, this message translates to:
  /// **'Xuất PDF đề cho từng mã kèm phiếu trả lời có mã QR, in ngay trên máy in của trường.'**
  String get onboardingPrintBody;

  /// O01 màn 3/3: tiêu đề
  ///
  /// In vi, this message translates to:
  /// **'Chấm cả lớp bằng camera'**
  String get onboardingGradeTitle;

  /// O01 màn 3/3: mô tả
  ///
  /// In vi, this message translates to:
  /// **'Đưa lần lượt từng phiếu vào khung. App tự đọc mã đề, số báo danh và cho điểm chỉ trong 1–2 giây mỗi bài.'**
  String get onboardingGradeBody;

  /// O01: tạo bộ đề mẫu rồi vào tab Bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Dùng thử với bộ đề mẫu'**
  String get onboardingTrySample;

  /// O01: vào form tạo bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Tạo bộ đề của tôi'**
  String get onboardingCreateOwn;

  /// O01: lỗi khi tạo bộ đề mẫu
  ///
  /// In vi, this message translates to:
  /// **'Chưa tạo được bộ đề mẫu. Hãy thử lại.'**
  String get onboardingSampleFailed;

  /// US-33: tên bộ đề mẫu
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề mẫu – Toán 10'**
  String get sampleExamSetTitle;

  /// S02: nhãn trên thẻ bộ đề mẫu
  ///
  /// In vi, this message translates to:
  /// **'Mẫu'**
  String get examSetSampleLabel;

  /// S01: nút phụ ở trạng thái rỗng
  ///
  /// In vi, this message translates to:
  /// **'Dùng thử bộ đề mẫu'**
  String get examSetTrySample;

  /// S02: gợi ý trên danh sách khi có bộ đề mẫu
  ///
  /// In vi, this message translates to:
  /// **'In phiếu mẫu rồi thử chấm'**
  String get sampleHintTitle;

  /// S02: mô tả gợi ý bộ đề mẫu
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đã tô sẵn {correct}/{total} câu đúng. In ra hoặc mở trên máy tính, rồi chấm bằng camera.'**
  String sampleHintBody(int correct, int total);

  /// Màn PDF phiếu mẫu: tiêu đề
  ///
  /// In vi, this message translates to:
  /// **'Phiếu mẫu đã tô'**
  String get sampleSheetScreenTitle;

  /// Màn PDF phiếu mẫu: hướng dẫn
  ///
  /// In vi, this message translates to:
  /// **'Mở phiếu này trên màn hình máy tính hoặc in ra, rồi vào Chấm bài › {title}. Kết quả đúng là {correct}/{total} câu, SBD {studentCode}.'**
  String sampleSheetScreenHint(
    String title,
    int correct,
    int total,
    String studentCode,
  );

  /// Màn PDF phiếu mẫu: nút In
  ///
  /// In vi, this message translates to:
  /// **'In'**
  String get sampleSheetPrint;

  /// Màn PDF phiếu mẫu: nút Chia sẻ
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get sampleSheetShareAction;

  /// Màn PDF phiếu mẫu: lỗi
  ///
  /// In vi, this message translates to:
  /// **'Không dựng được phiếu mẫu.'**
  String get sampleSheetLoadError;

  /// Màn PDF phiếu mẫu: bộ đề không còn
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề mẫu đã bị xoá.'**
  String get sampleSheetMissing;

  /// Tên tệp PDF phiếu mẫu
  ///
  /// In vi, this message translates to:
  /// **'phieu-mau-{shortId}.pdf'**
  String sampleSheetFileName(String shortId);

  /// T01: tiêu đề nhóm Trợ giúp
  ///
  /// In vi, this message translates to:
  /// **'HỖ TRỢ'**
  String get settingsSectionHelp;

  /// T01: mở lại 3 màn giới thiệu
  ///
  /// In vi, this message translates to:
  /// **'Xem hướng dẫn'**
  String get settingsViewGuide;

  /// Màn PDF phiếu mẫu: mô tả khi bộ đề không còn
  ///
  /// In vi, this message translates to:
  /// **'Có thể tạo lại bộ đề mẫu ở Cài đặt › Xem hướng dẫn.'**
  String get sampleSheetMissingMessage;

  /// Màn PDF phiếu mẫu: mô tả lỗi
  ///
  /// In vi, this message translates to:
  /// **'Hãy thử lại sau giây lát.'**
  String get sampleSheetLoadErrorMessage;

  /// Màn PDF phiếu mẫu: dựng lại phiếu
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get sampleSheetRetry;

  /// Cài đặt: tiêu đề nhóm mặc định cho bộ đề mới (US-34)
  ///
  /// In vi, this message translates to:
  /// **'MẶC ĐỊNH CHO BỘ ĐỀ MỚI'**
  String get settingsSectionDefaults;

  /// Cài đặt: tiêu đề nhóm về app
  ///
  /// In vi, this message translates to:
  /// **'VỀ APP'**
  String get settingsSectionAbout;

  /// Cài đặt: điểm tối đa mặc định của bộ đề mới
  ///
  /// In vi, this message translates to:
  /// **'Điểm tối đa'**
  String get settingsDefaultMaxScore;

  /// Cài đặt: làm tròn điểm mặc định của bộ đề mới
  ///
  /// In vi, this message translates to:
  /// **'Làm tròn điểm'**
  String get settingsDefaultRounding;

  /// Cài đặt: số mã đề mặc định khi trộn lần đầu
  ///
  /// In vi, this message translates to:
  /// **'Số mã đề'**
  String get settingsDefaultVariantCount;

  /// Cài đặt: cỡ chữ PDF đề mặc định
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ trên đề'**
  String get settingsDefaultFontSize;

  /// Cài đặt: lời nhắc trong hộp thoại đổi mặc định, bộ đề đã tạo giữ nguyên
  ///
  /// In vi, this message translates to:
  /// **'Chỉ áp dụng cho bộ đề tạo sau khi đổi.'**
  String get settingsDefaultsHint;

  /// Cài đặt: lỗi khi số mã đề ngoài khoảng
  ///
  /// In vi, this message translates to:
  /// **'Số mã đề từ 1 đến {max}'**
  String settingsVariantCountRange(int max);

  /// Cài đặt: tự thu thẻ kết quả để chấm phiếu tiếp
  ///
  /// In vi, this message translates to:
  /// **'Tự chuyển phiếu tiếp sau 2 giây'**
  String get settingsGradingAutoAdvance;

  /// Cài đặt: mở email góp ý soạn sẵn
  ///
  /// In vi, this message translates to:
  /// **'Gửi góp ý'**
  String get settingsSendFeedback;

  /// Cài đặt: mở trang app trên cửa hàng
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá app'**
  String get settingsRateApp;

  /// Cài đặt: mở trang chính sách quyền riêng tư
  ///
  /// In vi, this message translates to:
  /// **'Chính sách quyền riêng tư'**
  String get settingsPrivacyPolicy;

  /// Cài đặt: mở trang điều khoản sử dụng
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản sử dụng'**
  String get settingsTerms;

  /// Cài đặt: dòng phiên bản cuối màn hình
  ///
  /// In vi, this message translates to:
  /// **'1001 bộ đề · phiên bản {version}'**
  String settingsVersion(String version);

  /// Tiêu đề email góp ý
  ///
  /// In vi, this message translates to:
  /// **'Góp ý 1001 bộ đề v{version}'**
  String settingsFeedbackSubject(String version);

  /// Cài đặt: báo lỗi khi không mở được liên kết hay email
  ///
  /// In vi, this message translates to:
  /// **'Không mở được. Kiểm tra trình duyệt hoặc ứng dụng email trên máy.'**
  String get settingsOpenFailed;

  /// Cài đặt: công tắc gửi báo crash (US-35)
  ///
  /// In vi, this message translates to:
  /// **'Gửi báo lỗi tự động'**
  String get settingsCrashReports;

  /// Cài đặt: dòng phụ dưới công tắc gửi báo lỗi
  ///
  /// In vi, this message translates to:
  /// **'Chỉ gửi loại lỗi và model máy, không gửi dữ liệu học sinh'**
  String get settingsCrashReportsHint;

  /// Hộp thoại khi chạm Gửi góp ý (US-35)
  ///
  /// In vi, this message translates to:
  /// **'Đính kèm nhật ký kỹ thuật (không chứa dữ liệu học sinh)?'**
  String get feedbackAttachLogTitle;

  /// Nội dung hộp thoại đính kèm nhật ký
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký 7 ngày gần nhất chỉ có mã lỗi khi chấm phiếu, thời gian xử lý và model máy.'**
  String get feedbackAttachLogMessage;

  /// Nút đính kèm nhật ký
  ///
  /// In vi, this message translates to:
  /// **'Có'**
  String get feedbackAttachLogYes;

  /// Nút gửi góp ý không kèm nhật ký
  ///
  /// In vi, this message translates to:
  /// **'Không'**
  String get feedbackAttachLogNo;

  /// Nội dung email góp ý có kèm log.txt (chọn ứng dụng email từ bảng chia sẻ)
  ///
  /// In vi, this message translates to:
  /// **'Gửi tới: {email}\n\nNội dung góp ý:\n'**
  String feedbackLogBody(String email);

  /// Mục menu dev: ném lỗi Dart không bắt (US-35)
  ///
  /// In vi, this message translates to:
  /// **'Gây crash thử (Dart)'**
  String get devCrashDart;

  /// Mục menu dev: làm app thoát bằng crash native (US-35)
  ///
  /// In vi, this message translates to:
  /// **'Gây crash thử (native)'**
  String get devCrashNative;

  /// Snackbar menu dev khi chưa bật báo crash
  ///
  /// In vi, this message translates to:
  /// **'Bản build chưa có SENTRY_DSN nên không gây crash native được.'**
  String get devCrashUnavailable;

  /// Mục trong Cài đặt (T01, US-46)
  ///
  /// In vi, this message translates to:
  /// **'Nhóm tag và tag'**
  String get settingsTagGroups;

  /// Số nhóm tag bên phải mục Cài đặt (T01)
  ///
  /// In vi, this message translates to:
  /// **'{count} nhóm'**
  String settingsTagGroupCount(int count);

  /// Tiêu đề màn K07
  ///
  /// In vi, this message translates to:
  /// **'Nhóm tag và tag'**
  String get tagGroupsTitle;

  /// Đoạn giới thiệu đầu màn K07
  ///
  /// In vi, this message translates to:
  /// **'Gắn tag cho câu hỏi và bộ đề để lọc, sắp xếp và nhóm. Kéo thẻ để đổi thứ tự nhóm.'**
  String get tagGroupsIntro;

  /// Nút + trên thanh tiêu đề K07
  ///
  /// In vi, this message translates to:
  /// **'Thêm nhóm tag'**
  String get tagGroupAdd;

  /// Nút dưới màn K07 và tiêu đề K08 khi tạo nhóm
  ///
  /// In vi, this message translates to:
  /// **'Nhóm tag mới'**
  String get tagGroupNew;

  /// Dòng phụ thẻ nhóm (K07)
  ///
  /// In vi, this message translates to:
  /// **'Chọn 1 tag · {count} tag'**
  String tagGroupSummarySingle(int count);

  /// Dòng phụ thẻ nhóm (K07)
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhiều · {count} tag'**
  String tagGroupSummaryMultiple(int count);

  /// Nút bút trên thẻ nhóm (K07)
  ///
  /// In vi, this message translates to:
  /// **'Sửa nhóm {name}'**
  String tagGroupEditTooltip(String name);

  /// Trạng thái rỗng K07
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nhóm tag'**
  String get tagGroupsEmptyTitle;

  /// Trạng thái rỗng K07
  ///
  /// In vi, this message translates to:
  /// **'Tạo nhóm như Khối lớp, Môn học, Chương để phân loại câu hỏi và bộ đề.'**
  String get tagGroupsEmptyMessage;

  /// Lỗi tải K07
  ///
  /// In vi, this message translates to:
  /// **'Không tải được nhóm tag.'**
  String get tagGroupsLoadFailed;

  /// Chip thêm tag trên thẻ nhóm (K07)
  ///
  /// In vi, this message translates to:
  /// **'Tag mới'**
  String get tagNewChip;

  /// Dialog thêm tag từ K07
  ///
  /// In vi, this message translates to:
  /// **'Tag mới trong {group}'**
  String tagNewDialogTitle(String group);

  /// Nhãn ô tên tag
  ///
  /// In vi, this message translates to:
  /// **'Tên tag'**
  String get tagNameLabel;

  /// Snackbar sau khi thêm tag từ K07
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm tag {name}'**
  String tagAdded(String name);

  /// Tiêu đề K08
  ///
  /// In vi, this message translates to:
  /// **'Sửa nhóm tag'**
  String get tagGroupEditTitle;

  /// Nút thùng rác trên thanh tiêu đề K08
  ///
  /// In vi, this message translates to:
  /// **'Xoá nhóm tag'**
  String get tagGroupDelete;

  /// Nhãn ô tên nhóm (K08)
  ///
  /// In vi, this message translates to:
  /// **'Tên nhóm'**
  String get tagGroupNameLabel;

  /// Nhãn chọn màu (K08)
  ///
  /// In vi, this message translates to:
  /// **'Màu'**
  String get tagGroupColorLabel;

  /// Tên màu nhóm tag
  ///
  /// In vi, this message translates to:
  /// **'Xanh dương'**
  String get tagColorBlue;

  /// Tên màu nhóm tag
  ///
  /// In vi, this message translates to:
  /// **'Xanh ngọc'**
  String get tagColorTeal;

  /// Tên màu nhóm tag
  ///
  /// In vi, this message translates to:
  /// **'Tím'**
  String get tagColorPurple;

  /// Tên màu nhóm tag
  ///
  /// In vi, this message translates to:
  /// **'Vàng đất'**
  String get tagColorAmber;

  /// Tên màu nhóm tag
  ///
  /// In vi, this message translates to:
  /// **'Hồng'**
  String get tagColorRose;

  /// Tên màu nhóm tag
  ///
  /// In vi, this message translates to:
  /// **'Xám'**
  String get tagColorSlate;

  /// Nhãn kiểu gắn (K08)
  ///
  /// In vi, this message translates to:
  /// **'Mỗi câu hỏi / bộ đề được gắn'**
  String get tagGroupSelectLabel;

  /// Kiểu gắn (K08)
  ///
  /// In vi, this message translates to:
  /// **'Chỉ 1 tag'**
  String get tagGroupSingle;

  /// Kiểu gắn (K08)
  ///
  /// In vi, this message translates to:
  /// **'Nhiều tag'**
  String get tagGroupMultiple;

  /// Nhãn phạm vi dùng (K08)
  ///
  /// In vi, this message translates to:
  /// **'Dùng cho'**
  String get tagGroupUsedForLabel;

  /// Phạm vi dùng (K08)
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi'**
  String get tagGroupForQuestions;

  /// Phạm vi dùng (K08)
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề'**
  String get tagGroupForExamSets;

  /// Nhãn danh sách tag (K08)
  ///
  /// In vi, this message translates to:
  /// **'Tag trong nhóm · {count}'**
  String tagGroupTagsLabel(int count);

  /// Số câu hỏi đang dùng tag (K08)
  ///
  /// In vi, this message translates to:
  /// **'{count} câu'**
  String tagQuestionCount(int count);

  /// Tay kéo đổi thứ tự tag (K08)
  ///
  /// In vi, this message translates to:
  /// **'Kéo {name}'**
  String tagDragHandle(String name);

  /// Nút thùng rác của tag (K08)
  ///
  /// In vi, this message translates to:
  /// **'Xoá tag {name}'**
  String tagDelete(String name);

  /// Nút thêm dòng tag (K08)
  ///
  /// In vi, this message translates to:
  /// **'Thêm tag'**
  String get tagAdd;

  /// Lỗi ô tên nhóm
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên nhóm'**
  String get tagGroupNameRequired;

  /// Lỗi tên nhóm trùng (US-46-AC1)
  ///
  /// In vi, this message translates to:
  /// **'Đã có nhóm tên này'**
  String get tagGroupNameTaken;

  /// Lỗi ô tên tag
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên tag'**
  String get tagNameRequired;

  /// Lỗi tên tag trùng trong nhóm (US-46-AC1)
  ///
  /// In vi, this message translates to:
  /// **'Nhóm đã có tag tên này'**
  String get tagNameTaken;

  /// Giới hạn số nhóm (US-46-AC2)
  ///
  /// In vi, this message translates to:
  /// **'Đã đủ {max} nhóm tag. Xoá bớt nhóm không dùng để thêm nhóm mới.'**
  String tagGroupLimitReached(int max);

  /// Giới hạn số tag (US-46-AC2)
  ///
  /// In vi, this message translates to:
  /// **'Mỗi nhóm có tối đa {max} tag.'**
  String tagLimitReached(int max);

  /// Dialog xoá tag (US-46-AC4)
  ///
  /// In vi, this message translates to:
  /// **'Xoá tag {name}?'**
  String tagDeleteTitle(String name);

  /// Dialog xoá tag (US-46-AC4)
  ///
  /// In vi, this message translates to:
  /// **'{questions} câu hỏi và {examSets} bộ đề đang dùng tag này sẽ mất tag. Câu hỏi và bộ đề vẫn được giữ nguyên.'**
  String tagDeleteMessageUsed(int questions, int examSets);

  /// Dialog xoá tag chưa dùng (US-46-AC4)
  ///
  /// In vi, this message translates to:
  /// **'Chưa có câu hỏi hay bộ đề nào dùng tag này (0 câu hỏi, 0 bộ đề).'**
  String get tagDeleteMessageUnused;

  /// Dialog xoá nhóm (US-46-AC4)
  ///
  /// In vi, this message translates to:
  /// **'Xoá nhóm {name}?'**
  String tagGroupDeleteTitle(String name);

  /// Dialog xoá nhóm (US-46-AC4)
  ///
  /// In vi, this message translates to:
  /// **'{tags} tag của nhóm sẽ bị xoá và bỏ khỏi {questions} câu hỏi và {examSets} bộ đề. Câu hỏi và bộ đề vẫn được giữ nguyên.'**
  String tagGroupDeleteMessageUsed(int tags, int questions, int examSets);

  /// Dialog xoá nhóm chưa dùng (US-46-AC4)
  ///
  /// In vi, this message translates to:
  /// **'{tags} tag của nhóm sẽ bị xoá. Chưa có câu hỏi hay bộ đề nào dùng các tag này (0 câu hỏi, 0 bộ đề).'**
  String tagGroupDeleteMessageUnused(int tags);

  /// Nút xác nhận xoá
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get actionDelete;

  /// Cảnh báo đổi kiểu gắn (US-46)
  ///
  /// In vi, this message translates to:
  /// **'Đổi sang Chỉ 1 tag?'**
  String get tagGroupSingleWarningTitle;

  /// Cảnh báo đổi kiểu gắn (US-46)
  ///
  /// In vi, this message translates to:
  /// **'{questions} câu hỏi và {examSets} bộ đề đang có hơn 1 tag trong nhóm này. Giữ nguyên các mục đó, chỉ áp dụng cho lần gắn sau?'**
  String tagGroupSingleWarningMessage(int questions, int examSets);

  /// Nút đồng ý cảnh báo đổi kiểu gắn
  ///
  /// In vi, this message translates to:
  /// **'Giữ nguyên, áp dụng sau'**
  String get tagGroupSingleWarningConfirm;

  /// Không tắt được phạm vi Câu hỏi
  ///
  /// In vi, this message translates to:
  /// **'Tag của nhóm đang gắn trên {count} câu hỏi. Bỏ tag khỏi các câu đó trước khi tắt.'**
  String tagGroupScopeInUseQuestions(int count);

  /// Không tắt được phạm vi Bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Tag của nhóm đang gắn trên {count} bộ đề. Bỏ tag khỏi các bộ đề đó trước khi tắt.'**
  String tagGroupScopeInUseExamSets(int count);

  /// Dialog bỏ thay đổi K08
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa lưu nhóm tag. Nếu thoát bây giờ, các thay đổi sẽ mất.'**
  String get tagGroupDiscardMessage;

  /// Lỗi lưu K08
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được nhóm tag. Hãy thử lại.'**
  String get tagGroupSaveFailed;

  /// Snackbar sau khi xoá nhóm
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá nhóm {name}'**
  String tagGroupDeleted(String name);

  /// Lỗi tải nhóm tag (K07, K08)
  ///
  /// In vi, this message translates to:
  /// **'Hãy quay lại và mở lại màn hình.'**
  String get tagGroupsLoadFailedMessage;

  /// Nút thử lại khi tải nhóm tag lỗi (K07)
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get tagGroupsRetry;

  /// Tiêu đề bảng trượt bộ chọn tag (K04)
  ///
  /// In vi, this message translates to:
  /// **'Gắn tag'**
  String get tagPickerTitle;

  /// Liên kết mở màn Nhóm tag và tag từ bộ chọn tag (K04)
  ///
  /// In vi, this message translates to:
  /// **'Quản lý tag'**
  String get tagPickerManage;

  /// Gợi ý ô tìm trong bộ chọn tag (K04)
  ///
  /// In vi, this message translates to:
  /// **'Tìm hoặc tạo tag mới'**
  String get tagPickerSearchHint;

  /// Kiểu gắn của nhóm chỉ 1 tag, cạnh tên nhóm trong bộ chọn tag
  ///
  /// In vi, this message translates to:
  /// **'Chọn 1 tag'**
  String get tagPickerSingle;

  /// Kiểu gắn của nhóm nhiều tag, cạnh tên nhóm trong bộ chọn tag
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhiều'**
  String get tagPickerMultiple;

  /// Nút xác nhận bộ chọn tag, kèm số tag đang chọn
  ///
  /// In vi, this message translates to:
  /// **'Xong · {count} tag'**
  String tagPickerDone(int count);

  /// Dòng gợi ý tạo tag mới khi tìm tên chưa có
  ///
  /// In vi, this message translates to:
  /// **'Tạo tag ‘{name}’ trong nhóm…'**
  String tagPickerCreate(String name);

  /// Tiêu đề hộp chọn nhóm cho tag mới
  ///
  /// In vi, this message translates to:
  /// **'Tạo tag ‘{name}’ trong nhóm'**
  String tagPickerChooseGroup(String name);

  /// Nhãn trợ năng của tag chỉ gắn cho một số câu (viền nét đứt)
  ///
  /// In vi, this message translates to:
  /// **'{name}, có ở một số mục'**
  String tagPickerPartial(String name);

  /// Nhãn trợ năng của tag đã chọn
  ///
  /// In vi, this message translates to:
  /// **'{name}, đã chọn'**
  String tagPickerSelected(String name);

  /// Khi ô tìm không khớp tag nào
  ///
  /// In vi, this message translates to:
  /// **'Không có tag nào khớp'**
  String get tagPickerNoMatch;

  /// Bộ chọn tag khi không có nhóm trong phạm vi
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nhóm tag nào dùng cho mục này. Mở Quản lý tag để tạo nhóm.'**
  String get tagPickerEmpty;

  /// Snackbar khi tạo tag mới từ bộ chọn lỗi
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được tag. Hãy thử lại.'**
  String get tagPickerCreateFailed;

  /// Nhãn tab Kho câu hỏi ở thanh điều hướng dưới và tiêu đề màn gốc (K01)
  ///
  /// In vi, this message translates to:
  /// **'Kho câu hỏi'**
  String get tabQuestionBank;

  /// Nhãn trợ năng nút + trên thanh tiêu đề Kho câu hỏi
  ///
  /// In vi, this message translates to:
  /// **'Thêm câu hỏi'**
  String get bankAddTooltip;

  /// Nút nổi vàng thêm câu hỏi vào kho (K01)
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi'**
  String get bankAddQuestion;

  /// Gợi ý ô tìm của Kho câu hỏi, kèm số câu trong kho
  ///
  /// In vi, this message translates to:
  /// **'Tìm trong {count} câu hỏi'**
  String bankSearchHint(int count);

  /// Chip mở bảng Lọc, sắp xếp, nhóm (K01)
  ///
  /// In vi, this message translates to:
  /// **'Lọc'**
  String get bankFilter;

  /// Nhãn trợ năng số trên chip Lọc
  ///
  /// In vi, this message translates to:
  /// **'{count} bộ lọc đang bật'**
  String bankFilterActive(int count);

  /// Chip chọn cách nhóm danh sách, kèm tên nhóm tag đang dùng
  ///
  /// In vi, this message translates to:
  /// **'Nhóm: {name}'**
  String bankGroupChip(String name);

  /// Chip chọn cách nhóm khi danh sách chưa nhóm
  ///
  /// In vi, this message translates to:
  /// **'Nhóm'**
  String get bankGroupChipNone;

  /// Nhãn trợ năng nút × trên chip tag đang lọc
  ///
  /// In vi, this message translates to:
  /// **'Bỏ tag {name}'**
  String bankRemoveTag(String name);

  /// Số câu trong kho khi không lọc
  ///
  /// In vi, this message translates to:
  /// **'{count} câu'**
  String bankCount(int count);

  /// Phần sau số câu khớp bộ lọc (in đậm): trên tổng số câu trong kho, ví dụ “34 / 126 câu”
  ///
  /// In vi, this message translates to:
  /// **'/ {total} câu'**
  String bankCountOfTotal(int total);

  /// Nhãn trợ năng nút đổi cách sắp xếp
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp'**
  String get bankSortTooltip;

  /// Sắp xếp: sửa gần nhất lên đầu
  ///
  /// In vi, this message translates to:
  /// **'Mới sửa'**
  String get bankSortRecent;

  /// Sắp xếp: thêm sớm nhất lên đầu
  ///
  /// In vi, this message translates to:
  /// **'Cũ nhất'**
  String get bankSortOldest;

  /// Sắp xếp: theo nội dung câu hỏi từ A đến Z
  ///
  /// In vi, this message translates to:
  /// **'A → Z'**
  String get bankSortAz;

  /// Sắp xếp: dùng trong nhiều bộ đề nhất lên đầu
  ///
  /// In vi, this message translates to:
  /// **'Dùng nhiều nhất'**
  String get bankSortMostUsed;

  /// Tiêu đề mục cuối khi nhóm: câu chưa có tag nào của nhóm đó
  ///
  /// In vi, this message translates to:
  /// **'Chưa gắn tag'**
  String get bankUntagged;

  /// Nhãn trợ năng tiêu đề mục khi nhóm
  ///
  /// In vi, this message translates to:
  /// **'{name}, {count} câu'**
  String bankSectionCount(String name, int count);

  /// Đáp án đúng trên thẻ câu hỏi trong kho
  ///
  /// In vi, this message translates to:
  /// **'Đáp án {letter}'**
  String bankAnswer(String letter);

  /// Thẻ câu hỏi trong kho khi chưa có đáp án đúng
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn đáp án đúng'**
  String get bankNoAnswer;

  /// Số bộ đề đã dùng câu hỏi, trên thẻ câu hỏi
  ///
  /// In vi, this message translates to:
  /// **'dùng trong {count} bộ đề'**
  String bankUsedIn(int count);

  /// Thẻ câu hỏi khi chưa bộ đề nào dùng câu này
  ///
  /// In vi, this message translates to:
  /// **'chưa dùng'**
  String get bankUnused;

  /// Tiêu đề trạng thái trống của Kho câu hỏi (DS-08)
  ///
  /// In vi, this message translates to:
  /// **'Kho câu hỏi đang trống'**
  String get bankEmptyTitle;

  /// Mô tả trạng thái trống của Kho câu hỏi (DS-08)
  ///
  /// In vi, this message translates to:
  /// **'Soạn câu hỏi để dùng lại cho nhiều đề, hoặc lưu câu từ các bộ đề bạn đã có.'**
  String get bankEmptyMessage;

  /// Nút chính ở trạng thái trống của Kho câu hỏi
  ///
  /// In vi, this message translates to:
  /// **'Tạo câu hỏi'**
  String get bankCreateQuestion;

  /// Nút phụ ở trạng thái trống của Kho câu hỏi
  ///
  /// In vi, this message translates to:
  /// **'Lưu từ bộ đề có sẵn'**
  String get bankSaveFromExamSets;

  /// Snackbar khi chạm thao tác soạn câu hỏi trong kho chưa có ở bản này
  ///
  /// In vi, this message translates to:
  /// **'Tính năng này có trong bản cập nhật tới.'**
  String get bankComingSoon;

  /// Tiêu đề khi lọc hoặc tìm ra 0 câu (DS-08)
  ///
  /// In vi, this message translates to:
  /// **'Không có câu nào khớp bộ lọc'**
  String get bankNoMatchTitle;

  /// Các tag đang lọc khi không có câu nào khớp, nối bằng ·
  ///
  /// In vi, this message translates to:
  /// **'Đang lọc: {tags}'**
  String bankNoMatchFilters(String tags);

  /// Mô tả khi tìm ra 0 câu và không lọc tag
  ///
  /// In vi, this message translates to:
  /// **'Không có câu nào chứa “{query}”.'**
  String bankNoMatchSearch(String query);

  /// Nút bỏ mọi tag đang lọc và nội dung tìm khi không có câu nào khớp
  ///
  /// In vi, this message translates to:
  /// **'Xoá bộ lọc'**
  String get bankClearFilters;

  /// Tiêu đề khi không đọc được kho câu hỏi
  ///
  /// In vi, this message translates to:
  /// **'Không mở được kho câu hỏi'**
  String get bankLoadError;

  /// Mô tả khi không đọc được kho câu hỏi
  ///
  /// In vi, this message translates to:
  /// **'Hãy đóng app rồi mở lại.'**
  String get bankLoadErrorMessage;

  /// Tiêu đề bảng trượt K02
  ///
  /// In vi, this message translates to:
  /// **'Lọc, sắp xếp, nhóm'**
  String get bankFilterTitle;

  /// Nút bỏ mọi tag đã chọn trong bảng Lọc, sắp xếp, nhóm
  ///
  /// In vi, this message translates to:
  /// **'Xoá lọc'**
  String get bankFilterClear;

  /// Giải thích cách lọc theo tag trong bảng K02
  ///
  /// In vi, this message translates to:
  /// **'Trong một nhóm: câu có một trong các tag đã chọn. Giữa các nhóm: câu phải khớp tất cả nhóm.'**
  String get bankFilterRule;

  /// Tiêu đề phần sắp xếp trong bảng K02
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp'**
  String get bankSortLabel;

  /// Tiêu đề phần nhóm trong bảng K02
  ///
  /// In vi, this message translates to:
  /// **'Nhóm theo'**
  String get bankGroupLabel;

  /// Lựa chọn không nhóm danh sách
  ///
  /// In vi, this message translates to:
  /// **'Không nhóm'**
  String get bankGroupNone;

  /// Nút áp dụng bảng Lọc, sắp xếp, nhóm, kèm số câu sẽ hiện
  ///
  /// In vi, this message translates to:
  /// **'Xem {count} câu'**
  String bankFilterApply(int count);

  /// Tiêu đề thanh chọn nhiều trong Kho câu hỏi
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn {count} câu'**
  String bankSelectedCount(int count);

  /// Chọn mọi câu đang hiện trong chế độ chọn nhiều
  ///
  /// In vi, this message translates to:
  /// **'Chọn tất cả'**
  String get bankSelectAll;

  /// Nút gắn tag cho các câu đang chọn
  ///
  /// In vi, this message translates to:
  /// **'Gắn tag'**
  String get bankTagSelected;

  /// Nút xoá các câu đang chọn
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get bankDeleteSelected;

  /// Tiêu đề dialog xác nhận xoá câu hỏi trong kho
  ///
  /// In vi, this message translates to:
  /// **'Xoá {count} câu hỏi khỏi kho?'**
  String bankDeleteTitle(int count);

  /// Nội dung dialog xác nhận xoá câu hỏi trong kho (US-48-AC4)
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề đã dùng các câu này vẫn giữ nguyên bản sao của mình.'**
  String get bankDeleteMessage;

  /// Nút xác nhận xoá câu hỏi trong kho
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get bankDeleteConfirm;

  /// Snackbar sau khi xoá câu hỏi trong kho
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá {count} câu hỏi'**
  String bankDeleted(int count);

  /// Snackbar khi gắn tag hoặc xoá câu hỏi trong kho lỗi
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được thay đổi. Hãy thử lại.'**
  String get bankActionFailed;

  /// Nhãn trợ năng của thẻ câu hỏi đang được chọn
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn'**
  String get bankSelectedLabel;

  /// Tiêu đề màn soạn câu hỏi mới trong kho (K03)
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi mới'**
  String get bankEditorNewTitle;

  /// Tiêu đề màn sửa một câu trong kho (K03)
  ///
  /// In vi, this message translates to:
  /// **'Sửa câu hỏi'**
  String get bankEditorEditTitle;

  /// Nút Lưu trên thanh tiêu đề màn soạn câu trong kho
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get bankEditorSave;

  /// Nút lưu câu vào kho rồi mở form trống, giữ tag
  ///
  /// In vi, this message translates to:
  /// **'Lưu, soạn tiếp'**
  String get bankEditorSaveAndNext;

  /// Nút chính lưu câu vào kho rồi quay lại
  ///
  /// In vi, this message translates to:
  /// **'Lưu vào kho'**
  String get bankEditorSaveToBank;

  /// Nhãn khu vực tag ở đầu màn soạn câu trong kho
  ///
  /// In vi, this message translates to:
  /// **'Tag'**
  String get bankEditorTags;

  /// Nút mở bộ chọn tag ở màn soạn câu trong kho
  ///
  /// In vi, this message translates to:
  /// **'Thêm tag'**
  String get bankEditorAddTag;

  /// Snackbar sau khi lưu câu vào kho
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu vào kho'**
  String get bankEditorSaved;

  /// Thông báo khi lưu câu thiếu nội dung, đáp án hoặc đáp án đúng
  ///
  /// In vi, this message translates to:
  /// **'Câu chưa hoàn chỉnh'**
  String get bankEditorIncomplete;

  /// Tiêu đề cảnh báo câu trùng
  ///
  /// In vi, this message translates to:
  /// **'Câu này đã có trong kho'**
  String get bankEditorDuplicateTitle;

  /// Nội dung cảnh báo câu trùng
  ///
  /// In vi, this message translates to:
  /// **'Kho đã có một câu cùng nội dung và đáp án.'**
  String get bankEditorDuplicateMessage;

  /// Nút mở câu đã có trong kho
  ///
  /// In vi, this message translates to:
  /// **'Xem câu đó'**
  String get bankEditorDuplicateView;

  /// Nút vẫn lưu câu trùng
  ///
  /// In vi, this message translates to:
  /// **'Vẫn lưu'**
  String get bankEditorDuplicateSaveAnyway;

  /// Mục menu nhân bản câu trong kho
  ///
  /// In vi, this message translates to:
  /// **'Nhân bản'**
  String get bankEditorDuplicate;

  /// Snackbar sau khi nhân bản câu trong kho
  ///
  /// In vi, this message translates to:
  /// **'Đã nhân bản câu hỏi'**
  String get bankEditorDuplicated;

  /// Snackbar khi nhân bản lúc còn thay đổi chưa lưu
  ///
  /// In vi, this message translates to:
  /// **'Hãy lưu thay đổi trước khi nhân bản.'**
  String get bankEditorSaveBeforeDuplicate;

  /// Nhãn trợ năng của nút menu trên màn soạn câu trong kho
  ///
  /// In vi, this message translates to:
  /// **'Thêm thao tác'**
  String get bankEditorMore;

  /// Tiêu đề hỏi khi rời màn soạn câu trong kho lúc chưa lưu
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi chưa lưu?'**
  String get bankEditorDiscardTitle;

  /// Nội dung hỏi khi rời màn soạn câu chưa lưu
  ///
  /// In vi, this message translates to:
  /// **'Nội dung vừa nhập sẽ không được lưu vào kho.'**
  String get bankEditorDiscardMessage;

  /// Nút xác nhận bỏ thay đổi chưa lưu
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi'**
  String get bankEditorDiscardConfirm;

  /// Nút ở lại màn soạn câu
  ///
  /// In vi, this message translates to:
  /// **'Soạn tiếp'**
  String get bankEditorKeepEditing;

  /// Lỗi khi không đọc được câu trong kho
  ///
  /// In vi, this message translates to:
  /// **'Không mở được câu hỏi'**
  String get bankEditorLoadFailed;

  /// Gợi ý khi không mở được câu trong kho
  ///
  /// In vi, this message translates to:
  /// **'Câu này có thể đã bị xoá. Hãy quay lại kho câu hỏi.'**
  String get bankEditorLoadFailedMessage;

  /// Banner khi sửa câu trong kho đã được chép vào bộ đề
  ///
  /// In vi, this message translates to:
  /// **'Đã dùng trong {count} bộ đề – sửa ở đây không làm đổi các đề đó'**
  String bankEditorUsedIn(int count);

  /// K05 · Thêm câu từ kho: Soạn từng câu
  ///
  /// In vi, this message translates to:
  /// **'Soạn từng câu'**
  String get pickWrite;

  /// K05 · Thêm câu từ kho: Chọn từ kho câu hỏi
  ///
  /// In vi, this message translates to:
  /// **'Chọn từ kho câu hỏi'**
  String get pickTitle;

  /// K05 · Thêm câu từ kho: Dán nhiều câu cùng lúc
  ///
  /// In vi, this message translates to:
  /// **'Dán nhiều câu cùng lúc'**
  String get pickPaste;

  /// K05 · Thêm câu từ kho: Đã có trong đề này
  ///
  /// In vi, this message translates to:
  /// **'Đã có trong đề này'**
  String get pickAlreadyAdded;

  /// K05 · Thêm câu từ kho: {count} câu phù hợp
  ///
  /// In vi, this message translates to:
  /// **'{count} câu phù hợp'**
  String pickMatched(int count);

  /// K05 · Thêm câu từ kho: Chọn ngẫu nhiên
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngẫu nhiên'**
  String get pickRandom;

  /// K05 · Thêm câu từ kho: Đã chọn {count}
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn {count}'**
  String pickSelected(int count);

  /// K05 · Thêm câu từ kho: Còn {count} chỗ trống
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} chỗ trống'**
  String pickRemaining(int count);

  /// K05 · Thêm câu từ kho: Thêm {count} câu vào đề
  ///
  /// In vi, this message translates to:
  /// **'Thêm {count} câu vào đề'**
  String pickAdd(int count);

  /// K05 · Thêm câu từ kho: Bộ đề chỉ còn {count} chỗ. Tăng số câu?
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề chỉ còn {count} chỗ. Tăng số câu?'**
  String pickFull(int count);

  /// K05 · Thêm câu từ kho: Đã thêm {count} câu từ kho
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm {count} câu từ kho'**
  String pickAdded(int count);

  /// K05 · Thêm câu từ kho: Thử lại
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get pickRetry;

  /// K05 · Thêm câu từ kho: còn {count} chỗ
  ///
  /// In vi, this message translates to:
  /// **'còn {count} chỗ'**
  String pickCapacity(int count);

  /// K06 · Lưu cả bộ đề vào kho
  ///
  /// In vi, this message translates to:
  /// **'Lưu cả bộ đề vào kho'**
  String get saveAllToBank;

  /// K06 · Lưu {count} câu vào kho
  ///
  /// In vi, this message translates to:
  /// **'Lưu {count} câu vào kho'**
  String saveBankTitle(int count);

  /// K06 · Từ bộ đề “{title}”
  ///
  /// In vi, this message translates to:
  /// **'Từ bộ đề “{title}”'**
  String saveBankFrom(String title);

  /// K06 · Gắn tag cho cả {count} câu
  ///
  /// In vi, this message translates to:
  /// **'Gắn tag cho cả {count} câu'**
  String saveBankTags(int count);

  /// K06 · Lấy sẵn từ tag của bộ đề. Có thể sửa tag từng câu sau trong kho.
  ///
  /// In vi, this message translates to:
  /// **'Lấy sẵn từ tag của bộ đề. Có thể sửa tag từng câu sau trong kho.'**
  String get saveBankHint;

  /// K06 · {count} câu đã có trong kho
  ///
  /// In vi, this message translates to:
  /// **'{count} câu đã có trong kho'**
  String saveBankDuplicates(int count);

  /// K06 · Bỏ qua câu trùng
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua câu trùng'**
  String get saveBankSkip;

  /// K06 · Chỉ lưu {count} câu mới
  ///
  /// In vi, this message translates to:
  /// **'Chỉ lưu {count} câu mới'**
  String saveBankOnly(int count);

  /// K06 · Vẫn lưu thành câu mới
  ///
  /// In vi, this message translates to:
  /// **'Vẫn lưu thành câu mới'**
  String get saveBankAgain;

  /// K06 · Lưu {count} câu
  ///
  /// In vi, this message translates to:
  /// **'Lưu {count} câu'**
  String saveBankButton(int count);

  /// K06 · Đã lưu {count} câu vào kho
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu {count} câu vào kho'**
  String saveBankDone(int count);

  /// K06 · Xem
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get saveBankView;

  /// K06 · Vừa lưu vào kho
  ///
  /// In vi, this message translates to:
  /// **'Vừa lưu vào kho'**
  String get saveBankRecent;

  /// Bộ đề và tag (US-52)
  ///
  /// In vi, this message translates to:
  /// **'Dùng để lọc, sắp xếp và nhóm danh sách bộ đề'**
  String get examTagHint;

  /// Bộ đề và tag (US-52)
  ///
  /// In vi, this message translates to:
  /// **'Gắn tag {name}?'**
  String examSuggestTag(String name);

  /// Bộ đề và tag (US-52)
  ///
  /// In vi, this message translates to:
  /// **'Mới tạo'**
  String get examSortNewest;

  /// Bộ đề và tag (US-52)
  ///
  /// In vi, this message translates to:
  /// **'Nhiều bài chấm nhất'**
  String get examSortGraded;

  /// Bộ đề và tag (US-52)
  ///
  /// In vi, this message translates to:
  /// **'Chưa gắn {name}'**
  String examUntagged(String name);

  /// Bộ đề và tag (US-52)
  ///
  /// In vi, this message translates to:
  /// **'+{count}'**
  String examMoreTags(int count);

  /// Bộ đề và tag (US-52)
  ///
  /// In vi, this message translates to:
  /// **'Xem {count} bộ đề'**
  String examFilterApply(int count);

  /// Bộ đề và tag (US-52)
  ///
  /// In vi, this message translates to:
  /// **'Trong một nhóm, bộ đề cần có một trong các tag đã chọn. Giữa các nhóm, bộ đề phải khớp tất cả nhóm.'**
  String get examFilterRule;

  /// Bộ đề và tag (US-52)
  ///
  /// In vi, this message translates to:
  /// **'Môn học'**
  String get examSubjectGroup;

  /// Bộ đề và tag (US-52)
  ///
  /// In vi, this message translates to:
  /// **'{name}, {count} bộ đề'**
  String examSectionCount(String name, int count);

  /// No description provided for @wordImportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập từ file Word'**
  String get wordImportTitle;

  /// No description provided for @wordChoose.
  ///
  /// In vi, this message translates to:
  /// **'Chọn file Word'**
  String get wordChoose;

  /// No description provided for @wordChooseHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn file .docx có câu hỏi và 4 đáp án A–D. App nhận dấu *, gạch chân, chữ đỏ, in đậm, dòng Đáp án hoặc bảng đáp án cuối file.'**
  String get wordChooseHint;

  /// No description provided for @wordReading.
  ///
  /// In vi, this message translates to:
  /// **'Đang đọc file Word…'**
  String get wordReading;

  /// No description provided for @wordWrongType.
  ///
  /// In vi, this message translates to:
  /// **'File không phải tài liệu Word .docx. Hãy lưu lại dưới dạng .docx rồi chọn lại.'**
  String get wordWrongType;

  /// No description provided for @wordDamaged.
  ///
  /// In vi, this message translates to:
  /// **'File Word bị lỗi hoặc không đọc được. Hãy mở và lưu lại bằng Word rồi thử lại.'**
  String get wordDamaged;

  /// No description provided for @wordTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'File Word quá lớn. Hãy chia thành file nhỏ hơn (tối đa 32 MB).'**
  String get wordTooLarge;

  /// No description provided for @wordReadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc được file Word. Hãy kiểm tra file rồi chọn lại.'**
  String get wordReadFailed;

  /// No description provided for @wordNothingFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy câu hỏi. Hãy kiểm tra cách viết Câu 1, A., B., C., D. trong file.'**
  String get wordNothingFound;

  /// No description provided for @wordUnsupportedEquation.
  ///
  /// In vi, this message translates to:
  /// **'Chứa công thức Equation — chưa hỗ trợ'**
  String get wordUnsupportedEquation;

  /// No description provided for @wordUnsupportedImage.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh nhúng chưa đọc được đầy đủ — cần kiểm tra file gốc'**
  String get wordUnsupportedImage;

  /// No description provided for @classesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học'**
  String get classesTitle;

  /// No description provided for @classNew.
  ///
  /// In vi, this message translates to:
  /// **'Lớp mới'**
  String get classNew;

  /// No description provided for @className.
  ///
  /// In vi, this message translates to:
  /// **'Tên lớp'**
  String get className;

  /// No description provided for @classAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm học sinh'**
  String get classAdd;

  /// No description provided for @classImport.
  ///
  /// In vi, this message translates to:
  /// **'Nhập từ Excel'**
  String get classImport;

  /// No description provided for @classEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lớp học'**
  String get classEmpty;

  /// No description provided for @classImportFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được danh sách. Chọn tệp .xlsx có cột SBD và Họ tên.'**
  String get classImportFailed;

  /// No description provided for @classDuplicate.
  ///
  /// In vi, this message translates to:
  /// **'Trùng SBD'**
  String get classDuplicate;

  /// No description provided for @classInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra SBD và họ tên'**
  String get classInvalid;

  /// No description provided for @classReassignTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gán lại điểm?'**
  String get classReassignTitle;

  /// No description provided for @classReassignMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi danh sách sẽ đổi hoặc bỏ liên kết học sinh của {count} bài đã chấm theo SBD. Điểm cũ có thể được gán cho học sinh khác. Bạn có chắc muốn tiếp tục?'**
  String classReassignMessage(int count);

  /// No description provided for @classReassignConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Gán lại'**
  String get classReassignConfirm;

  /// No description provided for @classConflict.
  ///
  /// In vi, this message translates to:
  /// **'Các lớp cùng bộ đề có SBD trùng nhau. Hãy kiểm tra lại danh sách.'**
  String get classConflict;

  /// No description provided for @classOutside.
  ///
  /// In vi, this message translates to:
  /// **'SBD không có trong danh sách lớp'**
  String get classOutside;

  /// No description provided for @classAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bài'**
  String get classAbsent;

  /// No description provided for @classDone.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get classDone;

  /// No description provided for @classSize.
  ///
  /// In vi, this message translates to:
  /// **'{count} học sinh'**
  String classSize(int count);

  /// No description provided for @classMissing.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bài: {count} em'**
  String classMissing(int count);

  /// No description provided for @statsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thống kê'**
  String get statsTitle;

  /// No description provided for @statsList.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách'**
  String get statsList;

  /// No description provided for @statsDistribution.
  ///
  /// In vi, this message translates to:
  /// **'Phân bố điểm · {count} bài'**
  String statsDistribution(int count);

  /// No description provided for @statsReview.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tính {count} bài cần xem lại.'**
  String statsReview(int count);

  /// No description provided for @statsIncomplete.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tính {count} bài thiếu dữ liệu.'**
  String statsIncomplete(int count);

  /// No description provided for @statsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bài đủ dữ liệu để thống kê.'**
  String get statsEmpty;

  /// No description provided for @statsHardest.
  ///
  /// In vi, this message translates to:
  /// **'Câu khó nhất'**
  String get statsHardest;

  /// No description provided for @statsOriginal.
  ///
  /// In vi, this message translates to:
  /// **'Theo thứ tự đề gốc'**
  String get statsOriginal;

  /// No description provided for @statsAverage.
  ///
  /// In vi, this message translates to:
  /// **'Điểm trung bình theo mã đề'**
  String get statsAverage;

  /// No description provided for @statsCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã đề {code} · TB {score}'**
  String statsCode(int code, String score);

  /// No description provided for @statsRate.
  ///
  /// In vi, this message translates to:
  /// **'Câu {number} (đề gốc) · {percent}% đúng'**
  String statsRate(int number, int percent);

  /// No description provided for @statsMissingOption.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu nội dung phương án {letter}'**
  String statsMissingOption(String letter);

  /// No description provided for @statsWrong.
  ///
  /// In vi, this message translates to:
  /// **'Đáp án sai được chọn nhiều nhất · {letter}. {content}'**
  String statsWrong(String letter, String content);

  /// No description provided for @statsChoice.
  ///
  /// In vi, this message translates to:
  /// **'{letter} · {percent}%'**
  String statsChoice(String letter, int percent);

  /// No description provided for @statsBar.
  ///
  /// In vi, this message translates to:
  /// **'{score} điểm · {count} bài'**
  String statsBar(String score, int count);

  /// No description provided for @statsShareError.
  ///
  /// In vi, this message translates to:
  /// **'Không chia sẻ được ảnh thống kê. Vui lòng thử lại.'**
  String get statsShareError;

  /// Nhãn ô chọn loại câu ở màn soạn (US-56).
  ///
  /// In vi, this message translates to:
  /// **'Loại câu hỏi'**
  String get questionTypeLabel;

  /// Loại câu có 4 đáp án A–D.
  ///
  /// In vi, this message translates to:
  /// **'4 đáp án'**
  String get questionTypeMcq4;

  /// Loại câu gồm 4 ý, mỗi ý Đúng hoặc Sai.
  ///
  /// In vi, this message translates to:
  /// **'Đúng/Sai'**
  String get questionTypeTrueFalse;

  /// Lựa chọn Đúng của một ý.
  ///
  /// In vi, this message translates to:
  /// **'Đúng'**
  String get statementTrue;

  /// Lựa chọn Sai của một ý.
  ///
  /// In vi, this message translates to:
  /// **'Sai'**
  String get statementFalse;

  /// Tiêu đề phần 4 ý của câu Đúng/Sai.
  ///
  /// In vi, this message translates to:
  /// **'Các ý'**
  String get statementsLabel;

  /// Hướng dẫn cạnh tiêu đề Các ý.
  ///
  /// In vi, this message translates to:
  /// **'chọn Đúng hoặc Sai cho từng ý'**
  String get statementsHelp;

  /// Nhãn ô nội dung của một ý.
  ///
  /// In vi, this message translates to:
  /// **'Ý {letter}'**
  String statementLabel(String letter);

  /// Gợi ý trong ô nội dung của một ý.
  ///
  /// In vi, this message translates to:
  /// **'Nhập ý {letter}'**
  String statementHint(String letter);

  /// Nhãn cho trình đọc màn hình của cặp nút Đúng, Sai.
  ///
  /// In vi, this message translates to:
  /// **'Ý {letter} đúng hay sai'**
  String statementVerdictLabel(String letter);

  /// Cảnh báo ngay dưới ý chưa chọn.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn Đúng hoặc Sai'**
  String get statementMissingVerdict;

  /// Cảnh báo hai ý giống nhau.
  ///
  /// In vi, this message translates to:
  /// **'Ý {letter} trùng với ý {other}'**
  String statementDuplicate(String letter, String other);

  /// Nút thêm ảnh của một ý.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh cho ý {letter}'**
  String statementAddImage(String letter);

  /// Tên ảnh của một ý.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh minh hoạ ý {letter}'**
  String statementImage(String letter);

  /// Cảnh báo công thức trong danh sách câu.
  ///
  /// In vi, this message translates to:
  /// **'Sai công thức ở ý {letter}'**
  String statementFormulaError(String letter);

  /// Công tắc và nhãn: không đảo 4 ý khi trộn.
  ///
  /// In vi, this message translates to:
  /// **'Giữ thứ tự các ý'**
  String get statementLockOrder;

  /// Các ý chưa có nội dung, trong danh sách câu.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu ý {letters}'**
  String statementsMissing(String letters);

  /// Các ý chưa chọn, trong danh sách câu.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn Đúng/Sai ở ý {letters}'**
  String statementsUndecided(String letters);

  /// Thông báo khi mở lại nội dung chưa lưu trong kho.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở lại câu đang soạn dở'**
  String get bankDraftRestored;

  /// Trên thẻ câu ở màn thêm từ kho.
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề 4 đáp án không dùng được loại câu này'**
  String get pickWrongType;

  /// Màn soạn của kho: nháp bị hỏng (US-56).
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được câu đang soạn dở'**
  String get bankDraftUnreadableTitle;

  /// Giải thích khi nháp bị hỏng.
  ///
  /// In vi, this message translates to:
  /// **'Phần soạn dở vẫn còn trong máy nhưng không mở được. Bỏ phần này để soạn tiếp. Các câu đã lưu trong kho không đổi.'**
  String get bankDraftUnreadableMessage;

  /// Nút xoá nháp bị hỏng.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ phần soạn dở'**
  String get bankDraftDiscard;

  /// Loại câu học sinh tự tô đáp số (US-57).
  ///
  /// In vi, this message translates to:
  /// **'Trả lời ngắn'**
  String get questionTypeShortAnswer;

  /// Tiêu đề hỏi trước khi đổi loại làm mất đáp án đã nhập.
  ///
  /// In vi, this message translates to:
  /// **'Đổi loại câu hỏi?'**
  String get questionTypeChangeTitle;

  /// Đổi sang Trả lời ngắn khi đã có đáp án A–D hoặc ý a–d.
  ///
  /// In vi, this message translates to:
  /// **'Các đáp án (hoặc ý) đã nhập và ảnh của chúng sẽ bị bỏ. Nội dung câu hỏi vẫn giữ.'**
  String get questionTypeChangeLosesOptions;

  /// Đổi từ Trả lời ngắn sang loại khác khi đã có đáp số.
  ///
  /// In vi, this message translates to:
  /// **'Các đáp số đã nhập sẽ bị bỏ. Nội dung câu hỏi vẫn giữ.'**
  String get questionTypeChangeLosesShort;

  /// Nút xác nhận đổi loại câu.
  ///
  /// In vi, this message translates to:
  /// **'Đổi loại'**
  String get questionTypeChangeConfirm;

  /// Tiêu đề phần đáp số của câu trả lời ngắn.
  ///
  /// In vi, this message translates to:
  /// **'Đáp số'**
  String get shortAnswerLabel;

  /// Hướng dẫn dưới tiêu đề Đáp số.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi ô là một cách viết được chấm đúng.'**
  String get shortAnswerHelp;

  /// Gợi ý trong ô đáp số.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ 0,5'**
  String get shortAnswerHint;

  /// Nhãn cho trình đọc màn hình của ô đáp số.
  ///
  /// In vi, this message translates to:
  /// **'Đáp số, cách viết {number}'**
  String shortAnswerField(int number);

  /// Lỗi dưới ô đáp số không tô được trên phiếu.
  ///
  /// In vi, this message translates to:
  /// **'Đáp số tối đa 4 ký tự: chữ số, có thể có dấu trừ ở đầu và một dấu phẩy giữa hai chữ số. Ví dụ: 12; 0,5; -1,5'**
  String get shortAnswerInvalid;

  /// Lỗi dưới ô đáp số trùng với ô trước.
  ///
  /// In vi, this message translates to:
  /// **'Cách viết này đã có ở trên'**
  String get shortAnswerRepeated;

  /// Dòng trên các gợi ý cách viết tương đương.
  ///
  /// In vi, this message translates to:
  /// **'Cách viết khác cùng giá trị, chạm để chấp nhận:'**
  String get shortAnswerSuggestions;

  /// Chú thích nút gợi ý cách viết.
  ///
  /// In vi, this message translates to:
  /// **'Chấp nhận {answer}'**
  String shortAnswerAccept(String answer);

  /// Nút thêm một ô đáp số.
  ///
  /// In vi, this message translates to:
  /// **'Thêm cách viết'**
  String get shortAnswerAdd;

  /// Chú thích nút xoá một ô đáp số.
  ///
  /// In vi, this message translates to:
  /// **'Xoá cách viết {number}'**
  String shortAnswerRemove(int number);

  /// Nối các cách viết đáp số, ví dụ 0,5 hoặc 0,50.
  ///
  /// In vi, this message translates to:
  /// **' hoặc '**
  String get shortAnswerOr;

  /// Các đáp số trên thẻ câu hỏi và danh sách câu.
  ///
  /// In vi, this message translates to:
  /// **'Đáp số: {answers}'**
  String shortAnswerSummary(String answers);

  /// Cảnh báo câu trả lời ngắn chưa có đáp số.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đáp số'**
  String get shortAnswerMissing;

  /// Cảnh báo câu có đáp số sai cách viết hoặc bị trùng.
  ///
  /// In vi, this message translates to:
  /// **'Đáp số chưa hợp lệ'**
  String get shortAnswerNotAccepted;

  /// Màn chấm từ chối phiếu của bộ đề 3 phần.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chấm được bộ đề 3 phần. Bài này chưa được lưu.'**
  String get threePartsNotGraded;

  /// Tab Mã đề và Kết quả của bộ đề 3 phần.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chấm được bộ đề 3 phần'**
  String get threePartsNotYetTitle;

  /// Báo rõ những gì bộ đề 3 phần chưa làm được.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản này soạn, trộn và in được bộ đề 3 phần. Chấm bài sẽ có ở bản cập nhật sau.'**
  String get threePartsNotYetMessage;

  /// Nhãn chọn loại bộ đề trong form.
  ///
  /// In vi, this message translates to:
  /// **'Loại bộ đề'**
  String get examSetFieldKind;

  /// Vì sao không đổi được loại bộ đề.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đổi được loại khi bộ đề chưa có câu hỏi.'**
  String get examSetKindLocked;

  /// Tiêu đề một phần của bộ đề, ví dụ Phần II · Đúng/Sai.
  ///
  /// In vi, this message translates to:
  /// **'Phần {numeral} · {type}'**
  String examPartTitle(String numeral, String type);

  /// Nhãn ô số câu của một phần.
  ///
  /// In vi, this message translates to:
  /// **'Số câu'**
  String get examPartCountField;

  /// Nhãn ô điểm mỗi câu của một phần.
  ///
  /// In vi, this message translates to:
  /// **'Điểm mỗi câu'**
  String get examPartPointsField;

  /// Nhãn ô điểm phần II: điểm khi đúng cả 4 ý.
  ///
  /// In vi, this message translates to:
  /// **'Điểm tối đa mỗi câu'**
  String get examPartMaxPointsField;

  /// Giới hạn số câu của một phần, lấy từ phiếu.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa {max} câu'**
  String examPartCountHint(int max);

  /// Ô số câu của phần còn trống.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số câu, 0 nếu không dùng phần này'**
  String get examPartCountRequired;

  /// Điểm mỗi câu của phần không hợp lệ.
  ///
  /// In vi, this message translates to:
  /// **'Nhập từ 0,01 đến 100, tối đa 2 chữ số sau dấu phẩy'**
  String get examPartPointsInvalid;

  /// Cả ba phần đều 0 câu.
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề phải có ít nhất 1 câu.'**
  String get examPartsEmpty;

  /// Tổng điểm các phần vượt giới hạn.
  ///
  /// In vi, this message translates to:
  /// **'Tổng điểm không được quá 100.'**
  String get examPartsTooManyPoints;

  /// Tổng số câu và điểm tối đa của bộ đề 3 phần.
  ///
  /// In vi, this message translates to:
  /// **'Tổng: {count} câu · {score} điểm'**
  String examPartsTotal(int count, String score);

  /// Chưa tính được tổng vì có ô sai.
  ///
  /// In vi, this message translates to:
  /// **'Tổng: sửa các ô báo lỗi để tính'**
  String get examPartsTotalUnknown;

  /// Giảm số câu của một phần xuống dưới số câu đã soạn.
  ///
  /// In vi, this message translates to:
  /// **'Xoá {count} câu thừa?'**
  String examPartsTrimTitle(int count);

  /// Một dòng cho mỗi phần bị xoá bớt câu.
  ///
  /// In vi, this message translates to:
  /// **'Phần {numeral}: đã soạn {written} câu, giảm còn {keep} sẽ xoá {removed}.'**
  String examPartsTrimLine(
    String numeral,
    int written,
    int keep,
    String removed,
  );

  /// Câu duy nhất bị xoá.
  ///
  /// In vi, this message translates to:
  /// **'câu {number}'**
  String examPartsTrimOne(int number);

  /// Các câu bị xoá.
  ///
  /// In vi, this message translates to:
  /// **'câu {first} đến câu {last}'**
  String examPartsTrimRange(int first, int last);

  /// Số câu đã soạn trên dự định của một phần.
  ///
  /// In vi, this message translates to:
  /// **'{written}/{planned} câu · {points} điểm mỗi câu'**
  String examPartProgress(int written, int planned, String points);

  /// Như examPartProgress, cho phần II.
  ///
  /// In vi, this message translates to:
  /// **'{written}/{planned} câu · tối đa {points} điểm mỗi câu'**
  String examPartProgressMax(int written, int planned, String points);

  /// Phần của bộ đề cũ chưa đặt số câu.
  ///
  /// In vi, this message translates to:
  /// **'{written} câu đã soạn'**
  String examPartWritten(int written);

  /// Phần đặt 0 câu.
  ///
  /// In vi, this message translates to:
  /// **'Không dùng phần này'**
  String get examPartUnused;

  /// Nút thêm câu ở tiêu đề một phần.
  ///
  /// In vi, this message translates to:
  /// **'Thêm câu Phần {numeral}'**
  String examPartAdd(String numeral);

  /// Gọi tên một câu trong bộ đề 3 phần.
  ///
  /// In vi, this message translates to:
  /// **'Phần {numeral}, câu {number}'**
  String examPartQuestion(String numeral, int number);

  /// Nút trên thông báo, mở câu cần sửa.
  ///
  /// In vi, this message translates to:
  /// **'Đi tới Phần {numeral}, câu {number}'**
  String examPartGoToQuestion(String numeral, int number);

  /// Tay nắm kéo của một câu trong một phần.
  ///
  /// In vi, this message translates to:
  /// **'Kéo để sắp xếp Phần {numeral}, câu {number}'**
  String examPartDragHandle(String numeral, int number);

  /// Hành động xoá cho trình đọc màn hình.
  ///
  /// In vi, this message translates to:
  /// **'Xoá Phần {numeral}, câu {number}'**
  String examPartDeleteAction(String numeral, int number);

  /// Sau khi xoá một câu của một phần.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá câu {number} Phần {numeral}'**
  String examPartDeleted(String numeral, int number);

  /// Một phần có nhiều câu hơn dự định.
  ///
  /// In vi, this message translates to:
  /// **'Phần {numeral} có {written} câu, nhiều hơn số câu đã đặt ({planned}). Xoá bớt hoặc tăng số câu.'**
  String examPartOverPlanned(String numeral, int written, int planned);

  /// Không thêm hoặc chuyển câu vào phần đã đủ.
  ///
  /// In vi, this message translates to:
  /// **'Phần {numeral} đã đủ {count} câu.'**
  String examPartFull(String numeral, int count);

  /// Không thêm câu vào phần đặt 0 câu.
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề này không dùng Phần {numeral}.'**
  String examPartNotUsed(String numeral);

  /// Chỗ trống của một phần khi chọn từ kho.
  ///
  /// In vi, this message translates to:
  /// **'Phần {numeral} còn {count}'**
  String examPartRoom(String numeral, int count);

  /// Dán nhiều câu hơn chỗ trống của Phần I.
  ///
  /// In vi, this message translates to:
  /// **'Phần I còn {room} chỗ. Chỉ thêm {room} câu đầu? Muốn thêm hết, hãy tăng số câu Phần I trong Sửa thông tin.'**
  String pastePartNoRoomMessage(int room);

  /// Dán câu khi Phần I đã đủ.
  ///
  /// In vi, this message translates to:
  /// **'Phần I đã đủ câu. Muốn thêm, hãy tăng số câu Phần I trong Sửa thông tin.'**
  String get pastePartFullMessage;

  /// Thẻ bộ đề 3 phần: loại và số câu đã soạn.
  ///
  /// In vi, this message translates to:
  /// **'3 phần · {progress}'**
  String examSetProgressThreeParts(String progress);

  /// Chạm chọn thêm câu từ kho khi phần của nó đã đủ.
  ///
  /// In vi, this message translates to:
  /// **'Phần {numeral} chỉ còn {count} chỗ. Tăng số câu trong Sửa thông tin nếu cần thêm.'**
  String pickPartFull(String numeral, int count);

  /// No description provided for @threePartsNotFixedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa sửa được đáp án bộ đề 3 phần'**
  String get threePartsNotFixedTitle;

  /// No description provided for @threePartsNotFixedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Sửa đáp án đúng của bộ đề 3 phần đã trộn sẽ có ở bản cập nhật sau. Muốn sửa ngay, hãy nhân bản bộ đề rồi trộn lại.'**
  String get threePartsNotFixedMessage;

  /// No description provided for @gradingThreePartsHint.
  ///
  /// In vi, this message translates to:
  /// **'Bộ đề 3 phần chưa chấm được ở phiên bản này nên không có trong danh sách.'**
  String get gradingThreePartsHint;

  /// No description provided for @examPartsMissing.
  ///
  /// In vi, this message translates to:
  /// **'Còn thiếu: {parts}.'**
  String examPartsMissing(String parts);

  /// No description provided for @examPartQuestions.
  ///
  /// In vi, this message translates to:
  /// **'Phần {numeral} {count} câu'**
  String examPartQuestions(String numeral, int count);

  /// No description provided for @examPartsMissingAndIncomplete.
  ///
  /// In vi, this message translates to:
  /// **'Còn thiếu: {parts}. Ngoài ra còn {incomplete} câu chưa hoàn chỉnh.'**
  String examPartsMissingAndIncomplete(String parts, int incomplete);

  /// No description provided for @examPartName.
  ///
  /// In vi, this message translates to:
  /// **'Phần {numeral}'**
  String examPartName(String numeral);

  /// No description provided for @shuffleSheetShuffleStatements.
  ///
  /// In vi, this message translates to:
  /// **'Đảo thứ tự đáp án và các ý'**
  String get shuffleSheetShuffleStatements;

  /// No description provided for @statementTrueShort.
  ///
  /// In vi, this message translates to:
  /// **'Đ'**
  String get statementTrueShort;

  /// No description provided for @statementFalseShort.
  ///
  /// In vi, this message translates to:
  /// **'S'**
  String get statementFalseShort;

  /// No description provided for @answerTableVerdictsNote.
  ///
  /// In vi, this message translates to:
  /// **'Phần II: Đ là Đúng, S là Sai, theo thứ tự ý a, b, c, d đã in ở từng mã.'**
  String get answerTableVerdictsNote;

  /// No description provided for @variantCardPartCount.
  ///
  /// In vi, this message translates to:
  /// **'{numeral}: {count}'**
  String variantCardPartCount(String numeral, int count);

  /// No description provided for @variantCardPartsSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Mã đề {code}, {count} câu. {parts}. Xem trước'**
  String variantCardPartsSemantics(int code, int count, String parts);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
