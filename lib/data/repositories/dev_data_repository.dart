import 'package:drift/drift.dart';

import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../../domain/submission.dart';
import '../../domain/variant.dart';
import '../database.dart';
import '../default_tag_groups.dart';
import 'exam_set_repository.dart';
import 'question_bank_repository.dart';
import 'submission_repository.dart';
import 'variant_repository.dart';

/// Developer menu actions: seed sample data and wipe everything.
class DevDataRepository {
  DevDataRepository(this._db);

  final AppDatabase _db;

  /// Number of bank questions [createSampleData] adds.
  static const sampleBankQuestionCount = 30;

  /// Adds two sample exam sets (a draft, and a locked one with a variant and
  /// a graded submission so every table has rows) and
  /// [sampleBankQuestionCount] bank questions tagged from the suggested tag
  /// groups, which are re-created first if the teacher removed them.
  Future<void> createSampleData() => _db.transaction(() async {
    await _createSampleBank();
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

  /// Deletes every exam set, bank question and tag group (cascades remove
  /// all other rows), then restores the suggested tag groups so the app is
  /// as after a fresh install.
  Future<void> deleteAllData() => _db.transaction(() async {
    await _db.delete(_db.examSets).go();
    await _db.delete(_db.bankQuestions).go();
    await _db.delete(_db.tagGroups).go();
    await seedDefaultTagGroups(_db);
  });

  Future<void> _createSampleBank() async {
    var groups = await _defaultGroupTags();
    if (groups.length < defaultTagGroups.length) {
      await (_db.delete(_db.tagGroups)..where(
            (t) => t.name.isIn([for (final g in defaultTagGroups) g.name]),
          ))
          .go();
      await seedDefaultTagGroups(_db);
      groups = await _defaultGroupTags();
    }
    final [grades, subjects, levels] = [
      for (final g in defaultTagGroups) groups[g.name]!,
    ];
    final bank = QuestionBankRepository(_db);
    for (var i = 0; i < sampleBankQuestionCount; i++) {
      final a = i + 2;
      final b = i % 5 + 3;
      final answer = a * b;
      await bank.addBankQuestion(
        content: 'Tích $a × $b bằng',
        options: [
          OptionDraft(content: '${answer - b}'),
          OptionDraft(content: '$answer', isCorrect: true),
          OptionDraft(content: '${answer + b}'),
          OptionDraft(content: '${a + b}'),
        ],
        tagIds: {
          grades[i % grades.length],
          subjects.first,
          levels[i % levels.length],
        },
      );
    }
  }

  /// Tag ids by group name, for the suggested groups that still exist with
  /// all their tags.
  Future<Map<String, List<String>>> _defaultGroupTags() async {
    final result = <String, List<String>>{};
    for (final group in defaultTagGroups) {
      final row =
          await (_db.select(_db.tagGroups)
                ..where((t) => t.name.equals(group.name))
                ..orderBy([(t) => OrderingTerm.asc(t.position)])
                ..limit(1))
              .getSingleOrNull();
      if (row == null) continue;
      final tags =
          await (_db.select(_db.tags)
                ..where(
                  (t) => t.groupId.equals(row.id) & t.name.isIn(group.tags),
                )
                ..orderBy([(t) => OrderingTerm.asc(t.position)]))
              .get();
      if (tags.length == group.tags.length) {
        result[group.name] = [for (final t in tags) t.id];
      }
    }
    return result;
  }
}
