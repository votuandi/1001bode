import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'common/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App launches on the Bộ đề tab in Vietnamese', (tester) async {
    await pumpBodeApp(tester);

    expect(find.text('Bộ đề'), findsWidgets);
  });
}
