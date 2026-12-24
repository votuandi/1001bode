import 'dart:typed_data';

import '../../core/pdf/exam_paper_pdf.dart';
import '../../domain/exam_header.dart';
import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../../domain/question_draft.dart' show optionLetter;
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

/// A "3 phần" set cannot be printed yet: a paper or key with Phần I alone is
/// wrong (US-60 prints all three).
class ThreePartPrintingUnsupported extends VariantMismatch {
  ThreePartPrintingUnsupported(String examSetId)
    : super('Exam set $examSetId has three parts');
}

/// Throws [ThreePartPrintingUnsupported] for a "3 phần" set.
void refuseThreeParts(ExamSet examSet) {
  if (examSet.kind == ExamSetKind.threeParts) {
    throw ThreePartPrintingUnsupported(examSet.id);
  }
}

/// The exam paper of [variant]: questions and options in the order stored
/// with the variant (`question_order`, `option_orders`; US-20-AC1, AGENTS.md
/// rule 4), the header from Cài đặt and the exam set (US-19).
///
/// [images] maps every path of [paperImagePaths] to its bytes. Throws
/// [VariantMismatch] when the variant does not fit [questions] or the set
/// has three parts (US-60 prints them) and [MissingPaperImage] when a picture
/// is missing.
ExamPaper examPaperFor({
  required ExamSet examSet,
  required PrintHeader printHeader,
  required Variant variant,
  required List<QuestionWithOptions> questions,
  required Map<String, Uint8List> images,
  required AppLocalizations l10n,
  double? fontSize,
}) {
  refuseThreeParts(examSet);
  final printed = previewVariant(variant, questions);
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
      for (final q in printed)
        ExamPaperQuestion(
          content: q.content,
          passage: switch (q.passage) {
            final p? => '${l10n.groupInstruction(p.first, p.last)}\n${p.text}',
            null => null,
          },
          image: image(q.imagePath),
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
      end: l10n.examPaperEnd,
    ),
  );
}
