import 'dart:math';

import 'package:drift/drift.dart';

import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../../domain/question_list.dart';
import '../../domain/variant.dart';
import '../../domain/variant_parts.dart';
import '../../domain/variant_plan.dart';
import '../../domain/variant_plan.dart' as domain show planVariants;
import '../database.dart';
import '../ids.dart';
import 'exam_set_repository.dart';

/// Stored variants ("mã đề") of an exam set, and shuffling a set into them
/// (US-17).
class VariantRepository {
  VariantRepository(
    this._db, {
    int Function()? newSeed,
    DateTime Function()? clock,
  }) : _newSeed = newSeed ?? _randomSeed,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;

  /// Base seed of each shuffle; random unless a test fixes it.
  final int Function() _newSeed;
  final DateTime Function() _clock;

  late final _examSets = ExamSetRepository(_db);

  static final _random = Random.secure();
  static int _randomSeed() => _random.nextInt(1 << 32);

  /// Variants of an exam set by code.
  Stream<List<Variant>> watchVariants(String examSetId) =>
      (_db.select(_db.variants)
            ..where((t) => t.examSetId.equals(examSetId))
            ..orderBy([(t) => OrderingTerm.asc(t.code)]))
          .watch();

  Future<Variant?> findByCode(String examSetId, int code) =>
      (_db.select(_db.variants)
            ..where((t) => t.examSetId.equals(examSetId) & t.code.equals(code)))
          .getSingleOrNull();

  /// Graded sheets over every variant of an exam set.
  Stream<int> watchSubmissionCount(String examSetId) =>
      _submissionCount(examSetId).watchSingle();

  Selectable<int> _submissionCount(String examSetId) {
    final count = _db.submissions.id.count();
    final query =
        _db.selectOnly(_db.submissions).join([
            innerJoin(
              _db.variants,
              _db.variants.id.equalsExp(_db.submissions.variantId),
              useColumns: false,
            ),
          ])
          ..addColumns([count])
          ..where(_db.variants.examSetId.equals(examSetId));
    return query.map((row) => row.read(count)!);
  }

  /// Pending sheets have no variant FK yet, but still need the printed keys.
  Selectable<bool> _hasPendingSheets(String examSetId) {
    final count = _db.pendingSheets.id.count();
    final query = _db.selectOnly(_db.pendingSheets)
      ..addColumns([count])
      ..where(_db.pendingSheets.examSetId.equals(examSetId));
    return query.map((row) => row.read(count)! > 0);
  }

  Stream<bool> watchHasPendingSheets(String examSetId) =>
      _hasPendingSheets(examSetId).watchSingle();

  /// Shuffles the questions of [examSetId] into the variants of [settings]
  /// with a fresh random seed. Nothing is stored: show
  /// [VariantPlan.lowDiversity] if set, then [saveVariants].
  ///
  /// With [replace] ("Trộn lại toàn bộ") the codes of the current variants
  /// may be reused. Throws [ArgumentError] for settings that cannot be used
  /// (count, three-digit codes, a code already taken) and [StateError] when
  /// the set is gone or not ready to shuffle.
  Future<VariantPlan> planVariants(
    String examSetId,
    ShuffleSettings settings, {
    bool replace = false,
  }) async {
    final questions = await _readyQuestions(examSetId);
    final taken = replace ? const <int>[] : await _codes(examSetId);
    final problem = checkShuffleSettings(settings, takenCodes: taken);
    if (problem != null) {
      throw ArgumentError.value(problem, 'settings', 'cannot be used');
    }
    return domain.planVariants(questions, settings, baseSeed: _newSeed());
  }

