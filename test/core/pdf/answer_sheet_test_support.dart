import 'package:bode1001/core/pdf/answer_sheet_ops.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Chữ in trên phiếu lấy đúng từ l10n tiếng Việt như màn hình dùng.
AnswerSheetTexts viTexts() {
  final l10n = lookupAppLocalizations(const Locale('vi'));
  return AnswerSheetTexts(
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
}
