import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../../domain/submission.dart';
import '../../domain/variant.dart';
import '../database.dart';
import 'exam_set_repository.dart';
import 'submission_repository.dart';
import 'variant_repository.dart';

/// Developer menu actions: seed sample data and wipe everything.
class DevDataRepository {
  DevDataRepository(this._db);

  final AppDatabase _db;

  /// Adds two sample exam sets: a draft, and a locked one with a variant and
  /// a graded submission so every table has rows.
  Future<void> createSampleData() => _db.transaction(() async {
    final examSets = ExamSetRepository(_db);
    final draft = await examSets.createExamSet(
      title: 'Kiểm tra 15 phút – Hàm số',
      subject: 'Toán',
      grade: 12,
      durationMin: 15,
    );
    await examSets.addQuestion(
      draft.id,
      content: 'Đạo hàm của hàm số y = x² là',
      options: const [
        OptionDraft(content: 'y′ = 2x', isCorrect: true),
        OptionDraft(content: 'y′ = x'),
        OptionDraft(content: 'y′ = 2'),
        OptionDraft(content: 'y′ = x²'),
      ],
    );
    await examSets.addQuestion(
      draft.id,
      content: 'Hàm số y = −x + 1 nghịch biến trên',
      options: const [
        OptionDraft(content: '(0; +∞)'),
        OptionDraft(content: '(−∞; 0)'),
        OptionDraft(content: 'ℝ', isCorrect: true),
        OptionDraft(content: 'Cả A, B, C đều sai'),
      ],
      lockOptionOrder: true,
    );

    final locked = await examSets.createExamSet(
      title: 'Giữa kỳ I – Vật lý 11',
      subject: 'Vật lý',
      grade: 11,
      durationMin: 45,
    );
    await examSets.addQuestion(
      locked.id,
      content: 'Đơn vị của điện tích là',
      options: const [
        OptionDraft(content: 'Vôn (V)'),
        OptionDraft(content: 'Culông (C)', isCorrect: true),
        OptionDraft(content: 'Ampe (A)'),
        OptionDraft(content: 'Oát (W)'),
      ],
    );
    final [variant] = await VariantRepository(_db).addVariants(locked.id, [
      const VariantDraft(
        code: 101,
        seed: 101,
        questionOrder: [0],
        optionOrders: [
          [1, 0, 2, 3],
        ],
        answerKey: [0],
        contentHash: 'sample',
      ),
    ]);
    await examSets.updateExamSet(locked.copyWith(status: ExamSetStatus.locked));
    await SubmissionRepository(_db).addSubmission(
      SubmissionDraft(
        variantId: variant.id,
        studentCode: '000001',
        rawMarks: const [
          [0.92, 0.05, 0.04, 0.06],
        ],
        score: 10,
        correctCount: 1,
        status: SubmissionStatus.auto,
        scannedAt: DateTime.now(),
      ),
    );
  });

  /// Deletes every exam set; cascades remove all other rows.
  Future<void> deleteAllData() => _db.transaction(() async {
    await _db.delete(_db.examSets).go();
  });
}
