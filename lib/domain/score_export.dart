/// Score export of an exam set (US-29): the table of graded sheets, then
/// written as CSV (UTF-8 with BOM) or as a minimal Excel workbook (.xlsx).
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'grading.dart';
import 'results.dart';
import 'submission.dart';

/// File formats of "Xuất điểm" (DS-07).
enum ScoreExportFormat {
  xlsx(
    'xlsx',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  ),
  csv('csv', 'text/csv');

  const ScoreExportFormat(this.extension, this.mimeType);

  final String extension;
  final String mimeType;
}

/// Texts of the exported file, from the app's localizations.
class ScoreExportLabels {
  const ScoreExportLabels({
    required this.index,
    required this.studentCode,
    required this.name,
    required this.variantCode,
    required this.correctCount,
    required this.score,
    required this.status,
    required this.scannedAt,
    required this.question,
    required this.statusAuto,
    required this.statusReview,
    required this.statusEdited,
    required this.multiple,
    required this.sheetName,
  });

  final String index;
  final String studentCode;
  final String name;
  final String variantCode;
  final String correctCount;
  final String score;
  final String status;
  final String scannedAt;

  /// Header of the column of question n (from 1).
  final String Function(int n) question;
  final String statusAuto;
  final String statusReview;
  final String statusEdited;

  /// Cell of a question with two or more options filled.
  final String multiple;

  /// Name of the worksheet in the .xlsx file.
  final String sheetName;
}

/// A table to export. A cell is a [String], a [num] or null (empty).
class ScoreTable {
  const ScoreTable({required this.header, required this.rows});

  final List<String> header;
  final List<List<Object?>> rows;
}

/// Sheets marked "Cần xem lại"; the export asks before going on (US-29-AC3).
int reviewCountOf(Iterable<GradedSubmission> sheets) => sheets
    .where((s) => s.submission.status == SubmissionStatus.needsReview)
    .length;

const _letters = ['A', 'B', 'C', 'D'];

/// One row per sheet, sorted by student number (unread numbers last, then
/// by time graded). Students with no sheet have no score.
/// With [withAnswers], one column per printed question holds the letter
/// the student chose: the teacher's fix when there is one. Scores and
/// correct counts are the stored ones, so a question scored for everyone
/// (US-28) is already counted.
ScoreTable buildScoreTable(
  Iterable<GradedSubmission> sheets, {
  required ScoreExportLabels labels,
  bool withAnswers = false,
  Map<String, String> names = const {},
  String absentLabel = "",
}) {
  final submitted = sheets.toList();
  final questions = withAnswers
      ? submitted.fold<int>(
          0,
          (most, s) => s.submission.answers.length > most
              ? s.submission.answers.length
              : most,
        )
      : 0;
  final records =
      <({String? code, GradedSubmission? sheet})>[
        for (final sheet in submitted)
          (code: sheet.submission.studentCode, sheet: sheet),
        for (final code in names.keys.toSet().difference({
          for (final sheet in submitted) ?sheet.submission.studentCode,
        }))
          (code: code, sheet: null),
      ]..sort((a, b) {
        if (a.code == null && b.code != null) return 1;
        if (b.code == null && a.code != null) return -1;
        final byCode = (a.code ?? '').compareTo(b.code ?? '');
        if (byCode != 0 || a.sheet == null || b.sheet == null) return byCode;
        return _byTime(a.sheet!, b.sheet!);
      });
  return ScoreTable(
    header: [
      labels.index,
      labels.studentCode,
      labels.name,
      labels.variantCode,
      labels.correctCount,
      labels.score,
      labels.status,
      labels.scannedAt,
      for (var i = 1; i <= questions; i++) labels.question(i),
    ],
    rows: [
      for (final (i, record) in records.indexed)
        if (record.sheet case final sheet?)
          [
            i + 1,
            sheet.submission.studentCode ?? '',
            names[record.code] ?? '',
            sheet.variantCode,
            sheet.submission.correctCount,
            sheet.submission.score,
            switch (sheet.submission.status) {
              SubmissionStatus.auto => labels.statusAuto,
              SubmissionStatus.needsReview => labels.statusReview,
              SubmissionStatus.edited => labels.statusEdited,
            },
            _dateTime(sheet.submission.scannedAt),
            for (var q = 0; q < questions; q++)
              _answer(sheet.submission.answers, q, labels),
          ]
        else
          [
            i + 1,
            record.code,
            names[record.code],
            null,
            null,
            null,
            absentLabel,
            null,
            for (var i = 0; i < questions; i++) null,
          ],
    ],
  );
}

int _byTime(GradedSubmission a, GradedSubmission b) {
  final time = a.submission.scannedAt.compareTo(b.submission.scannedAt);
  return time != 0 ? time : a.id.compareTo(b.id);
}

String _answer(List<SheetAnswer> answers, int q, ScoreExportLabels labels) {
  if (q >= answers.length) return '';
  final answer = answers[q];
  if (answer.multiple) return labels.multiple;
  final choice = answer.choice;
  return choice != null && choice >= 0 && choice < _letters.length
      ? _letters[choice]
      : '';
}

