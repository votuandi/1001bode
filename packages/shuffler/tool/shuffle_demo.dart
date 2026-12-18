// Prints the answer keys of a shuffled demo exam (US-16 user journey):
//
//   dart run tool/shuffle_demo.dart --questions 40 --variants 8 [--seed 1]
//
// The same --seed prints the same output.
import 'dart:io';

import 'package:shuffler/shuffler.dart';

void main(List<String> args) {
  final options = <String, int>{'questions': 40, 'variants': 8, 'seed': 0};
  for (var i = 0; i < args.length; i++) {
    final name = args[i].startsWith('--') ? args[i].substring(2) : null;
    final value = i + 1 < args.length ? int.tryParse(args[i + 1]) : null;
    if (name == null || !options.containsKey(name) || value == null) {
      stderr.writeln(
        'Usage: dart run tool/shuffle_demo.dart '
        '[--questions N] [--variants N] [--seed N]',
      );
      exitCode = 64;
      return;
    }
    options[name] = value;
    i++;
  }
  stdout.write(
    renderDemo(
      questions: options['questions']!,
      variants: options['variants']!,
      seed: options['seed']!,
    ),
  );
}

/// The demo report: answer key per variant, A/B/C/D counts per variant and
/// the highest similarity between two variants.
String renderDemo({
  required int questions,
  required int variants,
  required int seed,
}) {
  // A fixed exam: correct answers cycle A–D, so any balance in the keys
  // comes from the shuffler.
  final exam = ShuffleExamSet([
    for (var q = 0; q < questions; q++) ShuffleQuestion(correctIndex: q % 4),
  ]);
  final result = generateVariants(exam, variants, 101, baseSeed: seed);
  const letters = 'ABCD';
  final out = StringBuffer()
    ..writeln('$questions câu, $variants mã đề, seed $seed')
    ..writeln()
    ..writeln('Mã   Đáp án');
  for (final v in result.variants) {
    out.writeln('${v.code}  ${v.answerKey.map((l) => letters[l]).join()}');
  }
  out
    ..writeln()
    ..writeln('Mã   A   B   C   D');
  for (final v in result.variants) {
    final counts = [0, 0, 0, 0];
    for (final l in v.answerKey) {
      counts[l]++;
    }
    out.writeln('${v.code}  ${counts.map((c) => '$c'.padLeft(2)).join('  ')}');
  }
  var maxSimilarity = 0.0;
  for (var a = 0; a < result.variants.length; a++) {
    for (var b = a + 1; b < result.variants.length; b++) {
      final s = similarity(result.variants[a], result.variants[b]);
      if (s > maxSimilarity) maxSimilarity = s;
    }
  }
  out
    ..writeln()
    ..writeln('Trùng lớn nhất giữa hai mã: ${_percent(maxSimilarity)}');
  for (final w in result.warnings) {
    out.writeln(
      'Cảnh báo ${w.code.id}: mã ${w.variantCodes.join(', ')} '
      '(trùng tới ${_percent(w.maxSimilarity)})',
    );
  }
  return out.toString();
}

String _percent(double share) => '${(share * 100).toStringAsFixed(1)}%';
