import 'dart:convert';
import 'dart:io';

import 'package:bode1001/domain/docx_parser.dart';

const wordMockRoot = 'test/fixtures/word/mock';

Map<String, dynamic> readWordExpectations() =>
    jsonDecode(File('$wordMockRoot/expected.json').readAsStringSync())
        as Map<String, dynamic>;

List<Map<String, dynamic>> expectedQuestions(
  Map<String, dynamic> corpus,
  Map<String, dynamic> sample,
) => [
  for (final q
      in (sample['questions'] ??
              (corpus['questionSets']
                  as Map<String, dynamic>)[sample['questionSet']])
          as List<dynamic>)
    q as Map<String, dynamic>,
];

/// Compare every field with an independently authored oracle, not isValid alone.
/// Does not modify the draft or infer the expected answer from input OOXML.
Map<String, dynamic> evaluateWordMockCorpus({
  Map<String, dynamic>? expectations,
}) {
  final corpus = expectations ?? readWordExpectations();
  final results = <Map<String, dynamic>>[];
  var assertions = 0;
  var original = 0;
  var correct = 0;
  var validFiles = 0;
  var safetyQuestions = 0;
  var errorFiles = 0;
  for (final item in corpus['files'] as List<dynamic>) {
    final sample = item as Map<String, dynamic>;
    if (sample['stage'] == 'service') continue;
    final name = sample['file'] as String;
    final mismatches = <String>[];
    final assertionsBefore = assertions;
    var originalInFile = 0;
    var matchedInFile = 0;
    void check(String field, Object? actual, Object? expected) {
      assertions++;
      if (jsonEncode(actual) != jsonEncode(expected)) mismatches.add(field);
    }

    final expectedFailure = sample['failure'];
    DocxDocument? document;
    String? failure;
    try {
      document = parseDocx(
        File('$wordMockRoot/$name').readAsBytesSync(),
        fileName: name,
      );
    } on DocxException catch (error) {
      failure = error.failure.name;
    }
    check('failure', failure, expectedFailure);
    if (expectedFailure != null) {
      errorFiles++;
    } else {
      final expected = expectedQuestions(corpus, sample);
      originalInFile = expected.length;
      check('questionCount', document?.questions.length, expected.length);
      final valid = sample['category'] == 'valid';
      if (valid) {
        validFiles++;
        original += expected.length;
      } else {
        safetyQuestions += expected.length;
      }
      var matched = 0;
      for (var i = 0; i < expected.length; i++) {
        if (document == null || i >= document.questions.length) {
          mismatches.add('question[$i].missing');
          continue;
        }
        final q = document.questions[i];
        final draft = q.draft;
        final before = mismatches.length;
        final oracle = expected[i];
        check('question[$i].number', q.number, oracle['number']);
        check('question[$i].content', draft.content, oracle['content']);
        check('question[$i].options', draft.options, oracle['options']);
        check('question[$i].correct', draft.correctIndex, oracle['correct']);
        check('question[$i].problems', [
          for (final p in q.problems)
            '${p.kind.name}${p.option == null ? '' : ':${p.option}'}',
        ], oracle['problems'] ?? <String>[]);
        check('question[$i].valid', q.isValid, valid);
        if (!valid &&
            q.readProblems.any(
              (p) =>
                  p.kind.name == 'unsupportedEquation' ||
                  p.kind.name == 'unsupportedImage',
            )) {
          check(
            'question[$i].blockedAfterAnswerEdit',
            q.edited(draft.withCorrect(0)).isValid,
            false,
          );
        }
        final imageOracle =
            oracle['images'] as List<dynamic>? ?? List.filled(5, <String>[]);
        final paths = [draft.imagePath, ...draft.optionImages];
        for (var slot = 0; slot < 5; slot++) {
          check(
            'question[$i].images[$slot]',
            [
              for (final bytes in document.images[paths[slot]] ?? <List<int>>[])
                base64Encode(bytes),
            ],
            [
              for (final image in imageOracle[slot] as List<dynamic>)
                base64Encode(File('$wordMockRoot/$image').readAsBytesSync()),
            ],
          );
        }
        if (before == mismatches.length) matched++;
      }
      // Missing/extra questions invalidate this file's numerator: no silent
      // omissions/duplicates can hide behind an otherwise correct question.
      if (valid && document?.questions.length == expected.length) {
        correct += matched;
        matchedInFile = matched;
      }
    }
    results.add({
      'file': name,
      'category': sample['category'],
      'originalQuestions': originalInFile,
      if (sample['category'] == 'valid') 'correctWithoutEdits': matchedInFile,
      'fieldAssertions': assertions - assertionsBefore,
      'mismatches': mismatches,
    });
  }
  return {
    'syntheticOnly': true,
    'teacherSources': 0,
    'totalFixtureFiles': (corpus['files'] as List<dynamic>).length,
    'serviceFilesExcluded': (corpus['files'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .where((s) => s['stage'] == 'service')
        .length,
    'validFiles': validFiles,
    'originalValidQuestions': original,
    'correctWithoutEdits': correct,
    'accuracyPercent': original == 0 ? 0 : 100 * correct / original,
    'safetyQuestionsExcluded': safetyQuestions,
    'errorFilesExcluded': errorFiles,
    'fieldAssertions': assertions,
    'passed': results.every((r) => (r['mismatches'] as List<dynamic>).isEmpty),
    'files': results,
  };
}
