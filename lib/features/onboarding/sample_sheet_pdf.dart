import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/pdf/answer_sheet_pdf.dart';
import '../../core/sheet_layout/sheet_layout.dart';
import '../../data/providers.dart';
import '../../domain/exam_set.dart';
import '../../domain/sample_exam_set.dart';
import '../../domain/variant.dart';
import '../../l10n/app_localizations.dart';
import '../pdf/export/export_package_data.dart' show answerSheetTexts;
import '../pdf/sample_sheet_providers.dart' show answerSheetFontsProvider;

/// Answer sheet of [variant] filled as a student would (US-33): the stored
/// answer key except [sampleWrongQuestions], SBD [sampleStudentCode] and the
/// variant code. Its QR is the real one of [examSet], so the app grades it.
Future<Uint8List> buildSampleSheetPdf({
  required ExamSet examSet,
  required Variant variant,
  required AnswerSheetTexts texts,
  required AnswerSheetFonts fonts,
}) {
  final questionCount = variant.answerKey.length;
  return buildAnswerSheetPdf(
    layout: layoutFor(questionCount: questionCount),
    payload: SheetQrPayload(
      shortId: examSet.shortId,
      variantCode: '${variant.code}',
      questionCount: questionCount,
    ),
    texts: texts,
    fonts: fonts,
    fill: SheetFill(
      choices: sampleSheetChoices(variant.answerKey),
      studentId: sampleStudentCode,
    ),
  );
}

/// The filled sample sheet of [examSetId] and the set itself; null when the
/// set or its variant [sampleSheetVariantCode] is gone.
final sampleSheetPdfProvider = FutureProvider.autoDispose
    .family<({ExamSet examSet, Uint8List pdf})?, String>((
      ref,
      examSetId,
    ) async {
      final examSet = await ref
          .watch(examSetRepositoryProvider)
          .getExamSet(examSetId);
      if (examSet == null) return null;
      final variant = await ref
          .watch(variantRepositoryProvider)
          .findByCode(examSetId, sampleSheetVariantCode);
      if (variant == null) return null;
      final fonts = await ref.watch(answerSheetFontsProvider.future);
      // The app is Vietnamese only (`BodeApp.locale`).
      final l10n = lookupAppLocalizations(const Locale('vi'));
      final pdf = await buildSampleSheetPdf(
        examSet: examSet,
        variant: variant,
        texts: answerSheetTexts(l10n),
        fonts: fonts,
      );
      return (examSet: examSet, pdf: pdf);
    });
