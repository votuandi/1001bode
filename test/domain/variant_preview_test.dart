import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/domain/variant_preview.dart';
import 'package:flutter_test/flutter_test.dart';

QuestionWithOptions _question(int position, int correct) => QuestionWithOptions(
  Question(
    id: 'q$position',
    examSetId: 'set',
    position: position,
    type: QuestionType.mcq4,
    content: 'Câu gốc ${position + 1}',
    imagePath: position == 1 ? 'images/q1.png' : null,
    lockOptionOrder: false,
  ),
  [
    for (var i = 0; i < 4; i++)
      AnswerOption(
        id: 'q$position-o$i',
        questionId: 'q$position',
        originalIndex: i,
        content: 'Q${position + 1} đáp án gốc $i',
        isCorrect: i == correct,
      ),
  ],
);

Variant _variant({
  required int code,
  required List<int> questionOrder,
  required List<List<int>> optionOrders,
  required List<int> answerKey,
  int seed = 1,
}) => Variant(
  id: 'v$code',
  examSetId: 'set',
  code: code,
  seed: seed,
  questionOrder: questionOrder,
  optionOrders: optionOrders,
  answerKey: answerKey,
  contentHash: 'hash',
);

void main() {
  // Original correct options: Q1 → A, Q2 → B, Q3 → C.
  final questions = [_question(0, 0), _question(1, 1), _question(2, 2)];

  group('previewVariant (US-18-AC1)', () {
    test('prints questions and options in the stored order', () {
      final variant = _variant(
        code: 102,
        questionOrder: [2, 0, 1],
        optionOrders: [
          [3, 2, 1, 0],
          [1, 0, 2, 3],
          [0, 1, 2, 3],
        ],
        answerKey: [1, 1, 1],
      );

      final preview = previewVariant(variant, questions);

      expect(preview.map((q) => q.originalPosition), [2, 0, 1]);
      expect(preview.map((q) => q.content), [
        'Câu gốc 3',
        'Câu gốc 1',
        'Câu gốc 2',
      ]);
      expect(preview[0].options.map((o) => o.content), [
        'Q3 đáp án gốc 3',
        'Q3 đáp án gốc 2',
        'Q3 đáp án gốc 1',
        'Q3 đáp án gốc 0',
      ]);
      expect(preview[1].options.map((o) => o.content), [
        'Q1 đáp án gốc 1',
        'Q1 đáp án gốc 0',
        'Q1 đáp án gốc 2',
        'Q1 đáp án gốc 3',
      ]);
      expect(preview[2].imagePath, 'images/q1.png');
    });

    test('marks the correct option from the stored answer key', () {
      final variant = _variant(
        code: 102,
        questionOrder: [2, 0, 1],
        optionOrders: [
          [3, 2, 1, 0],
          [1, 0, 2, 3],
          [0, 1, 2, 3],
        ],
        answerKey: [1, 1, 1],
      );

      final preview = previewVariant(variant, questions);

      for (final q in preview) {
        expect(
          [for (final o in q.options) o.isCorrect],
          [false, true, false, false],
        );
        expect(q.correctIndex, 1);
      }
    });

    test('ignores the seed: two variants with one seed but different stored '
        'orders preview differently', () {
      final a = _variant(
        code: 101,
        seed: 42,
        questionOrder: [0, 1, 2],
        optionOrders: [
          [0, 1, 2, 3],
          [0, 1, 2, 3],
          [0, 1, 2, 3],
        ],
        answerKey: [0, 1, 2],
      );
      final b = _variant(
        code: 102,
        seed: 42,
        questionOrder: [1, 2, 0],
        optionOrders: [
          [1, 0, 2, 3],
          [2, 1, 0, 3],
          [3, 2, 1, 0],
        ],
        answerKey: [0, 0, 3],
      );

      expect(previewVariant(a, questions).map((q) => q.originalPosition), [
        0,
        1,
        2,
      ]);
      expect(previewVariant(b, questions).map((q) => q.originalPosition), [
        1,
        2,
        0,
      ]);
    });

    test('refuses a variant whose stored orders do not fit the questions', () {
      final missing = _variant(
        code: 101,
        questionOrder: [0, 1, 7],
        optionOrders: [
          [0, 1, 2, 3],
          [0, 1, 2, 3],
          [0, 1, 2, 3],
        ],
        answerKey: [0, 1, 2],
      );
      final shortKey = _variant(
        code: 102,
        questionOrder: [0, 1, 2],
        optionOrders: [
          [0, 1, 2, 3],
          [0, 1, 2, 3],
          [0, 1, 2, 3],
        ],
        answerKey: [0, 1],
      );
      final badOption = _variant(
        code: 103,
        questionOrder: [0, 1, 2],
        optionOrders: [
          [0, 1, 2, 3],
          [0, 1, 2, 2],
          [0, 1, 2, 3],
        ],
        answerKey: [0, 1, 2],
      );

      for (final v in [missing, shortKey, badOption]) {
        expect(
          () => previewVariant(v, questions),
          throwsA(isA<VariantMismatch>()),
          reason: 'code ${v.code}',
        );
      }
    });
  });

  group('AnswerTable', () {
    final variants = [
      _variant(
        code: 101,
        questionOrder: [0, 1, 2],
        optionOrders: List.filled(3, [0, 1, 2, 3]),
        answerKey: [0, 1, 2],
      ),
      _variant(
        code: 102,
        questionOrder: [2, 1, 0],
        optionOrders: List.filled(3, [0, 1, 2, 3]),
        answerKey: [3, 0, 1],
      ),
    ];

    test('has a row per question and a column per code', () {
      final table = AnswerTable.of(variants);

      expect(table.codes, [101, 102]);
      expect(table.questionCount, 3);
      expect(table.letter(0, 0), 'A');
      expect(table.letter(0, 1), 'D');
      expect(table.letter(2, 1), 'B');
    });

    test('refuses variants of different lengths', () {
      expect(
        () => AnswerTable.of([
          variants[0],
          _variant(
            code: 103,
            questionOrder: [0, 1],
            optionOrders: List.filled(2, [0, 1, 2, 3]),
            answerKey: [0, 1],
          ),
        ]),
        throwsA(isA<VariantMismatch>()),
      );
    });
  });

  group('mostSimilarPair', () {
    test('is null for fewer than two variants', () {
      expect(mostSimilarPair(const []), isNull);
      expect(
        mostSimilarPair([
          _variant(
            code: 101,
            questionOrder: [0],
            optionOrders: const [
              [0, 1, 2, 3],
            ],
            answerKey: [0],
          ),
        ]),
        isNull,
      );
    });

    test('finds the pair sharing the most positions', () {
      Variant v(int code, List<int> order, List<int> key) => _variant(
        code: code,
        questionOrder: order,
        optionOrders: List.filled(order.length, [0, 1, 2, 3]),
        answerKey: key,
      );
      final pair = mostSimilarPair([
        v(101, [0, 1, 2, 3], [0, 1, 2, 3]),
        v(102, [1, 0, 3, 2], [1, 0, 3, 2]),
        v(103, [2, 3, 0, 1], [2, 3, 0, 1]),
        // Same answer as 101 at positions 0 and 1 → 50%.
        v(104, [3, 2, 1, 0], [0, 1, 0, 0]),
      ])!;

      expect((pair.first, pair.second), (101, 104));
      expect(pair.share, 0.5);
      expect(pair.acceptable, isFalse);
    });

    test('a pair at or under the shuffle threshold is acceptable', () {
      Variant v(int code, List<int> key) => _variant(
        code: code,
        questionOrder: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        optionOrders: List.filled(10, [0, 1, 2, 3]),
        answerKey: key,
      );
      // Same question at every position would be 100%: shuffle positions.
      final a = v(101, [0, 1, 2, 3, 0, 1, 2, 3, 0, 1]);
      final b = Variant(
        id: 'v102',
        examSetId: 'set',
        code: 102,
        seed: 1,
        questionOrder: [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
        optionOrders: List.filled(10, [0, 1, 2, 3]),
        answerKey: [0, 1, 2, 0, 1, 2, 3, 0, 1, 2],
        contentHash: 'hash',
      );
      final pair = mostSimilarPair([a, b])!;

      expect(pair.share, closeTo(0.3, 1e-9));
      expect(pair.acceptable, isTrue);
    });
  });
}
