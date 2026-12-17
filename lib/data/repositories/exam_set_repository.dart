import 'package:drift/drift.dart';

import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../database.dart';
import '../ids.dart';

/// Exam sets, their questions and answer options.
///
/// Every write runs in one transaction, so a failed step leaves no partial
/// rows. Reads are streams that emit again whenever the tables change.
class ExamSetRepository {
  ExamSetRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// All exam sets, newest first.
  Stream<List<ExamSet>> watchExamSets() =>
      (_db.select(_db.examSets)..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
            (t) => OrderingTerm.asc(t.title),
          ]))
          .watch();

  Stream<ExamSet?> watchExamSet(String id) => (_db.select(
    _db.examSets,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<ExamSet> createExamSet({
    required String title,
    String? subject,
    int? grade,
    int? durationMin,
    double maxScore = 10,
    double roundingStep = 0.25,
  }) => _db.transaction(() async {
    final shortId = await _unusedShortId();
    final row = ExamSet(
      id: newId(),
      shortId: shortId,
      title: title,
      subject: subject,
      grade: grade,
      durationMin: durationMin,
      maxScore: maxScore,
      roundingStep: roundingStep,
      status: ExamSetStatus.draft,
      createdAt: _clock(),
    );
    await _db.into(_db.examSets).insert(_examSetCompanion(row));
    return row;
  });

  /// Saves the editable fields of [examSet] (not id, short id or created-at).
  Future<void> updateExamSet(ExamSet examSet) => _db.transaction(() async {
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
          ),
        );
    if (updated == 0) throw StateError('Exam set ${examSet.id} not found');
  });

  /// Deletes the exam set with its questions, options, variants and
  /// submissions (foreign-key cascade).
  Future<void> deleteExamSet(String id) => _db.transaction(() async {
    await (_db.delete(_db.examSets)..where((t) => t.id.equals(id))).go();
  });

  /// Questions of an exam set in [Question.position] order, with options A–D.
  Stream<List<QuestionWithOptions>> watchQuestions(String examSetId) {
    final query =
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
    return query.watch().map((rows) {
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
    });
  }

  /// Appends a question after the last one, with [options] as A, B, C, D.
  Future<Question> addQuestion(
    String examSetId, {
    required String content,
    required List<OptionDraft> options,
    String? imagePath,
    bool lockOptionOrder = false,
    String? groupId,
    QuestionType type = QuestionType.mcq4,
    String? sourceBankId,
  }) => _db.transaction(() async {
    final maxPosition = _db.questions.position.max();
    final last =
        await (_db.selectOnly(_db.questions)
              ..addColumns([maxPosition])
              ..where(_db.questions.examSetId.equals(examSetId)))
            .map((row) => row.read(maxPosition))
            .getSingle();
    final question = Question(
      id: newId(),
      examSetId: examSetId,
      position: last == null ? 0 : last + 1,
      type: type,
      content: content,
      imagePath: imagePath,
      lockOptionOrder: lockOptionOrder,
      groupId: groupId,
      sourceBankId: sourceBankId,
    );
    await _db.into(_db.questions).insert(_questionCompanion(question));
    await _insertOptions(question.id, options);
    return question;
  });

  /// Saves [question]'s fields and replaces its options with [options].
  Future<void> updateQuestion(Question question, List<OptionDraft> options) =>
      _db.transaction(() async {
        final updated =
            await (_db.update(
              _db.questions,
            )..where((t) => t.id.equals(question.id))).write(
              QuestionsCompanion(
                type: Value(question.type),
                content: Value(question.content),
                imagePath: Value(question.imagePath),
                lockOptionOrder: Value(question.lockOptionOrder),
                groupId: Value(question.groupId),
              ),
            );
        if (updated == 0) {
          throw StateError('Question ${question.id} not found');
        }
        await (_db.delete(
          _db.answerOptions,
        )..where((t) => t.questionId.equals(question.id))).go();
        await _insertOptions(question.id, options);
      });

  /// Deletes a question (and its options) and closes the gap in positions.
  Future<void> deleteQuestion(String id) => _db.transaction(() async {
    final question = await (_db.select(
      _db.questions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (question == null) return;
    await (_db.delete(_db.questions)..where((t) => t.id.equals(id))).go();
    await _db.customUpdate(
      'UPDATE question SET position = position - 1 '
      'WHERE exam_set_id = ? AND position > ?',
      variables: [
        Variable.withString(question.examSetId),
        Variable.withInt(question.position),
      ],
      updates: {_db.questions},
    );
  });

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
        sourceBankId: Value(q.sourceBankId),
      );
}
