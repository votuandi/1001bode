import 'question_draft.dart';

/// What can be wrong with a question read from pasted text (US-15).
enum PasteProblemKind {
  /// No question text.
  missingContent,

  invalidFormula,

  /// Answer [PasteProblem.option] is absent or blank.
  missingOption,

  /// Neither `*` nor an "Đáp án: X" line names the correct answer.
  missingCorrect,

  /// Several answers are marked with `*`.
  multipleCorrect,

  /// `*` and "Đáp án: X" (or two "Đáp án" lines) name different answers.
  conflictingAnswer,

  /// Answer letter [PasteProblem.option] appears twice; the first is kept.
  duplicateOption,

  /// An answer past D ([PasteProblem.option] is 4 for E); it is dropped.
  extraOption,

  /// Unsupported Word Equation or OLE object.
  unsupportedEquation,

  /// Missing, unsupported or multiple embedded pictures in one field.
  unsupportedImage,
}

/// One problem of a [PastedQuestion]; [option] is the answer index (0 = A)
/// for the kinds about one answer.
class PasteProblem {
  const PasteProblem(this.kind, [this.option]);

  final PasteProblemKind kind;
  final int? option;

  @override
  bool operator ==(Object other) =>
      other is PasteProblem && other.kind == kind && other.option == option;

  @override
  int get hashCode => Object.hash(kind, option);

  @override
  String toString() => 'PasteProblem($kind, $option)';
}

/// A question read from pasted text, before it is added to the exam set.
class PastedQuestion {
  const PastedQuestion({
    this.number,
    required this.draft,
    this.readProblems = const [],
  });

  /// The number written in the text ("Câu 7." → 7), null when there was none.
  final int? number;

  final QuestionDraft draft;

  /// Problems found while reading that the draft alone cannot show.
  final List<PasteProblem> readProblems;

  /// Everything that keeps the question from being added. An unclear correct
  /// answer is never guessed (US-15-AC3): it stays empty and is reported.
  List<PasteProblem> get problems {
    final unclear = readProblems.any(
      (p) =>
          p.kind == PasteProblemKind.multipleCorrect ||
          p.kind == PasteProblemKind.conflictingAnswer,
    );
    return [
      if (draft.missingContent)
        const PasteProblem(PasteProblemKind.missingContent),
      if (draft.invalidContentFormula)
        const PasteProblem(PasteProblemKind.invalidFormula),
      for (final i in draft.invalidOptionFormulas)
        PasteProblem(PasteProblemKind.invalidFormula, i),
      ...readProblems,
      for (final i in draft.missingOptions.toList()..sort())
        PasteProblem(PasteProblemKind.missingOption, i),
      if (draft.missingCorrect && !unclear)
        const PasteProblem(PasteProblemKind.missingCorrect),
    ];
  }

  bool get isValid => problems.isEmpty;

  /// The question after the teacher fixed it in the preview: only [draft]
  /// decides what is still wrong.
  PastedQuestion edited(QuestionDraft draft) => PastedQuestion(
    number: number,
    draft: draft,
    readProblems: [
      for (final problem in readProblems)
        if (problem.kind == PasteProblemKind.unsupportedEquation ||
            problem.kind == PasteProblemKind.unsupportedImage)
          problem,
    ],
  );
}

