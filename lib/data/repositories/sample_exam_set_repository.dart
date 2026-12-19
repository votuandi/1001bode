import '../../domain/exam_set.dart';
import '../../domain/question_draft.dart';
import '../../domain/sample_exam_set.dart';
import '../database.dart';
import 'exam_set_repository.dart';
import 'variant_repository.dart';

/// Creates the onboarding "Bộ đề mẫu" (US-33): ten questions shuffled into
/// variants 101 and 102 and locked, like a set the teacher shuffled.
class SampleExamSetRepository {
  SampleExamSetRepository(this._db, {DateTime Function()? clock})
    : _examSets = ExamSetRepository(_db, clock: clock),
      _variants = VariantRepository(
        _db,
        newSeed: () => sampleShuffleSeed,
        clock: clock,
      );

  final AppDatabase _db;
  final ExamSetRepository _examSets;
  final VariantRepository _variants;

  /// The sample set, created with [title] unless one is still there (the
  /// intro reopened from "Xem hướng dẫn" does not add a second one).
  Future<ExamSet> ensureSampleExamSet({required String title}) =>
      _db.transaction(() async {
        final existing = await _examSets.findSampleExamSet();
        if (existing != null) return existing;
        final created = await _examSets.createExamSet(
          title: title,
          subject: sampleSubject,
          grade: sampleGrade,
          questionCount: sampleQuestions.length,
          isSample: true,
        );
        await _examSets.addQuestions(created.id, [
          for (final q in sampleQuestions)
            QuestionDraft(
              content: q.content,
              options: q.options,
              correctIndex: q.correct,
            ),
        ]);
        final plan = await _variants.planVariants(
          created.id,
          sampleShuffleSettings,
        );
        await _variants.saveVariants(created.id, plan);
        return (await _examSets.getExamSet(created.id))!;
      });
}
