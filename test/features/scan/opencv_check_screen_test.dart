import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/theme.dart';
import 'package:bode1001/core/vision/aruco_isolate_service.dart';
import 'package:bode1001/features/scan/marker_overlay_painter.dart';
import 'package:bode1001/features/scan/opencv_check_screen.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

import '../../support/test_database.dart';

// 1x1 transparent PNG bytes so Image.memory decodes cleanly in widget tests.
final Uint8List _validPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
);

Widget _buildTestApp({
  required ImageBytesPickerFn picker,
  required ArucoDetectorFn detector,
}) {
  return ProviderScope(
    overrides: [
      imageBytesPickerProvider.overrideWithValue(picker),
      arucoDetectorProvider.overrideWithValue(detector),
    ],
    child: MaterialApp(
      theme: buildBodeTheme(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const OpenCvCheckScreen(),
    ),
  );
}

void main() {
  testWidgets('Debug dev menu navigates to OpenCV check screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(overrides: testDatabaseOverrides(), child: const BodeApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu dev'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('OpenCV check'));
    await tester.pumpAndSettle();

    expect(find.byType(OpenCvCheckScreen), findsOneWidget);
    expect(find.text('Chọn ảnh'), findsOneWidget);
  });

  testWidgets(
    'Shows loading state while isolate runs, then 4 markers + stats',
    (tester) async {
      final completer = Completer<ArucoDetectionResult>();

      await tester.pumpWidget(
        _buildTestApp(
          picker: () async => _validPngBytes,
          detector: (_) => completer.future,
        ),
      );
      await tester.pumpAndSettle();

      // Empty state before picking an image.
      expect(
        find.text(
          'Chọn một ảnh chụp phiếu có 4 marker ArUco để kiểm tra nhận dạng.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Chọn ảnh'));
      await tester.pump();

      // Loading indicator is displayed while detector runs asynchronously.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Đang xử lý ảnh trong isolate…'), findsOneWidget);

      completer.complete(
        const ArucoDetectionResult(
          markers: [
            DetectedMarker(
              id: 0,
              corners: [
                MarkerPoint(10, 10),
                MarkerPoint(110, 10),
                MarkerPoint(110, 110),
                MarkerPoint(10, 110),
              ],
            ),
            DetectedMarker(
              id: 1,
              corners: [
                MarkerPoint(890, 10),
                MarkerPoint(990, 10),
                MarkerPoint(990, 110),
                MarkerPoint(890, 110),
              ],
            ),
            DetectedMarker(
              id: 2,
              corners: [
                MarkerPoint(890, 1290),
                MarkerPoint(990, 1290),
                MarkerPoint(990, 1390),
                MarkerPoint(890, 1390),
              ],
            ),
            DetectedMarker(
              id: 3,
              corners: [
                MarkerPoint(10, 1290),
                MarkerPoint(110, 1290),
                MarkerPoint(110, 1390),
                MarkerPoint(10, 1390),
              ],
            ),
          ],
          imageWidth: 1000,
          imageHeight: 1400,
          elapsedMs: 42,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Phát hiện 4 marker: 0, 1, 2, 3'), findsOneWidget);
      expect(
        find.text('Thời gian xử lý: 42 ms · Kích thước: 1000 × 1400 px'),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint && widget.painter is MarkerOverlayPainter,
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('Shows "Không tìm thấy marker" when image has no markers', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        picker: () async => _validPngBytes,
        detector: (_) async => const ArucoDetectionResult(
          markers: [],
          imageWidth: 640,
          imageHeight: 480,
          elapsedMs: 15,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chọn ảnh'));
    await tester.pumpAndSettle();

    expect(find.text('Không tìm thấy marker'), findsOneWidget);
    expect(
      find.text('Thời gian xử lý: 15 ms · Kích thước: 640 × 480 px'),
      findsOneWidget,
    );
  });

  testWidgets('Shows error state without crashing when detection throws', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        picker: () async => _validPngBytes,
        detector: (_) async =>
            throw const ArucoDetectionException('Invalid image'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chọn ảnh'));
    await tester.pumpAndSettle();

    expect(
      find.text('Không thể xử lý ảnh đã chọn. Hãy thử ảnh khác.'),
      findsOneWidget,
    );
  });
}
