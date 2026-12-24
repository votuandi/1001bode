import 'package:drift/drift.dart';

import '../../domain/bank_draft.dart';
import '../../domain/bank_list.dart';
import '../../domain/question.dart';
import '../../domain/question_bank.dart';
import '../../domain/question_structure.dart';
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

  /// Bank questions whose normalized content and answers equal these
  /// (US-49-AC2), leaving out [excludeId] (the question being edited).
  Future<List<BankQuestion>> findDuplicates(
    String content,
    List<OptionDraft> options, {
    String? excludeId,
    QuestionType type = QuestionType.mcq4,
    List<String> shortAnswers = const [],
    List<String> unfinishedAnswers = const [],
  }) {
    final hash = questionContentHash(
      content,
      options,
      type: type,
      shortAnswers: shortAnswers,
      unfinishedAnswers: unfinishedAnswers,
    );
    final query = _db.select(_db.bankQuestions)
      ..where((t) => t.contentHash.equals(hash));
    if (excludeId != null) query.where((t) => t.id.equals(excludeId).not());
    query.orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query.get();
  }

  /// Number of exam sets holding a copy of bank question [id].
  Future<int> countExamSetsUsing(String id) async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(DISTINCT exam_set_id) AS c FROM question '
          'WHERE source_bank_id = ?',
          variables: [Variable.withString(id)],
          readsFrom: {_db.questions},
        )
        .getSingle();
    return row.read<int>('c');
  }

  /// Tags of the bank question saved last (added or edited), which a new
  /// question starts with (US-49); empty when the bank is empty.
  Future<Set<String>> lastSavedTagIds() async {
    final rows = await _db
        .customSelect(
          'SELECT tag_id FROM bank_question_tag WHERE bank_question_id = '
          '(SELECT id FROM bank_question '
          'ORDER BY updated_at DESC, rowid DESC LIMIT 1)',
          readsFrom: {_db.bankQuestions, _db.bankQuestionTags},
        )
        .get();
    return {for (final r in rows) r.read<String>('tag_id')};
  }

  /// Copies bank question [id] into a new bank question with the same
  /// content, answers, pictures and tags (US-49-AC3). Exam sets using the
  /// source are not linked to the copy. Throws [StateError] when missing.
  Future<BankQuestion> duplicateBankQuestion(String id) =>
      _db.transaction(() async {
        final source = await getBankQuestion(id);
        if (source == null) throw StateError('Bank question $id not found');
        final q = source.question;
        return addBankQuestion(
          content: q.content,
          imagePath: q.imagePath,
          lockOptionOrder: q.lockOptionOrder,
          type: q.type,
          shortAnswers: q.shortAnswers,
          unfinishedAnswers: q.unfinishedAnswers,
          tagIds: source.tagIds,
          options: [
            for (final o in source.options)
              OptionDraft(
                content: o.content,
                imagePath: o.imagePath,
                isCorrect: o.isCorrect,
                undecided: o.undecided,
              ),
          ],
        );
      });

  /// Adds a bank question with [options] as A–D and [tagIds] (tag rules are
  /// checked; a violation throws [TagRuleException] and nothing is stored).
  /// Throws [QuestionStructureException] when [options] or [shortAnswers] do
  /// not fit [type].
  Future<BankQuestion> addBankQuestion({
    required String content,
    required List<OptionDraft> options,
    String? imagePath,
    bool lockOptionOrder = false,
    QuestionType type = QuestionType.mcq4,
    Set<String> tagIds = const {},
    List<String> shortAnswers = const [],
    List<String> unfinishedAnswers = const [],
  }) => _db.transaction(() async {
    checkQuestionStructure(
      type: type,
      optionTotal: options.length,
      shortAnswers: shortAnswers,
      unfinishedAnswers: unfinishedAnswers,
    );
    final now = _clock();
    final question = BankQuestion(
      id: newId(),
      type: type,
      content: content,
      imagePath: imagePath,
      lockOptionOrder: lockOptionOrder,
      contentHash: questionContentHash(
        content,
        options,
        type: type,
        shortAnswers: shortAnswers,
        unfinishedAnswers: unfinishedAnswers,
      ),
      createdAt: now,
      updatedAt: now,
      shortAnswers: shortAnswers,
      unfinishedAnswers: unfinishedAnswers,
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
            shortAnswers: Value(question.shortAnswers),
            unfinishedAnswers: Value(question.unfinishedAnswers),
          ),
        );
    await _insertOptions(question.id, options);
    if (tagIds.isNotEmpty) {
      await TagRepository(_db).setBankQuestionTags(question.id, tagIds);
    }
    return question;
  });

  /// Saves [question]'s fields and replaces its options, and its tags when
  /// [tagIds] is given (tag rules are checked as in [addBankQuestion]).
  /// Exam sets that copied it earlier keep their own copy unchanged.
  Future<void> updateBankQuestion(
    BankQuestion question,
    List<OptionDraft> options, {
    Set<String>? tagIds,
  }) => _db.transaction(() async {
    checkQuestionStructure(
      type: question.type,
      optionTotal: options.length,
      shortAnswers: question.shortAnswers,
      unfinishedAnswers: question.unfinishedAnswers,
    );
    final updated =
        await (_db.update(
          _db.bankQuestions,
        )..where((t) => t.id.equals(question.id))).write(
          BankQuestionsCompanion(
            type: Value(question.type),
            content: Value(question.content),
            imagePath: Value(question.imagePath),
            lockOptionOrder: Value(question.lockOptionOrder),
            contentHash: Value(
              questionContentHash(
                question.content,
                options,
                type: question.type,
                shortAnswers: question.shortAnswers,
                unfinishedAnswers: question.unfinishedAnswers,
              ),
            ),
            shortAnswers: Value(question.shortAnswers),
            unfinishedAnswers: Value(question.unfinishedAnswers),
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
    if (tagIds != null) {
      await TagRepository(_db).setBankQuestionTags(question.id, tagIds);
    }
  });

  /// Deletes a bank question with its options and tag links. Exam sets
  /// that copied it keep their copy (US-48-AC4).
  Future<void> deleteBankQuestion(String id) => deleteBankQuestions({id});

  /// Deletes several bank questions at once, as [deleteBankQuestion].
  Future<void> deleteBankQuestions(Set<String> ids) => _db.transaction(
    () async {
      await (_db.delete(_db.bankQuestions)..where((t) => t.id.isIn(ids))).go();
      await (_db.delete(_db.bankDrafts)..where((t) => t.id.isIn(ids))).go();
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
        '(SELECT group_concat(o.original_index || CASE WHEN o.undecided '
        "THEN '?' WHEN o.is_correct THEN '+' ELSE '-' END) "
        'FROM bank_option o WHERE o.bank_question_id = b.id '
        "AND b.type = 'true_false') AS verdicts, "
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
              verdicts: _verdicts(row.readNullable<String>('verdicts')),
              examSetCount: row.read<int>('exam_set_count'),
            ),
        ],
      );

  /// Đúng/Sai of statements a–d from the unordered `0+,1-,2?,3+` of
  /// [watchBankQuestionSummaries]; null = not chosen.
  static List<bool?> _verdicts(String? joined) {
    if (joined == null) return const [];
    final items = joined.split(',')..sort();
    return [
      for (final item in items)
        switch (item[item.length - 1]) {
          '+' => true,
          '-' => false,
          _ => null,
        },
    ];
  }

  /// The unfinished edit of bank question [id] (null: of a new question)
  /// kept by [saveDraft], or null when there is none (US-56-AC3). Throws
  /// [BankDraftUnreadableException] when what is stored cannot be read; it
  /// stays stored until [deleteDraft].
  Future<BankDraft?> getDraft(String? id) async {
    final row = await _db
        .customSelect(
          'SELECT draft FROM bank_draft WHERE id = ?',
          variables: [Variable.withString(id ?? _newDraftId)],
          readsFrom: {_db.bankDrafts},
        )
        .getSingleOrNull();
    if (row == null) return null;
    try {
      return const BankDraftConverter().fromSql(row.read<String>('draft'));
      // Damaged content shows as an Error (a bad cast) or an Exception.
    } catch (e) {
      throw BankDraftUnreadableException(e);
    }
  }

  /// Keeps what is typed in the bank editor until it is saved or dropped, so
  /// closing the app loses nothing. It is not a question of the bank.
  Future<void> saveDraft(String? id, BankDraft draft) => _db
      .into(_db.bankDrafts)
      .insertOnConflictUpdate(
        BankDraftsCompanion.insert(id: id ?? _newDraftId, draft: draft),
      );

  Future<void> deleteDraft(String? id) => (_db.delete(
    _db.bankDrafts,
  )..where((t) => t.id.equals(id ?? _newDraftId))).go();

  static const _newDraftId = 'new';

  /// Re-read both sides inside the write transaction. Only provenance
  /// changes on the exam side, even for an already shuffled exam.
  Future<List<String>> saveFromExamSet(
    String examSetId,
    Set<String> ids, {
    required Set<String> tagIds,
    required bool includeDuplicates,
  }) => _db.transaction(() async {
    final selection = await _selection(examSetId, ids);
    final saved = <String>[];
    for (final (row, duplicate) in selection) {
      if (duplicate && !includeDuplicates) continue;
      final q = row.question;
      final copy = await addBankQuestion(
        content: q.content,
        type: q.type,
        imagePath: q.imagePath,
        lockOptionOrder: q.lockOptionOrder,
        options: _drafts(row),
        shortAnswers: q.shortAnswers,
        unfinishedAnswers: q.unfinishedAnswers,
        tagIds: tagIds,
      );
      await (_db.update(_db.questions)..where((t) => t.id.equals(q.id))).write(
        QuestionsCompanion(sourceBankId: Value(copy.id)),
      );
      saved.add(copy.id);
    }
    return saved;
  });

  Future<int> countInBank(String examSetId, Set<String> ids) async =>
      (await _selection(examSetId, ids)).where((e) => e.$2).length;

  List<OptionDraft> _drafts(QuestionWithOptions row) => [
    for (final o in row.options)
      OptionDraft(
        content: o.content,
        imagePath: o.imagePath,
        isCorrect: o.isCorrect,
        undecided: o.undecided,
      ),
  ];

  Future<List<(QuestionWithOptions, bool)>> _selection(
    String examSetId,
    Set<String> ids,
  ) async {
    final rows = (await ExamSetRepository(_db).getQuestions(examSetId))
        .where((r) => ids.contains(r.question.id))
        .toList();
    if (rows.length != ids.length) {
      throw StateError('Question selection changed');
    }
    final hashes = {
      for (final r in rows)
        r.question.id: questionContentHash(
          r.question.content,
          _drafts(r),
          type: r.question.type,
          shortAnswers: r.question.shortAnswers,
          unfinishedAnswers: r.question.unfinishedAnswers,
        ),
    };
    final sources = rows
        .map((r) => r.question.sourceBankId)
        .whereType<String>();
    final matches =
        await (_db.select(_db.bankQuestions)..where(
              (t) => t.id.isIn(sources) | t.contentHash.isIn(hashes.values),
            ))
            .get();
    final existingIds = {for (final m in matches) m.id};
    final existingHashes = {for (final m in matches) m.contentHash};
    return [
      for (final row in rows)
        (
          row,
          existingIds.contains(row.question.sourceBankId) ||
              existingHashes.contains(hashes[row.question.id]),
        ),
    ];
  }

  /// Save the entire selection in tap order. Recheck duplicates here in
  /// case a question changed while the picker was open. addQuestion checks
  /// the current lock and capacity, rolling back the batch on failure.
  Future<void> appendFromBank(String examSetId, List<String> ids) =>
      _db.transaction(() async {
        final rows = await ExamSetRepository(_db).getQuestions(examSetId);
        final index = ExamBankIndex(rows);
        for (final id in ids) {
          await _copy(id, examSetId, index);
        }
      });

  /// Copies a bank question to the end of a draft exam set.
  ///
  /// Throws [StateError] when the exam set is locked (it was shuffled) or
  /// either row is missing.
  Future<Question> copyToExamSet(String bankQuestionId, String examSetId) =>
      _db.transaction(() => _copy(bankQuestionId, examSetId, null));

  Future<Question> _copy(
    String bankQuestionId,
    String examSetId,
    ExamBankIndex? index,
  ) async {
    final source = await getBankQuestion(bankQuestionId);
    if (source == null) {
      throw StateError('Bank question $bankQuestionId not found');
    }
    final q = source.question;
    if (index != null && !index.include(q)) {
      throw StateError('Question already in exam set');
    }
    return ExamSetRepository(_db).addQuestion(
      examSetId,
      content: q.content,
      imagePath: q.imagePath,
      lockOptionOrder: q.lockOptionOrder,
      type: q.type,
      sourceBankId: q.id,
      shortAnswers: q.shortAnswers,
      unfinishedAnswers: q.unfinishedAnswers,
      options: [
        for (final o in source.options)
          OptionDraft(
            content: o.content,
            imagePath: o.imagePath,
            isCorrect: o.isCorrect,
            undecided: o.undecided,
          ),
      ],
    );
  }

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
              undecided: Value(option.undecided),
            ),
          );
    }
  }
}
