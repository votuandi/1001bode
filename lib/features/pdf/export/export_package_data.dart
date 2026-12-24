import 'dart:typed_data';

import '../../../core/pdf/answer_sheet_pdf.dart';
import '../../../core/pdf/exam_package_pdf.dart';
import '../../../core/sheet_layout/sheet_layout.dart';
import '../../../domain/exam_header.dart';
import '../../../domain/exam_set.dart';
import '../../../domain/export_file_name.dart';
import '../../../domain/question.dart';
import '../../../domain/variant.dart';
import '../../../domain/variant_preview.dart';
import '../../../l10n/app_localizations.dart';
import '../../exam_set/exam_set_part_fields.dart' show examPartTitle;
import '../../variant/answer_cell_text.dart';
import '../exam_paper_data.dart';
import 'export_options.dart';

/// Wording of the answer sheet, the same as the US-04 sample sheet.
AnswerSheetTexts answerSheetTexts(AppLocalizations l10n) => AnswerSheetTexts(
  title: l10n.sheetPdfTitle,
  name: l10n.sheetPdfName,
  className: l10n.sheetPdfClass,
  studentId: l10n.sheetPdfStudentId,
  variantCode: l10n.sheetPdfVariantCode,
  instructions: l10n.sheetPdfInstructions,
  reminder: l10n.blankReminder,
  parts: SheetPartTexts(
    multipleChoice: l10n.sheetPdfPartOne,
    trueFalse: l10n.sheetPdfPartTwo,
    shortAnswer: l10n.sheetPdfPartThree,
    question: l10n.sheetPdfQuestion,
    trueLabel: l10n.sheetPdfTrue,
    falseLabel: l10n.sheetPdfFalse,
  ),
);

/// QR of the sheet of [variant]: v2 with the counts of each part for a
/// "3 phần" set, both from the stored keys.
SheetQrPayload _sheetPayload(ExamSet examSet, Variant variant) =>
    switch (variant.partCounts) {
      null => SheetQrPayload(
        shortId: examSet.shortId,
        variantCode: '${variant.code}',
        questionCount: variant.answerKey.length,
      ),
      final counts => SheetQrPayload.threeParts(
        shortId: examSet.shortId,
        variantCode: '${variant.code}',
        partCounts: counts,
      ),
    };

/// The package of [options] from what is stored: exam papers in the stored
/// order (US-20), a sheet per variant whose QR names the set, the code and
/// the question count (US-21-AC1), and the answer key from the stored keys.
///
/// Throws [VariantMismatch] when a picked code is missing or does not fit
/// [examSet] or [questions], and [MissingPaperImage] when a picture is
/// missing.
ExamPackageRequest examPackageRequest({
  required ExamSet examSet,
  required PrintHeader printHeader,
  required List<Variant> variants,
  required List<QuestionWithOptions> questions,
  required Map<String, Uint8List> images,
  required AppLocalizations l10n,
  required ExportOptions options,
}) {
  final byCode = {for (final v in variants) v.code: v};
  final picked = [
    for (final code in options.codes)
      byCode[code] ?? (throw VariantMismatch('Variant $code is missing')),
  ];
  if (picked.isEmpty) throw ArgumentError('No variant picked');
  for (final v in picked) {
    checkVariantKind(examSet, v);
  }
  final withPaper = options.withPaper;
  final table = AnswerTable.of(picked);

  return ExamPackageRequest(
    kind: options.kind,
    copies:
        options.kind == ExamPackageKind.combined ||
            options.kind == ExamPackageKind.shared
        ? options.copies
        : 1,
    interleave: options.interleave,
    sheetTexts: answerSheetTexts(l10n),
    names: ExamPackageNames(exportFileStem(examSet)),
    variants: [
      for (final v in picked)
        PackageVariant(
          code: v.code,
          paper: withPaper
              ? examPaperFor(
                  examSet: examSet,
                  printHeader: printHeader,
                  variant: v,
                  questions: questions,
                  images: images,
                  l10n: l10n,
                )
              : null,
          sheet: _sheetPayload(examSet, v),
        ),
    ],
    answerKey: options.includeAnswerKey
        ? AnswerKeyDoc(
            title: l10n.exportAnswerKeyTitle(examSet.title),
            subtitle: [
              ?examSet.subject,
              if (examSet.grade case final g?) l10n.exportAnswerKeyGrade(g),
              l10n.exportAnswerKeyCodes(table.codes.length),
            ].join(' · '),
            codes: table.codes,
            sections: [
              for (final section in table.sections)
                AnswerKeySection(
                  title: switch (section.part) {
                    final part? => examPartTitle(l10n, part),
                    null => null,
                  },
                  questionHeader: switch (section.part) {
                    final part? => l10n.examPartName(part.numeral),
                    null => l10n.exportAnswerKeyQuestion,
                  },
                  columns: [
                    for (var c = 0; c < table.codes.length; c++)
                      [
                        for (var r = 0; r < section.questionCount; r++)
                          answerCellText(l10n, section.cell(r, c)),
                      ],
                  ],
                ),
            ],
            footer: l10n.exportAnswerKeyFooter,
            // US-28-AC4: what the mark of a "cho điểm mọi bài" question means.
            note: table.hasScoreAll
                ? l10n.answerKeyScoreAllNote(scoreAllMark)
                : null,
          )
        : null,
  );
}
