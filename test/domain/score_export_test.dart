import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/results.dart';
import 'package:bode1001/domain/score_export.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:flutter_test/flutter_test.dart';

const _labels = ScoreExportLabels(
  index: 'STT',
  studentCode: 'SBD',
  name: 'Họ tên',
  variantCode: 'Mã đề',
  correctCount: 'Số câu đúng',
  score: 'Điểm',
  status: 'Trạng thái',
  scannedAt: 'Thời gian chấm',
  question: _question,
  statusAuto: 'Tự động',
  statusReview: 'Cần xem lại',
  statusEdited: 'Đã sửa',
  multiple: 'Nhiều',
  sheetName: 'Bảng điểm',
);

String _question(int n) => 'Câu $n';

GradedSubmission _sheet(
  String id, {
  String? student,
  int code = 101,
  double? score,
  int? correct,
  SubmissionStatus status = SubmissionStatus.auto,
  List<SheetAnswer>? answers,
  int minute = 0,
}) => GradedSubmission(
  variantCode: code,
  submission: Submission(
    id: id,
    variantId: 'v$code',
    studentCode: student,
    rawMarks: const [],
    score: score,
    correctCount: correct,
    status: status,
    scannedAt: DateTime(2026, 12, 19, 14, minute),
    machineAnswers: answers,
  ),
);

final _sheets = [
  _sheet(
    'a',
    student: '012347',
    code: 104,
    score: 6,
    correct: 12,
    status: SubmissionStatus.needsReview,
    minute: 35,
    answers: const [
      SheetAnswer(choice: 1),
      SheetAnswer(multiple: true),
      SheetAnswer(),
    ],
  ),
  _sheet(
    'b',
    student: '012339',
    score: 8.5,
    correct: 17,
    status: SubmissionStatus.edited,
    minute: 31,
    answers: const [SheetAnswer(choice: 0), SheetAnswer(choice: 3)],
  ),
  _sheet('c', minute: 5),
];

/// The cells of `xl/worksheets/sheet1.xml`, row by row: numbers as [num],
/// inline strings as [String].
List<List<Object>> _xlsxRows(List<int> bytes) {
  final zip = ZipDecoder().decodeBytes(bytes);
  final sheet = utf8.decode(
    zip.findFile('xl/worksheets/sheet1.xml')!.content as List<int>,
  );
  final rows = RegExp(r'<row [^>]*>(.*?)</row>').allMatches(sheet);
  return [
    for (final row in rows)
      [
        for (final c in RegExp(
          r'<c r="[A-Z]+\d+"( t="inlineStr")?[^>]*>(?:<v>([^<]*)</v>|<is><t[^>]*>([^<]*)</t></is>)</c>',
        ).allMatches(row.group(1)!))
          c.group(1) == null ? num.parse(c.group(2)!) : c.group(3)!,
      ],
  ];
}

