import 'package:bode1001/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

Future<void> _pickDevAction(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Menu dev'));
  await settle(tester);
  await tester.tap(find.text(label));
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('dev menu seeds two sample exam sets and wipes them after '
      'confirmation', (tester) async {
    setPhone(tester);
    await tester.pumpWidget(
      ProviderScope(overrides: testDatabaseOverrides(), child: const BodeApp()),
    );
    await settle(tester);
    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);

    await _pickDevAction(tester, 'Tạo dữ liệu mẫu');
    expect(find.text('Đã tạo 2 bộ đề mẫu'), findsOneWidget);
    expect(find.text('Kiểm tra 15 phút – Hàm số'), findsOneWidget);
    expect(find.text('Giữa kỳ I – Vật lý 11'), findsOneWidget);
    expect(find.text('Chưa có bộ đề nào'), findsNothing);

    // Cancelling keeps the data.
    await _pickDevAction(tester, 'Xoá toàn bộ dữ liệu');
    expect(find.text('Xoá toàn bộ dữ liệu?'), findsOneWidget);
    await tester.tap(find.text('Huỷ'));
    await settle(tester);
    expect(find.text('Giữa kỳ I – Vật lý 11'), findsOneWidget);

    await _pickDevAction(tester, 'Xoá toàn bộ dữ liệu');
    await tester.tap(find.text('Xoá hết'));
    await settle(tester);
    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
    expect(find.text('Giữa kỳ I – Vật lý 11'), findsNothing);
  });
}
