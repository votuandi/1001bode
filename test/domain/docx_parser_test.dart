import 'dart:convert';

import 'package:bode1001/domain/docx_parser.dart';
import 'package:bode1001/domain/paste_parser.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/docx_fixture.dart';

void main() {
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
          wordParagraph('Câu 1. Chọn đáp án') +
          '<w:tbl><w:tr>' +
          [
            for (final s in ['A. Một', '*B. Hai', 'C. Ba', 'D. Bốn'])
              '<w:tc>${wordParagraph(s)}</w:tc>',
          ].join() +
          '</w:tr></w:tbl>';
      final q = parseDocx(docxFixture(body)).questions.single;
      expect(q.draft.options, ['Một', 'Hai', 'Ba', 'Bốn']);
      expect(q.draft.correctIndex, 1);
    });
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
    expect(result.images[draft.imagePath], [1, 2, 3]);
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