void main() {
  test('US-41-AC2 joins names and keeps absent scores blank', () {
    final table = buildScoreTable(
      [_sheet('a', student: '012346', score: 8)],
      labels: _labels,
      names: const {'012345': 'An', '012346': 'Bình'},
      absentLabel: 'Chưa có bài',
    );
    expect(table.rows, [
      [1, '012345', 'An', null, null, null, 'Chưa có bài', null],
      [2, '012346', 'Bình', 101, null, 8, 'Tự động', '19/12/2026 14:00'],
    ]);
    expect(
      _xlsxRows(encodeScoreXlsx(table, sheetName: 'Điểm')).last,
      contains('Bình'),
    );
    expect(utf8.decode(encodeScoreCsv(table)), contains('012345,An'));
  });

  group('buildScoreTable', () {
    test('columns of US-29, sorted by student number, empty name', () {
      final table = buildScoreTable(_sheets, labels: _labels);
      expect(table.header, [
        'STT',
        'SBD',
        'Họ tên',
        'Mã đề',
        'Số câu đúng',
        'Điểm',
        'Trạng thái',
        'Thời gian chấm',
      ]);
      expect(table.rows, [
        [1, '012339', '', 101, 17, 8.5, 'Đã sửa', '19/12/2026 14:31'],
        [2, '012347', '', 104, 12, 6, 'Cần xem lại', '19/12/2026 14:35'],
        // Unread student number and not graded yet: last, empty cells.
        [3, '', '', 101, null, null, 'Tự động', '19/12/2026 14:05'],
      ]);
    });

    test('scores are numbers, not text (US-29-AC2)', () {
      final table = buildScoreTable(_sheets, labels: _labels);
      final scoreColumn = table.header.indexOf('Điểm');
      expect(table.rows[0][scoreColumn], isA<double>());
      expect(table.rows[0][scoreColumn], 8.5);
    });

    test('one column per question with the letter the student chose', () {
      final table = buildScoreTable(
        _sheets,
        labels: _labels,
        withAnswers: true,
      );
      expect(table.header.sublist(8), ['Câu 1', 'Câu 2', 'Câu 3']);
      expect(table.rows[0].sublist(8), ['A', 'D', '']);
      expect(table.rows[1].sublist(8), ['B', 'Nhiều', '']);
      expect(table.rows[2].sublist(8), ['', '', '']);
    });

    test('hand-fixed answers win over what the reader saw', () {
      final fixed = GradedSubmission(
        variantCode: 101,
        submission: Submission(
          id: 'f',
          variantId: 'v',
          studentCode: '1',
          rawMarks: const [],
          status: SubmissionStatus.edited,
          scannedAt: DateTime(2026),
          machineAnswers: const [SheetAnswer()],
          manualAnswers: const [SheetAnswer(choice: 2)],
        ),
      );
      final table = buildScoreTable(
        [fixed],
        labels: _labels,
        withAnswers: true,
      );
      expect(table.rows.single.last, 'C');
    });

    test('counts the sheets still to review', () {
      expect(reviewCountOf(_sheets), 1);
      expect(reviewCountOf(_sheets.sublist(1)), 0);
    });
  });

  group('encodeScoreCsv', () {
    test('starts with a UTF-8 BOM so Excel reads Vietnamese (US-29-AC1)', () {
      final bytes = encodeScoreCsv(buildScoreTable(_sheets, labels: _labels));
      expect(bytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
      final text = utf8.decode(bytes.sublist(3));
      final lines = text.split('\r\n');
      expect(
        lines.first,
        'STT,SBD,Họ tên,Mã đề,Số câu đúng,Điểm,Trạng thái,Thời gian chấm',
      );
      // Numbers unquoted with a dot, so a gradebook reads them as numbers.
      expect(lines[1], '1,012339,,101,17,8.5,Đã sửa,19/12/2026 14:31');
      expect(lines[2], '2,012347,,104,12,6,Cần xem lại,19/12/2026 14:35');
      expect(lines[3], '3,,,101,,,Tự động,19/12/2026 14:05');
    });

    test('quotes fields with separators, quotes and line breaks', () {
      const table = ScoreTable(
        header: ['a'],
        rows: [
          ['x,y'],
          ['say "hi"'],
          ['two\nlines'],
        ],
      );
      final text = utf8.decode(encodeScoreCsv(table).sublist(3));
      expect(text, 'a\r\n"x,y"\r\n"say ""hi"""\r\n"two\nlines"\r\n');
    });
  });

  group('encodeScoreXlsx', () {
    test('a workbook Excel can open, scores as number cells (US-29-AC2)', () {
      final bytes = encodeScoreXlsx(
        buildScoreTable(_sheets, labels: _labels, withAnswers: true),
        sheetName: _labels.sheetName,
      );
      final zip = ZipDecoder().decodeBytes(bytes);
      for (final name in [
        '[Content_Types].xml',
        '_rels/.rels',
        'xl/workbook.xml',
        'xl/_rels/workbook.xml.rels',
        'xl/styles.xml',
        'xl/worksheets/sheet1.xml',
      ]) {
        expect(zip.findFile(name), isNotNull, reason: name);
      }
      final workbook = utf8.decode(
        zip.findFile('xl/workbook.xml')!.content as List<int>,
      );
      expect(workbook, contains('name="Bảng điểm"'));

      final rows = _xlsxRows(bytes);
      expect(rows.first.take(3), ['STT', 'SBD', 'Họ tên']);
      expect(rows[1], [
        1,
        '012339',
        101,
        17,
        8.5,
        'Đã sửa',
        '19/12/2026 14:31',
        'A',
        'D',
      ]);
      // Empty cells are left out; the score of row 2 is the number 6.
      expect(rows[2][4], 6);
      expect(rows[2][4], isA<num>());
    });

    test('escapes XML in text', () {
      final bytes = encodeScoreXlsx(
        const ScoreTable(header: ['<a & "b">'], rows: []),
        sheetName: 'S',
      );
      final zip = ZipDecoder().decodeBytes(bytes);
      final sheet = utf8.decode(
        zip.findFile('xl/worksheets/sheet1.xml')!.content as List<int>,
      );
      expect(sheet, contains('&lt;a &amp; &quot;b&quot;&gt;'));
    });
  });
}
