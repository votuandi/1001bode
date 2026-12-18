import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Tệp giấy phép SIL OFL 1.1 của font Be Vietnam Pro đóng gói trong app.
const beVietnamProLicenseAsset = 'assets/fonts/BeVietnamPro-OFL.txt';

/// Tên gói hiển thị trên trang giấy phép.
const beVietnamProLicensePackage = 'Be Vietnam Pro';

/// Giấy phép SIL OFL 1.1 của Noto Sans Math, font dự phòng cho ký hiệu toán
/// (∞, π, √, ∈…) khi in đề (US-20).
const notoSansMathLicenseAsset = 'assets/fonts/NotoSansMath-OFL.txt';
const notoSansMathLicensePackage = 'Noto Sans Math';

/// Đăng ký giấy phép của font đóng gói (OFL yêu cầu phân phối kèm giấy phép).
void registerBundledLicenses([AssetBundle? bundle]) {
  final source = bundle ?? rootBundle;
  LicenseRegistry.addLicense(() async* {
    for (final (package, asset) in [
      (beVietnamProLicensePackage, beVietnamProLicenseAsset),
      (notoSansMathLicensePackage, notoSansMathLicenseAsset),
    ]) {
      final text = await source.loadString(asset);
      yield LicenseEntryWithLineBreaks([package], text);
    }
  });
}
