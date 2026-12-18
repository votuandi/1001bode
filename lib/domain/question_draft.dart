import 'question.dart';

/// Number of answer options of a [QuestionType.mcq4] question (A–D).
const optionCount = 4;

/// Letter of option [index]: 0 → A … 3 → D.
String optionLetter(int index) => String.fromCharCode(0x41 + index);

/// Whether a stored question is complete (US-11-AC3): it has content, four
/// non-blank answers and exactly one correct answer.
bool isQuestionComplete(QuestionWithOptions question) =>
    !_isBlank(question.question.content) &&
    question.options.length == optionCount &&
    question.options.every((o) => !_isBlank(o.content)) &&
    question.options.where((o) => o.isCorrect).length == 1;

/// What the question editor (S04) holds for one question while it is typed.
///
/// Immutable; [correctIndex] makes "exactly one correct answer" (US-11-AC1)
/// impossible to break: choosing another answer replaces the old choice.
class QuestionDraft {
  const QuestionDraft({
    this.content = '',
    this.options = const ['', '', '', ''],
    this.correctIndex,
  });

  /// Draft of a stored question, options in A–D order. A stored question with
  /// several correct answers keeps the first one.
  factory QuestionDraft.fromQuestion(QuestionWithOptions stored) {
    final options = List.filled(optionCount, '');
    int? correct;
    for (final option in stored.options) {
      final index = option.originalIndex;
      if (index < 0 || index >= optionCount) continue;
      options[index] = option.content;
      if (option.isCorrect) correct ??= index;
    }
    return QuestionDraft(
      content: stored.question.content,
      options: List.unmodifiable(options),
      correctIndex: correct,
    );
  }

  final String content;

  /// Texts of A, B, C, D, kept exactly as typed (line breaks included).
  final List<String> options;
  final int? correctIndex;

  QuestionDraft withContent(String value) => QuestionDraft(
    content: value,
    options: options,
    correctIndex: correctIndex,
  );

  QuestionDraft withOption(int index, String value) => QuestionDraft(
    content: content,
    options: List.unmodifiable([...options]..[index] = value),
    correctIndex: correctIndex,
  );

  QuestionDraft withCorrect(int index) =>
      QuestionDraft(content: content, options: options, correctIndex: index);

  bool get missingContent => _isBlank(content);

  /// Indexes (0 = A) of blank answers.
  Set<int> get missingOptions => {
    for (final (i, text) in options.indexed)
      if (_isBlank(text)) i,
  };

  bool get missingCorrect => correctIndex == null;

  bool get isComplete =>
      !missingContent && missingOptions.isEmpty && !missingCorrect;

  /// Nothing typed or chosen yet.
  bool get isBlank =>
      missingContent && missingOptions.length == optionCount && missingCorrect;

  /// Index of the first earlier answer with the same text (spaces ignored at
  /// the ends and collapsed inside), or null. Blank answers never match.
  int? duplicateOf(int index) {
    final text = _normalize(options[index]);
    if (text.isEmpty) return null;
    for (var i = 0; i < index; i++) {
      if (_normalize(options[i]) == text) return i;
    }
    return null;
  }

  /// The four options to store, A–D, with only [correctIndex] correct.
  List<OptionDraft> toOptionDrafts() => [
    for (final (i, text) in options.indexed)
      OptionDraft(content: text, isCorrect: i == correctIndex),
  ];

  @override
  bool operator ==(Object other) =>
      other is QuestionDraft &&
      other.content == content &&
      other.correctIndex == correctIndex &&
      _sameList(other.options, options);

  @override
  int get hashCode =>
      Object.hash(content, correctIndex, Object.hashAll(options));
}

bool _isBlank(String text) => text.trim().isEmpty;

String _normalize(String text) => text.trim().replaceAll(RegExp(r'\s+'), ' ');

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
