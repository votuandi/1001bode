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

  /// Tên ứng dụng hiển thị trên màn hình chào và thanh tiêu đề
  ///
  /// In vi, this message translates to:
  /// **'1001 bộ đề'**
  String get appTitle;

  /// Mô tả ngắn trên màn hình chào khởi tạo
  ///
  /// In vi, this message translates to:
  /// **'Soạn đề, trộn mã đề và chấm phiếu bằng camera'**
  String get welcomeSubtitle;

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
