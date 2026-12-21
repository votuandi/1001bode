import 'dart:convert';
import 'dart:io';

import 'package:bode1001/data/question_images.dart';
import 'package:bode1001/domain/paste_parser.dart';
import 'package:bode1001/features/word_import/word_import_service.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../support/docx_fixture.dart';
import '../../support/test_database.dart';

void main() {
  test('US-38-AC3: multiple pictures in one field keep their order', () async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final dir = await Directory.systemTemp.createTemp('word-images-');
    addTearDown(() => dir.delete(recursive: true));
    final store = QuestionImageStore(db, baseDirectory: () async => dir);
    const drawings =
        '<w:r><w:drawing><a:blip r:embed="red"/></w:drawing></w:r>'
        '<w:r><w:drawing><a:blip r:embed="blue"/></w:drawing></w:r>';
    final bytes = docxFixture(
      wordQuestion(correct: 1, properties: '<w:b/>').replaceFirst(
        'Nội dung 1</w:t></w:r>',
        'Nội dung 1</w:t></w:r>$drawings',
      ),
      parts: {
        'word/_rels/document.xml.rels': utf8.encode(
          '<Relationships>'
          '<Relationship Id="red" Target="media/red.png"/>'
          '<Relationship Id="blue" Target="media/blue.png"/></Relationships>',
        ),
        'word/media/red.png': img.encodePng(
          img.Image(width: 20, height: 20)..clear(img.ColorRgb8(255, 0, 0)),
        ),
        'word/media/blue.png': img.encodePng(
          img.Image(width: 20, height: 20)..clear(img.ColorRgb8(0, 0, 255)),
        ),
      },
    );
    final questions = await WordImportService(store)
        .read(XFile.fromData(bytes, path: 'de.docx'));
    expect(questions.single.isValid, isTrue);
    final file = await store.resolve(questions.single.draft.imagePath!);
    final composite = img.decodeJpg(await file.readAsBytes())!;
    expect(composite.width, 20);
    expect(composite.height, 40);
    expect(composite.getPixel(10, 5).r, greaterThan(200));
    expect(composite.getPixel(10, 35).b, greaterThan(200));
    await store.deleteUnused(questions.single.draft.imagePaths);
    expect(await file.exists(), isFalse);
  });

  test('unreadable or externally linked pictures remain excluded after editing', () async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final dir = await Directory.systemTemp.createTemp('word-bad-image-');
    addTearDown(() => dir.delete(recursive: true));
    final store = QuestionImageStore(db, baseDirectory: () async => dir);
    for (final external in [false, true]) {
      const drawing =
          '<w:r><w:drawing><a:blip r:embed="bad"/></w:drawing></w:r>';
      final bytes = docxFixture(
        wordQuestion().replaceFirst('</w:p>', '$drawing</w:p>'),
        parts: {
          'word/_rels/document.xml.rels': utf8.encode(
            '<Relationships><Relationship Id="bad" '
            'Target="${external ? 'https://example.invalid/private.png' : 'media/bad.png'}" '
            '${external ? 'TargetMode="External"' : ''}/></Relationships>',
          ),
          if (!external) 'word/media/bad.png': [0, 1, 2, 3],
        },
      );
      final questions = await WordImportService(store)
          .read(XFile.fromData(bytes, path: 'de.docx'));
      final q = questions.single;
      expect(
        q.readProblems.map((p) => p.kind),
        contains(PasteProblemKind.unsupportedImage),
      );
      expect(q.edited(q.draft.withCorrect(0)).isValid, isFalse);
    }
  });
}