/// Splits [text] pasted from Word, Zalo or a web page into questions
/// (US-15). Pure Dart.
///
/// A question starts with "Câu 1." / "Câu 1:" / "1." / "1)"; answers start
/// with "A." / "A)" / "a."; the correct answer has `*` before its letter or
/// is named by an "Đáp án: C" line after the answers. Line breaks inside the
/// question and its answers are kept; spaces are tidied. Text before the
/// first question without answers (a title) and after an "Đáp án" line (an
/// explanation) is skipped.
List<PastedQuestion> parsePastedQuestions(String text) {
  final questions = <PastedQuestion>[];
  _Builder? current;

  void finish() {
    final built = current?.build();
    if (built != null) questions.add(built);
    current = null;
  }

  for (final raw in _lines(text)) {
    final line = _tidy(raw);
    final builder = current;
    if (line.isEmpty) {
      builder?.blank = true;
      continue;
    }

    final head = _questionHead.firstMatch(line);
    if (head != null) {
      finish();
      current = _Builder(int.parse(head[1]!))..text(head[2]!);
      continue;
    }

    final numbered = _numberHead.firstMatch(line);
    if (numbered != null) {
      final number = int.parse(numbered[1]!);
      if (builder == null ||
          builder.hasOptions ||
          builder.answered ||
          (builder.number != null && number == builder.number! + 1)) {
        finish();
        current = _Builder(number)..text(numbered[2]!);
        continue;
      }
    }

    if (builder != null && !builder.answered) {
      final answer = _answerLine.firstMatch(line);
      if (answer != null) {
        builder.answer(_letterIndex(answer[1]!));
        continue;
      }
    }

    final options = _options(raw);
    if (options != null) {
      // Answers after an "Đáp án" line (or a new block of answers after a
      // full one) begin a question without a number.
      if (builder == null || builder.answered) {
        finish();
        current = _Builder(null);
      }
      for (final option in options) {
        current!.option(option);
      }
      continue;
    }

    if (builder == null) {
      current = _Builder(null)..text(line);
    } else if (builder.answered) {
      // An explanation ("Lời giải: …") after the answer line.
    } else if (builder.blank && builder.optionsRead == optionCount) {
      // A blank line after four answers: the next question has no number.
      finish();
      current = _Builder(null)..text(line);
    } else {
      builder.text(line);
    }
  }
  finish();
  return questions;
}

/// "Câu 1." "Câu 1:" "Câu 1)" "Câu1" — "Câu" may be typed with a combining
/// circumflex.
final _questionHead = RegExp(
  r'^c(?:â|a\u0302|a)u\s*(\d+)\s*[.:)]?\s*(.*)$',
  caseSensitive: false,
  unicode: true,
);

/// "1." "1)" but not "1.5".
final _numberHead = RegExp(r'^(\d+)\s*[.)](?!\d)\s*(.*)$');

/// "Đáp án: C", "ĐÁP ÁN C.", "Đáp án đúng: c", "ĐA: C" (the short form needs
/// its colon). "á" may be typed with a combining acute accent.
final _answerLine = RegExp(
  r'^(?:(?:đ|d)(?:á|a\u0301|a)p\s*(?:á|a\u0301|a)n'
  r'(?:\s*(?:đ|d)(?:ú|u\u0301|u)ng)?\s*[:.\-–]?|(?:đ|d)\s*/?\s*a\s*:)'
  r'\s*\*?\s*([a-d])\s*[.)]?$',
  caseSensitive: false,
  unicode: true,
);

/// One answer: optional `*`, a letter A–H (a–d in lower case), "." or ")",
/// optional `*`, the text.
final _optionHead = RegExp(
  r'^(\*?)\s*([A-Ha-d])\s*[.)]\s*(\*?)\s*(.*)$',
  unicode: true,
);

/// Where a second answer starts on the same line: after a tab or two spaces.
final _inlineOption = RegExp(
  r'(?<=\S)(?:[ \u00a0]*\t[ \t\u00a0]*|[ \u00a0]{2,})(?=\*?\s*[A-Da-d]\s*[.)])',
);

class _Option {
  const _Option(this.index, this.text, {required this.starred});

  final int index;
  final String text;
  final bool starred;
}

/// The answers on [raw] (one, or several laid out with tabs), or null when
/// the line is not an answer.
List<_Option>? _options(String raw) {
  final cleaned = _invisible(raw).trim();
  final first = _option(cleaned);
  if (first == null) return null;
  final parts = cleaned.split(_inlineOption);
  if (parts.length > 1) {
    final options = [for (final part in parts) _option(part.trim())];
    final consecutive = [
      for (var i = 1; i < options.length; i++)
        options[i] != null &&
            options[i - 1] != null &&
            options[i]!.index == options[i - 1]!.index + 1,
    ].every((ok) => ok);
    if (consecutive) return [for (final o in options) o!];
  }
  return [first];
}

