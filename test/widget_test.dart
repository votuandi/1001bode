import 'package:bode1001/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('BodeApp opens on the Bộ đề tab in Vietnamese', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BodeApp()));
    await tester.pumpAndSettle();

    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
    expect(find.text('Bộ đề'), findsWidgets);
  });
}
