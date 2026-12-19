import 'package:bode1001/domain/results.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:flutter_test/flutter_test.dart';

GradedSubmission _sheet(
  String id, {
  String? student,
  int code = 101,
  double? score,
  SubmissionStatus status = SubmissionStatus.auto,
  int minute = 0,
}) => GradedSubmission(
  submission: Submission(
    id: id,
    variantId: 'v$code',
    studentCode: student,
    rawMarks: const [],
    score: score,
    status: status,
    scannedAt: DateTime(2026, 12, 19, 14, minute),
  ),
  variantCode: code,
);

void main() {
  final sheets = [
    _sheet('a', student: '012345', code: 102, score: 8.5, minute: 32),
    _sheet(
      'b',
      student: '012347',
      code: 104,
      score: 6,
      status: SubmissionStatus.needsReview,
      minute: 35,
    ),
    _sheet(
      'c',
      student: '012339',
      score: 7.5,
      status: SubmissionStatus.edited,
      minute: 31,
    ),
    _sheet('d', student: '012341', code: 102, score: 3.5, minute: 28),
    _sheet('e', code: 103, score: 10, minute: 30),
  ];

  group('ResultSummary', () {
    test('counts, average, highest, lowest and sheets to review', () {
      final s = ResultSummary.of(sheets);
      expect(s.count, 5);
      expect(s.average, closeTo(7.1, 1e-9));
      expect(s.highest, 10);
      expect(s.lowest, 3.5);
      expect(s.reviewCount, 1);
    });

    test('empty list has no scores', () {
      final s = ResultSummary.of(const []);
      expect(s.count, 0);
      expect(s.average, isNull);
      expect(s.highest, isNull);
      expect(s.lowest, isNull);
    });

    test('sheets without a score count but do not move the scores', () {
      final s = ResultSummary.of([
        ...sheets,
        _sheet('f', status: SubmissionStatus.needsReview),
      ]);
      expect(s.count, 6);
      expect(s.average, closeTo(7.1, 1e-9));
      expect(s.reviewCount, 2);
    });

    test('average shows one decimal with a comma', () {
      expect(formatAverage(7.15), '7,2');
      expect(formatAverage(7), '7');
      expect(formatAverage(6.96), '7');
    });
  });

  group('ResultQuery', () {
    List<String> ids(ResultQuery q) => [for (final s in q.apply(sheets)) s.id];

    test('default: newest scan first', () {
      expect(ids(const ResultQuery()), ['b', 'a', 'c', 'e', 'd']);
    });

    test('sort by student number, sheets without one last', () {
      expect(ids(const ResultQuery(sort: ResultSort.studentCode)), [
        'c',
        'd',
        'a',
        'b',
        'e',
      ]);
    });

    test('sort by score both ways, sheets without a score last', () {
      final all = [...sheets, _sheet('f', minute: 40)];
      List<String> sorted(ResultSort sort) => [
        for (final s in ResultQuery(sort: sort).apply(all)) s.id,
      ];
      expect(sorted(ResultSort.scoreHigh), ['e', 'a', 'c', 'b', 'd', 'f']);
      expect(sorted(ResultSort.scoreLow), ['d', 'b', 'c', 'a', 'e', 'f']);
    });

    test('filter by status', () {
      expect(ids(const ResultQuery(status: SubmissionStatus.needsReview)), [
        'b',
      ]);
    });

    test('filter by variant code', () {
      expect(ids(const ResultQuery(variantCode: 102)), ['a', 'd']);
    });

    test('search keeps student numbers containing the text', () {
      expect(ids(const ResultQuery(search: '2345')), ['a']);
      expect(ids(const ResultQuery(search: ' 0123 ')), ['b', 'a', 'c', 'd']);
    });

    test('filters combine', () {
      expect(
        ids(
          const ResultQuery(
            variantCode: 102,
            search: '01234',
            sort: ResultSort.scoreLow,
          ),
        ),
        ['d', 'a'],
      );
    });

    test('codes of the sheets, ascending and once each', () {
      expect(variantCodesOf(sheets), [101, 102, 103, 104]);
    });
  });
}
