import '../../domain/question_draft.dart';
import '../../l10n/app_localizations.dart';

/// "a Đúng, b Sai, c Đúng, d Sai" for the statements of a true/false
/// question, in words so it never depends on colour (US-56-AC4).
String verdictsText(AppLocalizations l10n, List<bool> verdicts) => [
  for (final (i, verdict) in verdicts.indexed)
    '${statementLetter(i)} '
        '${verdict ? l10n.statementTrue : l10n.statementFalse}',
].join(', ');
