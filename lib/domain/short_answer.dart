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
