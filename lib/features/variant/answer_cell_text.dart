import '../../domain/variant_preview.dart';
import '../../l10n/app_localizations.dart';

/// "B", "Đ S Đ S" or "0,5 / 0,50": one cell of the answer table. All accepted
/// answers are shown, never joined by commas, which are part of them.
String answerCellText(AppLocalizations l10n, AnswerCell cell) => switch (cell) {
  LetterCell(:final letter) => letter,
  VerdictsCell(:final verdicts) => [
    for (final v in verdicts)
      v ? l10n.statementTrueShort : l10n.statementFalseShort,
  ].join(' '),
  ShortAnswerCell(:final answers) => answers.join(' / '),
};
