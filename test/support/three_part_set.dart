import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/domain/variant_parts.dart';
import 'package:bode1001/domain/variant_plan.dart';

const threePartPoints = PartPoints(part1: 0.25, part2: 1, part3: 0.5);

/// Room for one more question in each part of [addThreePartSet].
const threePartCounts = SheetPartCounts(
  multipleChoice: 3,
  trueFalse: 3,
  shortAnswer: 3,
);

const mcqOptions = [
  OptionDraft(content: '1'),
  OptionDraft(content: '2', isCorrect: true),
  OptionDraft(content: '3'),
  OptionDraft(content: '4'),
];

/// Statements a and c are Đúng; b has a picture.
const statements = [
  OptionDraft(content: 'Ý a', isCorrect: true),
  OptionDraft(content: 'Ý b', imagePath: 'question_images/tf_b.jpg'),
  OptionDraft(content: 'Ý c', isCorrect: true),
  OptionDraft(content: 'Ý d'),
];

/// Variant 101 of [addThreePartSet]: positions 0–1 are Phần I, 2–3 Phần II,
/// 4–5 Phần III, all reversed.
const threePartDraft = VariantDraft(
  code: 101,
  seed: 7,
  questionOrder: [1, 0],
  optionOrders: [
    [3, 2, 1, 0],
    [1, 0, 2, 3],
  ],
  answerKey: [2, 0],
  contentHash: 'h',
  trueFalse: TrueFalsePart(
    questionOrder: [3, 2],
    statementOrders: [
      [1, 0, 3, 2],
      [0, 1, 2, 3],
    ],
    answerKey: [
      [false, true, false, true],
      [true, false, true, false],
    ],
  ),
  shortAnswer: ShortAnswerPart(
    questionOrder: [5, 4],
    answerKey: [
      ['-12'],
      ['0,5', '0,50'],
    ],
  ),
);

const threePartMarks = SheetPartMarks(
  trueFalse: [
    [
      [0.9, 0.1],
      [0.05, 0.95],
      [0, 1],
      [0.8, 0.85],
    ],
  ],
  shortAnswer: [
    [
      [0.1, 0.9],
      [0.2],
      [],
      [1],
    ],
  ],
);

const threePartAnswers = SheetPartAnswers(
  trueFalse: [
    [
      SheetAnswer(choice: 0),
      SheetAnswer(choice: 1),
      SheetAnswer(),
      SheetAnswer(multiple: true),
    ],
  ],
  shortAnswer: [
    [
      SheetAnswer(choice: 10),
      SheetAnswer(choice: 1),
      SheetAnswer(needsReview: true),
      SheetAnswer(),
    ],
  ],
);

/// A draft "3 phần" set with two questions of each type.
Future<ExamSet> addThreePartSet(
  AppDatabase db, {
  SheetPartCounts counts = threePartCounts,
}) async {
  final repo = ExamSetRepository(db);
  final set = await repo.createExamSet(
    title: 'Đề 3 phần',
    kind: ExamSetKind.threeParts,
    partPoints: threePartPoints,
    partCounts: counts,
  );
  for (final i in [1, 2]) {
    await repo.addQuestion(set.id, content: 'Câu I.$i', options: mcqOptions);
  }
  for (final i in [1, 2]) {
    await repo.addQuestion(
      set.id,
      type: QuestionType.trueFalse,
      content: 'Câu II.$i',
      options: statements,
      lockOptionOrder: i == 2,
    );
  }
  for (final answers in [
    ['0,5', '0,50'],
    ['-12'],
  ]) {
    await repo.addQuestion(
      set.id,
      type: QuestionType.shortAnswer,
      content: 'Câu III ${answers.first}',
      options: const [],
      shortAnswers: answers,
    );
  }
  return set;
}

/// [addThreePartSet] with nothing missing, shuffled into 101, 102… and so
/// locked.
Future<ExamSet> addShuffledThreePartSet(
  AppDatabase db, {
  int variants = 2,
}) async {
  final set = await addThreePartSet(
    db,
    counts: const SheetPartCounts(
      multipleChoice: 2,
      trueFalse: 2,
      shortAnswer: 2,
    ),
  );
  final repo = VariantRepository(db, newSeed: () => 59);
  await repo.saveVariants(
    set.id,
    await repo.planVariants(
      set.id,
      ShuffleSettings(count: variants, startCode: 101),
    ),
  );
  return (await ExamSetRepository(db).getExamSet(set.id))!;
}

/// [addThreePartSet] with variant 101 and one read sheet, written past the
/// repository: it stores no sheet of such a set until US-62 grades them.
Future<(ExamSet, Submission)> addGradedThreePartSet(AppDatabase db) async {
  final set = await addThreePartSet(db);
  final [variant] = await VariantRepository(db)
      .addVariants(set.id, [threePartDraft]);
  final submission = Submission(
    id: 'three-part-sheet',
    variantId: variant.id,
    rawMarks: const [
      [0, 0, 1, 0],
      [1, 0, 0, 0],
    ],
    status: SubmissionStatus.needsReview,
    scannedAt: DateTime(2026, 12, 24),
    machineAnswers: const [SheetAnswer(choice: 2), SheetAnswer(choice: 0)],
    partMarks: threePartMarks,
    machinePartAnswers: threePartAnswers,
    machineStatus: SubmissionStatus.needsReview,
  );
  await db
      .into(db.submissions)
      .insert(SubmissionRepository.companionOf(submission));
  return (set, submission);
}
