import 'package:drift/drift.dart';

import '../../domain/bank_list.dart';
import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../../domain/question_bank.dart';
import '../database.dart';
import '../ids.dart';
import 'exam_set_repository.dart';
import 'tag_repository.dart';

/// The question bank: questions kept outside exam sets, with their tags.
///
/// Every write runs in one transaction. Adding a bank question to an exam set
/// copies it ([copyToExamSet]); the exam set never refers to the bank row.
class QuestionBankRepository {
  QuestionBankRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Bank questions carrying [tagIds], newest first.
  ///
  /// Tags of one group are alternatives ("một trong"); tags of different
  /// groups must all match ("tất cả"). No tags: every bank question.
  Stream<List<BankQuestion>> watchBankQuestions({
    Set<String> tagIds = const {},
  }) async* {
    final query = await _filterQuery(tagIds);
    yield* query.watch();
  }

  /// One-shot form of [watchBankQuestions].
  Future<List<BankQuestion>> filterByTags(Set<String> tagIds) async =>
      (await _filterQuery(tagIds)).get();

  /// A bank question with options A–D and tag ids, or null when missing.
  Future<BankQuestionWithOptions?> getBankQuestion(String id) async {
    final question = await (_db.select(
      _db.bankQuestions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (question == null) return null;
    final options =
        await (_db.select(_db.bankOptions)
              ..where((t) => t.bankQuestionId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.originalIndex)]))
            .get();
    final tagIds = await (_db.select(
      _db.bankQuestionTags,
    )..where((t) => t.bankQuestionId.equals(id))).map((r) => r.tagId).get();
    return BankQuestionWithOptions(question, options, tagIds.toSet());
  }

  /// Bank questions whose normalized content and answers equal these.
  Future<List<BankQuestion>> findDuplicates(
    String content,
    List<OptionDraft> options,
  ) {
    final hash = questionContentHash(content, options);
    return (_db.select(
      _db.bankQuestions,
    )..where((t) => t.contentHash.equals(hash))).get();
  }

  /// Adds a bank question with [options] as A–D and [tagIds] (tag rules are
  /// checked; a violation throws [TagRuleException] and nothing is stored).
  Future<BankQuestion> addBankQuestion({
    required String content,
    required List<OptionDraft> options,
    String? imagePath,
    bool lockOptionOrder = false,
    QuestionType type = QuestionType.mcq4,
    Set<String> tagIds = const {},
  }) => _db.transaction(() async {
    final now = _clock();
    final question = BankQuestion(
      id: newId(),
      type: type,
      content: content,
      imagePath: imagePath,
      lockOptionOrder: lockOptionOrder,
      contentHash: questionContentHash(content, options),
      createdAt: now,
      updatedAt: now,
    );
    await _db
        .into(_db.bankQuestions)
        .insert(
          BankQuestionsCompanion.insert(
            id: question.id,
            type: question.type,
            content: question.content,
            imagePath: Value(question.imagePath),
            lockOptionOrder: Value(question.lockOptionOrder),
            contentHash: question.contentHash,
            createdAt: question.createdAt,
            updatedAt: question.updatedAt,
          ),
        );
    await _insertOptions(question.id, options);
    if (tagIds.isNotEmpty) {
      await TagRepository(_db).setBankQuestionTags(question.id, tagIds);
    }
    return question;
  });

  /// Saves [question]'s fields and replaces its options. Exam sets that
  /// copied it earlier keep their own copy unchanged.
  Future<void> updateBankQuestion(
    BankQuestion question,
    List<OptionDraft> options,
  ) => _db.transaction(() async {
    final updated =
        await (_db.update(
          _db.bankQuestions,
        )..where((t) => t.id.equals(question.id))).write(
          BankQuestionsCompanion(
            type: Value(question.type),
            content: Value(question.content),
            imagePath: Value(question.imagePath),
            lockOptionOrder: Value(question.lockOptionOrder),
            contentHash: Value(questionContentHash(question.content, options)),
            updatedAt: Value(_clock()),
          ),
        );
    if (updated == 0) {
      throw StateError('Bank question ${question.id} not found');
    }
    await (_db.delete(
      _db.bankOptions,
    )..where((t) => t.bankQuestionId.equals(question.id))).go();
    await _insertOptions(question.id, options);
  });

  /// Deletes a bank question with its options and tag links. Exam sets
  /// that copied it keep their copy (US-48-AC4).
  Future<void> deleteBankQuestion(String id) => deleteBankQuestions({id});

