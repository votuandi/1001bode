import 'dart:math';

import 'package:shuffler/shuffler.dart';

/// Option texts of one question, kept beside the shuffler input so tests can
/// check that the answer key points at the right *content*, not just an index.
class ExamFixture {
  ExamFixture(this.examSet, this.optionTexts);

  final ShuffleExamSet examSet;

  /// optionTexts[q][j]: content of original option j of question q.
  final List<List<String>> optionTexts;

  String correctText(int question) =>
      optionTexts[question][examSet.questions[question].correctIndex];
}

/// A random exam set built from a fixed [seed] (test data only; the shuffler
/// itself never uses `dart:math` Random).
ExamFixture randomExam(
  int seed, {
  int minQuestions = 1,
  int maxQuestions = 60,
  double keepPositionRate = 0.1,
  double lockOptionRate = 0.1,
}) {
  final rng = Random(seed);
  final n = minQuestions + rng.nextInt(maxQuestions - minQuestions + 1);
  final questions = <ShuffleQuestion>[];
  final texts = <List<String>>[];
  for (var q = 0; q < n; q++) {
    // Some questions repeat an option text, so content checks are not
    // satisfied by accident.
    final duplicate = rng.nextDouble() < 0.1;
    texts.add([
      for (var j = 0; j < 4; j++) duplicate && j == 3 ? 'q$q-o0' : 'q$q-o$j',
    ]);
    // Correct option is never the duplicated one, so its text is unique.
    questions.add(
      ShuffleQuestion(
        correctIndex: rng.nextInt(duplicate ? 3 : 4),
        keepPosition: rng.nextDouble() < keepPositionRate,
        lockOptionOrder: rng.nextDouble() < lockOptionRate,
      ),
    );
  }
  return ExamFixture(ShuffleExamSet(questions), texts);
}

/// A plain exam set: [n] questions, correct answers cycling A–D.
ShuffleExamSet plainExam(int n) => ShuffleExamSet([
  for (var q = 0; q < n; q++) ShuffleQuestion(correctIndex: q % 4),
]);

/// Longest run of equal letters in [key].
int longestRun(List<int> key) {
  var best = 0;
  var run = 0;
  for (var i = 0; i < key.length; i++) {
    run = i > 0 && key[i] == key[i - 1] ? run + 1 : 1;
    if (run > best) best = run;
  }
  return best;
}

/// How many times each letter A–D is the correct answer in [key].
List<int> letterCounts(List<int> key) {
  final counts = [0, 0, 0, 0];
  for (final letter in key) {
    counts[letter]++;
  }
  return counts;
}