  /// Stores [plan] and locks the set (US-17-AC3), all in one transaction.
  ///
  /// [replace] deletes the current variants first ("Trộn lại toàn bộ",
  /// US-17-AC4); it is refused once a sheet is scanned. Throws [StateError]
  /// when the set changed since [plan] was made, is not ready, a code is
  /// taken or a graded or pending sheet exists.
  Future<List<Variant>> saveVariants(
    String examSetId,
    VariantPlan plan, {
    bool replace = false,
  }) => _db.transaction(() async {
    final questions = await _readyQuestions(examSetId);
    if (examContentHash(questions) != plan.contentHash) {
      throw StateError('Exam set $examSetId changed since it was shuffled');
    }
    if (replace) {
      final graded = await _submissionCount(examSetId).getSingle();
      if (graded > 0) {
        throw StateError('Exam set $examSetId has $graded graded sheets');
      }
      if (await _hasPendingSheets(examSetId).getSingle()) {
        throw StateError('Cannot replace variants while sheets await a code');
      }
      await (_db.delete(
        _db.variants,
      )..where((t) => t.examSetId.equals(examSetId))).go();
    } else {
      final taken = (await _codes(examSetId)).toSet();
      if (plan.drafts.any((d) => taken.contains(d.code))) {
        throw StateError('A code of the plan is taken in $examSetId');
      }
    }
    final saved = await addVariants(examSetId, plan.drafts);
    await (_db.update(
      _db.examSets,
    )..where((t) => t.id.equals(examSetId))).write(
      ExamSetsCompanion(
        status: const Value(ExamSetStatus.locked),
        updatedAt: Value(_clock()),
        // New codes after "Trộn lại toàn bộ" have not been handed out.
        publishedAt: replace ? const Value(null) : const Value.absent(),
      ),
    );
    return saved;
  });

  /// Questions of [examSetId]; throws [StateError] when the set is gone or
  /// not ready to shuffle (every planned question written and complete). A
  /// "3 phần" set is refused until the shuffler handles its parts (US-59).
  Future<List<QuestionWithOptions>> _readyQuestions(String examSetId) async {
    final examSet = await _examSets.getExamSet(examSetId);
    if (examSet == null) throw StateError('Exam set $examSetId not found');
    if (examSet.kind == ExamSetKind.threeParts) {
      throw StateError('Exam set $examSetId has three parts');
    }
    final questions = await _examSets.getQuestions(examSetId);
    final status = QuestionListStatus.of(
      questions,
      planned: examSet.questionCount,
    );
    if (!status.readyToShuffle) {
      throw StateError('Exam set $examSetId is not ready to shuffle');
    }
    return questions;
  }

  Future<List<int>> _codes(String examSetId) =>
      (_db.selectOnly(_db.variants)
            ..addColumns([_db.variants.code])
            ..where(_db.variants.examSetId.equals(examSetId)))
          .map((row) => row.read(_db.variants.code)!)
          .get();

  /// Stores [drafts] for an exam set in one transaction; all or none.
  /// Throws [ArgumentError] when a draft's parts do not fit the set's kind.
  Future<List<Variant>> addVariants(
    String examSetId,
    List<VariantDraft> drafts,
  ) => _db.transaction(() async {
    final examSet = await _examSets.getExamSet(examSetId);
    if (examSet?.kind == ExamSetKind.threeParts) {
      final questions = await _examSets.getQuestions(examSetId);
      for (final draft in drafts) {
        checkThreePartVariant(draft, questions);
      }
    } else if (drafts.any(
      (d) => d.trueFalse != null || d.shortAnswer != null,
    )) {
      throw ArgumentError('Exam set $examSetId has no parts');
    }
    final saved = <Variant>[];
    for (final draft in drafts) {
      final variant = Variant(
        id: newId(),
        examSetId: examSetId,
        code: draft.code,
        seed: draft.seed,
        questionOrder: draft.questionOrder,
        optionOrders: draft.optionOrders,
        answerKey: draft.answerKey,
        contentHash: draft.contentHash,
        trueFalse: draft.trueFalse,
        shortAnswer: draft.shortAnswer,
      );
      await _db
          .into(_db.variants)
          .insert(
            VariantsCompanion.insert(
              id: variant.id,
              examSetId: examSetId,
              code: variant.code,
              seed: variant.seed,
              questionOrder: variant.questionOrder,
              optionOrders: variant.optionOrders,
              answerKey: variant.answerKey,
              contentHash: variant.contentHash,
              trueFalse: Value(variant.trueFalse),
              shortAnswer: Value(variant.shortAnswer),
            ),
          );
      saved.add(variant);
    }
    return saved;
  });

  /// Deletes a variant and its submissions.
  Future<void> deleteVariant(String id) => _db.transaction(() async {
    await (_db.delete(_db.variants)..where((t) => t.id.equals(id))).go();
  });
}
