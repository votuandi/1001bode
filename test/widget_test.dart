import 'package:bode1001/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('BodeApp renders Vietnamese welcome screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BodeApp()));
    await tester.pumpAndSettle();

    expect(find.text('1001 bộ đề'), findsWidgets);
    expect(
      find.text('Soạn đề, trộn mã đề và chấm phiếu bằng camera'),
      findsOneWidget,
    );
  });
}
