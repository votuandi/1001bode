import 'package:bode1001/domain/answer_fix.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/scoring.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:flutter_test/flutter_test.dart';

QuestionWithOptions _question(int position, int correct) => QuestionWithOptions(
  Question(
    id: 'q$position',
    examSetId: 'set',
    position: position,
    type: QuestionType.mcq4,
    content: 'Câu ${position + 1}',
    lockOptionOrder: false,
  ),
  [
    for (var i = 0; i < 4; i++)
      AnswerOption(
        id: 'q$position-o$i',
        questionId: 'q$position',
        originalIndex: i,
        content: 'Câu ${position + 1} đáp án $i',
        isCorrect: i == correct,
      ),
  ],
);

List<Variant> _shuffled(List<QuestionWithOptions> questions, {int count = 6}) {
  final plan = planVariants(
    questions,
    ShuffleSettings(count: count, startCode: 101),
    baseSeed: 2028,
  );
  return [
    for (final d in plan.drafts)
      Variant(
        id: 'v${d.code}',
        examSetId: 'set',
        code: d.code,
        seed: d.seed,
        questionOrder: d.questionOrder,
        optionOrders: d.optionOrders,
        answerKey: d.answerKey,
        contentHash: d.contentHash,
      ),
  ];
}

Submission _sheet({
  required List<SheetAnswer>? machine,
  List<SheetAnswer>? manual,
  SubmissionStatus status = SubmissionStatus.auto,
  double? score,
}) => Submission(
  id: 's',
  variantId: 'v101',
  rawMarks: const [],
  score: score,
  status: status,
  scannedAt: DateTime.utc(2026, 12, 19),
  machineAnswers: machine,
  manualAnswers: manual,
);

