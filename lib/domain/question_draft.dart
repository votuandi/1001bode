import 'formulas.dart';
import 'question.dart';
import 'question_bank.dart';
import 'short_answer.dart';

export 'question.dart' show optionCount;

/// Letter of option [index]: 0 → A … 3 → D.
String optionLetter(int index) => String.fromCharCode(0x41 + index);

/// Letter of statement [index] of a true/false question: 0 → a … 3 → d.
String statementLetter(int index) => String.fromCharCode(0x61 + index);

/// The letter of answer or statement [index] of a [type] question.
String partLetter(QuestionType type, int index) =>
    type == QuestionType.trueFalse
    ? statementLetter(index)
    : optionLetter(index);

/// Whether a stored question is complete (US-11-AC3): it has content and,
/// by type, four non-blank answers with exactly one correct, four non-blank
/// true/false statements each chosen Đúng or Sai (US-56-AC1), or at least one valid short answer. A picture
/// counts as content (US-12: a chart can be the whole answer).
bool isQuestionComplete(QuestionWithOptions question) {
  final q = question.question;
  if (_isEmpty(q.content, q.imagePath) || !validFormulas(q.content)) {
    return false;
  }
  return switch (q.type) {
    QuestionType.mcq4 =>
      _hasFourTexts(question.options) &&
          question.options.where((o) => o.isCorrect).length == 1,
    QuestionType.trueFalse =>
      _hasFourTexts(question.options) &&
          question.options.every((o) => !o.undecided),
    QuestionType.shortAnswer =>
      q.shortAnswers.isNotEmpty && q.shortAnswers.every(isValidShortAnswer),
  };
}

bool _hasFourTexts(List<AnswerOption> options) =>
    options.length == optionCount &&
    options.every(
      (o) => !_isEmpty(o.content, o.imagePath) && validFormulas(o.content),
    );

/// What the question editor (S04) holds for one question while it is typed.
///
/// Immutable; [correctIndex] makes "exactly one correct answer" (US-11-AC1)
/// impossible to break: choosing another answer replaces the old choice.
/// A true/false question uses [options] as its statements a–d and [verdicts]
/// instead of [correctIndex]; both are kept when [type] changes, so choosing
/// the wrong type loses nothing.
class QuestionDraft {
  const QuestionDraft({
    this.type = QuestionType.mcq4,
    this.content = '',
    this.options = const ['', '', '', ''],
    this.correctIndex,
    this.verdicts = const [null, null, null, null],
    this.imagePath,
    this.optionImages = const [null, null, null, null],
    this.keepPosition = false,
    this.lockOptionOrder = false,
    this.optionLockHintDone = false,
  });

  /// Draft of a stored question, options in A–D order. A stored question with
  /// several correct answers keeps the first one.
  factory QuestionDraft.fromQuestion(QuestionWithOptions stored) =>
      QuestionDraft._fromStored(
        type: stored.question.type,
        content: stored.question.content,
        imagePath: stored.question.imagePath,
        options: [
          for (final o in stored.options)
            (
              o.originalIndex,
              o.content,
              o.imagePath,
              o.undecided ? null : o.isCorrect,
            ),
        ],
        keepPosition: stored.question.keepPosition,
        lockOptionOrder: stored.question.lockOptionOrder,
        optionLockHintDone: stored.question.optionLockHintDone,
      );

  /// Draft of a bank question (US-49), as [QuestionDraft.fromQuestion].
  /// The bank has no fixed position, and the lock hint is not stored there.
  factory QuestionDraft.fromBank(BankQuestionWithOptions stored) =>
      QuestionDraft._fromStored(
        type: stored.question.type,
        content: stored.question.content,
        imagePath: stored.question.imagePath,
        options: [
          for (final o in stored.options)
            (
              o.originalIndex,
              o.content,
              o.imagePath,
              o.undecided ? null : o.isCorrect,
            ),
        ],
        lockOptionOrder: stored.question.lockOptionOrder,
      );

