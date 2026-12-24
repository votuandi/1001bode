import 'package:drift/drift.dart';

import '../../domain/answer_fix.dart';
import '../../domain/exam_parts.dart';
import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../../domain/question_draft.dart';
import '../../domain/question_list.dart';
import '../../domain/question_structure.dart';
import '../../domain/scoring.dart';
import '../../domain/submission.dart';
import '../../domain/variant.dart';
import '../database.dart';
import '../ids.dart';
import '../question_images.dart';
import 'submission_repository.dart';
import 'tag_repository.dart';
import 'roster_repository.dart';
import '../../domain/roster.dart';

/// Exam sets, their questions and answer options.
///
/// Every write runs in one transaction, so a failed step leaves no partial
/// rows. Reads are streams that emit again whenever the tables change.
class ExamSetRepository {
  ExamSetRepository(this._db, {DateTime Function()? clock, this._images})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Deletes illustration files no row uses any more after a question or set
  /// is removed (US-12-AC3). Null in tests that store no files.
  final QuestionImageStore? _images;

  /// All exam sets, most recently edited first.
  Stream<List<ExamSet>> watchExamSets() =>
      (_db.select(_db.examSets)..orderBy([
            (t) => OrderingTerm.desc(t.updatedAt),
            (t) => OrderingTerm.asc(t.title),
            (t) => OrderingTerm.asc(t.id),
          ]))
          .watch();

  /// The exam-set list (S02): every set, most recently edited first, with
  /// its question, variant and graded-sheet counts. Emits again whenever any
  /// of those tables changes, wherever the change was made.
  Stream<List<ExamSetSummary>> watchExamSetSummaries() => _summaryQuery()
      .watch()
      .map((rows) => [for (final row in rows) _summary(row)]);

  /// One exam set with its counts (the form needs how many questions are
  /// written and how many sheets are graded); null when no such set exists.
  Future<ExamSetSummary?> getExamSetSummary(String id) async {
    final row = await _summaryQuery(id: id).getSingleOrNull();
    return row == null ? null : _summary(row);
  }

  Selectable<QueryRow> _summaryQuery({String? id}) => _db.customSelect(
    'SELECT e.*, '
    '(SELECT group_concat(c.class_id) FROM exam_classes c WHERE c.exam_set_id=e.id) AS class_ids, '
    '(SELECT group_concat(t.tag_id) FROM exam_set_tag t WHERE t.exam_set_id = e.id) AS tag_ids, '
    '(SELECT COUNT(*) FROM question q WHERE q.exam_set_id = e.id) '
    'AS question_total, '
    '(SELECT COUNT(*) FROM variant v WHERE v.exam_set_id = e.id) '
    'AS variant_total, '
    '(SELECT COUNT(*) FROM submission s JOIN variant v '
    'ON s.variant_id = v.id WHERE v.exam_set_id = e.id) '
    'AS submission_total '
    'FROM exam_set e '
    '${id == null ? '' : 'WHERE e.id = ? '}'
    'ORDER BY e.updated_at DESC, e.title ASC, e.id ASC',
    variables: [if (id != null) Variable.withString(id)],
    readsFrom: {
      _db.examSets,
      _db.questions,
      _db.variants,
      _db.submissions,
      _db.examSetTags,
      _db.examClasses,
    },
  );

  /// Shuffled exam sets for the "Chấm bài" tab (C01, US-23): the one graded
  /// most recently first, then sets nobody graded yet by last edit. Draft
  /// sets cannot be graded and are left out.
  Stream<List<ExamSetSummary>> watchGradableExamSets() => _db
      .customSelect(
        'SELECT * FROM ('
        'SELECT e.*, '
        '(SELECT group_concat(c.class_id) FROM exam_classes c WHERE c.exam_set_id=e.id) AS class_ids, '
        '(SELECT group_concat(t.tag_id) FROM exam_set_tag t WHERE t.exam_set_id = e.id) AS tag_ids, '
        '(SELECT COUNT(*) FROM question q WHERE q.exam_set_id = e.id) '
        'AS question_total, '
        '(SELECT COUNT(*) FROM variant v WHERE v.exam_set_id = e.id) '
        'AS variant_total, '
        '(SELECT COUNT(*) FROM submission s JOIN variant v '
        'ON s.variant_id = v.id WHERE v.exam_set_id = e.id) '
        'AS submission_total, '
        '(SELECT MAX(s.scanned_at) FROM submission s JOIN variant v '
        'ON s.variant_id = v.id WHERE v.exam_set_id = e.id) '
        'AS last_scanned_at '
        'FROM exam_set e) '
        'WHERE variant_total > 0 '
        'ORDER BY COALESCE(last_scanned_at, updated_at) DESC, '
        'title ASC, id ASC',
        readsFrom: {
          _db.examSets,
          _db.questions,
          _db.variants,
          _db.submissions,
          _db.examSetTags,
          _db.examClasses,
        },
      )
      .watch()
      .map((rows) => [for (final row in rows) _summary(row)]);

  ExamSetSummary _summary(QueryRow row) => ExamSetSummary(
    examSet: _db.examSets.map(row.data),
    questionTotal: row.read<int>('question_total'),
    variantTotal: row.read<int>('variant_total'),
    submissionTotal: row.read<int>('submission_total'),
    classIds: {...?row.readNullable<String>('class_ids')?.split(',')},
    tagIds: {...?row.readNullable<String>('tag_ids')?.split(',')},
  );

  /// Exam sets the teacher made, without the onboarding sample (US-33-AC2):
  /// what the free-tier limit of US-43 counts.
  Future<int> countOwnExamSets() {
    final count = _db.examSets.id.count();
    return (_db.selectOnly(_db.examSets)
          ..addColumns([count])
          ..where(_db.examSets.isSample.not()))
        .map((row) => row.read(count)!)
        .getSingle();
  }

