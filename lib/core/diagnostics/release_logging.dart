import 'package:flutter/foundation.dart';

/// Release builds write no debug lines to the console or logcat
/// (US-36-AC2): `debugPrint` from the app and its packages becomes a no-op.
/// Crashes still reach the technical log and crash reporting (US-35), which
/// do not go through `debugPrint`.
void silenceDebugLogs({bool release = kReleaseMode}) {
  if (!release) return;
  debugPrint = (String? message, {int? wrapWidth}) {};
}
