import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Synthetic OOXML samples for automated checks, never teacher-corpus evidence.
Uint8List docxFixture(String body, {Map<String, List<int>> parts = const {}}) {
  final archive = Archive();
  final entries = <String, List<int>>{
    '[Content_Types].xml': utf8.encode(
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Default Extension="png" ContentType="image/png"/>'
      '<Override PartName="/word/document.xml" '
      'ContentType="application/vnd.openxmlformats-officedocument.'
      'wordprocessingml.document.main+xml"/>'
      '${parts.containsKey('word/styles.xml') ? '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>' : ''}'
      '</Types>',
    ),
    '_rels/.rels': utf8.encode(
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="document" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
      '</Relationships>',
    ),
    if (parts.containsKey('word/styles.xml'))
      'word/_rels/document.xml.rels': utf8.encode(
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="styles" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
        '</Relationships>',
      ),
    'word/document.xml': utf8.encode(
      '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" '
      'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
      'xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math">'
      '<w:body>$body</w:body></w:document>',
    ),
    ...parts,
  };
  for (final entry in entries.entries) {
    archive.addFile(
      ArchiveFile(entry.key, entry.value.length, entry.value)
        // 1980-01-01 UTC, representable by ZIP; reproducible across runs.
        ..lastModTime = 315532800,
    );
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

String wordParagraph(String text, {String properties = ''}) =>
    '<w:p><w:r><w:rPr>$properties</w:rPr><w:t xml:space="preserve">'
    '${const HtmlEscape().convert(text)}</w:t></w:r></w:p>';

String wordQuestion({int number = 1, int? correct, String properties = ''}) =>
    wordParagraph('Câu $number. Nội dung $number') +
    [
      for (var i = 0; i < 4; i++)
        wordParagraph(
          '${String.fromCharCode(65 + i)}. Lựa chọn $i',
          properties: i == correct ? properties : '',
        ),
    ].join();
