import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B', imagePath: 'b.png'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

VariantDraft _variant(int code) => VariantDraft(
  code: code,
  seed: code * 7,
  questionOrder: const [1, 0],
  optionOrders: const [
    [3, 2, 1, 0],
    [0, 1, 2, 3],
  ],
  answerKey: const [3, 0],
  contentHash: 'hash-$code',
);

SubmissionDraft _submission(String variantId, String code) => SubmissionDraft(
  variantId: variantId,
  studentCode: code,
  rawMarks: const [
    [0.9, 0.1, 0.05, 0.0],
    [0.02, 0.85, 0.1, 0.0],
  ],
  score: 5,
  correctCount: 1,
  status: SubmissionStatus.needsReview,
  imagePath: 'sheet-$code.jpg',
  scannedAt: DateTime.utc(2026, 12, 16, 8),
);

const _tables = [
  'exam_set',
  'question',
  'option',
  'variant',
  'submission',
  'exam_set_tag',
];

/// Every row of the exam-set tables, sorted, for exact before/after checks.
Future<Map<String, List<Map<String, Object?>>>> _dump(AppDatabase db) async => {
  for (final table in _tables)
    table: [
      for (final row
          in await db
              .customSelect('SELECT * FROM "$table" ORDER BY 1, 2')
              .get())
        row.data,
    ],
};

