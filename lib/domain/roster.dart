import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:omr/omr.dart';
import 'package:xml/xml.dart';

import 'export_file_name.dart';

typedef Student = (String code, String name);
typedef ClassList = ({String id, String name, List<Student> students});
typedef Roster = ({bool linked, Map<String, String> names});

typedef ScoreOwner = ({String classId, String code, String name});
typedef ScoreChange = ({String sheet, ScoreOwner? before, ScoreOwner? after});

/// Only the exact changes shown for confirmation may be retried.
class ScoreReassignment implements Exception {
  ScoreReassignment(Set<ScoreChange> changes)
    : changes = Set.unmodifiable(changes);
  final Set<ScoreChange> changes;
}

class OverlappingClasses implements Exception {
  const OverlappingClasses();
}

String normalizeCode(String input) {
  final value = input.trim();
  return RegExp(r'^[0-9]+$').hasMatch(value)
      ? value.padLeft(SheetV1.studentIdColumns, '0')
      : value;
}

bool validCode(String code) =>
    code.length == SheetV1.studentIdColumns &&
    RegExp(r'^[0-9]+$').hasMatch(code);
bool validStudent(Student row) => row.$2.trim().isNotEmpty && validCode(row.$1);

Set<String> duplicateCodes(Iterable<Student> rows) {
  final seen = <String>{};
  return {
    for (final row in rows)
      if (!seen.add(row.$1)) row.$1,
  };
}

const maxRosterBytes = 16 * 1024 * 1024;

/// OOXML spreadsheet. Read only local worksheet and string parts, never
/// evaluate formulas or resolve external links.
List<Student> parseRoster(List<int> bytes) {
  try {
    if (bytes.length > maxRosterBytes) throw const FormatException();
    final zip = ZipDecoder().decodeBytes(bytes, verify: true);
    if (zip.length > 5000 ||
        zip.fold<int>(0, (size, f) => size + f.size) > 64 * 1024 * 1024) {
      throw const FormatException();
    }
    XmlDocument? read(String path) {
      final file = zip.findFile(path);
      return file == null ? null : XmlDocument.parse(utf8.decode(file.content));
    }

    final strings = [
      for (final s
          in read('xl/sharedStrings.xml')
                  ?.findAllElements('si', namespaceUri: '*') ??
              <XmlElement>[])
        _text(s),
    ];
    String value(XmlElement cell) {
      final raw =
          cell.getElement('v', namespaceUri: '*')?.innerText.trim() ?? '';
      return switch (cell.getAttribute('t')) {
        's' => strings[int.parse(raw)],
        'inlineStr' => _text(cell),
        _ => raw,
      };
    }

    for (final file in zip.where(
      (f) => RegExp(r'^xl/worksheets/[^/]+\.xml$').hasMatch(f.name),
    )) {
      String? code, name;
      final rows = <Student>[];
      for (final row in read(
        file.name,
      )!.findAllElements('row', namespaceUri: '*')) {
        final cells = <String, String>{};
        for (final cell in row.findElements('c', namespaceUri: '*')) {
          final column =
              cell.getAttribute('r')?.replaceAll(RegExp('[0-9]'), '') ??
              cells.length.toString();
          cells[column] = value(cell);
        }
        if (code == null || name == null) {
          code = null;
          name = null;
          for (final entry in cells.entries) {
            final key = foldVietnamese(entry.value)
                .toLowerCase()
                .replaceAll(RegExp(r'[\s\u0300-\u036f]'), '');
            if (key == 'sbd' || key == 'sobaodanh') code = entry.key;
            if (key == 'hoten' || key == 'hovaten') name = entry.key;
          }
          continue;
        }
        final raw = cells[code] ?? '';
        final fullName = cells[name] ?? '';
        if (raw.isEmpty && fullName.isEmpty) continue;
        final number = RegExp(r'^[0-9]+\.0+$').hasMatch(raw)
            ? num.tryParse(raw)
            : null;
        final digits =
            number != null &&
                number.isFinite &&
                number >= 0 &&
                number == number.toInt()
            ? number.toInt().toString()
            : raw;
        rows.add((normalizeCode(digits), fullName));
      }
      if (rows.isNotEmpty) return rows;
    }
  } on Object {
    // Do not propagate XML fragments or student details to error reporting.
    throw const FormatException();
  }
  throw const FormatException();
}

String _text(XmlElement e) => e
    .findAllElements('t', namespaceUri: '*')
    .map((t) => t.innerText)
    .join()
    .trim();
