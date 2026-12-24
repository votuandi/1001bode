import 'sheet_layout/sheet_constants_v2.dart';

/// Most characters an answer has: the sheet has this many columns.
const maxShortAnswerLength = SheetV2.shortAnswerColumns;

final _shortAnswer = RegExp(r'^-?[0-9]+(,[0-9]+)?$');

/// Whether [answer] can be filled in on the sheet (US-54): 1–4 characters,
/// digits with at most one minus sign, in front, and at most one comma,
/// between two digits. The only place this rule is written, for the editor
/// and the reader; nothing is trimmed or converted here.
bool isValidShortAnswer(String answer) =>
    answer.length <= maxShortAnswerLength && _shortAnswer.hasMatch(answer);
