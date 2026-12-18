import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fresh in-memory database. Streams close synchronously so widget tests do
/// not end with pending timers.
AppDatabase openTestDatabase([QueryExecutor? executor]) => AppDatabase(
  DatabaseConnection(
    executor ?? NativeDatabase.memory(),
    closeStreamsSynchronously: true,
  ),
);

/// Provider overrides that give the app a fresh in-memory database.
List<Override> testDatabaseOverrides() => [
  appDatabaseProvider.overrideWith((ref) {
    final db = openTestDatabase();
    ref.onDispose(db.close);
    return db;
  }),
];

/// Runs a real database call from a widget test and returns its result.
///
/// Drift does real I/O, which never finishes on the fake clock of
/// `testWidgets`: awaiting a repository call directly there hangs the test.
Future<T> runDb<T>(WidgetTester tester, Future<T> Function() body) async =>
    (await tester.runAsync(body)) as T;
