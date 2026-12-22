import 'dart:io';

import 'package:bode1001/data/question_images.dart';
import 'package:bode1001/domain/paste_parser.dart';
import 'package:bode1001/features/word_import/word_import_service.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../support/test_database.dart';
import '../support/word_mock_corpus.dart';

void main() {
  test(
    'measurement rejects wrong text, answer, order, counts and image order',
    () {
      for (final field in [
        'content',
        'options',
        'correct',
        'number',
        'images',
        'count',
      ]) {
        final corpus = readWordExpectations();
        final files = (corpus['files'] as List<dynamic>)
            .cast<Map<String, dynamic>>();
        final basic =
            (corpus['questionSets'] as Map<String, dynamic>)['basic']
                as List<dynamic>;
        final first = basic.first as Map<String, dynamic>;
        switch (field) {
          case 'content':
            first['content'] = 'Nội dung sai nhưng vẫn hợp lệ';
          case 'options':
            first['options'] = ['Huế', 'Hà Nội', 'Đà Nẵng', 'Cần Thơ'];
          case 'correct':
            first['correct'] = 3;
          case 'number':
            first['number'] = 999;
          case 'images':
            final sample = files.singleWhere(
              (f) => f['file'] == '13-images.docx',
            );
            final q =
                (sample['questions'] as List<dynamic>).first
                    as Map<String, dynamic>;
            (q['images'] as List<dynamic>)[0] = ['blue.png', 'red.png'];
          case 'count':
            basic.removeLast();
        }
        final report = evaluateWordMockCorpus(expectations: corpus);
        expect(report['passed'], isFalse, reason: field);
        expect(
          report['correctWithoutEdits'],
          lessThan(report['originalValidQuestions'] as int),
          reason: field,
        );
      }
    },
  );

  test(
    'US-38: real parser matches the independent synthetic corpus oracle',
    () {
      final report = evaluateWordMockCorpus();
      expect(report['validFiles'], 15);
      expect(report['originalValidQuestions'], 52);
      expect(report['correctWithoutEdits'], 52);
      expect(report['accuracyPercent'], 100);
      expect(report['safetyQuestionsExcluded'], 10);
      expect(report['errorFilesExcluded'], 4);
      expect(report['passed'], isTrue, reason: '${report['files']}');
    },
  );

  test('US-38-AC3: corpus images survive the real import service in the right slots', () async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final directory = await Directory.systemTemp.createTemp('word-corpus-');
    addTearDown(() => directory.delete(recursive: true));
    final store = QuestionImageStore(db, baseDirectory: () async => directory);
    final corpus = readWordExpectations();
    final sample = (corpus['files'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .singleWhere((s) => s['file'] == '13-images.docx');
    final oracle = expectedQuestions(corpus, sample);
    final questions = await WordImportService(store)
        .read(XFile('$wordMockRoot/13-images.docx'));
    expect(questions.length, oracle.length);
    for (var i = 0; i < oracle.length; i++) {
      final q = questions[i];
      expect(q.isValid, isTrue);
      final images = oracle[i]['images'] as List<dynamic>;
      final slots = [q.draft.imagePath, ...q.draft.optionImages];
      for (var slot = 0; slot < 5; slot++) {
        final expected = images[slot] as List<dynamic>;
        if (expected.isEmpty) {
          expect(slots[slot], isNull);
          continue;
        }
        final file = await store.resolve(slots[slot]!);
        final decoded = img.decodeJpg(await file.readAsBytes())!;
        expect(decoded.width, 20);
        expect(decoded.height, 20 * expected.length);
        for (var picture = 0; picture < expected.length; picture++) {
          final pixel = decoded.getPixel(10, 10 + 20 * picture);
          expect(
            pixel.r,
            expected[picture] == 'red.png' ? greaterThan(200) : lessThan(50),
          );
          expect(
            pixel.b,
            expected[picture] == 'blue.png' ? greaterThan(200) : lessThan(50),
          );
          expect(pixel.g, lessThan(50));
        }
      }
    }
  });

  test(
    'US-38-AC4: unreadable raster corpus stays blocked after answer edits',
    () async {
      final db = openTestDatabase();
      addTearDown(db.close);
      final directory = await Directory.systemTemp.createTemp(
        'word-corpus-bad-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final store = QuestionImageStore(
        db,
        baseDirectory: () async => directory,
      );
      final result = await WordImportService(store)
          .read(XFile('$wordMockRoot/17-unreadable-raster.docx'));
      expect(result.length, 1);
      final q = result.single;
      expect(q.draft.correctIndex, 0);
      expect(q.draft.imagePath, isNull);
      expect(q.problems.map((p) => p.kind), [
        PasteProblemKind.unsupportedImage,
      ]);
      expect(q.isValid, isFalse);
      expect(q.edited(q.draft.withCorrect(1)).isValid, isFalse);
    },
  );
}
