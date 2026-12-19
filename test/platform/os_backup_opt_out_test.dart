import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Questions, SBD, scores and sheet pictures never leave the phone through
/// the OS cloud backup (AGENTS.md rule 7, owner 2026-12-16). The app's own
/// backup (US-32) is the only way out, and only where the teacher sends it.
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml');

  String application() {
    final text = manifest.readAsStringSync();
    final match = RegExp(r'<application\b[^>]*>').firstMatch(text);
    expect(match, isNotNull, reason: 'no <application> in the manifest');
    return match![0]!;
  }

  test('Android Auto Backup is off', () {
    expect(application(), contains('android:allowBackup="false"'));
    expect(application(), contains('android:fullBackupContent="false"'));
  });

  test('Android 12+ excludes every domain from cloud and device transfer', () {
    expect(
      application(),
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    final rules = File('android/app/src/main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();
    for (final section in ['cloud-backup', 'device-transfer']) {
      final body = RegExp(
        '<$section[^>]*>(.*?)</$section>',
        dotAll: true,
      ).firstMatch(rules)?[1];
      expect(body, isNotNull, reason: 'no <$section> section');
      expect(body, isNot(contains('<include')));
      for (final domain in [
        'root',
        'file',
        'database',
        'sharedpref',
        'external',
      ]) {
        expect(
          body,
          contains('<exclude domain="$domain" path="."/>'),
          reason: '$section keeps $domain',
        );
      }
    }
  });

  test('iOS marks the app data folders as excluded from iCloud backup', () {
    final delegate = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    expect(delegate, contains('isExcludedFromBackup = true'));
    expect(delegate, contains('.applicationSupportDirectory'));
    expect(delegate, contains('excludeAppDataFromBackup()'));
  });
}
