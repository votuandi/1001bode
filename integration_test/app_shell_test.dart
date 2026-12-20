import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'common/app.dart';

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

/// Pumps frames for one second; the gallery has an endless spinner.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-07: tabs keep state, gallery reachable, Back pops', (
    tester,
  ) async {
    await pumpBodeApp(tester);
    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);

    // US-07-AC2: Component gallery from the dev menu.
    await tester.tap(find.byTooltip('Menu dev'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Component gallery'));
    await _settle(tester);
    expect(find.text('Component gallery'), findsOneWidget);
    await tester.tap(find.text('Nền tối'));
    await _settle(tester);
    expect(
      Theme.of(tester.element(find.text('Nền tối'))).brightness,
      Brightness.dark,
    );

    // US-07-AC1: switch tabs and come back to the same sub-screen and state.
    // Kho câu hỏi is the second tab since US-48.
    await tester.tap(_tab('Kho câu hỏi'));
    await _settle(tester);
    expect(find.text('Kho câu hỏi đang trống'), findsOneWidget);
    await tester.tap(_tab('Chấm bài'));
    await _settle(tester);
    expect(find.text('Chưa có bộ đề để chấm'), findsOneWidget);
    await tester.tap(_tab('Cài đặt'));
    await _settle(tester);
    // Cài đặt has its first option since US-19.
    expect(find.byKey(const Key('settingsPrintHeader')), findsOneWidget);
    await tester.tap(_tab('Bộ đề'));
    await _settle(tester);
    expect(find.text('Component gallery'), findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );

    // Android Back from the sub-screen returns to the tab root.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Component gallery'), findsNothing);
    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
  });
}
