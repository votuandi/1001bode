import 'dart:math';

import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:flutter_test/flutter_test.dart';

/// Question [n] at [position] with options "q<n>-0" … "q<n>-3".
QuestionWithOptions _question(
  int position, {
  int correct = 0,
  bool keepPosition = false,
  bool lockOptionOrder = false,
  String? content,
}) {
  final id = 'q$position';
  return QuestionWithOptions(
    Question(
      id: id,
      examSetId: 'set',
      position: position,
      type: QuestionType.mcq4,
      content: content ?? 'Câu $position',
      lockOptionOrder: lockOptionOrder,
      keepPosition: keepPosition,
    ),
    [
      for (var i = 0; i < 4; i++)
        AnswerOption(
          id: '$id-$i',
          questionId: id,
          originalIndex: i,
          content: '$id-$i',
          isCorrect: i == correct,
        ),
    ],
  );
}

List<QuestionWithOptions> _exam(int n, {int seed = 1}) {
  final rng = Random(seed);
  return [for (var i = 0; i < n; i++) _question(i, correct: rng.nextInt(4))];
}

String _correctContent(QuestionWithOptions q) =>
    q.options.firstWhere((o) => o.isCorrect).content;

void main() {
  group('checkShuffleSettings (US-17-AC1)', () {
    test('accepts 1–24 three-digit codes', () {
      expect(
        checkShuffleSettings(const ShuffleSettings(count: 4, startCode: 101)),
        isNull,
      );
      expect(
        checkShuffleSettings(const ShuffleSettings(count: 24, startCode: 976)),
        isNull,
      );
      expect(
        checkShuffleSettings(const ShuffleSettings(count: 1, startCode: 100)),
        isNull,
      );
    });

    test('rejects a count outside 1–24', () {
      for (final count in [0, -1, 25]) {
        expect(
          checkShuffleSettings(ShuffleSettings(count: count, startCode: 101)),
          ShuffleSettingsProblem.count,
        );
      }
    });

    test('rejects codes that are not three digits', () {
      expect(
        checkShuffleSettings(const ShuffleSettings(count: 2, startCode: 99)),
        ShuffleSettingsProblem.codeRange,
      );
      expect(
        checkShuffleSettings(const ShuffleSettings(count: 2, startCode: 999)),
        ShuffleSettingsProblem.codeRange,
      );
    });

    test('rejects a code the set already has', () {
      expect(
        checkShuffleSettings(
          const ShuffleSettings(count: 2, startCode: 105),
          takenCodes: [101, 102, 103, 104, 105, 106],
        ),
        ShuffleSettingsProblem.codeTaken,
      );
      expect(
        checkShuffleSettings(
          const ShuffleSettings(count: 2, startCode: 107),
          takenCodes: [101, 102, 103, 104, 105, 106],
        ),
        isNull,
      );
    });

    test('nextVariantCode continues after the highest code', () {
      expect(nextVariantCode(const []), 101);
      expect(nextVariantCode(const [103, 101, 106]), 107);
    });
  });

  group('planVariants (US-17-AC2)', () {
    test('codes follow the start code, each with its seed and hash', () {
      final exam = _exam(20);
      final plan = planVariants(
        exam,
        const ShuffleSettings(count: 6, startCode: 101),
        baseSeed: 42,
      );
      expect([for (final d in plan.drafts) d.code], [
        101,
        102,
        103,
        104,
        105,
        106,
      ]);
      expect({for (final d in plan.drafts) d.seed}, hasLength(6));
      for (final d in plan.drafts) {
        expect(d.contentHash, examContentHash(exam));
        expect(d.questionOrder, hasLength(20));
        expect(d.optionOrders, hasLength(20));
        expect(d.answerKey, hasLength(20));
      }
      expect(plan.lowDiversity, isNull);
    });

    test('same questions, settings and seed give the same plan', () {
      final exam = _exam(30);
      const settings = ShuffleSettings(count: 8, startCode: 201);
      final a = planVariants(exam, settings, baseSeed: 7);
      final b = planVariants(exam, settings, baseSeed: 7);
      for (var i = 0; i < a.drafts.length; i++) {
        expect(a.drafts[i].seed, b.drafts[i].seed);
        expect(a.drafts[i].questionOrder, b.drafts[i].questionOrder);
        expect(a.drafts[i].optionOrders, b.drafts[i].optionOrders);
        expect(a.drafts[i].answerKey, b.drafts[i].answerKey);
      }
    });

    test('question order lists positions, not list indexes', () {
      final exam = [
        _question(3, correct: 1),
        _question(7, correct: 2),
        _question(9, correct: 3),
      ];
      final plan = planVariants(
        exam,
        const ShuffleSettings(count: 3, startCode: 101),
        baseSeed: 3,
      );
      for (final d in plan.drafts) {
        expect(d.questionOrder.toSet(), {3, 7, 9});
      }
    });

    test('switches off keep question order and A–D', () {
      final exam = _exam(12);
      final plan = planVariants(
        exam,
        const ShuffleSettings(
          count: 3,
          startCode: 101,
          shuffleQuestions: false,
          shuffleOptions: false,
        ),
        baseSeed: 9,
      );
      for (final d in plan.drafts) {
        expect(d.questionOrder, [for (var i = 0; i < 12; i++) i]);
        for (final perm in d.optionOrders) {
          expect(perm, [0, 1, 2, 3]);
        }
      }
    });

    test('a short exam with many variants warns LOW_DIVERSITY', () {
      final plan = planVariants(
        _exam(5),
        const ShuffleSettings(count: 10, startCode: 101),
        baseSeed: 1,
      );
      expect(plan.lowDiversity, isNotNull);
      expect(plan.lowDiversity!.code.id, 'LOW_DIVERSITY');
      expect(plan.suggestedCount, inInclusiveRange(1, 9));
      // The suggested count is really free of the warning.
      final fewer = planVariants(
        _exam(5),
        ShuffleSettings(count: plan.suggestedCount!, startCode: 101),
        baseSeed: 1,
      );
      expect(fewer.lowDiversity, isNull);
    });

    test('a question without exactly one correct option is refused', () {
      final broken = _question(0);
      final twoCorrect = QuestionWithOptions(broken.question, [
        for (final o in broken.options)
          AnswerOption(
            id: o.id,
            questionId: o.questionId,
            originalIndex: o.originalIndex,
            content: o.content,
            isCorrect: o.originalIndex < 2,
          ),
      ]);
      expect(
        () => planVariants(
          [twoCorrect],
          const ShuffleSettings(count: 1, startCode: 101),
          baseSeed: 1,
        ),
        throwsArgumentError,
      );
    });
  });

  group('examContentHash', () {
    test('changes with text, correct answer or flags', () {
      final base = examContentHash([_question(0), _question(1)]);
      expect(examContentHash([_question(0), _question(1)]), base);
      expect(
        examContentHash([_question(0, content: 'khác'), _question(1)]),
        isNot(base),
      );
      expect(
        examContentHash([_question(0, correct: 2), _question(1)]),
        isNot(base),
      );
      expect(
        examContentHash([_question(0, keepPosition: true), _question(1)]),
        isNot(base),
      );
      expect(
        examContentHash([_question(0, lockOptionOrder: true), _question(1)]),
        isNot(base),
      );
    });
  });

  test('answerLetterCounts counts A–D', () {
    expect(answerLetterCounts([0, 1, 1, 3, 3, 3]), [1, 2, 0, 3]);
  });

  group('property', () {
    test('answer key points at the original correct content '
        '(1,000 random exam sets)', () {
      final rng = Random(2026);
      for (var round = 0; round < 1000; round++) {
        final n = 1 + rng.nextInt(40);
        final exam = [
          for (var i = 0; i < n; i++)
            _question(
              i,
              correct: rng.nextInt(4),
              keepPosition: rng.nextInt(6) == 0,
              lockOptionOrder: rng.nextInt(6) == 0,
            ),
        ];
        final byPosition = {for (final q in exam) q.question.position: q};
        final plan = planVariants(
          exam,
          ShuffleSettings(
            count: 1 + rng.nextInt(4),
            startCode: 101,
            shuffleQuestions: rng.nextBool(),
            shuffleOptions: rng.nextBool(),
          ),
          baseSeed: rng.nextInt(1 << 32),
        );
        for (final d in plan.drafts) {
          expect(d.questionOrder.toSet(), byPosition.keys.toSet());
          expect(d.questionOrder, hasLength(n));
          for (var i = 0; i < n; i++) {
            final q = byPosition[d.questionOrder[i]]!;
            final printed = d.optionOrders[i];
            final original = printed[d.answerKey[i]];
            expect(q.options[original].content, _correctContent(q));
            if (q.question.keepPosition) {
              expect(d.questionOrder[i], q.question.position);
            }
            if (q.question.lockOptionOrder) expect(printed, [0, 1, 2, 3]);
          }
        }
      }
    });
  });
}
