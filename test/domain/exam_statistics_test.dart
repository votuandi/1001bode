import 'package:bode1001/domain/exam_statistics.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:flutter_test/flutter_test.dart';

const variants = [
  Variant(
    id: 'a',
    examSetId: 'set',
    code: 101,
    seed: 0,
    questionOrder: [0, 1],
    optionOrders: [
      [0, 1, 2, 3],
      [0, 1, 2, 3],
    ],
    answerKey: [0, 1],
    contentHash: 'a',
  ),
  Variant(
    id: 'b',
    examSetId: 'set',
    code: 102,
    seed: 0,
    questionOrder: [1, 0],
    optionOrders: [
      [2, 0, 3, 1],
      [3, 2, 0, 1],
    ],
    answerKey: [3, 2],
    contentHash: 'b',
  ),
];

Submission sheet(
  String id,
  double score,
  List<SheetAnswer> answers, {
  SubmissionStatus status = SubmissionStatus.auto,
  List<SheetAnswer>? manual,
}) => Submission(
  id: '$id-$score',
  variantId: id,
  rawMarks: const [],
  score: score,
  status: status,
  scannedAt: DateTime(2026),
  machineAnswers: answers,
  manualAnswers: manual,
);

void main() {
  const a = SheetAnswer(choice: 0),
      b = SheetAnswer(choice: 1),
      c = SheetAnswer(choice: 2),
      d = SheetAnswer(choice: 3);
  test('US-42-AC1 joins both permutations, counts blanks and ranks original questions', () {
    final stats = ExamStatistics.compute(
      const {0, 1},
      variants,
      [
        sheet('a', 5, [c, b]),
        sheet('b', 5, [d, b]),
        sheet('b', 5, [const SheetAnswer(), c]),
      ],
    );
    expect(stats.questions[0].correct, 1);
    expect(stats.questions[0].choices, [1, 0, 2, 0]);
    expect(stats.questions[0].commonWrong, 2);
    expect(stats.questions[1].correct, 2);
    expect(stats.questions[1].choices, [0, 2, 0, 0]);
    expect(stats.questions[1].commonWrong, isNull);
    expect(stats.hardest.first.position, 0);
  });
  test('US-42-AC2 uses edited answers and excludes pending scores from all aggregates', () {
    final stats = ExamStatistics.compute(
      const {0, 1},
      variants,
      [
        sheet('a', 10, [a, b], status: SubmissionStatus.needsReview),
        sheet('b', 10, [a, b], status: SubmissionStatus.edited, manual: [d, c]),
        sheet('b', 0, [const SheetAnswer(multiple: true), const SheetAnswer()]),
      ],
    );
    expect(stats.review, 1);
    expect(stats.count, 2);
    expect(stats.distribution, {0: 1, 10: 1});
    expect(stats.averages, {102: 5});
    expect(stats.questions[0].choices, [1, 0, 0, 0]);
    expect(stats.questions[1].correct, 1);
  });
  test('No fabricated percentage for missing answers', () {
    final stats = ExamStatistics.compute(
      const {0, 1},
      variants,
      [sheet('a', 5, [])],
    );
    expect(stats.count, 0);
    expect(stats.incomplete, 1);
    expect(stats.hardest, isEmpty);
  });
  test('US-42-R1 cannot use a short variant for a larger original set', () {
    final stats = ExamStatistics.compute(
      const {0, 1, 2},
      variants,
      [
        sheet('a', 10, [a, b]),
      ],
    );
    expect(stats.incomplete, 1);
    expect(stats.count, 0);
    expect(stats.questions, isEmpty);
  });
  for (final (name, order, options, first) in [
    ('duplicate question', [0, 0], [0, 1, 2, 3], a),
    ('unknown position', [0, 2], [0, 1, 2, 3], a),
    ('missing D', [0, 1], [0, 1, 2], d),
    ('duplicate option', [0, 1], [0, 1, 1, 3], b),
    ('out of range option', [0, 1], [0, 1, 2, 4], d),
  ]) {
    test('US-42-R1 excludes the whole sheet for $name', () {
      final broken = Variant(
        id: 'bad',
        examSetId: 'set',
        code: 103,
        seed: 0,
        questionOrder: order,
        optionOrders: [
          options,
          [0, 1, 2, 3],
        ],
        answerKey: [0, 1],
        contentHash: 'bad',
      );
      final stats = ExamStatistics.compute(
        const {0, 1},
        [...variants, broken],
        [
          sheet('bad', 10, [first, b]),
          sheet('a', 5, [a, c]),
        ],
      );
      expect(stats.incomplete, 1);
      expect(stats.count, 1);
      expect(stats.averages, {101: 5});
      expect(stats.distribution, {5: 1});
      expect(stats.questions.map((q) => q.correct), [1, 0]);
    });
  }
}
