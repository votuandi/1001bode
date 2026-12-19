import 'package:sentry_flutter/sentry_flutter.dart';

/// Rule 7 for crash reports (US-35-AC2): what leaves the device is the kind
/// of error, where it happened (stack frames) and the device, OS and app
/// version. Messages, widget descriptions, extra data, user, request and
/// free-text breadcrumbs may quote a question, an SBD or a score, so they
/// never go.
///
/// Event and breadcrumb fields are kept by allow list: anything Sentry adds
/// later is dropped until it is reviewed here.
abstract final class CrashPrivacy {
  /// Contexts kept on an event: device model, OS, Dart/Flutter runtime, app
  /// version and screen names, GPU, locale and trace ids. Everything else
  /// (`flutter_error_details` with the widget tree text, `response`,
  /// `feedback`, custom contexts) is removed.
  static const keptContexts = {
    'device',
    'os',
    'runtimes',
    'app',
    'gpu',
    'culture',
    'trace',
  };

  /// Automatic breadcrumbs that only carry system state (app paused,
  /// rotation, connectivity, memory warnings).
  static const keptBreadcrumbCategories = {
    'app.lifecycle',
    'ui.lifecycle',
    'device.orientation',
    'device.event',
    'device.connectivity',
    'network.event',
  };

  /// A technical token: ASCII letters, `_`, `.`, `-`, no digits or spaces,
  /// so neither an SBD, a score nor a sentence of a question fits.
  static final _token = RegExp(r'^[A-Za-z_.\-]{1,64}$');

  /// The event as it may leave the device.
  static SentryEvent scrubEvent(SentryEvent event) {
    event
      ..message = null
      // Still filled by older integrations; must not leave the device.
      // ignore: deprecated_member_use
      ..extra = null
      ..user = null
      ..request = null
      ..tags = null
      ..transaction = null
      ..culprit = null
      ..serverName = null
      ..breadcrumbs = [
        for (final crumb in event.breadcrumbs ?? const <Breadcrumb>[])
          ?scrubBreadcrumb(crumb),
      ];
    for (final exception in event.exceptions ?? const <SentryException>[]) {
      exception.value = null;
      final mechanism = exception.mechanism;
      if (mechanism != null) {
        mechanism
          ..description = null
          ..data = null;
      }
    }
    event.contexts.removeWhere((key, _) => !keptContexts.contains(key));
    return event;
  }

  /// [crumb] reduced to system state, or null when it is not a kept
  /// category (prints, navigation arguments, custom notes are dropped).
  static Breadcrumb? scrubBreadcrumb(Breadcrumb? crumb) {
    if (crumb == null) return null;
    if (!keptBreadcrumbCategories.contains(crumb.category)) return null;
    final message = crumb.message;
    crumb
      ..message = message != null && _token.hasMatch(message) ? message : null
      ..data = {
        for (final MapEntry(:key, :value)
            in (crumb.data ?? const <String, dynamic>{}).entries)
          if (_token.hasMatch(key) && _isTechnical(value)) key: value,
      };
    return crumb;
  }

  static bool _isTechnical(Object? value) => switch (value) {
    bool() => true,
    String() => _token.hasMatch(value),
    _ => false,
  };
}
