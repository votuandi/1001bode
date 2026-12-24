import 'package:drift/drift.dart';

import '../../domain/answer_fix.dart';
import '../../domain/exam_set.dart';
import '../../domain/scoring.dart';
import '../../domain/variant.dart';
import '../../domain/variant_plan.dart';
import '../database.dart';
import '../ids.dart';
import 'exam_set_repository.dart';

/// Changing the correct answer of a locked exam set and regrading its
/// sheets (US-28). The only write a locked set's questions and answer keys
/// allow (AGENTS.md rule 5).
class AnswerFixRepository {
  AnswerFixRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  late final _examSets = ExamSetRepository(_db);

  /// Answer changes of an exam set, newest first (US-28-AC3).
  Stream<List<AnswerChange>> watchChanges(String examSetId) =>
      (_db.select(_db.answerChanges)
            ..where((t) => t.examSetId.equals(examSetId))
            ..orderBy([(t) => OrderingTerm.desc(t.changedAt)]))
          .watch();

  /// Gives question [questionId] of locked set [examSetId] the answer
  /// [answer] (original option index 0–3, or [scoreAllAnswer] for "Cho điểm
  /// câu này với mọi bài"), in one transaction: the question's options, the
  /// answer key of every variant (through its stored option orders), the
  /// score of every graded sheet (answers fixed by hand stay, US-28-AC2) and
  /// a log entry. Returns null when [answer] is already the question's.
  ///
  /// Throws [StateError] when the set or question is gone or the set is not
  /// locked or has three parts (regraded in US-62), and [ArgumentError] for
  /// an answer out of range.
  Future<RegradeSummary?> changeAnswer(
    String examSetId,
    String questionId,
    int answer,
  ) {
    if (answer != scoreAllAnswer && (answer < 0 || answer > 3)) {
      throw ArgumentError.value(answer, 'answer', 'not an option or all');
    }
    return _db.transaction(() async {
      final examSet = await _examSets.getExamSet(examSetId);
      if (examSet == null) throw StateError('Exam set $examSetId not found');
      if (examSet.status != ExamSetStatus.locked) {
        throw StateError('Exam set $examSetId is not locked');
      }
      if (examSet.kind == ExamSetKind.threeParts) {
        throw StateError('Exam set $examSetId has three parts');
      }
      final questions = await _examSets.getQuestions(examSetId);
      final target = questions
          .where((q) => q.question.id == questionId)
          .firstOrNull;
      if (target == null) {
        throw StateError('Question $questionId not in $examSetId');
      }
      final from = target.question.scoreAll
          ? scoreAllAnswer
          : target.options.where((o) => o.isCorrect).single.originalIndex;
      if (from == answer) return null;

      if (answer == scoreAllAnswer) {
        await (_db.update(_db.questions)..where((t) => t.id.equals(questionId)))
            .write(const QuestionsCompanion(scoreAll: Value(true)));
      } else {
        await (_db.update(_db.questions)..where((t) => t.id.equals(questionId)))
            .write(const QuestionsCompanion(scoreAll: Value(false)));
        for (final o in target.options) {
          await (_db.update(
            _db.answerOptions,
          )..where((t) => t.id.equals(o.id))).write(
            AnswerOptionsCompanion(isCorrect: Value(o.originalIndex == answer)),
          );
        }
      }
      final hash = examContentHash(await _examSets.getQuestions(examSetId));

      final position = target.question.position;
      final variants = await (_db.select(
        _db.variants,
      )..where((t) => t.examSetId.equals(examSetId))).get();
      final keys = <String, List<int>>{};
      for (final v in variants) {
        final key = remapAnswerKey(v, position, answer);
        keys[v.id] = key;
        await (_db.update(_db.variants)..where((t) => t.id.equals(v.id))).write(
          VariantsCompanion(answerKey: Value(key), contentHash: Value(hash)),
        );
      }

      final submissions = await (_db.select(
        _db.submissions,
      )..where((t) => t.variantId.isIn(keys.keys))).get();
      final rounding = ScoreRounding.fromStep(examSet.roundingStep);
      var changed = 0;
      for (final s in submissions) {
        final r = regradeSubmission(
          s,
          answerKey: keys[s.variantId]!,
          maxScore: examSet.maxScore,
          rounding: rounding,
        );
        if (r.score != s.score) changed++;
        await (_db.update(
          _db.submissions,
        )..where((t) => t.id.equals(s.id))).write(
          SubmissionsCompanion(
            score: Value(r.score),
            correctCount: Value(r.correctCount),
            status: Value(r.status),
          ),
        );
      }

      final now = _clock();
      await _db
          .into(_db.answerChanges)
          .insert(
            AnswerChangesCompanion.insert(
              id: newId(),
              examSetId: examSetId,
              questionId: questionId,
              position: position,
              fromAnswer: from,
              toAnswer: answer,
              changedAt: now,
              regradedCount: submissions.length,
              changedScoreCount: changed,
            ),
          );
      await (_db.update(_db.examSets)..where((t) => t.id.equals(examSetId)))
          .write(ExamSetsCompanion(updatedAt: Value(now)));
      return RegradeSummary(
        regraded: submissions.length,
        changedScores: changed,
      );
    });
  }
}
