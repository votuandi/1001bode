import 'package:bode1001/domain/roster.dart';
import 'package:bode1001/domain/score_export.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final header in ['Họ tên', 'HO TEN', 'Họ và tên']) {
    test('US-41-AC1 $header before distant SBD, numeric and text codes', () {
      final bytes = encodeScoreXlsx(
        ScoreTable(
          header: ['STT', header, 'Khác', ' sBd '],
          rows: const [
            [1, 'An', null, 12345],
            [2, 'Bình', null, '012345'],
          ],
        ),
        sheetName: 'Lớp',
      );
      final rows = parseRoster(bytes);
      expect(rows, [('012345', 'An'), ('012345', 'Bình')]);
      expect(duplicateCodes(rows), {'012345'});
    });
  }
  test('missing header fails', () {
    expect(
      () => parseRoster(
        encodeScoreXlsx(
          const ScoreTable(header: ['SBD'], rows: []),
          sheetName: 'Lớp',
        ),
      ),
      throwsFormatException,
    );
  });
}