  /// The onboarding sample set, if one is still there (US-33).
  Future<ExamSet?> findSampleExamSet() =>
      (_db.select(_db.examSets)
            ..where((t) => t.isSample)
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<ExamSet?> getExamSet(String id) => (_db.select(
    _db.examSets,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// The exam set printed with [shortId] in its sheets' QR, if any.
  Future<ExamSet?> getExamSetByShortId(String shortId) => (_db.select(
    _db.examSets,
  )..where((t) => t.shortId.equals(shortId))).getSingleOrNull();

  Stream<ExamSet?> watchExamSet(String id) => (_db.select(
    _db.examSets,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<Roster> roster(String id) => RosterRepository(_db).roster(id);

  /// Creates a draft set. [partPoints] and [partCounts] are required for a
  /// "3 phần" set and refused for a "4 đáp án" one ([ArgumentError]); a part
  /// larger than the answer sheet throws [SheetLayoutException]. The
  /// [maxScore] and [questionCount] of a "3 phần" set are the totals of its
  /// parts, whatever is passed (US-58-AC1).
  Future<ExamSet> createExamSet({
    required String title,
    String? subject,
    int? grade,
    int? durationMin,
    double maxScore = 10,
    double roundingStep = 0.25,
    int? questionCount,
    String? examPeriod,
    bool isSample = false,
    Set<String> tagIds = const {},
    Set<String> classIds = const {},
    int? variantCount,
    double? pdfFontSize,
    ExamSetKind kind = ExamSetKind.mcq4,
    PartPoints? partPoints,
    SheetPartCounts? partCounts,
  }) => _db.transaction(() async {
    if ((kind == ExamSetKind.threeParts) != (partCounts != null)) {
      throw ArgumentError.value(partCounts, 'partCounts', 'not for $kind');
    }
    final shortId = await _unusedShortId();
    final now = _clock();
    final row = _withPartTotals(
      ExamSet(
        id: newId(),
        shortId: shortId,
        title: title,
        subject: subject,
        grade: grade,
        durationMin: durationMin,
        maxScore: maxScore,
        roundingStep: roundingStep,
        status: ExamSetStatus.draft,
        createdAt: now,
        questionCount: questionCount,
        updatedAt: now,
        examPeriod: examPeriod,
        isSample: isSample,
        variantCount: variantCount,
        pdfFontSize: pdfFontSize,
        kind: kind,
        partPoints: partPoints,
        partCounts: partCounts,
      ),
    );
    await _db.into(_db.examSets).insert(_examSetCompanion(row));
    if (classIds.isNotEmpty) await RosterRepository(_db).link(row.id, classIds);
    if (tagIds.isNotEmpty) {
      await TagRepository(_db).setExamSetTags(row.id, tagIds);
    }
    return row;
  });

  /// Records the first PDF export of [id]'s variants ("đã phát hành",
  /// US-21-AC4). Later exports keep the first date; the edit time is not
  /// touched since nothing in the set changed.
  Future<void> markPublished(String id) async {
    await (_db.update(_db.examSets)
          ..where((t) => t.id.equals(id) & t.publishedAt.isNull()))
        .write(ExamSetsCompanion(publishedAt: Value(_clock())));
  }

  /// [set] with the max score and question count its parts add up to, so the
  /// two can never disagree. Throws [ArgumentError] when the parts do not fit
  /// the kind and [SheetLayoutException] when one is too large.
  static ExamSet _withPartTotals(ExamSet set) {
    final points = set.partPoints;
    final counts = set.partCounts;
    if (set.kind != ExamSetKind.threeParts) {
      if (points != null || counts != null) {
        throw ArgumentError('A set of kind ${set.kind} has no parts');
      }
      return set;
    }
    if (points == null || !points.isValid) {
      throw ArgumentError.value(points, 'partPoints');
    }
    if (counts == null) return set;
    counts.check();
    return set.copyWith(
      questionCount: counts.total,
      maxScore: points.maxScore(counts),
    );
  }

  /// Saves the editable fields of [edited] (not id, short id or created-at).
  ///
  /// The kind changes only while the set has no question (US-58-AC4), and a
  /// locked "3 phần" set keeps its counts: [StateError] otherwise. Parts are
  /// checked and totalled as in [createExamSet].
  Future<void> updateExamSet(ExamSet edited) => _db.transaction(() async {
    final examSet = _withPartTotals(edited);
    final stored = await getExamSet(examSet.id);
    if (stored == null) throw StateError('Exam set ${examSet.id} not found');
    final locked = stored.status == ExamSetStatus.locked;
    if (examSet.kind != stored.kind &&
        (locked || await _written(examSet.id) > 0)) {
      throw StateError('Exam set ${examSet.id} keeps its kind');
    }
    if (examSet.kind == ExamSetKind.threeParts &&
        examSet.kind == stored.kind &&
        examSet.partCounts != stored.partCounts &&
        (locked || examSet.partCounts == null)) {
      throw StateError('Exam set ${examSet.id} keeps its question counts');
    }
    final updated =
        await (_db.update(
          _db.examSets,
        )..where((t) => t.id.equals(examSet.id))).write(
          ExamSetsCompanion(
            title: Value(examSet.title),
            subject: Value(examSet.subject),
            grade: Value(examSet.grade),
            durationMin: Value(examSet.durationMin),
            maxScore: Value(examSet.maxScore),
            roundingStep: Value(examSet.roundingStep),
            status: Value(examSet.status),
            questionCount: Value(examSet.questionCount),
            examPeriod: Value(examSet.examPeriod),
            kind: Value(examSet.kind),
            partPoints: Value(examSet.partPoints),
            partCounts: Value(examSet.partCounts),
            updatedAt: Value(_clock()),
          ),
        );
    if (updated == 0) throw StateError('Exam set ${examSet.id} not found');
  });

  /// Saves the form of an exam set (US-10) in one transaction.
  ///
  /// [trimQuestions] deletes the written questions past
  /// [ExamSet.questionCount], or past the count of their part in a "3 phần"
  /// set (only for a draft; a locked set keeps its questions). [rescore] recomputes the score of every graded sheet from
  /// its correct count with the set's max score and rounding step.
  Future<void> saveExamSetInfo(
    ExamSet examSet, {
    Set<String>? tagIds,
    Set<String>? classIds,
    ScoreReassignment? approved,
    bool trimQuestions = false,
    bool rescore = false,
  }) async {
    final removedImages = <String?>[];
    await _db.transaction(() async {
      if (trimQuestions) {
        final stored = await (_db.select(
          _db.examSets,
        )..where((t) => t.id.equals(examSet.id))).getSingleOrNull();
        if (stored == null) {
          throw StateError('Exam set ${examSet.id} not found');
        }
        if (stored.status == ExamSetStatus.locked) {
          throw StateError('Exam set ${examSet.id} is locked');
        }
        final rows = await getQuestions(examSet.id);
        final Iterable<QuestionWithOptions> trimmed;
        if (examSet.kind == ExamSetKind.threeParts) {
          final counts = examSet.partCounts;
          if (counts == null) throw ArgumentError('partCounts is required');
          trimmed = [
            for (final part in SheetPart.values)
              ...questionsOfPart(rows, part).skip(counts.of(part)),
          ];
        } else {
          final keep = examSet.questionCount;
          if (keep == null) throw ArgumentError('questionCount is required');
          trimmed = rows.where((q) => q.question.position >= keep);
        }
        final ids = {for (final q in trimmed) q.question.id};
        removedImages.addAll(await _imagePaths(ids.toList()));
        await (_db.delete(_db.questions)..where((t) => t.id.isIn(ids))).go();
        // Trimming Phần I leaves a gap before Phần II.
        await _writeOrder([
          for (final q in rows)
            if (!ids.contains(q.question.id)) q,
        ]);
      }
      await updateExamSet(examSet);
      if (classIds != null) {
        await RosterRepository(_db)
            .link(examSet.id, classIds, approved: approved);
      }
      if (tagIds != null) {
        await TagRepository(_db).setExamSetTags(examSet.id, tagIds);
      }
      if (rescore) await _rescore(examSet);
    });
    await _images?.deleteUnused(removedImages);
  }

  Future<void> _rescore(ExamSet examSet) async {
    final stored = await getExamSet(examSet.id);
    if (stored?.kind == ExamSetKind.threeParts) {
      // The formula below is for four-answer sets; never store a wrong score.
      throw StateError('Exam set ${examSet.id} has three parts');
    }
    final rounding = ScoreRounding.fromStep(examSet.roundingStep);
    final rows =
        await (_db.select(_db.submissions).join([
              innerJoin(
                _db.variants,
                _db.variants.id.equalsExp(_db.submissions.variantId),
              ),
            ])..where(
              _db.variants.examSetId.equals(examSet.id) &
                  _db.submissions.correctCount.isNotNull(),
            ))
            .get();
    for (final row in rows) {
      final submission = row.readTable(_db.submissions);
      final variant = row.readTable(_db.variants);
      final questionCount = variant.answerKey.length;
      if (questionCount == 0) continue;
      await (_db.update(
        _db.submissions,
      )..where((t) => t.id.equals(submission.id))).write(
        SubmissionsCompanion(
          score: Value(
            computeScore(
              correct: submission.correctCount!,
              questionCount: questionCount,
              maxScore: examSet.maxScore,
              rounding: rounding,
            ),
          ),
        ),
      );
    }
  }

  /// Deletes the exam set with its questions, options, variants, submissions
  /// and tag links (foreign-key cascade).
  ///
  /// Returns everything that was removed, so [restoreExamSet] can undo the
  /// delete; null when no such set exists. Illustration files stay until
  /// [discardDeleted] (the undo window closed) or the next app start.
  Future<DeletedExamSet?> deleteExamSet(String id) => _db.transaction(() async {
    final examSet = await (_db.select(
      _db.examSets,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (examSet == null) return null;
    final questions = await (_db.select(
      _db.questions,
    )..where((t) => t.examSetId.equals(id))).get();
    final questionIds = [for (final q in questions) q.id];
    final options = await (_db.select(
      _db.answerOptions,
    )..where((t) => t.questionId.isIn(questionIds))).get();
    final variants = await (_db.select(
      _db.variants,
    )..where((t) => t.examSetId.equals(id))).get();
    final variantIds = [for (final v in variants) v.id];
    final pending = await (_db.select(
      _db.pendingSheets,
    )..where((s) => s.examSetId.equals(id))).get();
    final submissions = await (_db.select(
      _db.submissions,
    )..where((t) => t.variantId.isIn(variantIds))).get();
    final answerChanges = await (_db.select(
      _db.answerChanges,
    )..where((t) => t.examSetId.equals(id))).get();
    final classIds = await (_db.select(
      _db.examClasses,
    )..where((t) => t.examSetId.equals(id))).get();
    final tagIds =
        await (_db.selectOnly(_db.examSetTags)
              ..addColumns([_db.examSetTags.tagId])
              ..where(_db.examSetTags.examSetId.equals(id)))
            .map((row) => row.read(_db.examSetTags.tagId)!)
            .get();
    await (_db.delete(_db.examSets)..where((t) => t.id.equals(id))).go();
    return DeletedExamSet._(
      examSet: examSet,
      questions: questions,
      options: options,
      variants: variants,
      pending: pending,
      submissions: submissions,
      answerChanges: answerChanges,
      tagIds: tagIds,
      classIds: {for (final link in classIds) link.classId},
    );
  });

  /// Deletes the illustration files of a set removed by [deleteExamSet] once
  /// it can no longer be restored (US-12-AC3). Files another row still uses
  /// (a duplicated set, a bank copy) are kept.
  Future<void> discardDeleted(DeletedExamSet deleted) async {
    await _images?.deleteUnused([
      for (final q in deleted.questions) q.imagePath,
      for (final o in deleted.options) o.imagePath,
    ]);
  }

  /// Puts back a set removed by [deleteExamSet] with the same ids: its
  /// questions, options, variants, graded sheets and tag links. Tags deleted
  /// in the meantime are skipped.
  Future<void> restoreExamSet(DeletedExamSet deleted) =>
      _db.transaction(() async {
        await _db.into(_db.examSets).insert(_examSetCompanion(deleted.examSet));
        for (final q in deleted.questions) {
          await _db.into(_db.questions).insert(_questionCompanion(q));
        }
        for (final o in deleted.options) {
          await _db.into(_db.answerOptions).insert(_optionCompanion(o));
        }
        for (final v in deleted.variants) {
          await _db.into(_db.variants).insert(_variantCompanion(v));
        }
        await RosterRepository(_db).link(deleted.examSet.id, deleted.classIds);
        for (final sheet in deleted.pending) {
          await _db.into(_db.pendingSheets).insert(sheet);
        }
        for (final s in deleted.submissions) {
          await _db.into(_db.submissions).insert(_submissionCompanion(s));
        }
        for (final c in deleted.answerChanges) {
          await _db.into(_db.answerChanges).insert(_answerChangeCompanion(c));
        }

        final liveTags =
            await (_db.selectOnly(_db.tags)
                  ..addColumns([_db.tags.id])
                  ..where(_db.tags.id.isIn(deleted.tagIds)))
                .map((row) => row.read(_db.tags.id)!)
                .get();
        for (final tagId in liveTags) {
          await _db
              .into(_db.examSetTags)
              .insert(
                ExamSetTagsCompanion.insert(
                  examSetId: deleted.examSet.id,
                  tagId: tagId,
                ),
              );
        }
      });

  /// Copies an exam set as a new draft titled [title]: same settings, tags,
  /// questions and options (new ids), but no variants and no graded sheets.
  Future<ExamSet> duplicateExamSet(String id, {required String title}) =>
      _db.transaction(() async {
        final source = await (_db.select(
          _db.examSets,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (source == null) throw StateError('Exam set $id not found');
        final now = _clock();
        final copy = ExamSet(
          id: newId(),
          shortId: await _unusedShortId(),
          title: title,
          subject: source.subject,
          grade: source.grade,
          durationMin: source.durationMin,
          maxScore: source.maxScore,
          roundingStep: source.roundingStep,
          status: ExamSetStatus.draft,
          createdAt: now,
          questionCount: source.questionCount,
          updatedAt: now,
          examPeriod: source.examPeriod,
          variantCount: source.variantCount,
          pdfFontSize: source.pdfFontSize,
          kind: source.kind,
          partPoints: source.partPoints,
          partCounts: source.partCounts,
        );
        await _db.into(_db.examSets).insert(_examSetCompanion(copy));
        final questions = _groupOptions(await _questionsQuery(id).get());
        for (final entry in questions) {
          final q = entry.question;
          final questionCopy = Question(
            id: newId(),
            examSetId: copy.id,
            position: q.position,
            type: q.type,
            content: q.content,
            imagePath: q.imagePath,
            lockOptionOrder: q.lockOptionOrder,
            groupId: q.groupId,
            passage: q.passage,
            shuffleWithinGroup: q.shuffleWithinGroup,
            sourceBankId: q.sourceBankId,
            keepPosition: q.keepPosition,
            optionLockHintDone: q.optionLockHintDone,
            shortAnswers: q.shortAnswers,
            unfinishedAnswers: q.unfinishedAnswers,
          );
          await _db
              .into(_db.questions)
              .insert(_questionCompanion(questionCopy));
          await _insertOptions(questionCopy.id, [
            for (final o in entry.options)
              OptionDraft(
                content: o.content,
                imagePath: o.imagePath,
                isCorrect: o.isCorrect,
                undecided: o.undecided,
              ),
          ]);
        }
        await _db.customInsert(
          'INSERT INTO exam_set_tag (exam_set_id, tag_id) '
          'SELECT ?, tag_id FROM exam_set_tag WHERE exam_set_id = ?',
          variables: [Variable.withString(copy.id), Variable.withString(id)],
          updates: {_db.examSetTags},
        );
        return copy;
      });

  /// Questions of an exam set in [Question.position] order, with options A–D.
  Stream<List<QuestionWithOptions>> watchQuestions(String examSetId) =>
      _questionsQuery(examSetId).watch().map(_groupOptions);

  /// Questions of an exam set as they are now; see [watchQuestions].
  Future<List<QuestionWithOptions>> getQuestions(String examSetId) =>
      _questionsQuery(examSetId).get().then(_groupOptions);

  JoinedSelectStatement<HasResultSet, dynamic> _questionsQuery(
    String examSetId,
  ) =>
      _db.select(_db.questions).join([
          leftOuterJoin(
            _db.answerOptions,
            _db.answerOptions.questionId.equalsExp(_db.questions.id),
          ),
        ])
        ..where(_db.questions.examSetId.equals(examSetId))
        ..orderBy([
          OrderingTerm.asc(_db.questions.position),
          OrderingTerm.asc(_db.answerOptions.originalIndex),
        ]);

  List<QuestionWithOptions> _groupOptions(List<TypedResult> rows) {
    final byId = <String, QuestionWithOptions>{};
    for (final row in rows) {
      final question = row.readTable(_db.questions);
      final entry = byId.putIfAbsent(
        question.id,
        () => QuestionWithOptions(question, []),
      );
      final option = row.readTableOrNull(_db.answerOptions);
      if (option != null) entry.options.add(option);
    }
    return byId.values.toList();
  }

  /// Appends a question after the last one, with [options] as A, B, C, D. In
  /// a "3 phần" set it goes to the end of the part of its [type].
  ///
  /// Throws [StateError] when the set is locked, already has its planned
  /// number of questions ("Số câu", US-13-AC2; that of the part in a "3 phần"
  /// set), or does not take questions of
  /// [type], and [QuestionStructureException] when [options] or
  /// [shortAnswers] do not fit [type].
  Future<Question> addQuestion(
    String examSetId, {
    required String content,
    required List<OptionDraft> options,
    String? imagePath,
    bool lockOptionOrder = false,
    bool keepPosition = false,
    bool optionLockHintDone = false,
    String? groupId,
    String? passage,
    bool shuffleWithinGroup = false,
    QuestionType type = QuestionType.mcq4,
    String? sourceBankId,
    List<String> shortAnswers = const [],
    List<String> unfinishedAnswers = const [],
  }) => _db.transaction(() async {
    final examSet = await _editableSet(examSetId);
    _checkQuestion(examSet, type, options, shortAnswers, unfinishedAnswers);
    await _ensureRoom(examSet, type);
    final position = await _endOf(examSet, type);
    await _shift(examSetId, from: position, by: 1);
    final question = Question(
      id: newId(),
      examSetId: examSetId,
      position: position,
      type: type,
      content: content,
      imagePath: imagePath,
      lockOptionOrder: lockOptionOrder,
      groupId: groupId,
      passage: passage,
      shuffleWithinGroup: shuffleWithinGroup,
      sourceBankId: sourceBankId,
      keepPosition: keepPosition,
      optionLockHintDone: optionLockHintDone,
      shortAnswers: shortAnswers,
      unfinishedAnswers: unfinishedAnswers,
    );
    await _db.into(_db.questions).insert(_questionCompanion(question));
    await _insertOptions(question.id, options);
    await _touch(examSetId);
    return question;
  });

  /// Reserve editable questions together so closing the editor mid-group
  /// never loses the passage or leaves a partially created group.
  Future<void> addQuestionGroup(
    String examSetId, {
    required String passage,
    required int count,
    required bool shuffleWithinGroup,
  }) => _db.transaction(() async {
    if (passage.trim().isEmpty || count < 2) {
      throw ArgumentError('Invalid passage group');
    }
    final set = await _editableSet(examSetId);
    final room = await _roomFor(set, QuestionType.mcq4);
    if (room != null && count > room) {
      throw StateError('Group exceeds planned count');
    }
    final id = newId();
    for (var i = 0; i < count; i++) {
      await addQuestion(
        examSetId,
        content: '',
        options: const QuestionDraft().toOptionDrafts(),
        groupId: id,
        passage: passage.trim(),
        shuffleWithinGroup: shuffleWithinGroup,
      );
    }
  });

  Future<void> updateQuestionGroup(
    String examSetId,
    String groupId, {
    required String passage,
    required bool shuffleWithinGroup,
  }) => _db.transaction(() async {
    await _editableSet(examSetId);
    if (passage.trim().isEmpty) throw ArgumentError('Empty passage');
    final changed =
        await (_db.update(_db.questions)..where(
              (t) => t.examSetId.equals(examSetId) & t.groupId.equals(groupId),
            ))
            .write(
              QuestionsCompanion(
                passage: Value(passage.trim()),
                shuffleWithinGroup: Value(shuffleWithinGroup),
              ),
            );
    if (changed == 0) throw StateError('Missing question group');
    await _touch(examSetId);
  });

  /// Appends [questions] after the last one, in their order, all or none
  /// (US-15: "Dán nhiều câu").
  ///
  /// [questionCount], when given, first raises the planned "Số câu" of the
  /// set: the teacher chose to grow the set rather than add only what fits.
  /// Throws [StateError] when the set is gone or locked, or the questions do
  /// not fit the planned count (of Phần I in a "3 phần" set: these are
  /// four-answer questions); [ArgumentError] when [questionCount] is below
  /// what the set would then hold, or given for a "3 phần" set, whose max
  /// score would change with it.
  Future<void> addQuestions(
    String examSetId,
    List<QuestionDraft> questions, {
    int? questionCount,
  }) => _db.transaction(() async {
    var examSet = await _editableSet(examSetId);
    final written = await _written(examSetId);
    final total = written + questions.length;
    if (questionCount != null) {
      if (examSet.kind == ExamSetKind.threeParts) {
        throw ArgumentError.value(questionCount, 'questionCount');
      }
      if (questionCount < total) {
        throw ArgumentError.value(
          questionCount,
          'questionCount',
          'must hold the $total questions',
        );
      }
      examSet = examSet.copyWith(questionCount: questionCount);
      await updateExamSet(examSet);
    }
    final room = await _roomFor(examSet, QuestionType.mcq4);
    if (room != null && questions.length > room) {
      throw StateError('Exam set $examSetId has room for $room questions');
    }
    for (final question in questions) {
      await addQuestion(
        examSetId,
        content: question.content,
        options: question.toOptionDrafts(),
        imagePath: question.imagePath,
        keepPosition: question.keepPosition,
        lockOptionOrder: question.lockOptionOrder,
        optionLockHintDone: question.optionLockHintDone,
      );
    }
  });

  /// Saves [question]'s fields and replaces its options with [options].
  /// Illustrations replaced or removed by the change are deleted.
  ///
  /// Throws [StateError] when the question is gone or its set (as stored,
  /// whatever [Question.examSetId] says) is locked: a shuffled set keeps its
  /// questions and answers (rule 5). Refuses data that does not fit the
  /// question's type as [addQuestion] does.
  ///
  /// Changing the type in a "3 phần" set moves the question to the end of the
  /// part of its new type; [StateError] when that part is full or the
  /// question belongs to a passage group.
  Future<void> updateQuestion(
    Question question,
    List<OptionDraft> options,
  ) async {
    final before = await _imagePaths([question.id]);
    await _db.transaction(() async {
      final stored = await (_db.select(
        _db.questions,
      )..where((t) => t.id.equals(question.id))).getSingleOrNull();
      if (stored == null) {
        throw StateError('Question ${question.id} not found');
      }
      final examSet = await _editableSet(stored.examSetId);
      _checkQuestion(
        examSet,
        question.type,
        options,
        question.shortAnswers,
        question.unfinishedAnswers,
      );
      var position = stored.position;
      if (question.type != stored.type) {
        if (stored.groupId != null) {
          throw StateError('Question ${question.id} is part of a group');
        }
        await _ensureRoom(examSet, question.type);
        final end = await _endOf(examSet, question.type);
        await _shift(examSet.id, from: end, by: 1);
        // Out of its old place, which closes up behind it.
        final old = position < end ? position : position + 1;
        await _shift(examSet.id, from: old + 1, by: -1);
        position = old < end ? end - 1 : end;
      }
      final updated =
          await (_db.update(
            _db.questions,
          )..where((t) => t.id.equals(question.id))).write(
            QuestionsCompanion(
              type: Value(question.type),
              position: Value(position),
              content: Value(question.content),
              imagePath: Value(question.imagePath),
              lockOptionOrder: Value(question.lockOptionOrder),
              shortAnswers: Value(question.shortAnswers),
              unfinishedAnswers: Value(question.unfinishedAnswers),
              keepPosition: Value(question.keepPosition),
              optionLockHintDone: Value(question.optionLockHintDone),
            ),
          );
      if (updated == 0) {
        throw StateError('Question ${question.id} not found');
      }
      await (_db.delete(
        _db.answerOptions,
      )..where((t) => t.questionId.equals(question.id))).go();
      await _insertOptions(question.id, options);
      await _touch(stored.examSetId);
    });
    await _images?.deleteUnused(before);
  }

  /// Deletes a question (and its options) and closes the gap in positions;
  /// then deletes its illustration files (US-12-AC3).
  Future<void> deleteQuestion(String id) async {
    final deleted = await removeQuestion(id);
    if (deleted != null) await discardDeletedQuestion(deleted);
  }

  /// Deletes a question (and its options) and closes the gap in positions,
  /// keeping its illustration files so [restoreQuestion] can undo it.
  ///
  /// Returns what was removed; null when no such question exists. Throws
  /// [StateError] when the set is locked.
  Future<DeletedQuestion?> removeQuestion(String id) =>
      _db.transaction(() async {
        final question = await (_db.select(
          _db.questions,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (question == null) return null;
        await _editableSet(question.examSetId);
        final options = await (_db.select(
          _db.answerOptions,
        )..where((t) => t.questionId.equals(id))).get();
        final preceding = <String>{};
        if (question.groupId case final groupId?) {
          final table = _db.questions;
          final ids =
              await (_db.selectOnly(table)
                    ..addColumns([table.id])
                    ..where(
                      table.examSetId.equals(question.examSetId) &
                          table.groupId.equals(groupId) &
                          table.position.isSmallerThanValue(question.position),
                    ))
                  .map((row) => row.read(table.id)!)
                  .get();
          preceding.addAll(ids);
        }
        await (_db.delete(_db.questions)..where((t) => t.id.equals(id))).go();
        await _shift(question.examSetId, from: question.position, by: -1);
        await _touch(question.examSetId);
        return DeletedQuestion._(
          question: question,
          options: options,
          preceding: preceding,
        );
      });

  /// Puts back a question removed by [removeQuestion] at its old place (or
  /// at the end when the list got shorter), with the same ids.
  ///
  /// Throws [StateError] when the set is gone, locked or full again.
  Future<void> restoreQuestion(DeletedQuestion deleted) => _db.transaction(
    () async {
      final q = deleted.question;
      final examSet = await _editableSet(q.examSetId);
      await _ensureRoom(examSet, q.type);
      final rows = await getQuestions(q.examSetId);
      final count = rows.length;
      final end = await _endOf(examSet, q.type);
      // In a "3 phần" set not before the start of its part either.
      final start = examSet.kind == ExamSetKind.threeParts
          ? end - questionsOfPart(rows, q.type.part).length
          : 0;
      var position = q.position.clamp(start, end);
      Question? sibling;
      if (q.groupId != null) {
        final members = rows.where((row) => row.question.groupId == q.groupId);
        if (members.isNotEmpty) {
          sibling = members.first.question;
          // A drag changes absolute positions. Count only surviving members
          // that preceded the deleted question in its own group.
          position =
              sibling.position +
              members
                  .where((row) => deleted._preceding.contains(row.question.id))
                  .length;
        }
      }
      // Undo after a drag must not insert a stranger inside another group.
      while (position > 0 &&
          position < count &&
          rows[position].question.groupId != q.groupId &&
          rows[position].question.groupId ==
              rows[position - 1].question.groupId &&
          rows[position].question.groupId != null) {
        position++;
      }

      await _shift(q.examSetId, from: position, by: 1);
      await _db
          .into(_db.questions)
          .insert(
            _questionCompanion(
              Question(
                id: q.id,
                examSetId: q.examSetId,
                position: position,
                type: q.type,
                content: q.content,
                imagePath: q.imagePath,
                lockOptionOrder: q.lockOptionOrder,
                groupId: q.groupId,
                passage: sibling?.passage ?? q.passage,
                shuffleWithinGroup:
                    sibling?.shuffleWithinGroup ?? q.shuffleWithinGroup,
                sourceBankId: q.sourceBankId,
                keepPosition: q.keepPosition,
                optionLockHintDone: q.optionLockHintDone,
                shortAnswers: q.shortAnswers,
                unfinishedAnswers: q.unfinishedAnswers,
              ),
            ),
          );
      for (final o in deleted.options) {
        await _db.into(_db.answerOptions).insert(_optionCompanion(o));
      }
      await _touch(q.examSetId);
    },
  );

  /// Deletes the illustration files of a question removed by
  /// [removeQuestion] once it can no longer be restored (US-12-AC3). Files
  /// another row still uses are kept.
  Future<void> discardDeletedQuestion(DeletedQuestion deleted) async {
    await _images?.deleteUnused([
      deleted.question.imagePath,
      for (final o in deleted.options) o.imagePath,
    ]);
  }

  /// Moves the question block at 0-based place [from] to place [to] (its place
  /// once moved) and stores every new position in one transaction
  /// (US-13-AC1).
  ///
  /// Throws [RangeError] for a place outside the list and [StateError] when
  /// the set is locked or [to] is in another part (US-58-AC3).
  Future<void> moveQuestion(
    String examSetId, {
    required int from,
    required int to,
  }) => _db.transaction(() async {
    await _editableSet(examSetId);
    final blocks = questionBlocks(await getQuestions(examSetId));
    RangeError.checkValidIndex(from, blocks, 'from');
    RangeError.checkValidIndex(to, blocks, 'to');
    if (from == to) return;
    if (blocks[from].first.question.type.part !=
        blocks[to].first.question.type.part) {
      throw StateError('A question stays in its part');
    }
    blocks.insert(to, blocks.removeAt(from));
    await _writeOrder(blocks.expand((block) => block));
    await _touch(examSetId);
  });

  /// Stores [rows] at positions 0, 1, 2…
  Future<void> _writeOrder(Iterable<QuestionWithOptions> rows) async {
    for (final (position, row) in rows.indexed) {
      if (row.question.position == position) continue;
      await (_db.update(_db.questions)
            ..where((t) => t.id.equals(row.question.id)))
          .write(QuestionsCompanion(position: Value(position)));
    }
  }

  /// The set [examSetId]; throws [StateError] when it is gone or locked.
  Future<ExamSet> _editableSet(String examSetId) async {
    final examSet = await (_db.select(
      _db.examSets,
    )..where((t) => t.id.equals(examSetId))).getSingleOrNull();
    if (examSet == null) throw StateError('Exam set $examSetId not found');
    if (examSet.status == ExamSetStatus.locked) {
      throw StateError('Exam set $examSetId is locked');
    }
    return examSet;
  }

  void _checkQuestion(
    ExamSet examSet,
    QuestionType type,
    List<OptionDraft> options,
    List<String> shortAnswers,
    List<String> unfinishedAnswers,
  ) {
    if (!examSet.accepts(type)) {
      throw StateError('Exam set ${examSet.id} only takes four-answer ones');
    }
    checkQuestionStructure(
      type: type,
      optionTotal: options.length,
      shortAnswers: shortAnswers,
      unfinishedAnswers: unfinishedAnswers,
    );
  }

  /// Throws [StateError] when [examSet] already has its planned count, or
  /// that of the part of [type] in a "3 phần" set (US-13-AC2, US-58-AC2).
  Future<void> _ensureRoom(ExamSet examSet, QuestionType type) async {
    if (await _roomFor(examSet, type) == 0) {
      throw StateError('Exam set ${examSet.id} has no room for ${type.name}');
    }
  }

  /// How many questions of [type] still fit; null when there is no limit.
  Future<int?> _roomFor(ExamSet examSet, QuestionType type) async {
    final int? limit;
    final int written;
    if (examSet.kind == ExamSetKind.threeParts) {
      limit = examSet.partCounts?.of(type.part) ?? type.part.maxQuestions;
      written = await _written(examSet.id, type: type);
    } else {
      limit = examSet.questionCount;
      written = await _written(examSet.id);
    }
    if (limit == null) return null;
    return written >= limit ? 0 : limit - written;
  }

  /// Number of questions written in [examSetId], or of its [type] ones.
  Future<int> _written(String examSetId, {QuestionType? type}) {
    final count = _db.questions.id.count();
    final query = _db.selectOnly(_db.questions)
      ..addColumns([count])
      ..where(_db.questions.examSetId.equals(examSetId));
    if (type != null) query.where(_db.questions.type.equalsValue(type));
    return query.map((row) => row.read(count)!).getSingle();
  }

  /// The position right after the last question of [type]'s part; after every
  /// question in a "4 đáp án" set. Parts are stored one after another.
  Future<int> _endOf(ExamSet examSet, QuestionType type) async {
    final maxPosition = _db.questions.position.max();
    final query = _db.selectOnly(_db.questions)
      ..addColumns([maxPosition])
      ..where(_db.questions.examSetId.equals(examSet.id));
    if (examSet.kind == ExamSetKind.threeParts) {
      query.where(
        _db.questions.type.isInValues([
          for (final part in SheetPart.values.take(type.part.index + 1))
            part.type,
        ]),
      );
    }
    final last = await query.map((row) => row.read(maxPosition)).getSingle();
    return last == null ? 0 : last + 1;
  }

  /// Adds [by] to the position of every question of [examSetId] at or after
  /// [from].
  Future<void> _shift(String examSetId, {required int from, required int by}) =>
      _db.customUpdate(
        'UPDATE question SET position = position + ? '
        'WHERE exam_set_id = ? AND position >= ?',
        variables: [
          Variable.withInt(by),
          Variable.withString(examSetId),
          Variable.withInt(from),
        ],
        updates: {_db.questions},
      );

  /// Illustration paths of [questionIds] and their options.
  Future<List<String?>> _imagePaths(List<String> questionIds) async {
    if (questionIds.isEmpty) return const [];
    final questions =
        await (_db.selectOnly(_db.questions)
              ..addColumns([_db.questions.imagePath])
              ..where(_db.questions.id.isIn(questionIds)))
            .map((row) => row.read(_db.questions.imagePath))
            .get();
    final options =
        await (_db.selectOnly(_db.answerOptions)
              ..addColumns([_db.answerOptions.imagePath])
              ..where(_db.answerOptions.questionId.isIn(questionIds)))
            .map((row) => row.read(_db.answerOptions.imagePath))
            .get();
    return [...questions, ...options];
  }

  /// Marks an exam set as edited now (the list sorts by this).
  Future<void> _touch(String examSetId) async {
    await (_db.update(_db.examSets)..where((t) => t.id.equals(examSetId)))
        .write(ExamSetsCompanion(updatedAt: Value(_clock())));
  }

  Future<void> _insertOptions(
    String questionId,
    List<OptionDraft> options,
  ) async {
    for (final (index, option) in options.indexed) {
      await _db
          .into(_db.answerOptions)
          .insert(
            AnswerOptionsCompanion.insert(
              id: newId(),
              questionId: questionId,
              originalIndex: index,
              content: option.content,
              imagePath: Value(option.imagePath),
              isCorrect: Value(option.isCorrect),
              undecided: Value(option.undecided),
            ),
          );
    }
  }

  Future<String> _unusedShortId() async {
    // 32^6 ≈ 1e9 codes; a clash is rare, so a few retries suffice.
    for (var attempt = 0; attempt < 20; attempt++) {
      final candidate = newShortId();
      final taken = await (_db.select(
        _db.examSets,
      )..where((t) => t.shortId.equals(candidate))).getSingleOrNull();
      if (taken == null) return candidate;
    }
    throw StateError('No free short id after 20 attempts');
  }

  static ExamSetsCompanion _examSetCompanion(ExamSet e) =>
      ExamSetsCompanion.insert(
        id: e.id,
        shortId: e.shortId,
        title: e.title,
        subject: Value(e.subject),
        grade: Value(e.grade),
        durationMin: Value(e.durationMin),
        maxScore: Value(e.maxScore),
        roundingStep: Value(e.roundingStep),
        status: e.status,
        createdAt: e.createdAt,
        questionCount: Value(e.questionCount),
        updatedAt: e.updatedAt,
        examPeriod: Value(e.examPeriod),
        publishedAt: Value(e.publishedAt),
        isSample: Value(e.isSample),
        variantCount: Value(e.variantCount),
        pdfFontSize: Value(e.pdfFontSize),
        kind: Value(e.kind),
        partPoints: Value(e.partPoints),
        partCounts: Value(e.partCounts),
      );

  static QuestionsCompanion _questionCompanion(Question q) =>
      QuestionsCompanion.insert(
        id: q.id,
        examSetId: q.examSetId,
        position: q.position,
        type: q.type,
        content: q.content,
        imagePath: Value(q.imagePath),
        lockOptionOrder: Value(q.lockOptionOrder),
        groupId: Value(q.groupId),
        passage: Value(q.passage),
        shuffleWithinGroup: Value(q.shuffleWithinGroup),
        sourceBankId: Value(q.sourceBankId),
        keepPosition: Value(q.keepPosition),
        optionLockHintDone: Value(q.optionLockHintDone),
        scoreAll: Value(q.scoreAll),
        shortAnswers: Value(q.shortAnswers),
        unfinishedAnswers: Value(q.unfinishedAnswers),
      );

  static AnswerChangesCompanion _answerChangeCompanion(AnswerChange c) =>
      AnswerChangesCompanion.insert(
        id: c.id,
        examSetId: c.examSetId,
        questionId: c.questionId,
        position: c.position,
        fromAnswer: c.fromAnswer,
        toAnswer: c.toAnswer,
        changedAt: c.changedAt,
        regradedCount: c.regradedCount,
        changedScoreCount: c.changedScoreCount,
      );

  static AnswerOptionsCompanion _optionCompanion(AnswerOption o) =>
      AnswerOptionsCompanion.insert(
        id: o.id,
        questionId: o.questionId,
        originalIndex: o.originalIndex,
        content: o.content,
        imagePath: Value(o.imagePath),
        isCorrect: Value(o.isCorrect),
        undecided: Value(o.undecided),
      );

  static VariantsCompanion _variantCompanion(Variant v) =>
      VariantsCompanion.insert(
        id: v.id,
        examSetId: v.examSetId,
        code: v.code,
        seed: v.seed,
        questionOrder: v.questionOrder,
        optionOrders: v.optionOrders,
        answerKey: v.answerKey,
        contentHash: v.contentHash,
        trueFalse: Value(v.trueFalse),
        shortAnswer: Value(v.shortAnswer),
      );

  static SubmissionsCompanion _submissionCompanion(Submission s) =>
      SubmissionRepository.companionOf(s);
}

/// Everything [ExamSetRepository.deleteExamSet] removed, kept in memory so
/// the delete can be undone (US-09).
class DeletedExamSet {
  const DeletedExamSet._({
    required this.examSet,
    required this.questions,
    required this.options,
    required this.variants,
    required this.pending,
    required this.submissions,
    required this.answerChanges,
    required this.tagIds,
    required this.classIds,
  });

  final ExamSet examSet;
  final List<Question> questions;
  final List<AnswerOption> options;
  final List<Variant> variants;
  final List<PendingSheet> pending;
  final List<Submission> submissions;
  final List<AnswerChange> answerChanges;
  final List<String> tagIds;
  final Set<String> classIds;
}

/// A question removed by [ExamSetRepository.removeQuestion], kept in memory
/// so the delete can be undone (US-13).
class DeletedQuestion {
  DeletedQuestion._({
    required this.question,
    required this.options,
    required Set<String> preceding,
  }) : _preceding = Set.unmodifiable(preceding);
  final Set<String> _preceding;

  final Question question;
  final List<AnswerOption> options;
}
