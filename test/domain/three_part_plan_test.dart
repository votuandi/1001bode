import 'dart:convert';
import 'dart:math';

import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/domain/variant_parts.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:bode1001/domain/variant_preview.dart';
import 'package:flutter_test/flutter_test.dart';

QuestionWithOptions _question(
  int position,
  QuestionType type, {
  List<bool> correct = const [],
  List<String> answers = const [],
  List<String> unfinished = const [],
  bool undecided = false,
  bool keepPosition = false,
  bool lockOptionOrder = false,
  String? groupId,
}) => QuestionWithOptions(
  Question(
    id: 'q$position',
    examSetId: 'set',
    position: position,
    type: type,
    content: 'Câu gốc $position',
    keepPosition: keepPosition,
    lockOptionOrder: lockOptionOrder,
    shortAnswers: answers,
    unfinishedAnswers: unfinished,
    groupId: groupId,
    passage: groupId == null ? null : 'Đoạn văn',
  ),
  [
    for (final (i, c) in correct.indexed)
      AnswerOption(
        id: 'q$position-$i',
        questionId: 'q$position',
        originalIndex: i,
        content: 'q$position ý gốc $i',
        isCorrect: c,
        undecided: undecided && i == 3,
      ),
  ],
);

/// A random "3 phần" set, stored in any order of parts.
List<QuestionWithOptions> _randomSet(int seed) {
  final rng = Random(seed);
  final types = [
    for (var i = 1 + rng.nextInt(20); i > 0; i--) QuestionType.mcq4,
    for (var i = rng.nextInt(9); i > 0; i--) QuestionType.trueFalse,
    for (var i = rng.nextInt(7); i > 0; i--) QuestionType.shortAnswer,
  ];
  if (seed.isEven) types.shuffle(rng);
  return [
    for (final (i, type) in types.indexed)
      _question(
        // Positions need not start at 0 or be next to each other.
        i * 2 + 3,
        type,
        keepPosition: rng.nextInt(8) == 0,
        lockOptionOrder: rng.nextInt(6) == 0,
        correct: switch (type) {
          QuestionType.mcq4 => [
            for (var o = 0, c = rng.nextInt(4); o < 4; o++) o == c,
          ],
          QuestionType.trueFalse => List.generate(4, (_) => rng.nextBool()),
          QuestionType.shortAnswer => const [],
        },
        answers: type == QuestionType.shortAnswer ? ['$i', '-$i'] : const [],
      ),
  ];
}

Variant _stored(VariantDraft d) => Variant(
  id: 'v${d.code}',
  examSetId: 'set',
  code: d.code,
  seed: d.seed,
  questionOrder: d.questionOrder,
  optionOrders: d.optionOrders,
  answerKey: d.answerKey,
  contentHash: d.contentHash,
  trueFalse: d.trueFalse,
  shortAnswer: d.shortAnswer,
);

String _json(VariantPlan plan) => jsonEncode([
  for (final d in plan.drafts)
    [
      d.code,
      d.seed,
      d.questionOrder,
      d.optionOrders,
      d.answerKey,
      d.contentHash,
      d.trueFalse!.questionOrder,
      d.trueFalse!.statementOrders,
      d.trueFalse!.answerKey,
      d.shortAnswer!.questionOrder,
      d.shortAnswer!.answerKey,
    ],
]);

