@Tags(['property'])
library;

import 'package:shuffler/shuffler.dart';
import 'package:test/test.dart';

import 'support/random_exam.dart';

/// Seeded property test of US-59 over 1,000 random "3 phần" sets. Every
/// question and statement has a text of its own, so the checks compare
/// content, not indexes. A failure names the exam seed so it can be replayed.
void main() {
  const examCount = 1000;

  test('invariants hold for $examCount random "3 phần" sets', () {
    final seen = <String, int>{};
    void saw(String what) => seen.update(what, (n) => n + 1, ifAbsent: () => 1);

    for (var seed = 0; seed < examCount; seed++) {
      final fixture = randomThreePartExam(seed);
      final exam = fixture.examSet;
      final count = 1 + seed % 8;
      final result = generateThreePartVariants(
        exam,
        count,
        101,
        baseSeed: seed * 31,
      );
      final reason = 'exam seed $seed, $count variants';
      expect(result.variants.map((v) => v.code), [
        for (var k = 0; k < count; k++) 101 + k,
      ], reason: reason);

      for (final v in result.variants) {
        // AC1: each part prints its own questions, each exactly once.
        expect(
          [for (final i in v.part1.questionOrder) 'I-$i']..sort(),
          [for (var i = 0; i < exam.part1.length; i++) 'I-$i']..sort(),
          reason: reason,
        );
        expect(
          [for (final i in v.trueFalseOrder) fixture.trueFalse[i].text]..sort(),
          [for (final q in fixture.trueFalse) q.text]..sort(),
          reason: reason,
        );
        expect(
          [for (final i in v.shortAnswerOrder) fixture.shortAnswers[i]]..sort(),
          [...fixture.shortAnswers]..sort(),
          reason: reason,
        );

        // AC1, Phần I: the key letter shows the correct content.
        expect(v.part1.answerKey, hasLength(exam.part1.length));
        for (final (i, q) in v.part1.questionOrder.indexed) {
          final printed = v.part1.optionOrders[i];
          expect(
            fixture.optionTexts[q][printed[v.part1.answerKey[i]]],
            fixture.optionTexts[q][exam.part1[q].correctIndex],
            reason: reason,
          );
        }

        // AC1, Phần II: a statement printed as Đúng is one written as Đúng.
        expect(v.statementOrders, hasLength(exam.part2.length));
        expect(v.trueFalseKey, hasLength(exam.part2.length));
        for (final (i, q) in v.trueFalseOrder.indexed) {
          final source = fixture.trueFalse[q];
          final order = v.statementOrders[i];
          expect(
            {
              for (final (k, s) in order.indexed)
                source.statements[s]: v.trueFalseKey[i][k],
            },
            source.verdictOf,
            reason: '$reason, Phần II position $i',
          );
          expect(order, hasLength(4), reason: reason);

          // AC2: kept questions and statement orders stay.
          final question = exam.part2[q];
          if (question.keepPosition) {
            expect(q, i, reason: reason);
            saw('kept II');
          }
          if (question.lockStatementOrder) {
            expect(order, [0, 1, 2, 3], reason: reason);
            saw('locked II');
          } else if (order.join() != '0123') {
            saw('shuffled statements');
          }
          if (q != i) saw('moved II');
        }
        for (final (i, q) in v.shortAnswerOrder.indexed) {
          if (exam.part3[q].keepPosition) {
            expect(q, i, reason: reason);
            saw('kept III');
          }
          if (q != i) saw('moved III');
        }

        // Phần I is what the four-answer shuffle gives for this seed, so its
        // kept questions, groups and locked options are too.
        if (exam.part1.isNotEmpty) {
          expect(
            v.part1,
            buildVariant(ShuffleExamSet(exam.part1), v.code, v.seed),
            reason: reason,
          );
          for (final (i, q) in v.part1.questionOrder.indexed) {
            if (exam.part1[q].keepPosition) expect(q, i, reason: reason);
            if (exam.part1[q].lockOptionOrder) {
              expect(v.part1.optionOrders[i], [0, 1, 2, 3], reason: reason);
            }
          }
        } else {
          saw('no Phần I');
        }
        // The stored seed alone rebuilds the variant.
        expect(buildThreePartVariant(exam, v.code, v.seed), v, reason: reason);
      }

      // AC3: same input, same output.
      final again = generateThreePartVariants(
        exam,
        count,
        101,
        baseSeed: seed * 31,
      );
      expect(again.variants, result.variants, reason: reason);
      expect(again.warnings, result.warnings, reason: reason);
    }

    // The loop above really met every case it claims to check.
    for (final what in [
      'kept II',
      'locked II',
      'shuffled statements',
      'moved II',
      'kept III',
      'moved III',
      'no Phần I',
    ]) {
      expect(seen[what] ?? 0, greaterThan(50), reason: what);
    }
  });
}
