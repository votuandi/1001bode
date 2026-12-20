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

/// Closes the on-screen keyboard and waits until the view has no bottom
/// inset. The integration binding uses the device's real keyboard, whose
/// insets arrive after `pumpAndSettle`; a tap aimed before they settle can
/// land on a sheet that is still moving.
Future<void> hideKeyboard(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  for (var i = 0; i < 100 && tester.view.viewInsets.bottom > 0; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(tester.view.viewInsets.bottom, 0, reason: 'keyboard still shown');
  await tester.pumpAndSettle();
}

/// Waits until the on-screen keyboard stops moving (its bottom inset is the
/// same for half a second), without taking focus away from the field.
Future<void> settleKeyboard(WidgetTester tester) async {
  var last = tester.view.viewInsets.bottom;
  var stableFrames = 0;
  for (var i = 0; i < 100 && stableFrames < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    final now = tester.view.viewInsets.bottom;
    stableFrames = now == last ? stableFrames + 1 : 0;
    last = now;
  }
  await tester.pumpAndSettle();
}
