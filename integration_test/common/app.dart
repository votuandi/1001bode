import 'package:bode1001/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Boots the app for integration tests.
/// Subsequent stories (US-08+) will inject an in-memory Drift database here.
Future<void> pumpBodeApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: BodeApp()));
  await tester.pumpAndSettle();
}
