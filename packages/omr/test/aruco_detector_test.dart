import 'dart:typed_data';

import 'package:omr/omr.dart';
import 'package:test/test.dart';

void main() {
  group('detectArucoMarkers', () {
    test(
      'detects all 4 ArUco markers with expected IDs and 4 corners each',
      () {
        final sheetBytes = generateSyntheticArucoSheet(
          width: 1000,
          height: 1400,
          markerIds: const [0, 1, 2, 3],
          markerSize: 150,
        );

        final result = detectArucoMarkers(sheetBytes);

        expect(result.imageWidth, 1000);
        expect(result.imageHeight, 1400);
        expect(result.elapsedMs, greaterThanOrEqualTo(0));
        expect(result.markers.length, 4);
        expect(result.markers.map((m) => m.id).toSet(), equals({0, 1, 2, 3}));
        for (final marker in result.markers) {
          expect(marker.corners.length, 4);
          for (final corner in marker.corners) {
            expect(corner.x, inInclusiveRange(0, 1000));
            expect(corner.y, inInclusiveRange(0, 1400));
          }
        }
      },
    );

    test('returns empty marker list on blank image without crashing', () {
      final blankBytes = generateBlankImage(width: 640, height: 480);

      final result = detectArucoMarkers(blankBytes);

      expect(result.imageWidth, 640);
      expect(result.imageHeight, 480);
      expect(result.markers, isEmpty);
    });

    test('throws ArucoDetectionException on invalid image bytes', () {
      final invalidBytes = Uint8List.fromList([1, 2, 3, 4, 5]);

      expect(
        () => detectArucoMarkers(invalidBytes),
        throwsA(isA<ArucoDetectionException>()),
      );
    });

    test('detects 4 markers on a 12 MP (4000x3000) image', () {
      final sheet12Mp = generateSyntheticArucoSheet(
        width: 4000,
        height: 3000,
        markerIds: const [0, 1, 2, 3],
        markerSize: 300,
        margin: 120,
      );

      final result = detectArucoMarkers(sheet12Mp);

      expect(result.imageWidth, 4000);
      expect(result.imageHeight, 3000);
      expect(result.markers.length, 4);
      expect(result.markers.map((m) => m.id).toSet(), equals({0, 1, 2, 3}));
    });
  });
}
