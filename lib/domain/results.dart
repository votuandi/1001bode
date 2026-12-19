import 'scoring.dart';
import 'submission.dart';

/// A graded sheet with the code of its variant, for the results list (C04).
class GradedSubmission {
  const GradedSubmission({required this.submission, required this.variantCode});

  final Submission submission;
  final int variantCode;

  String get id => submission.id;
}

/// Totals over the graded sheets of an exam set (US-26).
class ResultSummary {
  const ResultSummary({
    required this.count,
    required this.reviewCount,
    this.average,
    this.highest,
    this.lowest,
  });

  /// Sheets without a score (not graded yet) count as sheets and as sheets
  /// to review when marked so, but never move the scores.
  factory ResultSummary.of(Iterable<GradedSubmission> sheets) {
    var count = 0;
    var review = 0;
    var scored = 0;
    var sum = 0.0;
    double? highest;
    double? lowest;
    for (final sheet in sheets) {
      count++;
      if (sheet.submission.status == SubmissionStatus.needsReview) review++;
      final score = sheet.submission.score;
      if (score == null) continue;
      scored++;
      sum += score;
      if (highest == null || score > highest) highest = score;
      if (lowest == null || score < lowest) lowest = score;
    }
    return ResultSummary(
      count: count,
      reviewCount: review,
      average: scored == 0 ? null : sum / scored,
      highest: highest,
      lowest: lowest,
    );
  }

  final int count;
  final int reviewCount;
  final double? average;
  final double? highest;
  final double? lowest;
}

/// The average for display: one decimal, decimal comma ("7,2", "7").
String formatAverage(double value) =>
    formatScore(double.parse(value.toStringAsFixed(1)));

/// Orders of the results list (DS-07 sort menu).
enum ResultSort { newest, studentCode, scoreHigh, scoreLow }

/// What the results list shows: filters, search and order.
class ResultQuery {
  const ResultQuery({
    this.variantCode,
    this.status,
    this.search = '',
    this.sort = ResultSort.newest,
  });

  /// Only sheets of this variant; all when null.
  final int? variantCode;

  /// Only sheets with this status; all when null.
  final SubmissionStatus? status;

  /// Only sheets whose student number contains this text.
  final String search;
  final ResultSort sort;

  ResultQuery copyWith({
    int? Function()? variantCode,
    SubmissionStatus? Function()? status,
    String? search,
    ResultSort? sort,
  }) => ResultQuery(
    variantCode: variantCode == null ? this.variantCode : variantCode(),
    status: status == null ? this.status : status(),
    search: search ?? this.search,
    sort: sort ?? this.sort,
  );

  /// The sheets to show, in order. Runs once per change, not per row, so a
  /// list of 500 sheets scrolls without work in between (US-26-AC2).
  List<GradedSubmission> apply(Iterable<GradedSubmission> sheets) {
    final text = search.trim();
    final shown = [
      for (final sheet in sheets)
        if ((variantCode == null || sheet.variantCode == variantCode) &&
            (status == null || sheet.submission.status == status) &&
            (text.isEmpty ||
                (sheet.submission.studentCode?.contains(text) ?? false)))
          sheet,
    ];
    shown.sort(_compare);
    return shown;
  }

  int _compare(GradedSubmission a, GradedSubmission b) {
    final first = switch (sort) {
      ResultSort.newest => 0,
      ResultSort.studentCode => _lastWhenNull(
        a.submission.studentCode,
        b.submission.studentCode,
        (x, y) => x.compareTo(y),
      ),
      ResultSort.scoreHigh => _lastWhenNull(
        a.submission.score,
        b.submission.score,
        (x, y) => y.compareTo(x),
      ),
      ResultSort.scoreLow => _lastWhenNull(
        a.submission.score,
        b.submission.score,
        (x, y) => x.compareTo(y),
      ),
    };
    if (first != 0) return first;
    final time = b.submission.scannedAt.compareTo(a.submission.scannedAt);
    return time != 0 ? time : a.id.compareTo(b.id);
  }

  static int _lastWhenNull<T>(T? a, T? b, int Function(T, T) compare) {
    if (a == null) return b == null ? 0 : 1;
    if (b == null) return -1;
    return compare(a, b);
  }
}

/// Codes of the variants that have sheets, ascending, each once.
List<int> variantCodesOf(Iterable<GradedSubmission> sheets) =>
    {for (final s in sheets) s.variantCode}.toList()..sort();
