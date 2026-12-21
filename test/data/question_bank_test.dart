import 'dart:io';

import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/ids.dart';
import 'package:bode1001/data/repositories/dev_data_repository.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_bank.dart';
import 'package:bode1001/domain/tag.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

Future<int> _count(AppDatabase db, String table) async {
  final row = await db
      .customSelect('SELECT COUNT(*) AS c FROM "$table"')
      .getSingle();
  return row.read<int>('c');
}

void main() {
  late AppDatabase db;
  late QuestionBankRepository bank;
  late TagRepository tags;
  late ExamSetRepository examSets;
  late Map<String, TagGroupWithTags> groups;

  String tagId(String group, String name) =>
      groups[group]!.tags.firstWhere((t) => t.name == name).id;

  setUp(() async {
    db = openTestDatabase();
    bank = QuestionBankRepository(db);
    tags = TagRepository(db);
    examSets = ExamSetRepository(db);
    groups = {
      for (final g in await tags.watchTagGroups().first) g.group.name: g,
    };
  });
  tearDown(() => db.close());

  test(
    'US-51-AC1/2/3 locked copies retain pictures, tags and provenance',
    () async {
      final set = await examSets.createExamSet(title: 'Đề');
      final q = await examSets.addQuestion(
        set.id,
        content: 'Gốc',
        options: [
          const OptionDraft(content: 'A', imagePath: 'a.png', isCorrect: true),
          ..._options.skip(1),
        ],
        imagePath: 'q.png',
        lockOptionOrder: true,
      );
      await examSets.updateExamSet(
        (await examSets.getExamSet(set.id))!
            .copyWith(status: ExamSetStatus.locked),
      );
      final tag = tagId('Khối lớp', 'Lớp 10');
      Future<List<String>> save({bool includeDuplicates = false}) =>
          bank.saveFromExamSet(
            set.id,
            {q.id},
            tagIds: {tag},
            includeDuplicates: includeDuplicates,
          );
      final first = (await save()).single;
      final copy = (await bank.getBankQuestion(first))!;
      expect(copy.tagIds, {tag});
      expect(copy.question.imagePath, 'q.png');
      expect(copy.question.lockOptionOrder, isTrue);
      expect(copy.options.first.imagePath, 'a.png');
      expect(copy.options.first.isCorrect, isTrue);
      expect(
        (await examSets.getQuestions(set.id)).single.question.sourceBankId,
        first,
      );
      await bank.updateBankQuestion(
        BankQuestion(
          id: first,
          type: copy.question.type,
          content: 'Đã sửa',
          lockOptionOrder: false,
          contentHash: '',
          createdAt: copy.question.createdAt,
          updatedAt: copy.question.updatedAt,
        ),
        _options,
      );
      expect(await save(), isEmpty);
      final second = (await save(includeDuplicates: true)).single;
      expect(second, isNot(first));
      expect((await bank.getBankQuestion(second))!.question.content, 'Gốc');
      final original = (await examSets.getQuestions(set.id)).single.question;
      expect(original.sourceBankId, second);
      expect(original.content, 'Gốc');
      expect((await examSets.getExamSet(set.id))!.status, ExamSetStatus.locked);
    },
  );
  group('suggested tag groups on a fresh install', () {
    test('Khối lớp, Môn học, Mức độ with their tags and rules', () {
      expect(groups.keys, ['Khối lớp', 'Môn học', 'Mức độ']);
      final grade = groups['Khối lớp']!;
      expect(grade.group.singleSelect, isTrue);
      expect(grade.tags.map((t) => t.name), [
        for (var i = 6; i <= 12; i++) 'Lớp $i',
      ]);
      expect(groups['Môn học']!.group.singleSelect, isFalse);
      final level = groups['Mức độ']!;
      expect(level.group.singleSelect, isTrue);
      expect(level.group.forExamSets, isFalse);
      expect(level.tags.map((t) => t.name), [
        'Nhận biết',
        'Thông hiểu',
        'Vận dụng',
        'Vận dụng cao',
      ]);
    });
  });

  group('US-45-AC2 deleting tags and groups deletes only links', () {
    late BankQuestion q1;
    late BankQuestion q2;
    late ExamSet set;

    setUp(() async {
      q1 = await bank.addBankQuestion(
        content: 'Câu 1',
        options: _options,
        tagIds: {tagId('Mức độ', 'Thông hiểu'), tagId('Môn học', 'Toán')},
      );
      q2 = await bank.addBankQuestion(
        content: 'Câu 2',
        options: _options,
        tagIds: {tagId('Mức độ', 'Thông hiểu')},
      );
      set = await examSets.createExamSet(title: 'Đề');
      await tags.setExamSetTags(set.id, {
        tagId('Khối lớp', 'Lớp 10'),
        tagId('Môn học', 'Toán'),
      });
    });

    test('deleting "Thông hiểu" untags the questions but keeps them', () async {
      await tags.deleteTag(tagId('Mức độ', 'Thông hiểu'));
      expect(await _count(db, 'bank_question'), 2);
      expect(await _count(db, 'bank_option'), 8);
      expect((await bank.getBankQuestion(q1.id))!.tagIds, {
        tagId('Môn học', 'Toán'),
      });
      expect((await bank.getBankQuestion(q2.id))!.tagIds, isEmpty);
      final remaining = await tags.watchTagGroups().first;
      expect(
        remaining
            .firstWhere((g) => g.group.name == 'Mức độ')
            .tags
            .map((t) => t.name),
        ['Nhận biết', 'Vận dụng', 'Vận dụng cao'],
      );
    });

    test('deleting a tag used on an exam set keeps the exam set', () async {
      await tags.deleteTag(tagId('Môn học', 'Toán'));
      expect(await examSets.watchExamSets().first, hasLength(1));
      expect(await tags.watchExamSetTagIds(set.id).first, {
        tagId('Khối lớp', 'Lớp 10'),
      });
    });

    test(
      'deleting a group removes its tags; questions and exam sets stay',
      () async {
        await tags.deleteGroup(groups['Môn học']!.group.id);
        final remaining = await tags.watchTagGroups().first;
        expect(remaining.map((g) => g.group.name), ['Khối lớp', 'Mức độ']);
        expect(await _count(db, 'tag'), 7 + 4);
        expect(await _count(db, 'bank_question'), 2);
        expect(await examSets.watchExamSets().first, hasLength(1));
        expect((await bank.getBankQuestion(q1.id))!.tagIds, {
          tagId('Mức độ', 'Thông hiểu'),
        });
        expect(await tags.watchExamSetTagIds(set.id).first, {
          tagId('Khối lớp', 'Lớp 10'),
        });
      },
    );

    test('deleting a question or exam set keeps every tag', () async {
      await bank.deleteBankQuestion(q1.id);
      await examSets.deleteExamSet(set.id);
      expect(await _count(db, 'tag'), 7 + 6 + 4);
      expect(await _count(db, 'bank_question_tag'), 1);
      expect(await _count(db, 'exam_set_tag'), 0);
    });
  });

  group('US-45-AC3 the single-tag rule is enforced by the repository', () {
    test('two Mức độ tags on one bank question are rejected', () async {
      final q = await bank.addBankQuestion(content: 'Câu', options: _options);
      await expectLater(
        tags.setBankQuestionTags(q.id, {
          tagId('Mức độ', 'Nhận biết'),
          tagId('Mức độ', 'Vận dụng'),
        }),
        throwsA(isA<TagRuleException>()),
      );
      expect(await _count(db, 'bank_question_tag'), 0);
    });

    test('a rejected new question is not stored at all', () async {
      await expectLater(
        bank.addBankQuestion(
          content: 'Câu',
          options: _options,
          tagIds: {tagId('Khối lớp', 'Lớp 6'), tagId('Khối lớp', 'Lớp 7')},
        ),
        throwsA(isA<TagRuleException>()),
      );
      expect(await _count(db, 'bank_question'), 0);
      expect(await _count(db, 'bank_option'), 0);
    });

    test('a failed retag keeps the old tags', () async {
      final q = await bank.addBankQuestion(
        content: 'Câu',
        options: _options,
        tagIds: {tagId('Mức độ', 'Nhận biết')},
      );
      await expectLater(
        tags.setBankQuestionTags(q.id, {
          tagId('Mức độ', 'Nhận biết'),
          tagId('Mức độ', 'Vận dụng cao'),
        }),
        throwsA(isA<TagRuleException>()),
      );
      expect((await bank.getBankQuestion(q.id))!.tagIds, {
        tagId('Mức độ', 'Nhận biết'),
      });
    });

    test('two Khối lớp tags on one exam set are rejected', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      await expectLater(
        tags.setExamSetTags(set.id, {
          tagId('Khối lớp', 'Lớp 10'),
          tagId('Khối lớp', 'Lớp 11'),
        }),
        throwsA(isA<TagRuleException>()),
      );
    });

    test('a multi-select group takes several tags', () async {
      final q = await bank.addBankQuestion(
        content: 'Câu',
        options: _options,
        tagIds: {tagId('Môn học', 'Toán'), tagId('Môn học', 'Vật lý')},
      );
      expect((await bank.getBankQuestion(q.id))!.tagIds, hasLength(2));
    });

    test('a group not used for exam sets cannot tag one', () async {
      final set = await examSets.createExamSet(title: 'Đề');
      await expectLater(
        tags.setExamSetTags(set.id, {tagId('Mức độ', 'Nhận biết')}),
        throwsA(isA<TagRuleException>()),
      );
    });

    test('switching a group in use to single-select is rejected', () async {
      await bank.addBankQuestion(
        content: 'Câu',
        options: _options,
        tagIds: {tagId('Môn học', 'Toán'), tagId('Môn học', 'Vật lý')},
      );
      final subject = groups['Môn học']!.group;
      await expectLater(
        tags.updateGroup(subject.copyWith(singleSelect: true)),
        throwsA(isA<TagRuleException>()),
      );
      final stored = await tags.watchTagGroups().first;
      expect(
        stored.firstWhere((g) => g.group.id == subject.id).group.singleSelect,
        isFalse,
      );
    });

    test('a single-select group with one tag per item can switch', () async {
      final subject = groups['Môn học']!.group;
      await bank.addBankQuestion(
        content: 'Câu',
        options: _options,
        tagIds: {tagId('Môn học', 'Toán')},
      );
      await tags.updateGroup(subject.copyWith(singleSelect: true));
      final stored = await tags.watchTagGroups().first;
      expect(
        stored.firstWhere((g) => g.group.id == subject.id).group.singleSelect,
        isTrue,
      );
    });
  });

  group('US-45-AC4 filtering by tags', () {
    test('same group: any of; different groups: all of', () async {
      Future<String> add(String content, Set<String> tagIds) async =>
          (await bank.addBankQuestion(
            content: content,
            options: _options,
            tagIds: tagIds,
          )).id;
      final nb = tagId('Mức độ', 'Nhận biết');
      final th = tagId('Mức độ', 'Thông hiểu');
      final toan = tagId('Môn học', 'Toán');
      final ly = tagId('Môn học', 'Vật lý');
      final a = await add('a', {nb, toan});
      final b = await add('b', {th, ly});
      final c = await add('c', {th, toan, ly});
      final d = await add('d', {toan});

      Future<Set<String>> ids(Set<String> filter) async => {
        for (final q in await bank.filterByTags(filter)) q.id,
      };
      expect(await ids({}), {a, b, c, d});
      expect(await ids({nb, th}), {a, b, c});
      expect(await ids({toan}), {a, c, d});
      expect(await ids({th, toan}), {c});
      expect(await ids({nb, th, toan}), {a, c});
      expect(await ids({nb, ly}), isEmpty);
      expect(await ids({newId()}), isEmpty);
      expect(
        {
          for (final q in await bank.watchBankQuestions(tagIds: {ly}).first)
            q.id,
        },
        {b, c},
      );
    });

    test('2,000 questions filter in under 100 ms', () async {
      final grade = groups['Khối lớp']!.tags;
      final subject = groups['Môn học']!.tags;
      final level = groups['Mức độ']!.tags;
      final now = DateTime.utc(2026, 12, 17);
      await db.batch((b) {
        for (var i = 0; i < 2000; i++) {
          final id = 'q$i';
          b.insert(
            db.bankQuestions,
            BankQuestionsCompanion.insert(
              id: id,
              type: QuestionType.mcq4,
              content: 'Câu $i',
              contentHash: 'h$i',
              createdAt: now.add(Duration(seconds: i)),
              updatedAt: now.add(Duration(seconds: i)),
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
                isCorrect: Value(k == 0),
              ),
            );
          }
          for (final tag in {
            grade[i % grade.length],
            subject[i % subject.length],
            subject[(i ~/ 3) % subject.length],
            level[i % level.length],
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
      final filter = {
        grade[3].id,
        grade[4].id,
        subject[0].id,
        level[1].id,
        level[2].id,
      };
      final expected = [
        for (var i = 0; i < 2000; i++)
          if ({3, 4}.contains(i % grade.length) &&
              (i % subject.length == 0 || (i ~/ 3) % subject.length == 0) &&
              {1, 2}.contains(i % level.length))
            'q$i',
      ];
      expect(expected, isNotEmpty);

      // Measure every run, including the first (cold statement cache).
      final times = <int>[];
      for (var run = 0; run < 5; run++) {
        final watch = Stopwatch()..start();
        final result = await bank.filterByTags(filter);
        watch.stop();
        times.add(watch.elapsedMilliseconds);
        expect(result.map((q) => q.id).toSet(), expected.toSet());
      }
      expect(times, everyElement(lessThan(100)), reason: '$times ms');
    });
  });

  group('US-45-AC5 the backup file holds the bank and tags', () {
    test('every table, bank and tags included, lives in the one database '
        'file that the backup copies', () async {
      final dir = await Directory.systemTemp.createTemp('bode_backup');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/bode1001.sqlite');
      final source = AppDatabase(NativeDatabase(file));
      final sourceTags = {
        for (final g in await TagRepository(source).watchTagGroups().first)
          g.group.name: g,
      };
      final level = sourceTags['Mức độ']!.tags.first.id;
      final q = await QuestionBankRepository(source).addBankQuestion(
        content: 'Câu trong kho',
        options: _options,
        tagIds: {level},
      );
      final custom = await TagRepository(source).createGroup(name: 'Chương');
      await TagRepository(source).createTag(custom.id, 'Chương 1');
      await source.close();

      // US-32 zips the database file; a byte copy stands in for that here.
      final copy = await file.copy('${dir.path}/restored.sqlite');
      final restored = AppDatabase(NativeDatabase(copy));
      addTearDown(restored.close);
      final tables = await restored
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .map((r) => r.read<String>('name'))
          .get();
      expect(
        tables,
        containsAll(restored.allTables.map((t) => t.actualTableName)),
      );
      final stored = await QuestionBankRepository(restored)
          .getBankQuestion(q.id);
      expect(stored!.question.content, 'Câu trong kho');
      expect(stored.options, hasLength(4));
      expect(stored.tagIds, {level});
      final restoredGroups = await TagRepository(restored)
          .watchTagGroups()
          .first;
      expect(restoredGroups.map((g) => g.group.name), [
        'Khối lớp',
        'Môn học',
        'Mức độ',
        'Chương',
      ]);
      expect(restoredGroups.last.tags.single.name, 'Chương 1');
    });
  });

  group('adding a bank question to an exam set copies it', () {
    test('US-50 copies images, order, answers and usage atomically', () async {
      final set = await examSets.createExamSet(title: 'Đề', questionCount: 3);
      await examSets.addQuestion(set.id, content: 'Đã có', options: _options);
      final a = await bank.addBankQuestion(
        content: 'Mới',
        imagePath: 'q.png',
        lockOptionOrder: true,
        options: [
          ..._options.take(3),
          const OptionDraft(content: 'D', imagePath: 'd.png'),
        ],
      );
      final b = await bank.addBankQuestion(content: 'Sau', options: _options);
      final duplicate = await bank.addBankQuestion(
        content: '  đã  có ',
        options: _options.reversed.toList(),
      );
      await expectLater(
        bank.appendFromBank(set.id, [a.id, duplicate.id]),
        throwsStateError,
      );
      expect(await bank.countExamSetsUsing(a.id), 0);
      await bank.appendFromBank(set.id, [a.id, b.id]);
      final rows = await examSets.getQuestions(set.id);
      expect(rows.map((r) => r.question.content), ['Đã có', 'Mới', 'Sau']);
      expect(rows[1].question.sourceBankId, a.id);
      expect(rows[1].question.imagePath, 'q.png');
      expect(rows[1].question.lockOptionOrder, isTrue);
      expect(rows[1].options.map((o) => o.content), ['A', 'B', 'C', 'D']);
      expect(rows[1].options.singleWhere((o) => o.isCorrect).originalIndex, 0);
      expect(rows[1].options.last.imagePath, 'd.png');
      expect(await bank.countExamSetsUsing(a.id), 1);
      expect(await bank.countExamSetsUsing(b.id), 1);
    });

    test(
      'US-50 rejects stale capacity, source id after edits and locked sets',
      () async {
        final set = await examSets.createExamSet(title: 'Đề', questionCount: 2);
        final a = await bank.addBankQuestion(content: 'Gốc', options: _options);
        final b = await bank.addBankQuestion(content: 'B', options: _options);
        final c = await bank.addBankQuestion(content: 'C', options: _options);
        final copy = await bank.copyToExamSet(a.id, set.id);
        await examSets.updateQuestion(copy.copyWith(content: 'Khác'), _options);
        await expectLater(
          bank.appendFromBank(set.id, [a.id]),
          throwsStateError,
        );
        await expectLater(
          bank.appendFromBank(set.id, [b.id, c.id]),
          throwsStateError,
        );
        await examSets.updateExamSet(
          set.copyWith(status: ExamSetStatus.locked),
        );
        await expectLater(
          bank.appendFromBank(set.id, [b.id]),
          throwsStateError,
        );
        expect(await examSets.getQuestions(set.id), hasLength(1));
      },
    );

    test('later edits or deletion in the bank leave the copy alone', () async {
      final source = await bank.addBankQuestion(
        content: 'Gốc',
        options: _options,
        lockOptionOrder: true,
      );
      final set = await examSets.createExamSet(title: 'Đề');
      final copy = await bank.copyToExamSet(source.id, set.id);
      expect(copy.sourceBankId, source.id);
      expect(copy.id, isNot(source.id));

      await bank.updateBankQuestion(
        BankQuestion(
          id: source.id,
          type: source.type,
          content: 'Đã sửa',
          lockOptionOrder: false,
          contentHash: source.contentHash,
          createdAt: source.createdAt,
          updatedAt: source.updatedAt,
        ),
        const [
          OptionDraft(content: 'W'),
          OptionDraft(content: 'X', isCorrect: true),
          OptionDraft(content: 'Y'),
          OptionDraft(content: 'Z'),
        ],
      );
      var [stored] = await examSets.watchQuestions(set.id).first;
      expect(stored.question.content, 'Gốc');
      expect(stored.question.lockOptionOrder, isTrue);
      expect(stored.options.map((o) => o.content), ['A', 'B', 'C', 'D']);
      expect(stored.options.map((o) => o.isCorrect), [
        true,
        false,
        false,
        false,
      ]);

      await bank.deleteBankQuestion(source.id);
      [stored] = await examSets.watchQuestions(set.id).first;
      expect(stored.question.content, 'Gốc');
      expect(stored.question.sourceBankId, source.id);
    });

    test('a locked exam set takes no new question', () async {
      final source = await bank.addBankQuestion(
        content: 'Câu',
        options: _options,
      );
      final set = await examSets.createExamSet(title: 'Đề');
      await examSets.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
      await expectLater(
        bank.copyToExamSet(source.id, set.id),
        throwsA(isA<StateError>()),
      );
      expect(await _count(db, 'question'), 0);
    });
  });

  group('content hash spots duplicates', () {
    test('spacing, case and option order do not matter', () async {
      await bank.addBankQuestion(
        content: 'Thủ đô  của Việt Nam',
        options: _options,
      );
      final same = await bank.findDuplicates('  thủ đô của việt nam ', const [
        OptionDraft(content: 'b'),
        OptionDraft(content: 'A ', isCorrect: true),
        OptionDraft(content: 'D'),
        OptionDraft(content: 'C'),
      ]);
      expect(same, hasLength(1));
    });

    test('a different correct answer is a different question', () async {
      await bank.addBankQuestion(content: 'Câu', options: _options);
      final other = await bank.findDuplicates('Câu', const [
        OptionDraft(content: 'A'),
        OptionDraft(content: 'B', isCorrect: true),
        OptionDraft(content: 'C'),
        OptionDraft(content: 'D'),
      ]);
      expect(other, isEmpty);
    });
  });

  group('developer menu data', () {
    test('sample data: 3 tag groups and 30 tagged bank questions', () async {
      await DevDataRepository(db).createSampleData();
      final all = await tags.watchTagGroups().first;
      expect(all.map((g) => g.group.name), ['Khối lớp', 'Môn học', 'Mức độ']);
      final questions = await bank.filterByTags({});
      expect(questions, hasLength(DevDataRepository.sampleBankQuestionCount));
      expect(DevDataRepository.sampleBankQuestionCount, 30);
      for (final q in questions) {
        expect((await bank.getBankQuestion(q.id))!.tagIds, hasLength(3));
      }
      expect(
        await bank.filterByTags({tagId('Mức độ', 'Thông hiểu')}),
        isNotEmpty,
      );
    });

    test('wipe empties the bank and restores the suggested groups', () async {
      await DevDataRepository(db).createSampleData();
      await tags.createGroup(name: 'Chương');
      await DevDataRepository(db).deleteAllData();
      expect(await _count(db, 'bank_question'), 0);
      expect(await _count(db, 'bank_option'), 0);
      expect(await _count(db, 'bank_question_tag'), 0);
      expect(await _count(db, 'exam_set_tag'), 0);
      final all = await tags.watchTagGroups().first;
      expect(all.map((g) => g.group.name), ['Khối lớp', 'Môn học', 'Mức độ']);
      expect(await _count(db, 'tag'), 7 + 6 + 4);
    });
  });
}
