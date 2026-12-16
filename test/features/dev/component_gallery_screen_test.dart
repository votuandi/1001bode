import 'package:bode1001/app/theme.dart';
import 'package:bode1001/features/dev/component_gallery_screen.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:bode1001/ui/app_button.dart';
import 'package:bode1001/ui/app_card.dart';
import 'package:bode1001/ui/empty_state.dart';
import 'package:bode1001/ui/labeled_text_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';

Widget _app() => MaterialApp(
  theme: buildBodeTheme(),
  darkTheme: buildBodeTheme(brightness: Brightness.dark),
  locale: const Locale('vi'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: const ComponentGalleryScreen(),
);

Brightness _brightnessAt(WidgetTester tester, Finder finder) =>
    Theme.of(tester.element(finder)).brightness;

final _scrollable = find.descendant(
  of: find.byKey(const Key('galleryScroll')),
  matching: find.byType(Scrollable),
);

/// Scrolls the gallery to [finder] and checks it is on screen.
Future<void> _expectShown(WidgetTester tester, Finder finder) async {
  expect(finder, findsWidgets);
  await tester.ensureVisible(finder.first);
  await settle(tester);
}

/// Steps through the whole gallery, running [check] on each screenful.
Future<void> _forEachScreenful(
  WidgetTester tester,
  Future<void> Function() check,
) async {
  final position = tester.state<ScrollableState>(_scrollable.first).position;
  position.jumpTo(0);
  await settle(tester);
  while (true) {
    await check();
    if (position.pixels >= position.maxScrollExtent) break;
    position.jumpTo(
      (position.pixels + position.viewportDimension * 0.8).clamp(
        0,
        position.maxScrollExtent,
      ),
    );
    await settle(tester);
  }
}

Future<void> _expectAllComponents(
  WidgetTester tester,
  Brightness brightness,
) async {
  final components = <Finder>[
    find.widgetWithText(AppButton, 'Lưu và soạn câu hỏi'), // primary
    find.widgetWithText(AppButton, 'Tạo 4 mã đề'), // accent
    find.widgetWithText(AppButton, 'Thêm câu'), // secondary
    find.widgetWithText(AppButton, 'Bỏ qua'), // text
    find.widgetWithText(AppButton, 'Xoá bộ đề'), // danger
    find.widgetWithText(AppButton, 'Đang tạo…'), // loading
    find.widgetWithText(AppButton, 'Thêm mã đề'), // disabled
    find.byType(AppCard),
    find.byType(LabeledTextField),
    find.text('Vui lòng nhập tên bài kiểm tra'),
    find.widgetWithText(AppButton, 'Mở hộp thoại xác nhận'),
    find.widgetWithText(AppButton, 'Hiện thông báo có Hoàn tác'),
    find.byType(EmptyState),
  ];
  for (final component in components) {
    await _expectShown(tester, component);
    expect(_brightnessAt(tester, component.first), brightness);
  }
}

Future<void> _selectDark(WidgetTester tester) async {
  await tester.tap(find.text('Nền tối'));
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  group('US-07-AC2 component gallery', () {
    testWidgets('shows every shared component on light and dark', (
      tester,
    ) async {
      setPhone(tester);
      await tester.pumpWidget(_app());
      await settle(tester);

      expect(find.text('Component gallery'), findsOneWidget);
      await _expectAllComponents(tester, Brightness.light);

      await _expectShown(tester, find.text('Nền tối'));
      await _selectDark(tester);
      await _expectAllComponents(tester, Brightness.dark);
    });

    testWidgets('confirm dialog returns the choice', (tester) async {
      setPhone(tester);
      await tester.pumpWidget(_app());
      await settle(tester);
      final open = find.text('Mở hộp thoại xác nhận');

      await _expectShown(tester, open);
      await tester.tap(open);
      await settle(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Xoá bộ đề?'), findsOneWidget);
      await tester.tap(find.text('Huỷ'));
      await settle(tester);
      expect(find.text('Đã chọn Huỷ'), findsOneWidget);

      await tester.tap(open);
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Xoá'),
        ),
      );
      await settle(tester);
      expect(find.text('Đã chọn Xoá'), findsOneWidget);
    });

    testWidgets('dialog follows the dark gallery background', (tester) async {
      setPhone(tester);
      await tester.pumpWidget(_app());
      await settle(tester);
      await _selectDark(tester);
      final open = find.text('Mở hộp thoại xác nhận');
      await _expectShown(tester, open);
      await tester.tap(open);
      await settle(tester);
      expect(_brightnessAt(tester, find.text('Xoá bộ đề?')), Brightness.dark);
    });

    testWidgets('snackbar offers Hoàn tác for 5 seconds', (tester) async {
      setPhone(tester);
      await tester.pumpWidget(_app());
      await settle(tester);
      final show = find.text('Hiện thông báo có Hoàn tác');

      await _expectShown(tester, show);
      await tester.tap(show);
      await settle(tester);
      expect(find.text('Đã xoá câu 12'), findsOneWidget);
      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.duration, const Duration(seconds: 5));

      await tester.tap(find.text('Hoàn tác'));
      await settle(tester);
      expect(find.text('Đã hoàn tác'), findsOneWidget);
    });
  });

  group('US-07-AC3 gallery text is not cut at the largest text size', () {
    // 2.0× is Android's largest font size; 3.1× is iOS's largest
    // accessibility size.
    for (final (brightness, scale) in const [
      (Brightness.light, 2.0),
      (Brightness.dark, 2.0),
      (Brightness.light, 3.1),
    ]) {
      testWidgets('320 dp, ${brightness.name}, $scale×', (tester) async {
        setPhone(tester, logicalSize: const Size(320, 640), textScale: scale);
        await tester.pumpWidget(_app());
        await settle(tester);
        if (brightness == Brightness.dark) await _selectDark(tester);

        final scrollable = find.byType(Scrollable).first;
        for (var i = 0; i < 40; i++) {
          expect(tester.takeException(), isNull);
          expectNoClippedText(tester);
          final position = tester.state<ScrollableState>(scrollable).position;
          if (position.pixels >= position.maxScrollExtent) break;
          await tester.drag(scrollable, const Offset(0, -300));
          await settle(tester);
        }

        // Dialog and snackbar at the same scale.
        final open = find.text('Mở hộp thoại xác nhận');
        await _expectShown(tester, open);
        await tester.tap(open);
        await settle(tester);
        expect(tester.takeException(), isNull);
        expectNoClippedText(tester);
        expect(find.text('Xoá bộ đề?'), findsOneWidget);
        await tester.tap(find.text('Huỷ'));
        await settle(tester);

        final show = find.text('Hiện thông báo có Hoàn tác');
        await _expectShown(tester, show);
        await tester.tap(show);
        await settle(tester);
        expect(find.text('Đã xoá câu 12'), findsOneWidget);
        expect(tester.takeException(), isNull);
        expectNoClippedText(tester);
      });
    }
  });

  testWidgets('US-07-AC4 every gallery control is at least 44 × 44', (
    tester,
  ) async {
    setPhone(tester);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app());
    await settle(tester);

    await _forEachScreenful(tester, () async {
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });

    // Every button found in the tree, including off-screen ones.
    for (final element
        in find
            .byWidgetPredicate(
              (w) => w is ButtonStyleButton || w is IconButton,
              skipOffstage: false,
            )
            .evaluate()) {
      final size = (element.renderObject! as RenderBox).size;
      expect(size.width, greaterThanOrEqualTo(44), reason: '$element');
      expect(size.height, greaterThanOrEqualTo(44), reason: '$element');
    }
    semantics.dispose();
  });
}
