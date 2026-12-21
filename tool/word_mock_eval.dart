import 'dart:convert';
import 'dart:io';

import '../test/support/word_mock_corpus.dart';

void main(List<String> args) {
  final result = evaluateWordMockCorpus();
  if (args.length == 1) {
    File(args.single)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(result)}\n',
      );
  }
  stdout.writeln(
    'Synthetic DOCX: ${result['validFiles']} valid files; '
    '${result['correctWithoutEdits']}/${result['originalValidQuestions']} '
    'questions correct without edits (${result['accuracyPercent']}%); '
    '${result['fieldAssertions']} field assertions; '
    '${result['safetyQuestionsExcluded']} safety questions and '
    '${result['errorFilesExcluded']} file errors excluded; passed=${result['passed']}. '
    'Teacher sources=0; US-38-AC1 remains blocked.',
  );
  if (result['passed'] != true) {
    for (final file in result['files'] as List<Map<String, dynamic>>) {
      if ((file['mismatches'] as List<dynamic>).isNotEmpty) {
        stdout.writeln(file);
      }
    }
    exitCode = 1;
  }
}
