/// What pupils can fill in for a "trả lời ngắn" question (US-54): four
/// character columns on the sheet, each a digit, a minus sign or a comma.
library;

/// Most characters an answer has; the sheet has this many columns.
const maxShortAnswerLength = 4;

/// Characters of an answer. A mark read in a column is stored as an index
/// into this string: 0–9 for the digits, 10 for the minus, 11 for the comma.
const shortAnswerSymbols = '0123456789-,';

final _shortAnswer = RegExp(r'^-?[0-9]+(,[0-9]+)?$');

/// Whether [answer] can be filled in on the sheet: 1–4 characters, digits
/// with at most one minus sign, in front, and at most one comma, between two
/// digits. The only place this rule is written; nothing is trimmed or
/// converted here.
bool isValidShortAnswer(String answer) =>
    answer.length <= maxShortAnswerLength && _shortAnswer.hasMatch(answer);

/// [text] as it is written on the sheet: no spaces, a comma for the decimal
/// point, and the minus sign of the sheet for the dashes other apps paste.
/// Nothing else changes, so what cannot be filled in still cannot.
String normalizeShortAnswer(String text) => text
    .replaceAll(RegExp(r'\s'), '')
    .replaceAll('.', ',')
    .replaceAll(RegExp('[\u2212\u2013]'), '-');

/// Why a typed answer is not accepted.
enum ShortAnswerProblem {
  /// [isValidShortAnswer] refuses it.
  notFillable,

  /// The same writing is listed before.
  repeated,
}

/// The problem of each of [answers], null where there is none. A blank one
/// is not an answer yet, and so has none.
List<ShortAnswerProblem?> shortAnswerProblems(List<String> answers) {
  final seen = <String>{};
  return [
    for (final answer in answers)
      if (answer.isEmpty)
        null
      else if (!isValidShortAnswer(answer))
        ShortAnswerProblem.notFillable
      else if (!seen.add(answer))
        ShortAnswerProblem.repeated
      else
        null,
  ];
}

final _shortAnswerStart = RegExp(r'^-?([0-9]+,)?$');

/// Whether typing on can make [answer], refused as it is, valid: `-`, `1,`.
bool isShortAnswerStart(String answer) =>
    answer.length < maxShortAnswerLength && _shortAnswerStart.hasMatch(answer);

/// Other ways to write the values of [answers] that fit on the sheet, e.g.
/// `0,50` for `0,5`, without those already listed. Only offered: a writing
/// is accepted when the teacher picks it.
List<String> shortAnswerSuggestions(List<String> answers) {
  final result = <String>{};
  for (final answer in answers.where(isValidShortAnswer)) {
    final negative = answer.startsWith('-');
    final parts = answer.substring(negative ? 1 : 0).split(',');
    final whole = parts.first.replaceFirst(RegExp('^0+(?=[0-9])'), '');
    var fraction = parts.length == 1
        ? ''
        : parts.last.replaceFirst(RegExp(r'0+$'), '');
    final sign = negative && (whole != '0' || fraction.isNotEmpty) ? '-' : '';
    while (true) {
      final writing = '$sign$whole${fraction.isEmpty ? '' : ',$fraction'}';
      if (!isValidShortAnswer(writing)) break;
      result.add(writing);
      fraction += '0';
    }
  }
  return result.difference(answers.toSet()).toList();
}