  /// Deletes several bank questions at once, as [deleteBankQuestion].
  Future<void> deleteBankQuestions(Set<String> ids) => _db.transaction(
    () async {
      await (_db.delete(_db.bankQuestions)..where((t) => t.id.isIn(ids))).go();
    },
  );

  /// Every bank question with its tags, correct answer and the number of
  /// exam sets holding a copy, for the bank list (K01, US-48); updates on
  /// every change. Unordered: [buildBankList] sorts.
  Stream<List<BankQuestionSummary>> watchBankQuestionSummaries() => _db
      .customSelect(
        'SELECT b.*, '
        '(SELECT group_concat(t.tag_id) FROM bank_question_tag t '
        'WHERE t.bank_question_id = b.id) AS tag_ids, '
        '(SELECT MIN(o.original_index) FROM bank_option o '
        'WHERE o.bank_question_id = b.id AND o.is_correct = 1) '
        'AS correct_index, '
        '(SELECT COUNT(DISTINCT q.exam_set_id) FROM question q '
        'WHERE q.source_bank_id = b.id) AS exam_set_count '
        'FROM bank_question b',
        readsFrom: {
          _db.bankQuestions,
          _db.bankQuestionTags,
          _db.bankOptions,
          _db.questions,
        },
      )
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            BankQuestionSummary(
              question: _db.bankQuestions.map(row.data),
              tagIds: {...?row.readNullable<String>('tag_ids')?.split(',')},
              correctIndex: row.readNullable<int>('correct_index'),
              examSetCount: row.read<int>('exam_set_count'),
            ),
        ],
      );

  /// Copies a bank question to the end of a draft exam set.
  ///
  /// Throws [StateError] when the exam set is locked (it was shuffled) or
  /// either row is missing.
  Future<Question> copyToExamSet(String bankQuestionId, String examSetId) =>
      _db.transaction(() async {
        final examSet = await (_db.select(
          _db.examSets,
        )..where((t) => t.id.equals(examSetId))).getSingleOrNull();
        if (examSet == null) throw StateError('Exam set $examSetId not found');
        if (examSet.status == ExamSetStatus.locked) {
          throw StateError('Exam set $examSetId is locked');
        }
        final source = await getBankQuestion(bankQuestionId);
        if (source == null) {
          throw StateError('Bank question $bankQuestionId not found');
        }
        final q = source.question;
        return ExamSetRepository(_db).addQuestion(
          examSetId,
          content: q.content,
          imagePath: q.imagePath,
          lockOptionOrder: q.lockOptionOrder,
          type: q.type,
          sourceBankId: q.id,
          options: [
            for (final o in source.options)
              OptionDraft(
                content: o.content,
                imagePath: o.imagePath,
                isCorrect: o.isCorrect,
              ),
          ],
        );
      });

  Future<Selectable<BankQuestion>> _filterQuery(Set<String> tagIds) async {
    // Group the chosen tags; an unknown id forms its own group and so
    // matches nothing rather than being silently dropped.
    final groups = <String, Set<String>>{};
    if (tagIds.isNotEmpty) {
      final rows = await (_db.select(
        _db.tags,
      )..where((t) => t.id.isIn(tagIds))).get();
      final groupOf = {for (final t in rows) t.id: t.groupId};
      for (final id in tagIds) {
        groups.putIfAbsent(groupOf[id] ?? 'unknown:$id', () => {}).add(id);
      }
    }
    final query = _db.select(_db.bankQuestions);
    for (final ids in groups.values) {
      final links = _db.selectOnly(_db.bankQuestionTags)
        ..addColumns([_db.bankQuestionTags.tagId])
        ..where(
          _db.bankQuestionTags.bankQuestionId.equalsExp(_db.bankQuestions.id) &
              _db.bankQuestionTags.tagId.isIn(ids),
        );
      query.where((_) => existsQuery(links));
    }
    query.orderBy([
      (t) => OrderingTerm.desc(t.createdAt),
      (t) => OrderingTerm.asc(t.id),
    ]);
    return query;
  }

  Future<void> _insertOptions(
    String bankQuestionId,
    List<OptionDraft> options,
  ) async {
    for (final (index, option) in options.indexed) {
      await _db
          .into(_db.bankOptions)
          .insert(
            BankOptionsCompanion.insert(
              id: newId(),
              bankQuestionId: bankQuestionId,
              originalIndex: index,
              content: option.content,
              imagePath: Value(option.imagePath),
              isCorrect: Value(option.isCorrect),
            ),
          );
    }
  }
}
