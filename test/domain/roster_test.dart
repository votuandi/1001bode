import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:bode1001/domain/roster.dart';
import 'package:bode1001/domain/score_export.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('US-41-AC1 shared strings, sparse columns and heading below title', () {
    final archive = Archive()
      ..addFile(
        ArchiveFile.bytes(
          'xl/sharedStrings.xml',
          utf8.encode(
            '<sst><si><t>Số báo danh</t></si><si><t>Ho ten</t></si><si><r><t>An </t></r><r><t>Bình</t></r></si></sst>',
          ),
        ),
      )
      ..addFile(
        ArchiveFile.bytes(
          'xl/worksheets/sheet2.xml',
          utf8.encode('''
 <x:worksheet xmlns:x="urn:sheet"><x:sheetData>
 <x:row><x:c r="A1" t="inlineStr"><x:is><x:t>10A1</x:t></x:is></x:c></x:row>
 <x:row><x:c r="C3" t="s"><x:v>0</x:v></x:c><x:c r="AA3" t="s"><x:v>1</x:v></x:c></x:row>
 <x:row><x:c r="C4"><x:v>12345.0</x:v></x:c><x:c r="AA4" t="s"><x:v>2</x:v></x:c></x:row>
 </x:sheetData></x:worksheet>'''),
        ),
      );
    expect(parseRoster(ZipEncoder().encode(archive)), [('012345', 'An Bình')]);
  });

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