void main() {
  group(
    'US-28-AC1 the new answer reaches the right letter in every variant',
    () {
      final questions = [for (var p = 0; p < 12; p++) _question(p, p % 4)];
      final variants = _shuffled(questions);

      test('six variants are shuffled differently', () {
        expect(variants, hasLength(6));
        final orders = {for (final v in variants) v.questionOrder.join(',')};
        expect(orders.length, greaterThan(1));
      });

      for (var newAnswer = 0; newAnswer < 4; newAnswer++) {
        test('question 9 gets original option $newAnswer in all six', () {
          const position = 8;
          for (final v in variants) {
            final key = remapAnswerKey(v, position, newAnswer);
            final printed = v.questionOrder.indexOf(position);
            // The printed letter shows the chosen original option.
            expect(
              v.optionOrders[printed][key[printed]],
              newAnswer,
              reason: 'variant ${v.code}',
            );
            // Every other question keeps its letter.
            for (var i = 0; i < key.length; i++) {
              if (i != printed) expect(key[i], v.answerKey[i]);
            }
          }
        });
      }

      test('every question, every option, every variant points back to the '
          'chosen original option', () {
        for (final v in variants) {
          for (var p = 0; p < questions.length; p++) {
            for (var a = 0; a < 4; a++) {
              final key = remapAnswerKey(v, p, a);
              final printed = v.questionOrder.indexOf(p);
              expect(v.optionOrders[printed][key[printed]], a);
            }
          }
        }
      });

      test('"cho điểm mọi bài" marks the question in every variant', () {
        for (final v in variants) {
          final key = remapAnswerKey(v, 3, scoreAllAnswer);
          final printed = v.questionOrder.indexOf(3);
          expect(key[printed], scoreAllAnswer);
          expect(key.where((k) => k == scoreAllAnswer), hasLength(1));
        }
      });

      test('a question with its option order locked keeps A–D', () {
        final locked = [
          for (final q in questions)
            q.question.position == 5
                ? QuestionWithOptions(
                    Question(
                      id: q.question.id,
                      examSetId: 'set',
                      position: 5,
                      type: QuestionType.mcq4,
                      content: q.question.content,
                      lockOptionOrder: true,
                    ),
                    q.options,
                  )
                : q,
        ];
        for (final v in _shuffled(locked)) {
          final key = remapAnswerKey(v, 5, 2);
          expect(key[v.questionOrder.indexOf(5)], 2);
        }
      });

      test('rejects an answer out of range or a question not printed', () {
        final v = variants.first;
        expect(() => remapAnswerKey(v, 0, 4), throwsArgumentError);
        expect(() => remapAnswerKey(v, 0, -2), throwsArgumentError);
        expect(() => remapAnswerKey(v, 99, 1), throwsArgumentError);
      });

      test(
        'variants added after "cho điểm mọi bài" score the question too',
        () {
          final marked = [
            for (final q in questions)
              q.question.position == 2
                  ? QuestionWithOptions(
                      Question(
                        id: q.question.id,
                        examSetId: 'set',
                        position: 2,
                        type: QuestionType.mcq4,
                        content: q.question.content,
                        lockOptionOrder: false,
                        scoreAll: true,
                      ),
                      q.options,
                    )
                  : q,
          ];
          for (final v in _shuffled(marked, count: 3)) {
            expect(v.answerKey[v.questionOrder.indexOf(2)], scoreAllAnswer);
            expect(v.answerKey.where((k) => k == scoreAllAnswer), hasLength(1));
          }
          // Hashes of sets without it are unchanged.
          expect(examContentHash(marked), isNot(examContentHash(questions)));
        },
      );
    },
  );

  group('gradeSheet with "cho điểm mọi bài"', () {
    test('every sheet is right on it, blank, wrong, several or unsure', () {
      final g = gradeSheet(
        answers: const [
          SheetAnswer(),
          SheetAnswer(choice: 1),
          SheetAnswer(multiple: true),
          SheetAnswer(needsReview: true),
        ],
        answerKey: const [
          scoreAllAnswer,
          scoreAllAnswer,
          scoreAllAnswer,
          scoreAllAnswer,
        ],
        maxScore: 10,
        rounding: ScoreRounding.quarter,
      );
      expect(g.outcomes, everyElement(AnswerOutcome.correct));
      expect(g.score, 10);
    });
  });

  group('US-28-AC2 regrading keeps the answers fixed by hand', () {
    const key = [0, 1, 2, 3];

    test('a sheet fixed by hand is graded on the teacher\'s answers', () {
      final sheet = _sheet(
        machine: const [
          SheetAnswer(choice: 0),
          SheetAnswer(choice: 0),
          SheetAnswer(choice: 0),
          SheetAnswer(choice: 0),
        ],
        manual: const [
          SheetAnswer(choice: 0),
          SheetAnswer(choice: 1),
          SheetAnswer(choice: 2),
          SheetAnswer(),
        ],
        status: SubmissionStatus.edited,
      );
      final r = regradeSubmission(
        sheet,
        answerKey: key,
        maxScore: 10,
        rounding: ScoreRounding.quarter,
      );
      expect(r.correctCount, 3);
      expect(r.score, 7.5);
      expect(r.status, SubmissionStatus.edited);
    });

    test('a sheet read by the camera is graded on the machine answers and '
        'keeps its status', () {
      final sheet = _sheet(
        machine: const [
          SheetAnswer(choice: 0),
          SheetAnswer(needsReview: true),
          SheetAnswer(choice: 2),
          SheetAnswer(choice: 3),
        ],
        status: SubmissionStatus.needsReview,
      );
      final r = regradeSubmission(
        sheet,
        answerKey: key,
        maxScore: 10,
        rounding: ScoreRounding.quarter,
      );
      expect(r.correctCount, 3);
      expect(r.status, SubmissionStatus.needsReview);
    });

    test('a sheet with no stored answers keeps its score and needs review', () {
      final sheet = _sheet(machine: null, score: 6);
      final r = regradeSubmission(
        sheet,
        answerKey: key,
        maxScore: 10,
        rounding: ScoreRounding.quarter,
      );
      expect(r.score, 6);
      expect(r.status, SubmissionStatus.needsReview);
    });
  });
}
