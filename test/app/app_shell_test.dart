import 'package:bode1001/app/app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/layout_checks.dart';
import '../support/test_database.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(overrides: testDatabaseOverrides(), child: const BodeApp()),
  );
  await tester.pumpAndSettle();
}

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _openGallery(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Menu dev'));
  await settle(tester);
  await tester.tap(find.text('Component gallery'));
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  group('US-07-AC1 tabs keep their state (four since US-48)', () {
    testWidgets(
      'opens on Bộ đề; Chấm bài shows a placeholder, Cài đặt its list',
      (tester) async {
        setPhone(tester);
        await _pumpApp(tester);

        final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        expect(bar.destinations, hasLength(4));
        expect(
          [
            for (final d in bar.destinations)
              (d as NavigationDestination).label,
          ],
          ['Bộ đề', 'Kho câu hỏi', 'Chấm bài', 'Cài đặt'],
        );
        expect(bar.selectedIndex, 0);
        expect(find.text('Chưa có bộ đề nào'), findsOneWidget);

        await tester.tap(_tab('Chấm bài'));
        await settle(tester);
        expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          2,
        );
        expect(find.text('Chưa có bộ đề để chấm'), findsOneWidget);

        await tester.tap(_tab('Cài đặt'));
        await settle(tester);
        expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          3,
        );
        expect(find.text('Thông tin in trên đề'), findsOneWidget);
      },
    );

    testWidgets('a tab keeps its sub-screen and widget state across switches', (
      tester,
    ) async {
      setPhone(tester);
      await _pumpApp(tester);
      await _openGallery(tester);

      // Change state inside the sub-screen of the Bộ đề tab.
      await tester.tap(find.text('Nền tối'));
      await settle(tester);
      final field = find.byType(TextField).first;
      await tester.ensureVisible(field);
      await settle(tester);
      await tester.enterText(field, 'Đề giữa kỳ');
      await settle(tester);

      await tester.tap(_tab('Chấm bài'));
      await settle(tester);
      expect(find.text('Component gallery'), findsNothing);
      await tester.tap(_tab('Cài đặt'));
      await settle(tester);
      await tester.tap(_tab('Bộ đề'));
      await settle(tester);

      expect(find.text('Component gallery'), findsOneWidget);
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );
      expect(find.text('Đề giữa kỳ'), findsOneWidget);
    });

    testWidgets('tapping the current tab again returns to its root', (
      tester,
    ) async {
      setPhone(tester);
      await _pumpApp(tester);
      await _openGallery(tester);

      await tester.tap(_tab('Bộ đề'));
      await settle(tester);
      expect(find.text('Component gallery'), findsNothing);
      expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
    });

    testWidgets('Android Back pops a sub-screen, exits at a tab root', (
      tester,
    ) async {
      setPhone(tester);
      final platformCalls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          platformCalls.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _pumpApp(tester);
      await _openGallery(tester);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('Component gallery'), findsNothing);
      expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
      expect(platformCalls, isNot(contains('SystemNavigator.pop')));

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(platformCalls, contains('SystemNavigator.pop'));
    });
  });

  testWidgets('follows the system dark mode', (tester) async {
    setPhone(tester, brightness: Brightness.dark);
    await _pumpApp(tester);

    final context = tester.element(find.text('Chưa có bộ đề nào'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  group('US-07-AC3 text is not cut at the largest system text size', () {
    // 2.0× is Android's largest font size; 3.1× is iOS's largest
    // accessibility size.
    for (final (size, scale) in const [
      (Size(390, 844), 2.0),
      (Size(320, 640), 2.0),
      (Size(320, 640), 3.1),
    ]) {
      testWidgets('tab roots at $scale× on ${size.width.toInt()} dp', (
        tester,
      ) async {
        setPhone(tester, logicalSize: size, textScale: scale);
        await _pumpApp(tester);
        expect(tester.takeException(), isNull);
        expectNoClippedText(tester);

        for (final tab in ['Chấm bài', 'Cài đặt']) {
          await tester.tap(_tab(tab));
          await settle(tester);
          expect(tester.takeException(), isNull);
          expectNoClippedText(tester);
        }
      });
    }
  });

  testWidgets('US-07-AC4 tab bar and app bar meet the tap target size', (
    tester,
  ) async {
    setPhone(tester);
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
