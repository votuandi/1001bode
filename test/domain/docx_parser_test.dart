import 'dart:convert';

import 'package:bode1001/domain/docx_parser.dart';
import 'package:bode1001/domain/paste_parser.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/docx_fixture.dart';

void main() {
  test('US-39: structured Word fraction, root and powers import as inline TeX', () {
    const equation =
        '<m:oMath><m:f><m:num><m:sSup><m:e><m:r><m:t>x</m:t></m:r></m:e>'
        '<m:sup><m:r><m:t>2</m:t></m:r></m:sup></m:sSup></m:num>'
        '<m:den><m:rad><m:deg/><m:e><m:sSub><m:e><m:r><m:t>a</m:t></m:r></m:e>'
        '<m:sub><m:r><m:t>1</m:t></m:r></m:sub></m:sSub></m:e></m:rad></m:den></m:f></m:oMath>';
    final body = wordQuestion(
      correct: 0,
      properties: '<w:b/>',
    ).replaceFirst('</w:p>', '$equation</w:p>');
    final question = parseDocx(docxFixture(body)).questions.single;
    expect(question.draft.content, contains(r'$\frac{x^{2}}{\sqrt{a_{1}}}$'));
    expect(question.isValid, isTrue);
    final unknown = body.replaceFirst('<m:f>', '<m:f><m:unknown/>');
    expect(parseDocx(docxFixture(unknown)).questions.single.isValid, isFalse);
  });
  group('US-38-AC2: correct-answer conventions', () {
    for (final style in [
      '<w:b/>',
      '<w:u w:val="single"/>',
      '<w:color w:val="FF0000"/>',
    ]) {
      test('recognizes $style', () {
        final result = parseDocx(
          docxFixture(wordQuestion(correct: 2, properties: style)),
        );
        expect(result.questions.single.isValid, isTrue);
        expect(result.questions.single.draft.correctIndex, 2);
      });
    }
    test('star and explicit answer line', () {
      final body =
          wordQuestion().replaceFirst('B. Lựa', '*B. Lựa') +
          wordQuestion(number: 2) +
          wordParagraph('Đáp án: D');
      final result = parseDocx(docxFixture(body));
      expect(result.questions.map((q) => q.draft.correctIndex), [1, 3]);
    });
    test('formatting only the label and split runs still works', () {
      final body = wordQuestion().replaceFirst(
        '<w:r><w:rPr></w:rPr><w:t xml:space="preserve">B. Lựa chọn 1</w:t></w:r>',
        '<w:r><w:rPr><w:b/></w:rPr><w:t>B</w:t></w:r>'
            '<w:r><w:t>. Lựa chọn 1</w:t></w:r>',
      );
      expect(
        parseDocx(docxFixture(body)).questions.single.draft.correctIndex,
        1,
      );
    });
    test('all options bold or contradictory markings need review', () {
      final allBold = wordQuestion().replaceAll(
        '<w:rPr></w:rPr>',
        '<w:rPr><w:b/></w:rPr>',
      );
      final result = parseDocx(docxFixture(allBold));
      expect(result.questions.single.draft.correctIndex, isNull);
      expect(result.questions.single.isValid, isFalse);
      final conflict = parseDocx(
        docxFixture(
          wordQuestion(correct: 0, properties: '<w:b/>') +
              wordParagraph('Đáp án: C'),
        ),
      );
      expect(conflict.questions.single.isValid, isFalse);
    });
    test('answer table at the end maps by original question number', () {
      final table =
          '<w:tbl><w:tr><w:tc>${wordParagraph('Câu')}</w:tc>'
          '<w:tc>${wordParagraph('7')}</w:tc><w:tc>${wordParagraph('8')}</w:tc></w:tr>'
          '<w:tr><w:tc>${wordParagraph('Đáp án')}</w:tc>'
          '<w:tc>${wordParagraph('B')}</w:tc><w:tc>${wordParagraph('D')}</w:tc></w:tr></w:tbl>';
      final result = parseDocx(
        docxFixture(wordQuestion(number: 7) + wordQuestion(number: 8) + table),
      );
      expect(result.questions.length, 2);
      expect(result.questions.map((q) => q.draft.correctIndex), [1, 3]);
    });
    test('answer table conflicts are never guessed', () {
      final result = parseDocx(
        docxFixture(
          wordQuestion().replaceFirst('A. Lựa', '*A. Lựa') +
              wordParagraph('BẢNG ĐÁP ÁN') +
              wordParagraph('1. C'),
        ),
      );
      expect(result.questions.single.draft.correctIndex, isNull);
      expect(result.questions.single.isValid, isFalse);
    });
    test('options in a Word table stay in document order', () {
      final body =
          '${wordParagraph('Câu 1. Chọn đáp án')}<w:tbl><w:tr>'
          '${[
            for (final s in ['A. Một', '*B. Hai', 'C. Ba', 'D. Bốn']) '<w:tc>${wordParagraph(s)}</w:tc>',
          ].join()}</w:tr></w:tbl>';
      final q = parseDocx(docxFixture(body)).questions.single;
      expect(q.draft.options, ['Một', 'Hai', 'Ba', 'Bốn']);
      expect(q.draft.correctIndex, 1);
    });

    for (final withHeader in [false, true]) {
      test('stem table is not an answer key (header: $withHeader)', () {
        final body = wordQuestion().replaceFirst(
          '</w:p>',
          '</w:p>${_table([
            if (withHeader) ['Câu', 'Mã'],
            ['1', 'A'],
            ['2', 'B'],
          ])}',
        );
        final q = parseDocx(docxFixture(body)).questions.single;
        expect(
          q.draft.content,
          'Nội dung 1\n${withHeader ? 'Câu\nMã\n' : ''}1\nA\n2\nB',
        );
        expect(q.draft.options, [for (var i = 0; i < 4; i++) 'Lựa chọn $i']);
        expect(q.draft.correctIndex, isNull);
        expect(
          q.problems.map((p) => p.kind),
          contains(PasteProblemKind.missingCorrect),
        );
        expect(q.isValid, isFalse);
      });
    }

    test(
      'unlabelled trailing data is preserved without guessing an answer',
      () {
        final q = parseDocx(
          docxFixture(
            wordQuestion() +
                _table([
                  ['1', 'A'],
                  ['2', 'B'],
                ]),
          ),
        ).questions.single;
        expect(q.draft.options[3], 'Lựa chọn 3\n1\nA\n2\nB');
        expect(q.draft.correctIndex, isNull);
        expect(q.isValid, isFalse);
      },
    );

    test('a headed data table between questions is not an answer key', () {
      final questions = parseDocx(
        docxFixture(
          wordQuestion() +
              _table([
                ['Câu', 'Đáp án'],
                ['1', 'A'],
                ['2', 'B'],
              ]) +
              wordQuestion(number: 2),
        ),
      ).questions;
      expect(questions.length, 2);
      expect(
        questions.first.draft.options[3],
        'Lựa chọn 3\nCâu\nĐáp án\n1\nA\n2\nB',
      );
      expect(questions.map((q) => q.draft.correctIndex), [null, null]);
      expect(questions.every((q) => !q.isValid), isTrue);
    });

    test('explicit answer section accepts a headerless key at the end', () {
      final questions = parseDocx(
        docxFixture(
          wordQuestion() +
              wordQuestion(number: 2) +
              wordParagraph('BẢNG ĐÁP ÁN') +
              _table([
                ['1', 'A'],
                ['2', 'B'],
              ]),
        ),
      ).questions;
      expect(questions.map((q) => q.draft.correctIndex), [0, 1]);
      expect(questions.every((q) => q.isValid), isTrue);
    });
  });

  final layouts = <String, String Function(String)>{
    'paragraphs': (content) => content,
    'table cell': _cellTable,
    'nested tables': (content) => _cellTable(_cellTable(content)),
    'nested content controls and tables': (content) =>
        _contentControl(_cellTable(_contentControl(_cellTable(content)))),
    'row and cell content controls': (content) =>
        '<w:tbl>${_contentControl('<w:tr>${_contentControl('<w:tc>$content</w:tc>')}</w:tr>')}</w:tbl>',
  };
  for (final layout in layouts.entries) {
    for (final key in {
      'table': _table([
        ['1', 'C'],
      ]),
      'text': wordParagraph('1. C'),
    }.entries) {
      test('conflicting final ${key.key} key in ${layout.key}', () {
        final body = layout.value(
          wordQuestion().replaceFirst('A. Lựa', '*A. Lựa') +
              wordParagraph('BẢNG ĐÁP ÁN') +
              key.value,
        );
        final q = parseDocx(docxFixture(body)).questions.single;
        expect(q.draft.options.last, 'Lựa chọn 3');
        expect(q.draft.correctIndex, isNull);
        expect(q.isValid, isFalse);
        expect(
          q.problems.map((p) => p.kind),
          contains(PasteProblemKind.conflictingAnswer),
        );
      });
    }

    for (final value in ['B', 'Chưa rõ']) {
      for (final withFinalKey in [false, true]) {
        test(
          'intermediate data ($value) stays before ${layout.key} (final key: $withFinalKey)',
          () {
            final data = _table([
              ['Câu', 'Đáp án'],
              ['1', 'A'],
              ['2', value],
            ]);
            final key = withFinalKey
                ? _table([
                    ['Câu', 'Đáp án'],
                    ['1', 'C'],
                    ['2', 'D'],
                  ])
                : '';
            final questions = parseDocx(
              docxFixture(
                '${wordQuestion()}$data${layout.value(wordQuestion(number: 2))}$key',
              ),
            ).questions;
            expect(questions.map((q) => q.number), [1, 2]);
            expect(questions.map((q) => q.draft.content), [
              'Nội dung 1',
              'Nội dung 2',
            ]);
            expect(questions.first.draft.options, [
              'Lựa chọn 0',
              'Lựa chọn 1',
              'Lựa chọn 2',
              'Lựa chọn 3\nCâu\nĐáp án\n1\nA\n2\n$value',
            ]);
            expect(questions.last.draft.options, [
              for (var i = 0; i < 4; i++) 'Lựa chọn $i',
            ]);
            expect(
              questions.map((q) => q.draft.correctIndex),
              withFinalKey ? [2, 3] : [null, null],
            );
            for (final q in questions) {
              expect(q.isValid, withFinalKey);
              expect(
                q.problems.map((p) => p.kind),
                withFinalKey
                    ? isEmpty
                    : contains(PasteProblemKind.missingCorrect),
              );
            }
          },
        );
      }
    }
  }

  test('a layout cell can contain only the final answer section', () {
    final section = _cellTable(
      _contentControl(wordParagraph('Đáp án:')) +
          wordParagraph('') +
          _table([
            ['1', 'C'],
          ]) +
          wordParagraph(''),
    );
    final q = parseDocx(docxFixture(wordQuestion() + section)).questions.single;
    expect(q.draft.options.last, 'Lựa chọn 3');
    expect(q.draft.correctIndex, 2);
    expect(q.isValid, isTrue);
  });

  test('a key-like example in a layout cell stays before later questions', () {
    final body = _cellTable(
      wordQuestion() +
          wordParagraph('Đáp án') +
          _table([
            ['1', 'C'],
          ]) +
          wordQuestion(number: 2),
    );
    final questions = parseDocx(docxFixture(body)).questions;
    expect(questions.map((q) => q.number), [1, 2]);
    expect(questions.first.draft.options.last, 'Lựa chọn 3\nĐáp án\n1\nC');
    expect(questions.map((q) => q.draft.correctIndex), [null, null]);
  });

  test(
    'a final key inside a layout table applies only after its questions',
    () {
      final body = _cellTable(
        '${wordQuestion()}'
        '${_contentControl(_cellTable(wordQuestion(number: 2)))}'
        '${_table([
          ['Câu', 'Đáp án'],
          ['1', 'C'],
          ['2', 'D'],
        ])}',
      );
      final questions = parseDocx(docxFixture(body)).questions;
      expect(questions.map((q) => q.number), [1, 2]);
      expect(questions.map((q) => q.draft.correctIndex), [2, 3]);
      for (final q in questions) {
        expect(q.draft.options, [for (var i = 0; i < 4; i++) 'Lựa chọn $i']);
        expect(q.isValid, isTrue);
      }
    },
  );

  test('nested cell flow keeps pictures and standalone Equation warnings', () {
    const drawing =
        '<w:r><w:drawing><a:blip r:embed="rId1"/></w:drawing></w:r>';
    const equation = '<m:oMath><m:r><m:t>x</m:t></m:r></m:oMath>';
    final second = wordQuestion(number: 2, correct: 2, properties: '<w:b/>')
        .replaceFirst(
          'Nội dung 2</w:t></w:r>',
          'Nội dung 2</w:t></w:r>$drawing',
        )
        .replaceFirst(
          'Lựa chọn 1</w:t></w:r>',
          'Lựa chọn 1</w:t></w:r>$drawing',
        );
    final document = parseDocx(
      docxFixture(
        '${wordQuestion(correct: 0, properties: '<w:b/>')}'
        '${_cellTable(_contentControl(_cellTable('$second$equation')))}',
        parts: {
          'word/_rels/document.xml.rels': utf8.encode(
            '<Relationships><Relationship Id="rId1" Target="media/one.png"/></Relationships>',
          ),
          'word/media/one.png': [1, 2, 3],
        },
      ),
    );
    expect(document.questions.map((q) => q.number), [1, 2]);
    expect(document.questions.first.isValid, isTrue);
    final q = document.questions.last;
    expect(q.draft.content, 'Nội dung 2');
    expect(q.draft.options, [for (var i = 0; i < 4; i++) 'Lựa chọn $i']);
    expect(q.draft.correctIndex, 2);
    expect(q.draft.imagePath, isNotNull);
    expect(q.draft.optionImages[1], isNotNull);
    expect(document.images[q.draft.imagePath]!.single, [1, 2, 3]);
    expect(document.images[q.draft.optionImages[1]]!.single, [1, 2, 3]);
    expect(
      q.problems.map((p) => p.kind),
      contains(PasteProblemKind.unsupportedEquation),
    );
    expect(q.isValid, isFalse);
    expect(q.edited(q.draft.withCorrect(0)).isValid, isFalse);
  });

  test('content controls preserve question order, embedded images and options', () {
    const drawing =
        '<w:r><w:drawing><a:blip r:embed="rId1"/></w:drawing></w:r>';
    final wrappedQuestion =
        wordQuestion(number: 2, correct: 1, properties: '<w:b/>')
            .replaceFirst(
              'Nội dung 2</w:t></w:r>',
              'Nội dung 2</w:t></w:r>$drawing',
            )
            .replaceFirst(
              'Lựa chọn 2</w:t></w:r>',
              'Lựa chọn 2</w:t></w:r>$drawing',
            );
    final first = wordQuestion(correct: 0, properties: '<w:b/>');
    final last = wordQuestion(number: 3, correct: 2, properties: '<w:b/>');
    final document = parseDocx(
      docxFixture(
        '$first<w:sdt><w:sdtPr><w:alias w:val="Câu 99"/></w:sdtPr><w:sdtContent>'
        '<w:sdt><w:sdtContent>$wrappedQuestion</w:sdtContent></w:sdt>'
        '</w:sdtContent></w:sdt>$last',
        parts: {
          'word/_rels/document.xml.rels': utf8.encode(
            '<Relationships><Relationship Id="rId1" Target="media/one.png"/></Relationships>',
          ),
          'word/media/one.png': [1, 2, 3],
        },
      ),
    );
    expect(document.questions.map((q) => q.number), [1, 2, 3]);
    expect(document.questions.map((q) => q.draft.content), [
      'Nội dung 1',
      'Nội dung 2',
      'Nội dung 3',
    ]);
    expect(document.questions.map((q) => q.draft.correctIndex), [0, 1, 2]);
    expect(document.questions.every((q) => q.isValid), isTrue);
    final draft = document.questions[1].draft;
    expect(draft.options, [for (var i = 0; i < 4; i++) 'Lựa chọn $i']);
    expect(draft.imagePath, isNotNull);
    expect(draft.optionImages[2], isNotNull);
    expect(document.images[draft.imagePath]!.single, [1, 2, 3]);
    expect(document.images[draft.optionImages[2]]!.single, [1, 2, 3]);
  });

  for (final inParagraph in [false, true]) {
    test('content control Equation stays blocked (paragraph: $inParagraph)', () {
      const equation = '<m:oMath><m:r><m:t>x</m:t></m:r></m:oMath>';
      final first = wordQuestion(correct: 0, properties: '<w:b/>');
      final q = parseDocx(
        docxFixture(
          '$first<w:sdt><w:sdtContent>${inParagraph ? '<w:p>$equation</w:p>' : equation}</w:sdtContent></w:sdt>',
        ),
      ).questions.single;
      expect(q.draft.correctIndex, 0);
      expect(
        q.readProblems.map((p) => p.kind),
        contains(PasteProblemKind.unsupportedEquation),
      );
      expect(q.isValid, isFalse);
      expect(q.edited(q.draft.withCorrect(1)).isValid, isFalse);
    });
  }

  test('a trailing answer table inside a content control is read once', () {
    final questions = parseDocx(
      docxFixture(
        '${wordQuestion()}${wordQuestion(number: 2)}'
        '<w:sdt><w:sdtContent>${_table([
          ['Câu', 'Đáp án'],
          ['1', 'C'],
          ['2', 'D'],
        ])}</w:sdtContent></w:sdt>',
      ),
    ).questions;
    expect(questions.map((q) => q.number), [1, 2]);
    expect(questions.map((q) => q.draft.correctIndex), [2, 3]);
    expect(questions.every((q) => q.isValid), isTrue);
  });

  test('US-38-AC3: embedded images belong to the question and option', () {
    const drawing =
        '<w:r><w:drawing><a:blip r:embed="rId1"/></w:drawing></w:r>';
    final body = wordQuestion()
        .replaceFirst(
          'Nội dung 1</w:t></w:r>',
          'Nội dung 1</w:t></w:r>$drawing',
        )
        .replaceFirst(
          'Lựa chọn 2</w:t></w:r>',
          'Lựa chọn 2</w:t></w:r>$drawing',
        );
    final result = parseDocx(
      docxFixture(
        body,
        parts: {
          'word/_rels/document.xml.rels': utf8.encode(
            '<Relationships><Relationship Id="rId1" Target="media/one.png" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image"/></Relationships>',
          ),
          'word/media/one.png': [1, 2, 3],
        },
      ),
    );
    final draft = result.questions.single.draft;
    expect(draft.imagePath, isNotNull);
    expect(draft.optionImages[2], isNotNull);
    expect(draft.optionImages[0], isNull);
    expect(result.images[draft.imagePath]!.single, [1, 2, 3]);
    expect(draft.content, 'Nội dung 1');
    expect(draft.options[2], 'Lựa chọn 2');
  });

  test('Equation and missing images stay blocked after choosing an answer', () {
    final body = wordQuestion().replaceFirst(
      '</w:p>',
      '<m:oMath><m:r><m:t>x</m:t></m:r></m:oMath></w:p>',
    );
    final q = parseDocx(docxFixture(body)).questions.single;
    expect(
      q.readProblems.map((p) => p.kind),
      contains(PasteProblemKind.unsupportedEquation),
    );
    expect(q.edited(q.draft.withCorrect(0)).isValid, isFalse);
  });

  test('US-38-AC4: rejects malformed zip, XML and non-docx', () {
    expect(() => parseDocx([1, 2, 3]), throwsA(isA<DocxException>()));
    expect(
      () => parseDocx(docxFixture(wordQuestion()), fileName: 'de.doc'),
      throwsA(isA<DocxException>()),
    );
    expect(
      () => parseDocx(
        docxFixture('', parts: {'word/document.xml': utf8.encode('<broken>')}),
      ),
      throwsA(isA<DocxException>()),
    );
  });
}

String _table(List<List<String>> rows) =>
    '<w:tbl>${rows.map((row) => '<w:tr>${row.map((cell) => '<w:tc>${wordParagraph(cell)}</w:tc>').join()}</w:tr>').join()}</w:tbl>';

String _cellTable(String content) =>
    '<w:tbl><w:tr><w:tc>$content</w:tc></w:tr></w:tbl>';

String _contentControl(String content) =>
    '<w:sdt><w:sdtContent>$content</w:sdtContent></w:sdt>';