  factory QuestionDraft._fromStored({
    required QuestionType type,
    required String content,
    required String? imagePath,
    required List<(int, String, String?, bool?)> options,
    bool keepPosition = false,
    bool lockOptionOrder = false,
    bool optionLockHintDone = false,
  }) {
    final texts = List.filled(optionCount, '');
    final images = List<String?>.filled(optionCount, null);
    final verdicts = List<bool?>.filled(optionCount, null);
    int? correct;
    for (final (index, text, image, isCorrect) in options) {
      if (index < 0 || index >= optionCount) continue;
      texts[index] = text;
      images[index] = image;
      if (type == QuestionType.trueFalse) {
        verdicts[index] = isCorrect;
      } else if (isCorrect ?? false) {
        correct ??= index;
      }
    }
    return QuestionDraft(
      type: type,
      content: content,
      options: List.unmodifiable(texts),
      correctIndex: correct,
      verdicts: List.unmodifiable(verdicts),
      imagePath: imagePath,
      optionImages: List.unmodifiable(images),
      keepPosition: keepPosition,
      lockOptionOrder: lockOptionOrder,
      optionLockHintDone: optionLockHintDone,
    );
  }

  final QuestionType type;
  final String content;

  /// Texts of A, B, C, D (statements a–d), kept exactly as typed (line breaks included).
  final List<String> options;
  final int? correctIndex;

  /// Đúng (true) or Sai (false) of statements a–d; null while not chosen,
  /// which is never read as Sai.
  final List<bool?> verdicts;

  /// Illustration of the question (US-12), a stored relative path.
  final String? imagePath;

  /// Illustrations of A, B, C, D; null where an answer has none.
  final List<String?> optionImages;

  /// "Giữ nguyên vị trí câu" (US-14): same place in every variant.
  final bool keepPosition;

  /// "Không đảo thứ tự đáp án" (US-14): A–D stay as written.
  final bool lockOptionOrder;

  /// The hint to turn on [lockOptionOrder] was shown (US-14-AC2).
  final bool optionLockHintDone;

  QuestionDraft _copy({
    QuestionType? type,
    String? content,
    List<String>? options,
    int? correctIndex,
    List<bool?>? verdicts,
    String? Function()? imagePath,
    List<String?>? optionImages,
    bool? keepPosition,
    bool? lockOptionOrder,
    bool? optionLockHintDone,
  }) => QuestionDraft(
    type: type ?? this.type,
    content: content ?? this.content,
    options: options ?? this.options,
    correctIndex: correctIndex ?? this.correctIndex,
    verdicts: verdicts ?? this.verdicts,
    imagePath: imagePath == null ? this.imagePath : imagePath(),
    optionImages: optionImages ?? this.optionImages,
    keepPosition: keepPosition ?? this.keepPosition,
    lockOptionOrder: lockOptionOrder ?? this.lockOptionOrder,
    optionLockHintDone: optionLockHintDone ?? this.optionLockHintDone,
  );

  QuestionDraft withType(QuestionType value) => _copy(type: value);

  QuestionDraft withContent(String value) => _copy(content: value);

  QuestionDraft withOption(int index, String value) =>
      _copy(options: List.unmodifiable([...options]..[index] = value));

  QuestionDraft withCorrect(int index) => _copy(correctIndex: index);

  /// Sets statement [index] to Đúng (true) or Sai.
  QuestionDraft withVerdict(int index, bool value) =>
      _copy(verdicts: List.unmodifiable([...verdicts]..[index] = value));

  /// Sets or (with null) removes the question's illustration.
  QuestionDraft withImage(String? path) => _copy(imagePath: () => path);

  /// Sets or (with null) removes the illustration of answer [index].
  QuestionDraft withOptionImage(int index, String? path) =>
      _copy(optionImages: List.unmodifiable([...optionImages]..[index] = path));

  QuestionDraft withKeepPosition(bool value) => _copy(keepPosition: value);

