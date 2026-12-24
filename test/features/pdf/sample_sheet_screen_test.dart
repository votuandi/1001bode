import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/theme.dart';
import 'package:bode1001/core/sheet_layout/sheet_layout.dart';
import 'package:bode1001/features/pdf/sample_sheet_providers.dart';
import 'package:bode1001/features/pdf/sample_sheet_screen.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_database.dart';

class _Shared {
  Uint8List? bytes;
  String? fileName;
}

Widget _app(_Shared shared, {List<Uint8List>? previews}) => ProviderScope(
  overrides: [
    pdfSharerProvider.overrideWithValue((bytes, name) async {
      shared
        ..bytes = bytes
        ..fileName = name;
    }),
    pdfPreviewBuilderProvider.overrideWithValue((bytes) {
      previews?.add(bytes);
      return const Placeholder();
    }),
  ],
  child: MaterialApp(
    theme: buildBodeTheme(),
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: const SampleSheetScreen(),
  ),
);

final _count = find.byKey(const Key('sampleSheetQuestionCount'));
final _code = find.byKey(const Key('sampleSheetVariantCode'));
final _shortId = find.byKey(const Key('sampleSheetShortId'));
final _generate = find.byKey(const Key('sampleSheetGenerate'));
final _share = find.byKey(const Key('sampleSheetShare'));
final _preview = find.byKey(const Key('sampleSheetPreview'));

bool _enabled(WidgetTester tester, Finder f) =>
    tester.widget<ButtonStyleButton>(f).onPressed != null;

/// Dựng PDF thật (font, nén) chạy I/O thật nên cần runAsync.
Future<void> _tapGenerate(WidgetTester tester) async {
  await tester.tap(_generate);
  await tester.runAsync(() async {
    for (var i = 0; i < 50; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (find.byKey(const Key('sampleSheetPreview')).evaluate().isNotEmpty) {
        break;
      }
    }
  });
  await tester.pump();
}

void main() {
  testWidgets('form có 3 ô, giá trị mẫu 40 / 101 / ABC123, chưa chia sẻ được', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_Shared()));
    await tester.pumpAndSettle();

    expect(find.text('In phiếu mẫu'), findsOneWidget);
    expect(find.text('Số câu'), findsOneWidget);
    expect(find.text('Mã đề'), findsOneWidget);
    expect(find.text('Mã bộ đề (short_id)'), findsOneWidget);
    expect(
      find.text('Nhập số câu, mã đề và mã bộ đề rồi chạm “Tạo PDF”.'),
      findsOneWidget,
    );
    expect(_enabled(tester, _share), isFalse);
  });

  testWidgets('Tạo PDF hiện xem trước một trang, Chia sẻ gửi đúng tệp', (
    tester,
  ) async {
    final shared = _Shared();
    final previews = <Uint8List>[];
    await tester.pumpWidget(_app(shared, previews: previews));
    await tester.pumpAndSettle();

    await tester.enterText(_shortId, 'abc123');
    await _tapGenerate(tester);

    expect(_preview, findsOneWidget);
    expect(previews, isNotEmpty);
    final pdf = String.fromCharCodes(previews.last);
    expect(pdf, startsWith('%PDF-'));
    expect(RegExp('/Type\\s*/Page\\b').allMatches(pdf), hasLength(1));
    expect(_enabled(tester, _share), isTrue);

    await tester.tap(_share);
    await tester.pump();
    expect(shared.bytes, previews.last);
    expect(shared.fileName, 'phieu-tra-loi-ABC123-101.pdf');
  });

  testWidgets('US-55: phiếu 3 phần tạo PDF v2 và chia sẻ được', (tester) async {
    final shared = _Shared();
    final previews = <Uint8List>[];
    await tester.pumpWidget(_app(shared, previews: previews));
    await tester.pumpAndSettle();

    await tester.tap(find.text('3 phần'));
    await tester.pumpAndSettle();
    expect(_count, findsNothing);
    await _tapGenerate(tester);

    expect(_preview, findsOneWidget);
    final pdf = String.fromCharCodes(previews.last);
    expect(RegExp('/Type\\s*/Page\\b').allMatches(pdf), hasLength(1));
    expect(_enabled(tester, _share), isTrue);

    // Đổi lại loại phiếu thì bỏ PDF cũ.
    await tester.tap(find.text('4 đáp án'));
    await tester.pumpAndSettle();
    expect(_preview, findsNothing);
    expect(_enabled(tester, _share), isFalse);
  });

  testWidgets('ô nhập sai báo lỗi tiếng Việt và không tạo PDF', (tester) async {
    final previews = <Uint8List>[];
    await tester.pumpWidget(_app(_Shared(), previews: previews));
    await tester.pumpAndSettle();

    await tester.enterText(_count, '61');
    await tester.enterText(_code, '1234');
    await tester.enterText(_shortId, 'AB1');
    await tester.tap(_generate);
    await tester.pump();

    expect(
      find.text('Tối đa ${SheetV1.maxQuestions} câu mỗi phiếu'),
      findsOneWidget,
    );
    expect(find.text('Mã đề gồm 1 đến 3 chữ số'), findsOneWidget);
    expect(find.text('Gồm đúng 6 ký tự A–Z hoặc 0–9'), findsOneWidget);
    expect(previews, isEmpty);
    expect(_preview, findsNothing);
    expect(_enabled(tester, _share), isFalse);
  });

  testWidgets('menu dev có mục "In phiếu mẫu" mở màn hình', (tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: testDatabaseOverrides(), child: const BodeApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.developer_mode));
    await tester.pumpAndSettle();
    await tester.tap(find.text('In phiếu mẫu'));
    await tester.pumpAndSettle();

    expect(find.byType(SampleSheetScreen), findsOneWidget);
  });
}
