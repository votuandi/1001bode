import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'question.dart';

/// A question kept in the question bank ("kho câu hỏi"), outside any exam set.
///
/// Adding it to an exam set copies it into a [Question] whose
/// [Question.sourceBankId] points back here; later edits to the bank question
/// never touch that copy (see US-45).
class BankQuestion {
  const BankQuestion({
    required this.id,
    required this.type,
    required this.content,
    this.imagePath,
    required this.lockOptionOrder,
    required this.contentHash,
    required this.createdAt,
    required this.updatedAt,
    this.shortAnswers = const [],
    this.unfinishedAnswers = const [],
  });

  final String id;
  final QuestionType type;
  final String content;
  final String? imagePath;
  final bool lockOptionOrder;

  /// [questionContentHash] of the content and options; equal for duplicates.
  final String contentHash;
  final DateTime createdAt;

  /// Last time the content or answers were saved; [createdAt] until then.
  final DateTime updatedAt;

  /// As [Question.shortAnswers].
  final List<String> shortAnswers;

  /// As [Question.unfinishedAnswers]; only in a copy of an incomplete
  /// question of an exam set.
  final List<String> unfinishedAnswers;
}

/// One answer choice of a [BankQuestion].
class BankOption {
  const BankOption({
    required this.id,
    required this.bankQuestionId,
    required this.originalIndex,
    required this.content,
    this.imagePath,
    required this.isCorrect,
    this.undecided = false,
  });

  final String id;
  final String bankQuestionId;

  /// 0–3: A–D as authored.
  final int originalIndex;
  final String content;
  final String? imagePath;
  final bool isCorrect;

  /// As [AnswerOption.undecided].
  final bool undecided;
}

/// A bank question with its options ordered A–D and its tag ids.
class BankQuestionWithOptions {
  const BankQuestionWithOptions(this.question, this.options, this.tagIds);

  final BankQuestion question;
  final List<BankOption> options;
  final Set<String> tagIds;
}

/// Hash of a question's normalized content and answers, used to spot
/// duplicates in the bank.
///
/// Text is trimmed, inner whitespace collapsed and lower-cased; options are
/// compared as a set (order does not matter) together with which one is
/// correct. Images are not part of the hash. The other question types add
/// their type and accepted answers, so they never equal a four-answer
/// question and the hashes stored before US-54 still match.
String questionContentHash(
  String content,
  List<OptionDraft> options, {
  QuestionType type = QuestionType.mcq4,
  List<String> shortAnswers = const [],
  List<String> unfinishedAnswers = const [],
}) {
  final answers = [
    for (final o in options)
      '${o.undecided
          ? '?'
          : o.isCorrect
          ? '*'
          : '-'}${_normalize(o.content)}',
  ]..sort();
  final payload = jsonEncode([
    _normalize(content),
    answers,
    if (type != QuestionType.mcq4) ...[
      type.name,
      [...shortAnswers]..sort(),
      if (unfinishedAnswers.isNotEmpty) [...unfinishedAnswers]..sort(),
    ],
  ]);
  return sha256.convert(utf8.encode(payload)).toString();
}

String _normalize(String text) =>
    text.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

/// Both provenance and normalized content identify questions already in a set.
/// Editing a copy changes the hash but preserves its source id.
class ExamBankIndex {
  ExamBankIndex(List<QuestionWithOptions> rows) {
    for (final row in rows) {
      if (row.question.sourceBankId case final id?) _ids.add(id);
      _hashes.add(
        questionContentHash(
          row.question.content,
          [
            for (final o in row.options)
              OptionDraft(
                content: o.content,
                isCorrect: o.isCorrect,
                undecided: o.undecided,
              ),
          ],
          type: row.question.type,
          shortAnswers: row.question.shortAnswers,
          unfinishedAnswers: row.question.unfinishedAnswers,
        ),
      );
    }
  }

  final _ids = <String>{};
  final _hashes = <String>{};

  bool contains(BankQuestion q) =>
      _ids.contains(q.id) || _hashes.contains(q.contentHash);

  bool include(BankQuestion q) {
    if (contains(q)) return false;
    _ids.add(q.id);
    _hashes.add(q.contentHash);
    return true;
  }
}
