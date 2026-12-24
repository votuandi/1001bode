import 'package:bode1001/domain/exam_parts.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_list.dart';
import 'package:bode1001/features/exam_set/exam_set_form_logic.dart';
import 'package:flutter_test/flutter_test.dart';

QuestionWithOptions _question(int position, QuestionType type, {String? text}) {
  final id = 'q$position';
  return QuestionWithOptions(
    Question(
      id: id,
      examSetId: 'e',
      position: position,
      type: type,
      content: text ?? 'Câu',
      lockOptionOrder: false,
      shortAnswers: type == QuestionType.shortAnswer ? ['1'] : const [],
    ),
    [
      if (type != QuestionType.shortAnswer)
        for (var i = 0; i < 4; i++)
          AnswerOption(
            id: '$id-$i',
            questionId: id,
            originalIndex: i,
            content: '$i',
            isCorrect: i == 0,
          ),
    ],
  );
}

ExamSet _set({
  SheetPartCounts? counts = const SheetPartCounts(
    multipleChoice: 2,
    trueFalse: 1,
    shortAnswer: 1,
  ),
}) => ExamSet(
  id: 'e',
  shortId: 'ABCDEF',
  title: 'Đề',
  maxScore: 2,
  roundingStep: 0.25,
  status: ExamSetStatus.draft,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  questionCount: counts?.total,
  kind: ExamSetKind.threeParts,
  partPoints: const PartPoints(part1: 0.25, part2: 1, part3: 0.5),
  partCounts: counts,
);

void main() {
  test('US-58-AC1 the usual structure of every subject is worth 10', () {
    final math = suggestedPartStructure(math: true);
    expect(math.counts.toString(), '12/4/6');
    expect(math.points, const PartPoints(part1: 0.25, part2: 1, part3: 0.5));
    final other = suggestedPartStructure(math: false);
    expect(other.counts.toString(), '18/4/6');
    expect(other.points, const PartPoints(part1: 0.25, part2: 1, part3: 0.25));
    for (final s in [math, other]) {
      expect(s.points.maxScore(s.counts), 10);
    }
    // No floating-point noise: 3 × 0.1 is 0.3.
    expect(
      const PartPoints(
        part1: 0.1,
        part2: 0,
        part3: 0,
      ).maxScore(const SheetPartCounts(multipleChoice: 3)),
      0.3,
    );
  });

  test('US-58-AC2 counts go from 0 to what the sheet holds', () {
    for (final (part, most) in [
      (SheetPart.multipleChoice, 40),
      (SheetPart.trueFalse, 8),
      (SheetPart.shortAnswer, 6),
    ]) {
      expect(validatePartCount(part, '0'), isNull);
      expect(validatePartCount(part, '$most'), isNull);
      expect(validatePartCount(part, '${most + 1}'), PartCountError.tooMany);
      expect(validatePartCount(part, ''), PartCountError.missing);
    }
    const points = PartPoints(part1: 1, part2: 1, part3: 1);
    expect(
      validatePartTotals((counts: const SheetPartCounts(), points: points)),
      PartTotalsError.empty,
    );
    expect(
      validatePartTotals((
        counts: const SheetPartCounts(shortAnswer: 1),
        points: points,
      )),
      isNull,
    );
    expect(
      validatePartTotals((
        counts: const SheetPartCounts(multipleChoice: 40),
        points: const PartPoints(part1: 3, part2: 1, part3: 1),
      )),
      PartTotalsError.tooManyPoints,
    );
  });

  test('points have at most two decimals, so what is shown adds up', () {
    for (final ok in ['0,25', '0.01', '100', '1,1']) {
      expect(validatePartPoints(ok), isNull, reason: ok);
    }
    for (final bad in ['', '0', '0,125', '0,001', '101', '1,2,3']) {
      expect(validatePartPoints(bad), isNotNull, reason: bad);
    }
  });

  group('status of a "3 phần" set', () {
    test('a full part does not hide a missing one', () {
      final status = QuestionListStatus.ofSet(_set(), [
        _question(0, QuestionType.mcq4),
        _question(1, QuestionType.mcq4),
        _question(2, QuestionType.shortAnswer),
      ]);
      expect(status.parts.map((p) => p.room), [0, 1, 0]);
      expect(status.canAdd, isTrue);
      expect(status.unwritten, 1);
      expect(status.readyToShuffle, isFalse);
      expect(status.nextPlaceToFix, (part: SheetPart.trueFalse, index: 0));
    });

    test('too many in one part and too few in another is not ready', () {
      final status = QuestionListStatus.ofSet(_set(), [
        for (var i = 0; i < 3; i++) _question(i, QuestionType.mcq4),
        _question(3, QuestionType.trueFalse),
      ]);
      expect(status.written, status.planned);
      expect(status.overPlanned, isTrue);
      expect(status.unwritten, 1);
      expect(status.readyToShuffle, isFalse);
    });

    test('an incomplete question is found within its part', () {
      final status = QuestionListStatus.ofSet(_set(), [
        _question(0, QuestionType.mcq4),
        _question(1, QuestionType.mcq4),
        _question(2, QuestionType.trueFalse, text: ''),
        _question(3, QuestionType.shortAnswer),
      ]);
      expect(status.nextPlaceToFix, (part: SheetPart.trueFalse, index: 0));
      expect(status.canAdd, isFalse);
    });

    test('a set stored without counts is limited by the sheet', () {
      final status = QuestionListStatus.ofSet(_set(counts: null), [
        for (var i = 0; i < 8; i++) _question(i, QuestionType.trueFalse),
      ]);
      expect(status.parts.map((p) => p.room), [40, 0, 6]);
      expect(status.unwritten, 0);
    });

    test('a "4 đáp án" set has no parts', () {
      final set = ExamSet(
        id: 'e',
        shortId: 'ABCDEF',
        title: 'Đề',
        maxScore: 10,
        roundingStep: 0.25,
        status: ExamSetStatus.draft,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        questionCount: 1,
      );
      final status = QuestionListStatus.ofSet(set, [
        _question(0, QuestionType.mcq4),
      ]);
      expect(status.parts, isEmpty);
      expect(status.readyToShuffle, isTrue);
    });
  });
}
