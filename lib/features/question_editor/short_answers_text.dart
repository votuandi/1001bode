import '../../l10n/app_localizations.dart';

/// "Đáp số: 0,5 hoặc 0,50": never joined by commas, which are part of the
/// answers.
String shortAnswersText(AppLocalizations l10n, List<String> answers) =>
    l10n.shortAnswerSummary(answers.join(l10n.shortAnswerOr));
