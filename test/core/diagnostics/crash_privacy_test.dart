import 'dart:convert';

import 'package:bode1001/core/diagnostics/crash_privacy.dart';
import 'package:bode1001/core/diagnostics/crash_reporting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Strings of the teacher's data that must never leave the device (rule 7).
const _secrets = ['012345', '8,25', 'Thủ đô của Việt Nam', 'Nguyễn Văn A'];
const _question = 'Câu 3: Thủ đô của Việt Nam là? SBD 012345 được 8,25 điểm';

SentryEvent _eventFullOfTeacherData() => SentryEvent(
  message: SentryMessage(_question),
  // ignore: deprecated_member_use
  extra: {'question': _question},
  user: SentryUser(id: '012345', name: 'Nguyễn Văn A'),
  tags: {'student': '012345'},
  transaction: '/grading/012345',
  culprit: _question,
  exceptions: [
    SentryException(
      type: 'StateError',
      value: _question,
      mechanism: Mechanism(
        type: 'FlutterError',
        handled: false,
        description: _question,
        data: {'score': '8,25'},
      ),
    ),
  ],
  breadcrumbs: [
    Breadcrumb(message: _question, category: 'console'),
    Breadcrumb(category: 'navigation', data: {'to': '/grading/012345'}),
    Breadcrumb(
      category: 'app.lifecycle',
      message: 'paused',
      data: {'state': 'paused', 'note': _question, 'score': 8.25},
    ),
  ],
  contexts:
      Contexts(
          device: SentryDevice(model: 'SM-A515F', manufacturer: 'samsung'),
          operatingSystem: SentryOperatingSystem(
            name: 'Android',
            version: '13',
          ),
          app: SentryApp(version: '1.0.0'),
        )
        ..['flutter_error_details'] = {
          'information':
              'The relevant error-causing widget was: Text("$_question")',
        },
);

void main() {
  group('US-35-AC2 crash reports carry no teacher data', () {
    test('nothing of the question, SBD, score or name is sent', () {
      final sent = jsonEncode(
        CrashPrivacy.scrubEvent(_eventFullOfTeacherData()).toJson(),
      );
      for (final secret in _secrets) {
        expect(sent, isNot(contains(secret)), reason: secret);
      }
    });

    test('what helps fix the crash is kept', () {
      final event = CrashPrivacy.scrubEvent(_eventFullOfTeacherData());
      expect(event.exceptions!.single.type, 'StateError');
      expect(event.exceptions!.single.mechanism!.type, 'FlutterError');
      expect(event.contexts.device!.model, 'SM-A515F');
      expect(event.contexts.operatingSystem!.version, '13');
      expect(event.contexts.app!.version, '1.0.0');
      expect(event.contexts.containsKey('flutter_error_details'), isFalse);
      final [crumb] = event.breadcrumbs!;
      expect(crumb.category, 'app.lifecycle');
      expect(crumb.message, 'paused');
      expect(crumb.data, {'state': 'paused'});
    });

    test('breadcrumbs other than system state are dropped', () {
      expect(
        CrashPrivacy.scrubBreadcrumb(Breadcrumb(message: 'print: $_question')),
        isNull,
      );
      expect(
        CrashPrivacy.scrubBreadcrumb(
          Breadcrumb.userInteraction(subCategory: 'click', viewId: 'x'),
        ),
        isNull,
      );
    });
  });

  group('US-35 Sentry settings', () {
    late SentryFlutterOptions options;

    setUp(() {
      options = SentryFlutterOptions();
      configureCrashReporting(options, dsn: 'https://key@example.invalid/1');
    });

    test('AC1 catches native crashes as well as Dart errors', () {
      expect(options.enableNativeCrashHandling, isTrue);
      expect(options.dsn, 'https://key@example.invalid/1');
    });

    test('AC3 keeps reports on disk until the device is online', () {
      expect(options.maxCacheItems, greaterThan(0));
    });

    test('AC2 attaches no screenshot, widget tree, user data or prints', () {
      expect(options.sendDefaultPii, isFalse);
      expect(options.attachScreenshot, isFalse);
      expect(options.attachViewHierarchy, isFalse);
      expect(options.enablePrintBreadcrumbs, isFalse);
      expect(options.enableAutoNativeBreadcrumbs, isFalse);
      expect(options.replay.sessionSampleRate, 0);
      expect(options.replay.onErrorSampleRate, 0);
    });

    test('AC2 every event and breadcrumb goes through the filter', () async {
      final event = await options.beforeSend!(
        _eventFullOfTeacherData(),
        Hint(),
      );
      final sent = jsonEncode(event!.toJson());
      for (final secret in _secrets) {
        expect(sent, isNot(contains(secret)), reason: secret);
      }
      expect(
        options.beforeBreadcrumb!(Breadcrumb(message: _question), Hint()),
        isNull,
      );
    });
  });

  group('US-35 "Gửi báo lỗi tự động"', () {
    test('turning it off stops reporting, on starts it again', () async {
      var running = true;
      final calls = <String>[];
      final reporter = CrashReporter(
        dsn: 'https://key@example.invalid/1',
        start: (dsn) async {
          calls.add('start');
          running = true;
        },
        stop: () async {
          calls.add('stop');
          running = false;
        },
        isRunning: () => running,
      );

      await reporter.setEnabled(false);
      await reporter.setEnabled(false);
      await reporter.setEnabled(true);
      expect(calls, ['stop', 'start']);
    });

    test('a build without DSN never starts reporting', () async {
      final calls = <String>[];
      final reporter = CrashReporter(
        dsn: '',
        start: (dsn) async => calls.add('start'),
        isRunning: () => false,
      );
      expect(reporter.available, isFalse);
      await reporter.setEnabled(true);
      expect(calls, isEmpty);
    });

    test('tests and CI build without SENTRY_DSN', () {
      expect(sentryDsn, isEmpty);
    });
  });
}
