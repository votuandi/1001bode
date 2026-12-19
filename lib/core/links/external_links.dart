import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Addresses opened from Cài đặt (US-34).
///
/// GIỮ CHỖ: tên miền, hộp thư góp ý và mã App Store chốt ở US-36 (trang
/// chính sách đăng trên tên miền riêng). Không phát hành khi còn giữ chỗ.
abstract final class AppLinks {
  static final privacyPolicy = Uri.parse(
    'https://1001bode.vn/chinh-sach-quyen-rieng-tu',
  );
  static final terms = Uri.parse('https://1001bode.vn/dieu-khoan-su-dung');
  static const feedbackEmail = 'gopy@1001bode.vn';

  /// Apple ID of the app on the App Store; known once it is listed.
  static const appStoreId = '0000000000';

  /// Email to [feedbackEmail] with [subject] filled in. Spaces stay `%20`
  /// (not `+`, which mail apps show as is).
  static Uri feedback(String subject) => Uri.parse(
    'mailto:$feedbackEmail?subject=${Uri.encodeComponent(subject)}',
  );

  /// The app's store page for a rating.
  static Uri store({required String packageName, required bool ios}) => ios
      ? Uri.parse(
          'https://apps.apple.com/app/id$appStoreId?action=write-review',
        )
      : Uri.parse('https://play.google.com/store/apps/details?id=$packageName');
}

/// Opens web pages and email outside the app's screens. Nothing about the
/// teacher's data goes in the addresses (rule 7).
abstract interface class ExternalLinks {
  /// [uri] in a browser shown inside the app; false if none could open it.
  Future<bool> openPage(Uri uri);

  /// [uri] in the app that handles it (mail, store); false if none.
  Future<bool> openExternal(Uri uri);
}

class UrlLauncherLinks implements ExternalLinks {
  const UrlLauncherLinks();

  @override
  Future<bool> openPage(Uri uri) => _launch(uri, LaunchMode.inAppBrowserView);

  @override
  Future<bool> openExternal(Uri uri) =>
      _launch(uri, LaunchMode.externalApplication);

  static Future<bool> _launch(Uri uri, LaunchMode mode) async {
    try {
      return await launchUrl(uri, mode: mode);
    } on Exception {
      return false;
    }
  }
}

final externalLinksProvider = Provider<ExternalLinks>(
  (ref) => const UrlLauncherLinks(),
);

/// Version and package name of the running build.
typedef AppInfo = ({String version, String packageName, bool ios});

/// Read from the build itself (pubspec `version`, US-34-AC3), not written
/// by hand anywhere.
final appInfoProvider = FutureProvider<AppInfo>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return (
    version: info.version,
    packageName: info.packageName,
    ios: Platform.isIOS,
  );
});
