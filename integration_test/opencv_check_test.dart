import 'package:bode1001/core/vision/aruco_isolate_service.dart';
import 'package:bode1001/features/scan/opencv_check_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:omr/omr.dart';

import 'common/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'OpenCV check screen opens and detects 4 ArUco markers in isolate',
    (tester) async {
      await pumpBodeApp(tester);

      await tester.tap(find.byTooltip('Menu dev'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('OpenCV check'));
      await tester.pumpAndSettle();

      expect(find.byType(OpenCvCheckScreen), findsOneWidget);
      expect(find.text('Chọn ảnh'), findsOneWidget);

      // Verify native OpenCV binary loads and detects 4 markers in a background isolate.
      final sheetBytes = generateSyntheticArucoSheet(
        width: 1000,
        height: 1400,
        markerIds: const [0, 1, 2, 3],
        markerSize: 150,
      );
      final result = await detectArucoInIsolate(sheetBytes);

      expect(result.markers.length, 4);
      expect(result.markers.map((m) => m.id).toSet(), equals({0, 1, 2, 3}));
    },
  );
}