void main() {
  test('US-59-AC1 1,000 random sets: what is stored and previewed is the '
      'content written, each question once and in its part', () {
    for (var seed = 0; seed < 1000; seed++) {
      final questions = _randomSet(seed);
      final byId = {for (final q in questions) q.question.position: q};
      final plan = planVariants(
        questions,
        ShuffleSettings(count: 1 + seed % 4, startCode: 101),
        baseSeed: seed,
        threeParts: true,
      );
      for (final d in plan.drafts) {
        final reason = 'set $seed code ${d.code}';
        checkThreePartVariant(d, questions);
        final printed = <int>[];
        for (final (:part, questions: rows) in previewParts(
          _stored(d),
          questions,
        )) {
          final own = [
            for (final q in questions)
              if (q.question.type == rows.first.type) q,
          ];
          expect(rows, hasLength(own.length), reason: reason);
          expect(part, isNotNull);
          for (final (i, row) in rows.indexed) {
            final source = own[row.originalPosition];
            printed.add(source.question.position);
            expect(row.type, source.question.type, reason: reason);
            expect(row.content, source.question.content, reason: reason);
            expect(row.shortAnswers, source.question.shortAnswers);
            // Text → right or Đúng, whatever place it is printed at.
            expect(
              {for (final o in row.options) o.content: o.isCorrect},
              {for (final o in source.options) o.content: o.isCorrect},
              reason: reason,
            );
            if (source.question.keepPosition) {
              expect(row.originalPosition, i, reason: reason);
            }
            if (source.question.lockOptionOrder) {
              expect(
                row.options.map((o) => o.originalIndex),
                source.options.map((o) => o.originalIndex),
                reason: reason,
              );
            }
          }
        }
        expect(printed..sort(), byId.keys.toList()..sort(), reason: reason);
      }
    }
  });

  test('US-59-AC3 same seed, same stored variants; another seed differs', () {
    final questions = _randomSet(4);
    String plan(int seed) => _json(
      planVariants(
        questions,
        const ShuffleSettings(count: 4, startCode: 101),
        baseSeed: seed,
        threeParts: true,
      ),
    );
    expect(plan(9), plan(9));
    expect(plan(9), isNot(plan(10)));
  });

  test('US-59-AC2 switches off keep every part as written', () {
    final questions = _randomSet(12);
    final plan = planVariants(
      questions,
      const ShuffleSettings(
        count: 2,
        startCode: 101,
        shuffleQuestions: false,
        shuffleOptions: false,
      ),
      baseSeed: 1,
      threeParts: true,
    );
    for (final d in plan.drafts) {
      for (final part in previewParts(_stored(d), questions)) {
        for (final (i, q) in part.questions.indexed) {
          expect(q.originalPosition, i);
          expect(q.options.map((o) => o.originalIndex), [
            for (var o = 0; o < q.options.length; o++) o,
          ]);
        }
      }
    }
  });

  test(
    'US-59-AC2 a passage of Phần I stays together, numbered in its part',
    () {
      final questions = [
        for (var i = 0; i < 10; i++)
          _question(
            i,
            QuestionType.mcq4,
            correct: const [true, false, false, false],
            groupId: i >= 3 && i < 6 ? 'g' : null,
          ),
        _question(10, QuestionType.shortAnswer, answers: ['1']),
      ];
      final plan = planVariants(
        questions,
        const ShuffleSettings(count: 6, startCode: 101),
        baseSeed: 2,
        threeParts: true,
      );
      for (final d in plan.drafts) {
        final [part1, _] = previewParts(_stored(d), questions);
        final first = part1.questions.indexWhere((q) => q.passage != null);
        expect(
          part1.questions.skip(first).take(3).map((q) => q.originalPosition),
          [3, 4, 5],
        );
        expect(part1.questions[first].passage!.first, first + 1);
      }
    },
  );

  test('a question that is not finished is never given a guessed answer', () {
    const settings = ShuffleSettings(count: 1, startCode: 101);
    for (final bad in [
      _question(
        0,
        QuestionType.trueFalse,
        correct: [true, false, true, false],
        undecided: true,
      ),
      _question(0, QuestionType.trueFalse, correct: [true, false, true]),
      _question(0, QuestionType.shortAnswer),
      _question(0, QuestionType.shortAnswer, answers: ['12345']),
      _question(
        0,
        QuestionType.shortAnswer,
        answers: ['1'],
        unfinished: ['1,'],
      ),
      _question(0, QuestionType.mcq4, correct: [true, true, false, false]),
    ]) {
      expect(
        () => planVariants([bad], settings, baseSeed: 1, threeParts: true),
        throwsArgumentError,
      );
    }
    // Nor is another type taken for a four-answer question.
    expect(
      () => planVariants(
        [
          _question(
            0,
            QuestionType.trueFalse,
            correct: [true, false, false, false],
          ),
        ],
        settings,
        baseSeed: 1,
      ),
      throwsArgumentError,
    );
  });

  group('tables and previews', () {
    final questions = _randomSet(7);
    final variants = [
      for (final d in planVariants(
        questions,
        const ShuffleSettings(count: 3, startCode: 101),
        baseSeed: 5,
        threeParts: true,
      ).drafts)
        _stored(d),
    ];

    test('the table has a section per part with the stored answers', () {
      final table = AnswerTable.of(variants);
      expect(table.hasParts, isTrue);
      expect(table.codes, [101, 102, 103]);
      expect(table.questionCount, questions.length);
      for (final (c, v) in variants.indexed) {
        final parts = previewParts(v, questions);
        expect(table.sections.map((s) => s.part), parts.map((p) => p.part));
        for (final (s, section) in table.sections.indexed) {
          for (var r = 0; r < section.questionCount; r++) {
            final q = parts[s].questions[r];
            switch (section.cell(r, c)) {
              case LetterCell(:final letter):
                expect(
                  letter,
                  'ABCD'[q.options.indexWhere((o) => o.isCorrect)],
                );
              case VerdictsCell(:final verdicts):
                expect(verdicts, q.options.map((o) => o.isCorrect));
              case ShortAnswerCell(:final answers):
                expect(answers, q.shortAnswers);
            }
          }
        }
      }
      expect(table.columns(1, 3).codes, [102, 103]);
    });

    test('the most alike pair counts all parts', () {
      expect(mostSimilarPair([variants[0], variants[0]])!.share, 1);
      expect(mostSimilarPair(variants)!.share, lessThan(1));
    });

    test('a variant that lost a part, or answers of another question, is an '
        'error, not a guess', () {
      final v = variants.first;
      Variant copy({
        TrueFalsePart? part2,
        ShortAnswerPart? part3,
        List<int>? key,
      }) => _stored(
        VariantDraft(
          code: v.code,
          seed: v.seed,
          questionOrder: v.questionOrder,
          optionOrders: v.optionOrders,
          answerKey: key ?? v.answerKey,
          contentHash: v.contentHash,
          trueFalse: part2,
          shortAnswer: part3,
        ),
      );
      final part2 = v.trueFalse!;
      for (final bad in [
        copy(),
        copy(part2: part2),
        copy(
          part2: part2,
          part3: v.shortAnswer,
          key: [for (final k in v.answerKey) (k + 1) % 4],
        ),
        copy(
          part2: TrueFalsePart(
            questionOrder: part2.questionOrder,
            statementOrders: part2.statementOrders,
            answerKey: [
              for (final k in part2.answerKey) [for (final t in k) !t],
            ],
          ),
          part3: v.shortAnswer,
        ),
      ]) {
        expect(
          () => previewParts(bad, questions),
          throwsA(isA<VariantMismatch>()),
        );
      }
      expect(
        () => AnswerTable.of([v, copy()]),
        throwsA(isA<VariantMismatch>()),
      );
    });
  });
}
