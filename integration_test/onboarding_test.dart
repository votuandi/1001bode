import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Starts the app like `main.dart` on [file]: reads the onboarding flag
/// first, then shows the first screen.
Future<void> _start(WidgetTester tester, File file) async {
  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWith((ref) {
        final db = AppDatabase(
          DatabaseConnection(
            NativeDatabase(file),
            closeStreamsSynchronously: true,
          ),
        );
        ref.onDispose(db.close);
        return db;
      }),
    ],
  );
  addTearDown(container.dispose);
  await container.read(showOnboardingAtStartProvider.notifier).load();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      key: UniqueKey(),
      container: container,
      child: const BodeApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-33-AC1: giới thiệu chỉ tự hiện lần đầu; dùng thử tạo bộ '
      'đề mẫu có nhãn Mẫu và gợi ý; mở lại app vào thẳng tab Bộ đề', (
    tester,
  ) async {
    final dir = await Directory.systemTemp.createTemp('onboarding');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/bode1001.sqlite');

    await _start(tester, file);
    expect(find.text('1/3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboardingNext')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboardingNext')));
    await tester.pumpAndSettle();
    expect(find.text('3/3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboardingTrySample')));
    await tester.pumpAndSettle();
    expect(find.text('Bộ đề mẫu – Toán 10'), findsOneWidget);
    expect(find.byKey(const Key('examSetSampleBadge')), findsOneWidget);
    expect(find.text('In phiếu mẫu rồi thử chấm'), findsOneWidget);

    // Closed and opened again on the same data.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await _start(tester, file);
    expect(find.text('1/3'), findsNothing);
    expect(find.text('Bộ đề mẫu – Toán 10'), findsOneWidget);
  });
}
