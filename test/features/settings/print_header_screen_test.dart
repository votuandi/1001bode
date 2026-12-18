import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/domain/exam_header.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

const _longSchool =
    'Trường Trung học phổ thông Chuyên Nguyễn Quang Diêu thành phố Cao Lãnh '
    'tỉnh Đồng Tháp';
const _longDepartment =
    'Sở Giáo dục và Đào tạo tỉnh Bà Rịa – Vũng Tàu và các huyện lân cận';

Future<AppDatabase> _pump(WidgetTester tester) async {
  final db = openTestDatabase();
  addTearDown(db.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const BodeApp(),
    ),
  );
  await settle(tester);
  return db;
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('Cài đặt'));
  await settle(tester);
  await tester.tap(find.text('Thông tin in trên đề'));
  await settle(tester);
}

Finder _field(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

final _formScroll = find.descendant(
  of: find.byKey(const Key('printHeaderForm')),
  matching: find.byType(Scrollable),
);

/// Brings [finder] into view, scrolling the form down (fields) or up
/// (preview); with large text a long preview pushes fields out of the
/// list's built range.
Future<void> _reveal(WidgetTester tester, Finder finder, double delta) async {
  await tester.scrollUntilVisible(finder, delta, scrollable: _formScroll.first);
  await tester.pump();
}

Future<void> _enter(WidgetTester tester, String key, String text) async {
  await _reveal(tester, _field(key), 100);
  await tester.enterText(_field(key), text);
  await tester.pump();
}

Finder _inPreview(String text) => find.descendant(
  of: find.byKey(const Key('examHeaderPreview')),
  matching: find.text(text),
);

/// Text lines drawn in one column of the preview.
List<String> _column(WidgetTester tester, String key) => tester
    .widgetList<Text>(
      find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text)),
    )
    .map((t) => t.data!)
    .toList();

