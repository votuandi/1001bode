import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Boots the app for integration tests on a fresh in-memory database, so runs
/// neither see nor change the device's real data.
///
/// With [databaseFile] the app opens that file instead, so a test can close
/// the app and open it again on the same data.
Future<void> pumpBodeApp(WidgetTester tester, {File? databaseFile}) async {
  await tester.pumpWidget(
    ProviderScope(
      // A new key forces a fresh scope (and database connection) per call.
      key: UniqueKey(),
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase(
            DatabaseConnection(
              databaseFile == null
                  ? NativeDatabase.memory()
                  : NativeDatabase(databaseFile),
              closeStreamsSynchronously: true,
            ),
          );
          ref.onDispose(db.close);
          return db;
        }),
      ],
      child: const BodeApp(),
    ),
  );
  await tester.pumpAndSettle();
}
