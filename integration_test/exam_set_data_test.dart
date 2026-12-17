import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'common/app.dart';

Future<void> _pickDevAction(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Menu dev'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-08: sample data survives reopening the app; wipe empties '
      'the list', (tester) async {
    final dir = await Directory.systemTemp.createTemp('bode_it');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/bode1001.sqlite');

    await pumpBodeApp(tester, databaseFile: file);
    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
    await _pickDevAction(tester, 'Tạo dữ liệu mẫu');
    expect(find.text('Kiểm tra 15 phút – Hàm số'), findsOneWidget);
    expect(find.text('Giữa kỳ I – Vật lý 11'), findsOneWidget);

    // "Close" the app: a new ProviderScope opens a new connection to the file.
    await pumpBodeApp(tester, databaseFile: file);
    expect(find.text('Kiểm tra 15 phút – Hàm số'), findsOneWidget);
    expect(find.text('Giữa kỳ I – Vật lý 11'), findsOneWidget);

    await _pickDevAction(tester, 'Xoá toàn bộ dữ liệu');
    await tester.tap(find.text('Xoá hết'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
  });
}