_Option? _option(String text) {
  final match = _optionHead.firstMatch(text);
  if (match == null) return null;
  return _Option(
    _letterIndex(match[2]!),
    _collapse(match[4]!),
    starred: match[1]!.isNotEmpty || match[3]!.isNotEmpty,
  );
}

int _letterIndex(String letter) =>
    letter.toUpperCase().codeUnitAt(0) - 'A'.codeUnitAt(0);

/// Key of [_Builder.options] collecting the text of a dropped answer.
const _dropped = -1;

/// Collects the lines of one question.
class _Builder {
  _Builder(this.number);

  final int? number;
  final _content = <String>[];
  final options = <int, List<String>>{};
  final _starred = <int>{};
  final _problems = <PasteProblem>[];
  int? _named;
  var _conflict = false;

  /// The last answer added, for its continuation lines.
  int? _lastOption;

  /// The answer line was read; later text is an explanation.
  bool answered = false;

  /// A blank line was seen since the last text.
  bool blank = false;

  bool get hasOptions => options.isNotEmpty;

  /// Number of answers A–D read so far.
  int get optionsRead => options.keys.where((k) => k != _dropped).length;

  void text(String line) {
    blank = false;
    if (line.isEmpty) return;
    final last = _lastOption;
    if (last == null) {
      _content.add(line);
    } else {
      options[last]!.add(line);
    }
  }

  void option(_Option option) {
    blank = false;
    if (option.index >= optionCount) {
      _problems.add(PasteProblem(PasteProblemKind.extraOption, option.index));
      _discard();
      return;
    }
    if (options.containsKey(option.index)) {
      _problems.add(
        PasteProblem(PasteProblemKind.duplicateOption, option.index),
      );
      _discard();
      return;
    }
    options[option.index] = [if (option.text.isNotEmpty) option.text];
    if (option.starred) _starred.add(option.index);
    _lastOption = option.index;
  }

  /// Sends the dropped answer's text and continuation lines nowhere, so they
  /// do not run into the question or another answer.
  void _discard() {
    options[_dropped] = [];
    _lastOption = _dropped;
  }

  void answer(int index) {
    final previous = _named;
    if (previous != null && previous != index) _conflict = true;
    _named = index;
    answered = true;
  }

  PastedQuestion? build() {
    final real = {
      for (final e in options.entries)
        if (e.key != _dropped) e.key: e.value,
    };
    // A title or note before the first question: no answers, no answer line.
    if (number == null && real.isEmpty && _named == null) return null;

    final problems = [..._problems];
    int? correct;
    if (_starred.length > 1) {
      problems.insert(0, const PasteProblem(PasteProblemKind.multipleCorrect));
    } else if (_conflict ||
        (_starred.length == 1 && _named != null && _starred.single != _named)) {
      problems.insert(
        0,
        const PasteProblem(PasteProblemKind.conflictingAnswer),
      );
    } else {
      correct = _starred.isNotEmpty ? _starred.single : _named;
    }
    return PastedQuestion(
      number: number,
      draft: QuestionDraft(
        content: _content.join('\n'),
        options: List.unmodifiable([
          for (var i = 0; i < optionCount; i++)
            (real[i] ?? const []).join('\n'),
        ]),
        correctIndex: correct,
      ),
      readProblems: List.unmodifiable(problems),
    );
  }
}

/// Lines of [text]: Windows, old Mac and Unicode line breaks, and Word's soft
/// line break (Shift+Enter, U+000B).
List<String> _lines(String text) =>
    text.split(RegExp('\r\n|[\r\n\u000b\u000c\u0085\u2028\u2029]'));

/// [line] without invisible characters, with runs of spaces collapsed.
String _tidy(String line) => _collapse(_invisible(line));

String _invisible(String line) => line
    .replaceAll(RegExp('[\u200b-\u200d\u2060\ufeff\u00ad]'), '')
    .replaceAll(RegExp('[\u00a0\u2007\u202f\u3000]'), ' ');

String _collapse(String text) => text.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
