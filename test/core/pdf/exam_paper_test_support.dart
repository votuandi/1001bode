import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/core/pdf/exam_paper_pdf.dart';
import 'package:bode1001/domain/exam_header.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant.dart';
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
