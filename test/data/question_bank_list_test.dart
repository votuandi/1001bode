import 'dart:io';

import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/domain/bank_list.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/tag.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A'),
  OptionDraft(content: 'B', isCorrect: true),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

void main() {
  late AppDatabase db;
  late QuestionBankRepository bank;
  late TagRepository tags;
  late ExamSetRepository examSets;
  late List<TagGroupWithTags> groups;
  var now = DateTime.utc(2026, 12, 20, 8);

  String tagId(String group, String name) => groups
      .firstWhere((g) => g.group.name == group)
      .tags
      .firstWhere((t) => t.name == name)
      .id;

  setUp(() async {
    db = openTestDatabase();
    bank = QuestionBankRepository(db, clock: () => now);
    tags = TagRepository(db);
    examSets = ExamSetRepository(db);
    groups = await tags.watchTagGroups().first;
  });
  tearDown(() => db.close());

  group('bank list rows', () {
    test('carry tags, correct answer and exam sets using a copy', () async {
      final toan = tagId('Môn học', 'Toán');
      final q = await bank.addBankQuestion(
        content: 'Câu một',
        options: _options,
        tagIds: {toan},
      );
      final unused = await bank.addBankQuestion(
        content: 'Câu hai',
        options: const [
          OptionDraft(content: 'A'),
          OptionDraft(content: 'B'),
          OptionDraft(content: 'C'),
          OptionDraft(content: 'D'),
        ],
      );
      final s1 = await examSets.createExamSet(title: 'Đề 1');
      final s2 = await examSets.createExamSet(title: 'Đề 2');
      await bank.copyToExamSet(q.id, s1.id);
      await bank.copyToExamSet(q.id, s1.id);
      await bank.copyToExamSet(q.id, s2.id);

      final rows = {
        for (final r in await bank.watchBankQuestionSummaries().first)
          r.question.id: r,
      };
      expect(rows[q.id]!.tagIds, {toan});
      expect(rows[q.id]!.correctIndex, 1);
      expect(rows[q.id]!.examSetCount, 2);
      expect(rows[unused.id]!.tagIds, isEmpty);
      expect(rows[unused.id]!.correctIndex, isNull);
      expect(rows[unused.id]!.examSetCount, 0);
    });

    test(
      'saving a question moves its edited time, not its created time',
      () async {
        final q = await bank.addBankQuestion(content: 'Cũ', options: _options);
        expect(q.updatedAt, q.createdAt);
        final created = now;
        now = now.add(const Duration(hours: 2));
        await bank.updateBankQuestion(q, _options);
        final row = (await bank.getBankQuestion(q.id))!.question;
        expect(row.createdAt.isAtSameMomentAs(created), isTrue);
        expect(row.updatedAt.isAtSameMomentAs(now), isTrue);
      },
    );

    test('tagging several questions at once checks the rules', () async {
      final a = await bank.addBankQuestion(content: 'A', options: _options);
      final b = await bank.addBankQuestion(content: 'B', options: _options);
      final l10 = tagId('Khối lớp', 'Lớp 10');
      final l11 = tagId('Khối lớp', 'Lớp 11');
      await tags.setTagsOfBankQuestions({
        a.id: {l10},
        b.id: {l11},
      });
      expect((await bank.getBankQuestion(a.id))!.tagIds, {l10});
      expect((await bank.getBankQuestion(b.id))!.tagIds, {l11});
      // "Khối lớp" takes one tag: nothing is written when one item breaks it.
      await expectLater(
        tags.setTagsOfBankQuestions({
          a.id: const {},
          b.id: {l10, l11},
        }),
        throwsA(isA<TagRuleException>()),
      );
      expect((await bank.getBankQuestion(a.id))!.tagIds, {l10});
    });
  });

  group('US-48-AC3 filter, sort and grouping survive closing the app', () {
    test('saved preferences are read back after reopening the file', () async {
      final dir = await Directory.systemTemp.createTemp('bode_bank');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/bode1001.sqlite');

      final first = AppDatabase(NativeDatabase(file));
      final firstGroups = await TagRepository(first).watchTagGroups().first;
      final level = firstGroups.firstWhere((g) => g.group.name == 'Mức độ');
      final prefs = BankListPrefs(
        tagIds: {level.tags[0].id, level.tags[2].id},
        sort: BankSort.mostUsed,
        groupById: level.group.id,
      );
      expect(
        await SettingsRepository(first).getBankListPrefs(),
        const BankListPrefs(),
      );
      await SettingsRepository(first).saveBankListPrefs(prefs);
      await first.close();

      final second = AppDatabase(NativeDatabase(file));
      addTearDown(second.close);
      expect(await SettingsRepository(second).getBankListPrefs(), prefs);
    });

    test('saving the bank list leaves other settings alone', () async {
      final settings = SettingsRepository(db);
      await settings.saveCrashReportsEnabled(false);
      await settings.saveBankListPrefs(
        const BankListPrefs(sort: BankSort.alphabetical),
      );
      expect(await settings.getCrashReportsEnabled(), isFalse);
      await settings.saveBankListPrefs(const BankListPrefs());
      expect(await settings.getBankListPrefs(), const BankListPrefs());
    });
  });

  group('US-48-AC4 deleting bank questions leaves exam sets alone', () {
    test('copies in draft and locked sets keep content, answers and '
        'variants', () async {
      final q = await bank.addBankQuestion(
        content: 'Dùng trong đề',
        options: _options,
        tagIds: {tagId('Môn học', 'Toán')},
      );
      final other = await bank.addBankQuestion(
        content: 'Khác',
        options: _options,
      );
      final draft = await examSets.createExamSet(title: 'Nháp');
      final locked = await examSets.createExamSet(title: 'Đã trộn');
      await bank.copyToExamSet(q.id, draft.id);
      await bank.copyToExamSet(q.id, locked.id);
      await db.customStatement(
        "UPDATE exam_set SET status = 'locked' WHERE id = ?",
        [locked.id],
      );

      await bank.deleteBankQuestions({q.id, other.id});

      expect(await bank.watchBankQuestionSummaries().first, isEmpty);
      for (final set in [draft, locked]) {
        final copies = await examSets.watchQuestions(set.id).first;
        expect(copies, hasLength(1));
        final copy = copies.single;
        expect(copy.question.content, 'Dùng trong đề');
        expect(copy.question.sourceBankId, q.id);
        expect(copy.options.map((o) => o.content), ['A', 'B', 'C', 'D']);
        expect(copy.options.map((o) => o.isCorrect), [
          false,
          true,
          false,
          false,
        ]);
      }
      final lockedNow = await examSets.watchExamSet(locked.id).first;
      expect(lockedNow!.status.name, 'locked');
    });
  });

  group('US-48-AC2 2,000 questions', () {
    test('load, filter and group in under 300 ms', () async {
      final grade = groups.firstWhere((g) => g.group.name == 'Khối lớp');
      final subject = groups.firstWhere((g) => g.group.name == 'Môn học');
      final level = groups.firstWhere((g) => g.group.name == 'Mức độ');
      final start = DateTime.utc(2026, 12, 1);
      await db.batch((b) {
        for (var i = 0; i < 2000; i++) {
          final id = 'q$i';
          b.insert(
            db.bankQuestions,
            BankQuestionsCompanion.insert(
              id: id,
              type: QuestionType.mcq4,
              content: 'Tập nghiệm của bất phương trình số $i là',
              contentHash: 'h$i',
              createdAt: start.add(Duration(minutes: i)),
              updatedAt: start.add(Duration(minutes: 2 * i)),
            ),
          );
          for (var k = 0; k < 4; k++) {
            b.insert(
              db.bankOptions,
              BankOptionsCompanion.insert(
                id: '$id-$k',
                bankQuestionId: id,
                originalIndex: k,
                content: '$k',
                isCorrect: Value(k == i % 4),
              ),
            );
          }
          for (final tag in {
            grade.tags[i % grade.tags.length],
            subject.tags[i % subject.tags.length],
            level.tags[i % level.tags.length],
          }) {
            b.insert(
              db.bankQuestionTags,
              BankQuestionTagsCompanion.insert(
                bankQuestionId: id,
                tagId: tag.id,
              ),
            );
          }
        }
      });
      final prefs = BankListPrefs(
        tagIds: {grade.tags[4].id, subject.tags[0].id},
        sort: BankSort.alphabetical,
        groupById: level.group.id,
      );

      final times = <int>[];
      for (var run = 0; run < 3; run++) {
        final watch = Stopwatch()..start();
        final rows = await bank.watchBankQuestionSummaries().first;
        final view = buildBankList(
          rows,
          prefs: prefs,
          groups: groups,
          query: 'bat phuong trinh',
        );
        watch.stop();
        times.add(watch.elapsedMilliseconds);
        expect(view.total, 2000);
        expect(view.matched, greaterThan(0));
        expect(view.sections.map((s) => s.tag?.groupId).toSet(), {
          level.group.id,
        });
      }
      expect(times, everyElement(lessThan(300)), reason: '$times ms');
    });
  });
}
