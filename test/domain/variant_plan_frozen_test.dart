import 'dart:convert';

import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Everything stored for a "4 đáp án" set is frozen (US-59-AC3): the digest
/// was computed before "3 phần" sets could be shuffled. Never update it to
/// match the code.
void main() {
  test('same seed, same stored variants as before "3 phần" sets', () {
    final questions = [
      for (var i = 0; i < 25; i++)
        QuestionWithOptions(
          Question(
            id: 'q$i',
            examSetId: 'set',
            position: i,
            type: QuestionType.mcq4,
            content: 'Câu $i',
            keepPosition: i == 4,
            lockOptionOrder: i % 9 == 2,
            scoreAll: i == 7,
            groupId: i >= 10 && i < 14 ? 'g' : null,
            passage: i >= 10 && i < 14 ? 'Đoạn văn' : null,
            shuffleWithinGroup: i >= 10 && i < 14,
          ),
          [
            for (var o = 0; o < 4; o++)
              AnswerOption(
                id: 'q$i-$o',
                questionId: 'q$i',
                originalIndex: o,
                content: 'Đáp án $o',
                isCorrect: o == (i * 7 + 1) % 4,
              ),
          ],
        ),
    ];
    final plan = planVariants(
      questions,
      const ShuffleSettings(count: 6, startCode: 101),
      baseSeed: 20261224,
    );
    final stored = jsonEncode([
      for (final d in plan.drafts)
        [
          d.code,
          d.seed,
          d.questionOrder,
          d.optionOrders,
          d.answerKey,
          d.contentHash,
        ],
    ]);
    expect(
      sha256.convert(utf8.encode(stored)).toString(),
      '59629cb26cdf03246585bcb9505e098d55ed1b6f1b18a37d52cc2c9bf638ad51',
    );
    for (final d in plan.drafts) {
      expect((d.trueFalse, d.shortAnswer), (null, null));
    }
  });
}
