import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/theme.dart';
import 'package:bode1001/core/sheet_layout/sheet_layout.dart';
import 'package:bode1001/features/sheet_layout_preview/sheet_kind_fields.dart';
import 'package:bode1001/features/sheet_layout_preview/sheet_layout_painter.dart';
import 'package:bode1001/features/sheet_layout_preview/sheet_layout_preview_screen.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_database.dart';

Widget _app() => MaterialApp(
  theme: buildBodeTheme(),
  locale: const Locale('vi'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: const SheetLayoutPreviewScreen(),
);

final _field = find.byKey(const Key('sheetLayoutQuestionCount'));
final _canvas = find.byKey(const Key('sheetLayoutCanvas'));

SheetLayoutPainter _painter(WidgetTester tester) =>
    tester.widget<CustomPaint>(_canvas).painter! as SheetLayoutPainter;

void main() {
  testWidgets('mặc định 10 câu: 1 khối, đủ marker, QR, SBD, mã đề', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Xem layout phiếu'), findsOneWidget);
    expect(
      find.text('Phiên bản 1 · 1 khối trả lời · 130 ô tròn'),
      findsOneWidget,
    );
    final layout = _painter(tester).layout;
    expect(layout.questionCount, 10);
    expect(layout.markers, hasLength(4));
    expect(layout.studentIdGrid.bubbles, hasLength(60));
    expect(layout.variantCodeGrid.bubbles, hasLength(30));
  });

  testWidgets('đổi sang 40 rồi 60 câu: 4 rồi 6 khối', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.enterText(_field, '40');
    await tester.pump();
    expect(
      find.text('Phiên bản 1 · 4 khối trả lời · 250 ô tròn'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(ActionChip, '60'));
    await tester.pump();
    expect(
      find.text('Phiên bản 1 · 6 khối trả lời · 330 ô tròn'),
      findsOneWidget,
    );
    expect(_painter(tester).layout.questionCount, 60);
  });

  testWidgets('nhập 61 câu báo "Tối đa 60 câu mỗi phiếu"', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.enterText(_field, '61');
    await tester.pump();

    expect(find.text('Tối đa 60 câu mỗi phiếu'), findsOneWidget);
    expect(_canvas, findsNothing);
  });

  testWidgets('ô trống hoặc 0 câu báo lỗi giới hạn dưới', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.enterText(_field, '0');
    await tester.pump();
    expect(find.text('Phiếu cần ít nhất 1 câu'), findsOneWidget);
  });

  testWidgets('US-55: chọn 3 phần vẽ 12/4/6, chip 40/8/6 vẽ phiếu đầy', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('3 phần'));
    await tester.pumpAndSettle();
    expect(find.text('Phiên bản 2 · 3 phần · 428 ô tròn'), findsOneWidget);
    expect(
      _painter(tester).layout.partCounts,
      const SheetPartCounts(multipleChoice: 12, trueFalse: 4, shortAnswer: 6),
    );

    await tester.tap(find.widgetWithText(ActionChip, '40/8/6'));
    await tester.pump();
    expect(find.text('Phiên bản 2 · 3 phần · 572 ô tròn'), findsOneWidget);
    expect(
      _painter(tester).layout.partCounts,
      const SheetPartCounts(multipleChoice: 40, trueFalse: 8, shortAnswer: 6),
    );
  });

  testWidgets('US-55: phần vượt giới hạn báo lỗi nêu tên phần', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('3 phần'));
    await tester.pumpAndSettle();

    Future<void> enter(SheetPart part, String text) async {
      await tester.enterText(
        find.byKey(SheetPartCountFields.fieldKey(part)),
        text,
      );
      await tester.pump();
    }

    await enter(SheetPart.trueFalse, '9');
    expect(find.text('Phần II tối đa 8 câu'), findsOneWidget);
    expect(_canvas, findsNothing);

    await enter(SheetPart.trueFalse, '0');
    expect(find.text('Phiên bản 2 · 2 phần · 396 ô tròn'), findsOneWidget);

    await enter(SheetPart.multipleChoice, '0');
    await enter(SheetPart.shortAnswer, '');
    expect(find.text('Phiếu cần ít nhất 1 câu'), findsOneWidget);
  });

  testWidgets('menu dev có mục "Xem layout phiếu" mở màn hình', (tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: testDatabaseOverrides(), child: const BodeApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.developer_mode));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem layout phiếu'));
    await tester.pumpAndSettle();

    expect(find.byType(SheetLayoutPreviewScreen), findsOneWidget);
  });
}
