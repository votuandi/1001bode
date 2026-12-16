import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Tệp giấy phép SIL OFL 1.1 của font Be Vietnam Pro đóng gói trong app.
const beVietnamProLicenseAsset = 'assets/fonts/BeVietnamPro-OFL.txt';

/// Tên gói hiển thị trên trang giấy phép.
const beVietnamProLicensePackage = 'Be Vietnam Pro';

/// Đăng ký giấy phép của font đóng gói (OFL yêu cầu phân phối kèm giấy phép).
void registerBundledLicenses([AssetBundle? bundle]) {
  LicenseRegistry.addLicense(() async* {
    final text = await (bundle ?? rootBundle).loadString(
      beVietnamProLicenseAsset,
    );
    yield LicenseEntryWithLineBreaks([beVietnamProLicensePackage], text);
  });
}