/// "19/12/2026 14:35", local time.
String _dateTime(DateTime at) {
  final t = at.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(t.day)}/${two(t.month)}/${t.year} '
      '${two(t.hour)}:${two(t.minute)}';
}

/// A number as a file stores it: dot decimal, no trailing ".0".
String _number(num value) {
  if (value is int) return '$value';
  final d = value.toDouble();
  if (d == d.truncateToDouble() && d.abs() < 1e15) return '${d.toInt()}';
  return double.parse(d.toStringAsFixed(6)).toString();
}

/// CSV (RFC 4180, comma separated, CRLF) in UTF-8 with a BOM, so Excel
/// shows Vietnamese marks (US-29-AC1). Numbers are written plain with a
/// dot so spreadsheets and gradebook software read them as numbers.
Uint8List encodeScoreCsv(ScoreTable table) {
  String field(Object? cell) => switch (cell) {
    null => '',
    final num n => _number(n),
    final String s when s.contains(RegExp('[",\r\n]')) =>
      '"${s.replaceAll('"', '""')}"',
    final s => '$s',
  };
  final text = StringBuffer();
  for (final row in [table.header, ...table.rows]) {
    text
      ..write(
        row.indexed
            .map((entry) {
              final (i, cell) = entry;
              if (i == 2 &&
                  cell is String &&
                  RegExp(r'^\s*[=+@-]').hasMatch(cell)) {
                return field("'$cell");
              }
              return field(cell);
            })
            .join(','),
      )
      ..write('\r\n');
  }
  return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode('$text')]);
}

/// A one-sheet Excel workbook. Numbers are number cells, so Excel and
/// Google Sheets show them with the device's decimal separator and can
/// compute with them (US-29-AC2). The header row is bold.
Uint8List encodeScoreXlsx(ScoreTable table, {required String sheetName}) {
  final sheet = StringBuffer()
    ..write(_xmlHead)
    ..write(
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<sheetViews><sheetView workbookViewId="0">'
      '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
      '</sheetView></sheetViews><sheetData>',
    );
  final all = [table.header, ...table.rows];
  for (final (r, row) in all.indexed) {
    sheet.write('<row r="${r + 1}">');
    for (final (c, cell) in row.indexed) {
      final ref = '${_column(c)}${r + 1}';
      final style = r == 0 ? ' s="1"' : '';
      switch (cell) {
        case null:
          break;
        case final num n:
          sheet.write('<c r="$ref"$style><v>${_number(n)}</v></c>');
        case final String s when s.isEmpty:
          break;
        case final s:
          sheet.write(
            '<c r="$ref" t="inlineStr"$style><is><t xml:space="preserve">'
            '${_escape('$s')}</t></is></c>',
          );
      }
    }
    sheet.write('</row>');
  }
  sheet.write('</sheetData></worksheet>');

  final name = _escape(_sheetName(sheetName));
  final archive = Archive()
    ..add(ArchiveFile.string('[Content_Types].xml', _contentTypes))
    ..add(ArchiveFile.string('_rels/.rels', _rootRels))
    ..add(
      ArchiveFile.string(
        'xl/workbook.xml',
        '$_xmlHead<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
            'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
            '<sheets><sheet name="$name" sheetId="1" r:id="rId1"/></sheets></workbook>',
      ),
    )
    ..add(ArchiveFile.string('xl/_rels/workbook.xml.rels', _workbookRels))
    ..add(ArchiveFile.string('xl/styles.xml', _styles))
    ..add(ArchiveFile.string('xl/worksheets/sheet1.xml', '$sheet'));
  return ZipEncoder().encodeBytes(archive);
}

/// Excel column letters: 0 → A, 25 → Z, 26 → AA.
String _column(int index) {
  var n = index + 1;
  var letters = '';
  while (n > 0) {
    letters = String.fromCharCode(65 + (n - 1) % 26) + letters;
    n = (n - 1) ~/ 26;
  }
  return letters;
}

/// Excel refuses sheet names over 31 characters or with `[]:*?/\`.
String _sheetName(String name) {
  final clean = name.replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ').trim();
  final safe = clean.isEmpty ? 'Sheet1' : clean;
  return safe.length > 31 ? safe.substring(0, 31) : safe;
}

/// XML text: escaped, without control characters XML 1.0 cannot carry.
String _escape(String text) => text
    .replaceAll(RegExp('[\u0000-\u0008\u000B\u000C\u000E-\u001F]'), '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

const _xmlHead = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n';

const _contentTypes =
    '$_xmlHead<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
    '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
    '<Default Extension="xml" ContentType="application/xml"/>'
    '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
    '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
    '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
    '</Types>';

const _rootRels =
    '$_xmlHead<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
    '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
    '</Relationships>';

const _workbookRels =
    '$_xmlHead<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
    '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
    '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
    '</Relationships>';

const _styles =
    '$_xmlHead<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
    '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>'
    '<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
    '<fills count="2"><fill><patternFill patternType="none"/></fill>'
    '<fill><patternFill patternType="gray125"/></fill></fills>'
    '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
    '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
    '<cellXfs count="2"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
    '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/></cellXfs>'
    '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>'
    '</styleSheet>';
