import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'common/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App launches and displays Vietnamese title', (tester) async {
    await pumpBodeApp(tester);

    expect(find.text('1001 bộ đề'), findsWidgets);
  });
}
