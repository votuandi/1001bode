import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;

import '../test/support/docx_fixture.dart';

/// Only writes synthetic inputs. Never reads expected.json or calls the parser.
void main() {
  final root = Directory('test/fixtures/word/mock')
    ..createSync(recursive: true);
  void write(
    String name,
    String body, {
    Map<String, List<int>> parts = const {},
  }) {
    File('${root.path}/$name.docx')
        .writeAsBytesSync(docxFixture(body, parts: parts));
  }

  const prompts = [
    'Thủ đô của Việt Nam là gì?',
    'Giá trị của 2 + 3 bằng bao nhiêu?',
    'Chọn từ tiếng Anh chỉ màu đỏ.',
    'Kí hiệu hoá học của nước là gì?',
  ];
  const choices = [
    ['Hà Nội', 'Huế', 'Đà Nẵng', 'Cần Thơ'],
    ['3', '4', '5', '6'],
    ['Blue', 'Red', 'Green', 'White'],
    ['CO2', 'O2', 'NaCl', 'H2O'],
  ];
  const answers = [0, 2, 1, 3];
  String run(String text, [String properties = '']) =>
      '<w:r><w:rPr>$properties</w:rPr><w:t xml:space="preserve">'
      '${const HtmlEscape().convert(text)}</w:t></w:r>';
  String table(List<List<String>> rows) =>
      '<w:tbl>${rows.map((r) => '<w:tr>${r.map((c) => '<w:tc>${wordParagraph(c)}</w:tc>').join()}</w:tr>').join()}</w:tbl>';

  for (final mode in [
    '01-underline',
    '02-red',
    '03-bold',
    '04-star',
    '05-answer-line',
    '06-split-label',
    '07-content-mark',
    '08-inherited-style',
    '09-inline',
    '10-key-vertical',
    '11-key-horizontal',
    '12-key-text',
  ]) {
    final body = StringBuffer(
      wordParagraph('ĐỀ MÔ PHỎNG — không phải đề giáo viên'),
    );
    for (var q = 0; q < 4; q++) {
      body.write(wordParagraph('Câu ${q + 1}. ${prompts[q]}'));
      if (mode == '09-inline') {
        body.write(
          wordParagraph(
            [
              for (var o = 0; o < 4; o++)
                '${o == answers[q] ? '*' : ''}${String.fromCharCode(65 + o)}. ${choices[q][o]}',
            ].join('\t'),
          ),
        );
      } else {
        for (var o = 0; o < 4; o++) {
          final label = '${String.fromCharCode(65 + o)}. ';
          final correct = o == answers[q];
          final text = choices[q][o];
          final props = switch (mode) {
            '01-underline' => '<w:u w:val="single"/>',
            '02-red' => '<w:color w:val="E02020"/>',
            '03-bold' => '<w:b/>',
            _ => '',
          };
          if (mode == '06-split-label') {
            body.write(
              '<w:p>${run(label[0], correct ? '<w:b/>' : '')}${run('. $text')}</w:p>',
            );
          } else if (mode == '07-content-mark') {
            body.write(
              '<w:p>${run(label)}${run(text, correct ? '<w:u/>' : '')}</w:p>',
            );
          } else if (mode == '08-inherited-style') {
            body.write(
              '<w:p><w:pPr><w:pStyle w:val="Answer"/></w:pPr>'
              '${run('$label$text', correct ? '' : '<w:b w:val="0"/>')}</w:p>',
            );
          } else {
            body.write(
              wordParagraph(
                '${correct && mode == '04-star' ? '*' : ''}$label$text',
                properties: correct ? props : '',
              ),
            );
          }
        }
      }
      if (mode == '05-answer-line') {
        body.write(
          wordParagraph('Đáp án: ${String.fromCharCode(65 + answers[q])}'),
        );
        body.write(
          wordParagraph('Lời giải: phần này không nhập vào câu tiếp theo.'),
        );
      }
    }
    if (mode == '10-key-vertical') {
      body.write(
        table([
          ['Câu', 'Đáp án'],
          ['1', 'A'],
          ['2', 'C'],
          ['3', 'B'],
          ['4', 'D'],
        ]),
      );
    }
    if (mode == '11-key-horizontal') {
      body.write(
        table([
          ['Câu', '1', '2', '3', '4'],
          ['Đáp án', 'A', 'C', 'B', 'D'],
        ]),
      );
    }
    if (mode == '12-key-text') {
      body.write(wordParagraph('BẢNG ĐÁP ÁN'));
      body.write(wordParagraph('1-A   2:C   3)B   4.D'));
    }
    write(
      mode,
      body.toString(),
      parts: {
        if (mode == '08-inherited-style')
          'word/styles.xml': utf8.encode(
            '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
            '<w:style w:styleId="Base"><w:rPr><w:b/></w:rPr></w:style>'
            '<w:style w:styleId="Answer"><w:basedOn w:val="Base"/></w:style></w:styles>',
          ),
      },
    );
  }

  final red = img.encodePng(
    img.Image(width: 20, height: 20)..clear(img.ColorRgb8(255, 0, 0)),
  );
  final blue = img.encodePng(
    img.Image(width: 20, height: 20)..clear(img.ColorRgb8(0, 0, 255)),
  );
  File('${root.path}/red.png').writeAsBytesSync(red);
  File('${root.path}/blue.png').writeAsBytesSync(blue);
  String drawing(String id) =>
      '<w:r><w:drawing><a:blip r:embed="$id"/></w:drawing></w:r>';
  String illustrated(String text, List<String> ids) =>
      '<w:p>${run(text)}${ids.map(drawing).join()}</w:p>';
  write(
    '13-images',
    illustrated('Câu 7. Chọn hình màu đỏ.', ['red', 'blue']) +
        illustrated('*A. Hình một', ['red']) +
        illustrated('B. Hình hai', ['blue']) +
        wordParagraph('C. Không có hình') +
        wordParagraph('D. Không chọn') +
        illustrated('Câu 9. Chọn ảnh.', ['blue']) +
        illustrated('A. ', ['blue', 'red']) +
        wordParagraph('B. Chữ') +
        illustrated('*C. ', ['red']) +
        wordParagraph('D. Khác'),
    parts: {
      'word/_rels/document.xml.rels': utf8.encode(
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="red" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/red.png"/>'
        '<Relationship Id="blue" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/blue.png"/></Relationships>',
      ),
      'word/media/red.png': red,
      'word/media/blue.png': blue,
    },
  );
  write(
    '14-multiline',
    '<w:p>${run('Câu 12: Xét x < 5 & y > 2.')}<w:r><w:br/></w:r>'
        '${run('Chọn mệnh đề đúng.')}</w:p>'
        '<w:p>${run('a) Dòng một')}<w:r><w:br/></w:r>${run('Dòng hai')}</w:p>'
        '${wordParagraph('b) Sai')}${wordParagraph('c) *Đúng')}${wordParagraph('d) Khác')}',
  );
  write(
    '15-table-options',
    wordParagraph('21) Chọn số chẵn.') +
        table([
          ['A) 1', 'B) 3'],
          ['C) 5', '*D) 8'],
        ]),
  );

  write(
    '16-safety',
    wordQuestion(number: 1)
            .replaceAll('<w:rPr></w:rPr>', '<w:rPr><w:b/></w:rPr>') +
        wordQuestion(number: 2, correct: 0, properties: '<w:b/>') +
        wordParagraph('Đáp án: C') +
        wordQuestion(number: 3) +
        wordParagraph('Câu 4. Thiếu D') +
        wordParagraph('*A. Một') +
        wordParagraph('B. Hai') +
        wordParagraph('C. Ba') +
        wordQuestion(
          number: 5,
          correct: 1,
          properties: '<w:b/>',
        ).replaceFirst('</w:p>', '${drawing('missing')}</w:p>') +
        wordQuestion(
          number: 6,
          correct: 1,
          properties: '<w:b/>',
        ).replaceFirst('</w:p>', '${drawing('external')}</w:p>') +
        wordQuestion(number: 7, correct: 1, properties: '<w:b/>').replaceFirst(
          '</w:p>',
          '<m:oMath><m:r><m:t>x</m:t></m:r></m:oMath></w:p>',
        ) +
        wordQuestion(
          number: 8,
          correct: 1,
          properties: '<w:b/>',
        ).replaceFirst('</w:p>', '<w:r><w:object/></w:r></w:p>') +
        wordQuestion(number: 9, correct: 1, properties: '<w:b/>') +
        wordParagraph('B. Trùng nhãn') +
        wordQuestion(number: 10, correct: 1, properties: '<w:b/>') +
        wordParagraph('E. Thừa đáp án'),
    parts: {
      'word/_rels/document.xml.rels': utf8.encode(
        '<Relationships><Relationship Id="external" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="https://example.invalid/never-fetch.png" TargetMode="External"/></Relationships>',
      ),
    },
  );
  write(
    '17-unreadable-raster',
    wordQuestion(
      correct: 0,
      properties: '<w:b/>',
    ).replaceFirst('</w:p>', '${drawing('bad')}</w:p>'),
    parts: {
      'word/_rels/document.xml.rels': utf8.encode(
        '<Relationships><Relationship Id="bad" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/bad.png"/></Relationships>',
      ),
      'word/media/bad.png': [0, 1, 2, 3],
    },
  );
  write('18-bad-xml', '', parts: {'word/document.xml': utf8.encode('<broken')});
  write(
    '19-missing-body',
    '',
    parts: {'word/document.xml': utf8.encode('<document/>')},
  );
  File('${root.path}/20-corrupt-zip.docx')
      .writeAsBytesSync([0x50, 0x4b, 3, 4, 0]);
  File('${root.path}/21-wrong-type.doc')
      .writeAsBytesSync(File('${root.path}/04-star.docx').readAsBytesSync());
  stdout.writeln(
    'Generated 21 synthetic files (20 .docx, 1 wrong extension); expected.json untouched.',
  );
}
