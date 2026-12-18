import 'option_lock_phrases.dart';

/// Whether answer [text] contains one of [phrases] (by default
/// [optionLockPhrases]): it names other answers, so their order should stay
/// as written (US-14).
bool namesOtherOptions(String text, {List<String>? phrases}) {
  final normalized = _normalize(text);
  if (normalized.isEmpty) return false;
  final patterns = phrases == null ? _defaultPatterns : _compile(phrases);
  return patterns.any((p) => p.hasMatch(normalized));
}

/// Index (0 = A) of the first of [options] that names other answers, or null.
int? optionNamingOthers(List<String> options) {
  for (final (i, text) in options.indexed) {
    if (namesOtherOptions(text)) return i;
  }
  return null;
}

final _defaultPatterns = _compile(optionLockPhrases);

List<RegExp> _compile(List<String> phrases) => [
  for (final phrase in phrases)
    if (_normalize(phrase).isNotEmpty)
      RegExp(
        '(?<![\\p{L}\\p{N}])'
        '${RegExp.escape(_normalize(phrase)).replaceAll('#', '[a-d]')}'
        '(?![\\p{L}\\p{N}])',
        unicode: true,
      ),
];

/// Lower case, one space between words and after each comma.
String _normalize(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'\s*,\s*'), ', ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