  QuestionDraft withLockOptionOrder(bool value) =>
      _copy(lockOptionOrder: value);

  /// Records that the lock hint was shown, so it never shows again.
  QuestionDraft withOptionLockHintDone() => _copy(optionLockHintDone: true);

  /// Every illustration path of the draft.
  Set<String> get imagePaths => {?imagePath, for (final p in optionImages) ?p};

  bool get missingContent => _isEmpty(content, imagePath);

  /// Indexes (0 = A) of answers with neither text nor picture.
  Set<int> get missingOptions => {
    for (final (i, text) in options.indexed)
      if (_isEmpty(text, optionImages[i])) i,
  };

  bool get missingCorrect => type == QuestionType.mcq4 && correctIndex == null;

  /// Indexes (0 = a) of statements without Đúng or Sai chosen.
  Set<int> get missingVerdicts => {
    if (type == QuestionType.trueFalse)
      for (final (i, verdict) in verdicts.indexed)
        if (verdict == null) i,
  };

  /// The first answer or statement lacking its text or its Đúng/Sai.
  int? get firstMissingPart =>
      ({...missingOptions, ...missingVerdicts}.toList()..sort()).firstOrNull;

  bool get invalidContentFormula => !validFormulas(content);

  Iterable<int> get invalidOptionFormulas sync* {
    for (final (i, text) in options.indexed) {
      if (!validFormulas(text)) yield i;
    }
  }

  bool get isComplete =>
      !missingContent &&
      missingOptions.isEmpty &&
      !missingCorrect &&
      missingVerdicts.isEmpty &&
      !invalidContentFormula &&
      invalidOptionFormulas.isEmpty;

  /// Nothing typed or chosen yet.
  bool get isBlank =>
      missingContent &&
      missingOptions.length == optionCount &&
      correctIndex == null &&
      verdicts.every((v) => v == null);

  /// Index of the first earlier answer with the same text (spaces ignored at
  /// the ends and collapsed inside), or null. Blank answers never match, nor
  /// do answers with a picture (the same caption can name different charts).
  int? duplicateOf(int index) {
    final text = _normalize(options[index]);
    if (text.isEmpty || optionImages[index] != null) return null;
    for (var i = 0; i < index; i++) {
      if (optionImages[i] == null && _normalize(options[i]) == text) return i;
    }
    return null;
  }

  /// The options to store, A–D with only [correctIndex] correct, or the
  /// statements a–d with their [verdicts].
  List<OptionDraft> toOptionDrafts() => [
    if (type != QuestionType.shortAnswer)
      for (final (i, text) in options.indexed)
        OptionDraft(
          content: text,
          imagePath: optionImages[i],
          isCorrect: type == QuestionType.trueFalse
              ? verdicts[i] ?? false
              : i == correctIndex,
          undecided: type == QuestionType.trueFalse && verdicts[i] == null,
        ),
  ];

  @override
  bool operator ==(Object other) =>
      other is QuestionDraft &&
      other.type == type &&
      other.content == content &&
      other.correctIndex == correctIndex &&
      other.imagePath == imagePath &&
      other.keepPosition == keepPosition &&
      other.lockOptionOrder == lockOptionOrder &&
      other.optionLockHintDone == optionLockHintDone &&
      _sameList(other.options, options) &&
      _sameList(other.verdicts, verdicts) &&
      _sameList(other.optionImages, optionImages);

  @override
  int get hashCode => Object.hash(
    type,
    content,
    correctIndex,
    imagePath,
    keepPosition,
    lockOptionOrder,
    optionLockHintDone,
    Object.hashAll(options),
    Object.hashAll(verdicts),
    Object.hashAll(optionImages),
  );
}

bool _isBlank(String text) => text.trim().isEmpty;

bool _isEmpty(String text, String? image) => _isBlank(text) && image == null;

String _normalize(String text) => text.trim().replaceAll(RegExp(r'\s+'), ' ');

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
