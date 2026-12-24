import 'package:dartcv4/dartcv.dart' as cv;
import 'package:omr/omr.dart';
import 'package:test/test.dart';

void main() {
  test('bảng bit 4x4 khớp marker OpenCV DICT_4X4_50 cho mọi ID', () {
    for (var id = 0; id < ArucoDict4x4.markerCount; id++) {
      final cells = ArucoDict4x4.cells(id);
      expect(cells, hasLength(ArucoDict4x4.gridSize));
      final img = cv.arucoGenerateImageMarker(
        cv.PredefinedDictionaryType.DICT_4X4_50,
        id,
        ArucoDict4x4.gridSize,
        1,
      );
      try {
        for (var r = 0; r < ArucoDict4x4.gridSize; r++) {
          expect(cells[r], hasLength(ArucoDict4x4.gridSize));
          for (var c = 0; c < ArucoDict4x4.gridSize; c++) {
            final black = img.at<int>(r, c) == 0;
            expect(cells[r][c], black, reason: 'id $id ô ($r, $c)');
          }
        }
      } finally {
        img.dispose();
      }
    }
  });

  test('ID ngoài bảng bị từ chối', () {
    expect(() => ArucoDict4x4.cells(-1), throwsRangeError);
    expect(
      () => ArucoDict4x4.cells(ArucoDict4x4.markerCount),
      throwsRangeError,
    );
  });

  test('ID marker của SheetLayout v1, v2 nằm trong bảng', () {
    for (final id in [...SheetV1.markerIds, ...SheetV2.markerIds]) {
      expect(id, lessThan(ArucoDict4x4.markerCount));
    }
  });
}
