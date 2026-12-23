import 'submission.dart';
import 'variant.dart';

/// All indexes here refer to the authored question and options.
class QuestionStatistics {
  QuestionStatistics._(this.position);
  final int position;
  int _correct = 0;
  int get correct => _correct;
  final _choices = List.filled(4, 0);
  List<int> get choices => List.unmodifiable(_choices);
  final _wrong = List.filled(4, 0);

  /// Break ties in A–D order. Blanks and multiple marks have no single choice.
  int? get commonWrong {
    int? best;
    for (var i = 0; i < _wrong.length; i++) {
      if (_wrong[i] > (best == null ? 0 : _wrong[best])) best = i;
    }
    return best;
  }
}

// Validate restored mappings once per variant, before counting any sheet.
bool _isPermutation(List<int> order, Set<int> expected) =>
    order.length == expected.length && order.toSet().containsAll(expected);

bool _validVariant(Variant v, Set<int> positions) =>
    _isPermutation(v.questionOrder, positions) &&
    v.optionOrders.length == positions.length &&
    v.optionOrders.every((row) => _isPermutation(row, const {0, 1, 2, 3})) &&
    v.answerKey.length == positions.length &&
    v.answerKey.every((key) => key == scoreAllAnswer || (key >= 0 && key < 4));

class ExamStatistics {
  ExamStatistics._(
    this.count,
    this.review,
    this.incomplete,
    this.questions,
    this.distribution,
    this.averages,
  );
  final int count;
  final int review;
  final int incomplete;
  final List<QuestionStatistics> questions;
  final Map<double, int> distribution;
  final Map<int, double> averages;

  Iterable<QuestionStatistics> get hardest =>
      ([...questions]..sort((a, b) {
            final order = a.correct.compareTo(b.correct);
            return order == 0 ? a.position.compareTo(b.position) : order;
          }))
          .take(5);

  factory ExamStatistics.compute(
    Set<int> originalPositions,
    List<Variant> variants,
    Iterable<Submission> sheets,
  ) {
    final byId = {
      for (final v in variants)
        if (_validVariant(v, originalPositions)) v.id: v,
    };
    final totals = <int, ({double sum, int count})>{};
    final scores = <double, int>{};
    final questions = <int, QuestionStatistics>{};
    var count = 0, review = 0, incomplete = 0;
    for (final sheet in sheets) {
      if (sheet.status == SubmissionStatus.needsReview) {
        review++;
        continue;
      }
      final v = byId[sheet.variantId];
      final answers = sheet.answers;
      final score = sheet.score;
      if (v == null ||
          score == null ||
          answers.isEmpty ||
          answers.length != originalPositions.length ||
          answers.any(
            (answer) =>
                answer.choice != null &&
                (answer.choice! < 0 || answer.choice! >= 4),
          )) {
        incomplete++;
        continue;
      }
      count++;
      scores.update(score, (n) => n + 1, ifAbsent: () => 1);
      final total = totals[v.code] ?? (sum: 0.0, count: 0);
      totals[v.code] = (sum: total.sum + score, count: total.count + 1);
      for (final (i, answer) in answers.indexed) {
        final position = v.questionOrder[i];
        final q = questions.putIfAbsent(
          position,
          () => QuestionStatistics._(position),
        );
        final choice = answer.multiple || answer.needsReview
            ? null
            : answer.choice;
        final correct =
            v.answerKey[i] == scoreAllAnswer || choice == v.answerKey[i];
        if (correct) q._correct++;
        if (choice != null) {
          final original = v.optionOrders[i][choice];
          q._choices[original]++;
          if (!correct) q._wrong[original]++;
        }
      }
    }
    return ExamStatistics._(
      count,
      review,
      incomplete,
      List.unmodifiable(
        questions.values.toList()
          ..sort((a, b) => a.position.compareTo(b.position)),
      ),
      Map.unmodifiable({
        for (final score in scores.keys.toList()..sort()) score: scores[score]!,
      }),
      Map.unmodifiable({
        for (final code in totals.keys.toList()..sort())
          code: totals[code]!.sum / totals[code]!.count,
      }),
    );
  }
}
