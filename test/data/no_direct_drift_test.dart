import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// US-08-AC4: screens reach the database only through repositories.
///
/// Everything outside lib/data/ (screens, widgets, app shell, domain) must not
/// import Drift or the database file. Providers in lib/data/providers.dart
/// expose repositories, never the database itself to screens.
void main() {
  test('US-08-AC4 no file outside lib/data imports Drift or the database', () {
    final forbidden = RegExp(
      r'''import\s+['"](package:(drift|drift_flutter|sqlite3)[/:]|'''
      r'''[^'"]*data/database\.dart)''',
    );
    final readsDatabase = RegExp(r'appDatabaseProvider');
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll(r'\', '/');
      if (path.startsWith('lib/data/')) continue;
      final source = entity.readAsStringSync();
      if (forbidden.hasMatch(source) || readsDatabase.hasMatch(source)) {
        offenders.add(path);
      }
    }
    expect(offenders, isEmpty);
  });

  test('the check sees screens at all', () {
    expect(
      Directory('lib/features').listSync(recursive: true).whereType<File>(),
      isNotEmpty,
    );
  });
}
