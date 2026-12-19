import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:share_plus/share_plus.dart' as share;

import 'crash_privacy.dart';
import 'tech_log.dart';

/// Sentry project key, given at build time with
/// `--dart-define=SENTRY_DSN=...` (CI secret), never committed. Empty in
/// tests, CI and local builds: crash reporting then stays off and the app
/// runs as usual.
const sentryDsn = String.fromEnvironment('SENTRY_DSN');

/// Sentry settings for this app (US-35). Crashes from Dart and from native
/// code (OpenCV) are caught; reports wait on disk while offline and go once
/// the device is back online (US-35-AC3). Nothing the teacher typed or
/// photographed is attached (rule 7, [CrashPrivacy]).
void configureCrashReporting(
  SentryFlutterOptions options, {
  required String dsn,
}) {
  options
    ..dsn = dsn
    // AC1: Dart errors (FlutterError, PlatformDispatcher) and native
    // crashes (Android NDK signal handler, iOS crash reporter).
    ..enableNativeCrashHandling = true
    // AC3: envelopes are cached on disk and sent when a connection returns.
    ..maxCacheItems = 30
    // Rule 7: no screenshots, widget tree, user data or printed lines.
    ..sendDefaultPii = false
    ..attachScreenshot = false
    ..attachViewHierarchy = false
    ..enablePrintBreadcrumbs = false
    ..enableAutoNativeBreadcrumbs = false
    ..tracesSampleRate = null
    ..beforeSend = ((event, hint) => CrashPrivacy.scrubEvent(event))
    ..beforeBreadcrumb = ((crumb, hint) => CrashPrivacy.scrubBreadcrumb(crumb));
  options.replay
    ..sessionSampleRate = 0
    ..onErrorSampleRate = 0;
}

typedef CrashReportingStart = Future<void> Function(String dsn);

/// Turns crash reporting on and off with "Gửi báo lỗi tự động". Does
/// nothing when the build has no DSN.
class CrashReporter {
  CrashReporter({
    this._dsn = sentryDsn,
    CrashReportingStart? start,
    Future<void> Function()? stop,
    bool Function()? isRunning,
  }) : _start = start ?? _startSentry,
       _stop = stop ?? Sentry.close,
       _isRunning = isRunning ?? (() => Sentry.isEnabled);

  final String _dsn;
  final CrashReportingStart _start;
  final Future<void> Function() _stop;
  final bool Function() _isRunning;

  /// The build carries a DSN, so reports can be sent at all.
  bool get available => _dsn.isNotEmpty;

  /// Starts or stops reporting to match the setting.
  Future<void> setEnabled(bool enabled) async {
    if (!available) return;
    if (enabled && !_isRunning()) await _start(_dsn);
    if (!enabled && _isRunning()) await _stop();
  }

  static Future<void> _startSentry(String dsn) =>
      SentryFlutter.init((o) => configureCrashReporting(o, dsn: dsn));
}

final crashReporterProvider = Provider<CrashReporter>((ref) => CrashReporter());

/// Technical log in the app support folder (US-35).
final techLogProvider = Provider<TechLog>(
  (ref) => TechLog(directory: getApplicationSupportDirectory),
);

/// "Samsung SM-A515F · Android 13 (SDK 33)": the first lines of `log.txt`.
final deviceDescriptionProvider = FutureProvider<String>((ref) async {
  final plugin = DeviceInfoPlugin();
  if (Platform.isAndroid) {
    final info = await plugin.androidInfo;
    return '${info.manufacturer} ${info.model} · Android '
        '${info.version.release} (SDK ${info.version.sdkInt})';
  }
  if (Platform.isIOS) {
    final info = await plugin.iosInfo;
    return '${info.utsname.machine} · iOS ${info.systemVersion}';
  }
  return Platform.operatingSystemVersion;
});

/// Opens the share sheet with `log.txt` for a feedback email: [subject]
/// fills the subject, [text] the body. The file goes only where the teacher
/// sends it. Returns false when no sheet could open. Tests override it.
typedef FeedbackLogSharerFn = Future<bool> Function(
  String path,
  String subject,
  String text,
);

final feedbackLogSharerProvider = Provider<FeedbackLogSharerFn>(
  (ref) => (path, subject, text) async {
    final result = await share.SharePlus.instance.share(
      share.ShareParams(
        files: [share.XFile(path, mimeType: 'text/plain', name: 'log.txt')],
        fileNameOverrides: const ['log.txt'],
        subject: subject,
        text: text,
      ),
    );
    return result.status != share.ShareResultStatus.unavailable;
  },
);

/// Folder for the `log.txt` handed to the share sheet.
final feedbackLogDirectoryProvider = Provider<Future<Directory> Function()>(
  (ref) => getTemporaryDirectory,
);

/// Notes the type of every uncaught error in [log] and hands it on to the
/// handler set before (crash reporting chains after this).
void logUncaughtErrors(TechLog log) {
  void note(Object error, ErrorSource source) => unawaited(
    log.recordError(error, source: source).then((_) {}, onError: (Object _) {}),
  );
  final flutterHandler = FlutterError.onError;
  FlutterError.onError = (details) {
    note(details.exception, ErrorSource.flutter);
    flutterHandler?.call(details);
  };
  final platformHandler = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    note(error, ErrorSource.platform);
    return platformHandler?.call(error, stack) ?? false;
  };
}
