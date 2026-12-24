import 'dart:typed_data';

import '../../core/pdf/exam_paper_pdf.dart';
import '../../domain/exam_header.dart';
import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../../domain/question_draft.dart' show optionLetter, statementLetter;
import '../../domain/variant.dart';
import '../../domain/variant_preview.dart';
import '../../l10n/app_localizations.dart';
import '../settings/exam_header_preview.dart' show examHeaderLineText;

/// A picture the paper needs was not found; the PDF is not built without it
/// (AGENTS.md rule 2).
class MissingPaperImage implements Exception {
  const MissingPaperImage(this.path);

  final String path;

  @override
  String toString() => 'MissingPaperImage: $path';
}

/// Stored picture paths a paper of [questions] prints.
Set<String> paperImagePaths(List<QuestionWithOptions> questions) => {
  for (final q in questions) ...[
    ?q.question.imagePath,
    for (final o in q.options) ?o.imagePath,
  ],
};

/// Throws [VariantMismatch] unless [variant] stores Phần II and III exactly
/// when [examSet] is a "3 phần" set: printed otherwise, the paper, sheet or
/// key would lack questions.
void checkVariantKind(ExamSet examSet, Variant variant) {
  final threeParts = examSet.kind == ExamSetKind.threeParts;
  if ((variant.trueFalse != null) != threeParts ||
      (variant.shortAnswer != null) != threeParts) {
    throw VariantMismatch(
      'Variant ${variant.code} has other parts than its exam set',
    );
  }
}

/// "PHẦN II. …" above the [count] questions of [part] (US-60).
ExamPaperPartHeading _partHeading(
  AppLocalizations l10n,
  SheetPart part,
  int count,
) => switch (part) {
  SheetPart.multipleChoice => ExamPaperPartHeading(
    title: l10n.examPaperPartOne,
    instruction: l10n.examPaperPartOneGuide(count),
  ),
  SheetPart.trueFalse => ExamPaperPartHeading(
    title: l10n.examPaperPartTwo,
    instruction: l10n.examPaperPartTwoGuide(count),
  ),
  SheetPart.shortAnswer => ExamPaperPartHeading(
    title: l10n.examPaperPartThree,
    instruction: l10n.examPaperPartThreeGuide(count),
  ),
};

/// The exam paper of [variant]: questions and options in the order stored
/// with the variant (`question_order`, `option_orders`; US-20-AC1, AGENTS.md
/// rule 4), the header from Cài đặt and the exam set (US-19). A "3 phần" set
/// prints its parts in turn, each numbered from 1 (US-60).
///
/// [images] maps every path of [paperImagePaths] to its bytes. Throws
/// [VariantMismatch] when the variant does not fit [examSet] or [questions]
/// and [MissingPaperImage] when a picture is missing.
ExamPaper examPaperFor({
  required ExamSet examSet,
  required PrintHeader printHeader,
  required Variant variant,
  required List<QuestionWithOptions> questions,
  required Map<String, Uint8List> images,
  required AppLocalizations l10n,
  double? fontSize,
}) {
  checkVariantKind(examSet, variant);
  final parts = previewParts(variant, questions);
  final header = buildExamHeader(
    printHeader,
    examPeriod: examSet.examPeriod,
    subject: examSet.subject,
    grade: examSet.grade,
    durationMin: examSet.durationMin,
  );

  Uint8List? image(String? path) => switch (path) {
    null => null,
    final p => images[p] ?? (throw MissingPaperImage(p)),
  };

  ExamPaperLine line(HeaderLine line) =>
      ExamPaperLine(examHeaderLineText(l10n, line), switch (line.kind) {
        HeaderLineKind.school ||
        HeaderLineKind.examPeriod => ExamPaperLineStyle.bold,
        HeaderLineKind.group ||
        HeaderLineKind.duration => ExamPaperLineStyle.caption,
        _ => ExamPaperLineStyle.normal,
      });

  return ExamPaper(
    headerLeft: [for (final l in header.left) line(l)],
    headerRight: [for (final l in header.right) line(l)],
    // The set's size (Cài đặt defaults, US-34) unless the screen picks one.
    fontSize: fontSize ?? examSet.paperFontSize,
    questions: [
      for (final (:part, questions: printed) in parts)
        for (final (i, q) in printed.indexed)
          ExamPaperQuestion(
            number: i + 1,
            heading: part != null && i == 0
                ? _partHeading(l10n, part, printed.length)
                : null,
            content: q.content,
            passage: switch (q.passage) {
              final p? =>
                '${l10n.groupInstruction(p.first, p.last)}\n${p.text}',
              null => null,
            },
            image: image(q.imagePath),
            statements: q.type == QuestionType.trueFalse,
            options: [
              for (final o in q.options)
                ExamPaperOption(content: o.content, image: image(o.imagePath)),
            ],
          ),
    ],
    texts: ExamPaperTexts(
      student: l10n.examHeaderStudent,
      variantCode: l10n.examHeaderVariantCode(variant.code),
      pageCount: l10n.examPaperPageCount,
      footer: (page, pages) => l10n.examPaperFooter(variant.code, page, pages),
      questionLabel: l10n.examPaperQuestionLabel,
      optionLabels: [for (var i = 0; i < 4; i++) '${optionLetter(i)}.'],
      statementLabels: [for (var i = 0; i < 4; i++) '${statementLetter(i)})'],
      end: l10n.examPaperEnd,
    ),
  );
}