Future<void> _fillAll(WidgetTester tester) async {
  await _enter(tester, 'printHeaderDepartmentField', 'Sở GD&ĐT Đồng Tháp');
  await _enter(tester, 'printHeaderSchoolField', 'Trường THPT Cao Lãnh');
  await _enter(tester, 'printHeaderGroupField', 'Tổ Toán – Tin');
  await _enter(tester, 'printHeaderSchoolYearField', '2026–2027');
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Cài đặt opens the form; the preview follows each keystroke; '
      '"Lưu" saves and says "Đã lưu"', (tester) async {
    setPhone(tester);
    final db = await _pump(tester);
    await _open(tester);

    expect(find.text('Xem trước phần đầu đề'), findsOneWidget);
    expect(find.text('Ví dụ: Sở GD&ĐT [Tỉnh]'), findsOneWidget);
    expect(find.text('Ví dụ: Trường THPT [Tên trường]'), findsOneWidget);
    expect(
      find.text(
        'Ô để trống sẽ không in lên đề. Kỳ kiểm tra, môn và lớp lấy từ '
        'từng bộ đề.',
      ),
      findsOneWidget,
    );

    await _enter(tester, 'printHeaderSchoolField', 'Trường T');
    expect(_inPreview('TRƯỜNG T'), findsOneWidget);
    await _enter(tester, 'printHeaderSchoolField', 'Trường TH');
    expect(_inPreview('TRƯỜNG TH'), findsOneWidget);

    await _fillAll(tester);
    expect(_column(tester, 'examHeaderLeft'), [
      'SỞ GD&ĐT ĐỒNG THÁP',
      'TRƯỜNG THPT CAO LÃNH',
      'Tổ Toán – Tin',
    ]);
    expect(_column(tester, 'examHeaderRight'), [
      'KIỂM TRA 15 PHÚT',
      'Môn: Toán – Lớp 10',
      'Năm học 2026–2027',
      'Thời gian: 15 phút',
    ]);
    expect(_inPreview('Mã đề 101'), findsOneWidget);

    await tester.tap(find.byKey(const Key('printHeaderSave')));
    await settle(tester);
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(
      await runDb(tester, () => SettingsRepository(db).getPrintHeader()),
      const PrintHeader(
        department: 'Sở GD&ĐT Đồng Tháp',
        school: 'Trường THPT Cao Lãnh',
        group: 'Tổ Toán – Tin',
        schoolYear: '2026–2027',
      ),
    );
  });

  testWidgets('saved values are back when the screen opens again', (
    tester,
  ) async {
    setPhone(tester);
    final db = await _pump(tester);
    await runDb(
      tester,
      () =>
          SettingsRepository(db)
              .savePrintHeader(const PrintHeader(school: 'Trường THCS Mỹ Hội')),
    );
    await _open(tester);
    expect(
      tester
          .widget<TextField>(_field('printHeaderSchoolField'))
          .controller!
          .text,
      'Trường THCS Mỹ Hội',
    );
    expect(_inPreview('TRƯỜNG THCS MỸ HỘI'), findsOneWidget);
  });

  testWidgets('US-19-AC1 a blank field leaves no line and no gap', (
    tester,
  ) async {
    setPhone(tester);
    await _pump(tester);
    await _open(tester);
    await _fillAll(tester);

    double leftHeight() =>
        tester.getSize(find.byKey(const Key('examHeaderLeft'))).height;
    final full = leftHeight();

    await _enter(tester, 'printHeaderDepartmentField', '');
    await _enter(tester, 'printHeaderGroupField', '   ');
    await _enter(tester, 'printHeaderSchoolYearField', '');
    expect(_column(tester, 'examHeaderLeft'), ['TRƯỜNG THPT CAO LÃNH']);
    expect(_column(tester, 'examHeaderRight'), [
      'KIỂM TRA 15 PHÚT',
      'Môn: Toán – Lớp 10',
      'Thời gian: 15 phút',
    ]);
    // Only the one line is left: the column shrank to it, no empty rows.
    final schoolLine = tester
        .getSize(_inPreview('TRƯỜNG THPT CAO LÃNH'))
        .height;
    expect(leftHeight(), schoolLine);
    expect(leftHeight(), lessThan(full));
    expect(_inPreview('Năm học 2026–2027'), findsNothing);

    // Everything blank: the school column is empty, takes no height.
    await _enter(tester, 'printHeaderSchoolField', '');
    expect(_column(tester, 'examHeaderLeft'), isEmpty);
    expect(leftHeight(), 0);
  });

  for (final (size, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 640), 2.0),
  ]) {
    testWidgets('US-19-AC2 long names wrap inside the header at $scale× on '
        '${size.width.toInt()} dp', (tester) async {
      setPhone(tester, logicalSize: size, textScale: scale);
      await _pump(tester);
      await _open(tester);
      await _enter(tester, 'printHeaderDepartmentField', _longDepartment);
      await _enter(tester, 'printHeaderSchoolField', _longSchool);
      await _enter(
        tester,
        'printHeaderGroupField',
        'Tổ Toán – Tin học – Công nghệ và Giáo dục quốc phòng',
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      final preview = find.byKey(const Key('examHeaderPreview'));
      await _reveal(tester, preview, -100);
      expectNoClippedText(tester, within: preview);

      final school = _inPreview(_longSchool.toUpperCase());
      final left = tester.getRect(find.byKey(const Key('examHeaderLeft')));
      final schoolRect = tester.getRect(school);
      // Wrapped over several lines, all within its column.
      final lineHeight = tester.getSize(_inPreview('KIỂM TRA 15 PHÚT')).height;
      expect(schoolRect.height, greaterThan(lineHeight * 1.5));
      expect(schoolRect.left, greaterThanOrEqualTo(left.left));
      expect(schoolRect.right, lessThanOrEqualTo(left.right));
      expect(left.right, lessThanOrEqualTo(tester.getRect(preview).right));

      // The rest of the form still fits too.
      final form = find.byKey(const Key('printHeaderForm'));
      for (var i = 0; i < 4; i++) {
        expectNoClippedText(tester);
        await tester.drag(form, const Offset(0, -300));
        await settle(tester);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