void main() {
  late AppDatabase db;
  late DateTime now;
  late ExamSetRepository examSets;
  late VariantRepository variants;
  late SubmissionRepository submissions;
  late TagRepository tags;

  setUp(() {
    db = openTestDatabase();
    now = DateTime.utc(2026, 12, 1, 8);
    examSets = ExamSetRepository(db, clock: () => now);
    variants = VariantRepository(db);
    submissions = SubmissionRepository(db);
    tags = TagRepository(db);
  });
  tearDown(() => db.close());

  /// A locked set with 2 questions, 2 variants, 3 graded sheets and a tag.
  Future<ExamSet> seedLocked(String title) async {
    final set = await examSets.createExamSet(
      title: title,
      subject: 'Toán',
      grade: 10,
      durationMin: 15,
      questionCount: 40,
    );
    await examSets.addQuestion(set.id, content: 'Câu 1', options: _options);
    await examSets.addQuestion(
      set.id,
      content: 'Câu 2',
      options: _options,
      lockOptionOrder: true,
      imagePath: 'q2.png',
    );
    final saved = await variants.addVariants(set.id, [
      _variant(101),
      _variant(102),
    ]);
    await submissions.addSubmission(_submission(saved[0].id, '000001'));
    await submissions.addSubmission(_submission(saved[0].id, '000002'));
    await submissions.addSubmission(_submission(saved[1].id, '000003'));
    final groups = await tags.watchTagGroups().first;
    final group = groups.firstWhere((g) => g.group.forExamSets);
    await tags.setExamSetTags(set.id, {group.tags.first.id});
    final locked = (await examSets.watchExamSet(set.id).first)!;
    await examSets.updateExamSet(locked.copyWith(status: ExamSetStatus.locked));
    return (await examSets.watchExamSet(set.id).first)!;
  }

  group('summaries for the list', () {
    test('count questions, variants and graded sheets per set, last edited '
        'first', () async {
      final locked = await seedLocked('Giữa kỳ');
      now = now.add(const Duration(hours: 1));
      final draft = await examSets.createExamSet(title: 'Nháp');
      await examSets.addQuestion(draft.id, content: 'Câu', options: _options);

      final list = await examSets.watchExamSetSummaries().first;
      expect(list.map((s) => s.examSet.id), [draft.id, locked.id]);
      final [d, l] = list;
      expect((d.questionTotal, d.variantTotal, d.submissionTotal), (1, 0, 0));
      expect((l.questionTotal, l.variantTotal, l.submissionTotal), (2, 2, 3));
      expect(l.examSet.questionCount, 40);
      expect(l.examSet.status, ExamSetStatus.locked);
    });

    test('editing a question moves its set to the top', () async {
      final older = await examSets.createExamSet(title: 'Cũ');
      final q = await examSets.addQuestion(
        older.id,
        content: 'Câu',
        options: _options,
      );
      now = now.add(const Duration(minutes: 5));
      await examSets.createExamSet(title: 'Mới');

      Future<List<String>> titles() async => [
        for (final s in await examSets.watchExamSetSummaries().first)
          s.examSet.title,
      ];
      expect(await titles(), ['Mới', 'Cũ']);

      now = now.add(const Duration(minutes: 5));
      await examSets.updateQuestion(q, _options);
      expect(await titles(), ['Cũ', 'Mới']);
      final [top, ...] = await examSets.watchExamSetSummaries().first;
      expect(top.examSet.updatedAt.isAtSameMomentAs(now), isTrue);

      now = now.add(const Duration(minutes: 5));
      final other = (await examSets.watchExamSetSummaries().first).last;
      await examSets.addQuestion(
        other.examSet.id,
        content: 'Câu',
        options: _options,
      );
      expect(await titles(), ['Mới', 'Cũ']);

      now = now.add(const Duration(minutes: 5));
      await examSets.deleteQuestion(q.id);
      expect(await titles(), ['Cũ', 'Mới']);
    });

    test('US-09-AC1 the summary stream emits on changes to any of its '
        'tables', () async {
      final set = await seedLocked('Đề');
      final seen = <(int, int, int)>[];
      final sub = examSets.watchExamSetSummaries().listen(
        (list) => seen.add((
          list.single.questionTotal,
          list.single.variantTotal,
          list.single.submissionTotal,
        )),
      );
      await pumpEventQueue();
      final [variant, ...] = await variants.watchVariants(set.id).first;
      await submissions.addSubmission(_submission(variant.id, '000009'));
      await pumpEventQueue();
      await variants.deleteVariant(variant.id);
      await pumpEventQueue();
      final [q, ...] = await examSets.watchQuestions(set.id).first;
      // A locked set keeps its questions (US-13-AC3); only a cascade or a
      // direct write can remove one.
      await (db.delete(
        db.questions,
      )..where((t) => t.id.equals(q.question.id))).go();
      await pumpEventQueue();
      await sub.cancel();
      expect(seen, [(2, 2, 3), (2, 2, 4), (2, 1, 1), (1, 1, 1)]);
    });
  });

  group('US-09-AC2 delete and undo', () {
    test('restoring brings back every row exactly: set, questions, options, '
        'variants, graded sheets and tags', () async {
      final set = await seedLocked('Giữa kỳ');
      final other = await seedLocked('Giữ nguyên');
      final before = await _dump(db);

      final deleted = await examSets.deleteExamSet(set.id);
      expect(deleted, isNotNull);
      final afterDelete = await _dump(db);
      expect(afterDelete['exam_set']!.map((r) => r['id']), [other.id]);
      expect(afterDelete['submission'], hasLength(3));

      await examSets.restoreExamSet(deleted!);
      expect(await _dump(db), before);
    });

    test('the restored set grades as before: same variant answer keys and '
        'scores', () async {
      final set = await seedLocked('Đề');
      final keysBefore = [
        for (final v in await variants.watchVariants(set.id).first)
          [v.id, v.code, v.answerKey, v.optionOrders],
      ];
      final deleted = await examSets.deleteExamSet(set.id);
      await examSets.restoreExamSet(deleted!);
      final keysAfter = [
        for (final v in await variants.watchVariants(set.id).first)
          [v.id, v.code, v.answerKey, v.optionOrders],
      ];
      expect(keysAfter, keysBefore);
      final sheets = await submissions.watchForExamSet(set.id).first;
      expect(sheets.map((s) => s.studentCode).toSet(), {
        '000001',
        '000002',
        '000003',
      });
    });

    test('a tag removed before undo is skipped, the rest comes back', () async {
      final set = await seedLocked('Đề');
      final deleted = await examSets.deleteExamSet(set.id);
      await tags.deleteTag(deleted!.tagIds.single);
      await examSets.restoreExamSet(deleted);
      final dump = await _dump(db);
      expect(dump['exam_set_tag'], isEmpty);
      expect(dump['submission'], hasLength(3));
    });

    test('deleting a missing set returns null', () async {
      expect(await examSets.deleteExamSet('missing'), isNull);
    });
  });

  group('duplicate', () {
    test('copies settings, tags, questions and options as a new draft '
        'without variants or graded sheets', () async {
      final source = await seedLocked('Giữa kỳ');
      final sourceRows = await _dump(db);
      now = now.add(const Duration(days: 1));

      final copy = await examSets.duplicateExamSet(
        source.id,
        title: 'Giữa kỳ (bản sao)',
      );

      expect(copy.id, isNot(source.id));
      expect(copy.shortId, isNot(source.shortId));
      expect(copy.title, 'Giữa kỳ (bản sao)');
      expect(copy.status, ExamSetStatus.draft);
      expect(
        (copy.subject, copy.grade, copy.durationMin, copy.questionCount),
        ('Toán', 10, 15, 40),
      );
      expect(copy.updatedAt.isAtSameMomentAs(now), isTrue);

      final [top, _] = await examSets.watchExamSetSummaries().first;
      expect(top.examSet.id, copy.id);
      expect(
        (top.questionTotal, top.variantTotal, top.submissionTotal),
        (2, 0, 0),
      );

      final copied = await examSets.watchQuestions(copy.id).first;
      final original = await examSets.watchQuestions(source.id).first;
      expect(copied, hasLength(original.length));
      for (final (i, entry) in copied.indexed) {
        final q = entry.question;
        final o = original[i].question;
        expect(q.id, isNot(o.id));
        expect(
          (q.position, q.content, q.imagePath, q.lockOptionOrder),
          (o.position, o.content, o.imagePath, o.lockOptionOrder),
        );
        expect(
          [
            for (final opt in entry.options)
              (opt.originalIndex, opt.content, opt.imagePath, opt.isCorrect),
          ],
          [
            for (final opt in original[i].options)
              (opt.originalIndex, opt.content, opt.imagePath, opt.isCorrect),
          ],
        );
      }

      final copyTags = await db
          .customSelect(
            'SELECT tag_id FROM exam_set_tag WHERE exam_set_id = ?',
            variables: [Variable.withString(copy.id)],
          )
          .get();
      expect(copyTags, hasLength(1));

      // The source is untouched.
      final after = await _dump(db);
      for (final table in _tables) {
        final kept = [
          for (final row in after[table]!)
            if (sourceRows[table]!.any((r) => _sameRow(r, row))) row,
        ];
        expect(kept, sourceRows[table], reason: table);
      }
    });

    test('duplicating a missing set fails loudly', () async {
      expect(
        () => examSets.duplicateExamSet('missing', title: 'x'),
        throwsStateError,
      );
    });
  });
}

bool _sameRow(Map<String, Object?> a, Map<String, Object?> b) =>
    a.length == b.length && a.keys.every((k) => a[k] == b[k]);
