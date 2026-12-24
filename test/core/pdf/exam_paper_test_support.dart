import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/core/pdf/exam_paper_pdf.dart';
import 'package:bode1001/domain/exam_header.dart';
import 'package:bode1001/domain/exam_parts.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/domain/variant_parts.dart';
import 'package:bode1001/features/pdf/exam_paper_data.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

final examL10n = lookupAppLocalizations(const Locale('vi'));

ExamPaperFonts examFonts() {
  ByteData read(String path) =>
      File(path).readAsBytesSync().buffer.asByteData();
  return ExamPaperFonts(
    regular: read(ExamPaperFonts.regularAsset),
    bold: read(ExamPaperFonts.boldAsset),
    math: read(ExamPaperFonts.mathAsset),
  );
}

final sampleExamSet = ExamSet(
  id: 'set-1',
  shortId: 'ABC123',
  title: 'Kiểm tra 15 phút',
  subject: 'Toán',
  grade: 10,
  durationMin: 45,
  maxScore: 10,
  roundingStep: 0.25,
  status: ExamSetStatus.locked,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  examPeriod: 'Kiểm tra giữa kỳ I',
);

const samplePrintHeader = PrintHeader(
  department: 'Sở GD&ĐT Hà Nội',
  school: 'Trường THPT Chu Văn An',
  group: 'Tổ Toán – Tin',
  schoolYear: '2026–2027',
);

/// Question [position] with options "Đáp án `position`-`k`"; option 0 is
/// correct. [content] and [option] override the text.
QuestionWithOptions sampleQuestion(
  int position, {
  String? groupId,
  String? passage,
  String? content,
  String Function(int k)? option,
  String? imagePath,
}) {
  final id = 'q$position';
  return QuestionWithOptions(
    Question(
      id: id,
      examSetId: 'set-1',
      position: position,
      groupId: groupId,
      passage: passage,
      type: QuestionType.mcq4,
      content: content ?? 'Nội dung câu gốc số $position',
      imagePath: imagePath,
      lockOptionOrder: false,
    ),
    [
      for (var k = 0; k < 4; k++)
        AnswerOption(
          id: '$id-$k',
          questionId: id,
          originalIndex: k,
          content: option?.call(k) ?? 'Đáp án $position-$k',
          isCorrect: k == 0,
        ),
    ],
  );
}

/// A variant that prints the questions back to front with each option list
/// rotated by the printed index, so nothing stays in authoring order.
Variant sampleVariant(int count, {int code = 101}) {
  final order = [for (var i = count - 1; i >= 0; i--) i];
  final options = [
    for (var i = 0; i < count; i++) [for (var k = 0; k < 4; k++) (k + i) % 4],
  ];
  return Variant(
    id: 'v$code',
    examSetId: 'set-1',
    code: code,
    seed: 7,
    questionOrder: order,
    optionOrders: options,
    answerKey: [for (final o in options) o.indexOf(0)],
    contentHash: 'hash',
  );
}

final threePartExamSet = ExamSet(
  id: 'set-3',
  shortId: 'XYZ789',
  title: 'Thi thử tốt nghiệp',
  subject: 'Toán',
  grade: 12,
  durationMin: 90,
  maxScore: 10,
  roundingStep: 0.25,
  status: ExamSetStatus.locked,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  examPeriod: 'Thi thử tốt nghiệp',
  kind: ExamSetKind.threeParts,
);

/// Question of a "3 phần" set; its text names its original place. Statement
/// k of a Đúng/Sai question is Đúng when `position + k` is even; a short
/// answer accepts "d,5" and "d,50", d being the last digit of `position`.
QuestionWithOptions partQuestion(
  QuestionType type,
  int position, {
  String? content,
  String Function(int k)? option,
  String? imagePath,
  String? optionImagePath,
  String? groupId,
  String? passage,
}) {
  final id = 'p$position';
  final short = type == QuestionType.shortAnswer;
  return QuestionWithOptions(
    Question(
      id: id,
      examSetId: threePartExamSet.id,
      position: position,
      type: type,
      content: content ?? 'Nội dung gốc $position.',
      imagePath: imagePath,
      lockOptionOrder: false,
      groupId: groupId,
      passage: passage,
      shortAnswers: short
          ? ['${position % 10},5', '${position % 10},50']
          : const [],
    ),
    [
      if (!short)
        for (var k = 0; k < 4; k++)
          AnswerOption(
            id: '$id-$k',
            questionId: id,
            originalIndex: k,
            content: option?.call(k) ?? 'Ý $position-$k.',
            imagePath: k == 1 ? optionImagePath : null,
            isCorrect: type == QuestionType.mcq4
                ? k == 0
                : (position + k).isEven,
          ),
    ],
  );
}

/// [partQuestion]s of the three parts, positions running on.
List<QuestionWithOptions> partQuestions(SheetPartCounts counts) => [
  for (final (i, type) in [
    for (final part in SheetPart.values)
      for (var i = 0; i < counts.of(part); i++) part.type,
  ].indexed)
    partQuestion(type, i),
];

/// Each part back to front, options and statements rotated by the printed
/// index and [code].
Variant partVariant(List<QuestionWithOptions> questions, {int code = 101}) {
  List<QuestionWithOptions> of(QuestionType type) => [
    for (final q in questions.reversed)
      if (q.question.type == type) q,
  ];
  List<List<int>> orders(int count) => [
    for (var i = 0; i < count; i++)
      [for (var k = 0; k < 4; k++) (k + i + code) % 4],
  ];
  List<int> places(List<QuestionWithOptions> part) => [
    for (final q in part) q.question.position,
  ];
  final part1 = of(QuestionType.mcq4);
  final part2 = of(QuestionType.trueFalse);
  final part3 = of(QuestionType.shortAnswer);
  final options = orders(part1.length);
  final statements = orders(part2.length);
  return Variant(
    id: 'v$code',
    examSetId: threePartExamSet.id,
    code: code,
    seed: 7,
    questionOrder: places(part1),
    optionOrders: options,
    answerKey: [for (final o in options) o.indexOf(0)],
    contentHash: 'hash',
    trueFalse: TrueFalsePart(
      questionOrder: places(part2),
      statementOrders: statements,
      answerKey: [
        for (final (i, q) in part2.indexed)
          [for (final k in statements[i]) q.options[k].isCorrect],
      ],
    ),
    shortAnswer: ShortAnswerPart(
      questionOrder: places(part3),
      answerKey: [for (final q in part3) q.question.shortAnswers],
    ),
  );
}

ExamPaper partPaper(
  List<QuestionWithOptions> questions, {
  Variant? variant,
  Map<String, Uint8List> images = const {},
  double fontSize = examPaperDefaultFontSize,
}) => examPaperFor(
  examSet: threePartExamSet,
  printHeader: samplePrintHeader,
  variant: variant ?? partVariant(questions),
  questions: questions,
  images: images,
  l10n: examL10n,
  fontSize: fontSize,
);

ExamPaper samplePaper(
  List<QuestionWithOptions> questions,
  Variant variant, {
  Map<String, Uint8List> images = const {},
  double fontSize = examPaperDefaultFontSize,
}) => examPaperFor(
  examSet: sampleExamSet,
  printHeader: samplePrintHeader,
  variant: variant,
  questions: questions,
  images: images,
  l10n: examL10n,
  fontSize: fontSize,
);

Future<Uint8List> buildSample(ExamPaper paper) =>
    buildExamPaperPdf(paper, examFonts(), compress: false);
