import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/tag.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

/// US-46: managing tag groups and tags (K07, K08).
void main() {
  late AppDatabase db;
  late TagRepository tags;
  late QuestionBankRepository bank;
  late ExamSetRepository examSets;

  Future<Map<String, TagGroupWithTags>> groups() async => {
    for (final g in await tags.watchTagGroups().first) g.group.name: g,
  };

  Future<TagGroupWithTags> groupNamed(String name) async =>
      (await groups())[name]!;

  Future<String> tagId(String groupName, String tagName) async =>
      (await groupNamed(groupName)).tags
          .firstWhere((t) => t.name == tagName)
          .id;

  TagGroupEdit editOf(TagGroupWithTags g) => TagGroupEdit(
    id: g.group.id,
    name: g.group.name,
    color: g.group.color,
    singleSelect: g.group.singleSelect,
    forQuestions: g.group.forQuestions,
    forExamSets: g.group.forExamSets,
    tags: [for (final t in g.tags) TagEdit(id: t.id, name: t.name)],
  );

  setUp(() {
    db = openTestDatabase();
    tags = TagRepository(db);
    bank = QuestionBankRepository(db);
    examSets = ExamSetRepository(db);
  });
  tearDown(() => db.close());

  group('saving a group from the edit screen', () {
    test('a new group with six tags goes last, tags in order', () async {
      final id = await tags.saveGroup(
        TagGroupEdit(
          name: '  Chương · Toán 10 ',
          color: TagColor.purple,
          singleSelect: false,
          forQuestions: true,
          forExamSets: true,
          tags: [for (var i = 1; i <= 6; i++) TagEdit(name: 'Chương $i')],
        ),
      );
      final all = await tags.watchTagGroups().first;
      expect(all.last.group.id, id);
      expect(all.last.group.name, 'Chương · Toán 10');
      expect(all.last.group.color, TagColor.purple);
      expect(all.last.tags.map((t) => t.name), [
        for (var i = 1; i <= 6; i++) 'Chương $i',
      ]);
    });

    test('renames, reorders, adds and drops tags in one save', () async {
      final level = await groupNamed('Mức độ');
      final [a, b, c, d] = level.tags;
      await tags.saveGroup(
        editOf(level).copyWith(
          name: 'Mức độ nhận thức',
          color: TagColor.rose,
          tags: [
            TagEdit(id: d.id, name: d.name),
            TagEdit(id: a.id, name: 'Biết'),
            TagEdit(id: c.id, name: c.name),
            const TagEdit(name: 'Sáng tạo'),
          ],
        ),
      );
      final saved = await groupNamed('Mức độ nhận thức');
      expect(saved.group.color, TagColor.rose);
      expect(saved.tags.map((t) => t.name), [
        'Vận dụng cao',
        'Biết',
        'Vận dụng',
        'Sáng tạo',
      ]);
      expect(saved.tags.map((t) => t.position), [0, 1, 2, 3]);
      expect(saved.tags.any((t) => t.id == b.id), isFalse);
    });
  });

  group('US-46-AC1 names are unique, ignoring case', () {
    test('a second group named "môn HỌC" is rejected', () async {
      await expectLater(
        tags.createGroup(name: 'môn HỌC'),
        throwsA(isA<TagNameTakenException>()),
      );
      await expectLater(
        tags.saveGroup(
          const TagGroupEdit(
            name: ' MÔN học ',
            color: TagColor.blue,
            singleSelect: false,
            forQuestions: true,
            forExamSets: true,
            tags: [],
          ),
        ),
        throwsA(isA<TagNameTakenException>()),
      );
      expect((await groups()).length, 3);
    });

    test('renaming a group onto another group name is rejected', () async {
      final level = await groupNamed('Mức độ');
      await expectLater(
        tags.saveGroup(editOf(level).copyWith(name: 'KHỐI LỚP')),
        throwsA(isA<TagNameTakenException>()),
      );
      await expectLater(
        tags.updateGroup(level.group.copyWith(name: 'khối lớp')),
        throwsA(isA<TagNameTakenException>()),
      );
      // Its own name in another case is fine.
      await tags.saveGroup(editOf(level).copyWith(name: 'MỨC ĐỘ'));
      expect((await groups()).keys, contains('MỨC ĐỘ'));
    });

    test('a tag name repeated in its group is rejected', () async {
      final subject = await groupNamed('Môn học');
      await expectLater(
        tags.createTag(subject.group.id, 'toán'),
        throwsA(isA<TagNameTakenException>()),
      );
      await expectLater(
        tags.renameTag(await tagId('Môn học', 'Vật lý'), 'TOÁN '),
        throwsA(isA<TagNameTakenException>()),
      );
      await expectLater(
        tags.saveGroup(
          editOf(subject).copyWith(
            tags: [
              ...editOf(subject).tags,
              const TagEdit(name: 'tiếng anh'),
            ],
          ),
        ),
        throwsA(isA<TagNameTakenException>()),
      );
      expect((await groupNamed('Môn học')).tags, hasLength(6));
    });

    test('the same tag name in two groups is fine', () async {
      final level = await groupNamed('Mức độ');
      await tags.createTag(level.group.id, 'Toán');
      expect((await groupNamed('Mức độ')).tags.last.name, 'Toán');
    });

    test('blank names are rejected', () async {
      await expectLater(
        tags.createGroup(name: '   '),
        throwsA(isA<ArgumentError>()),
      );
      final level = await groupNamed('Mức độ');
      await expectLater(
        tags.createTag(level.group.id, ' '),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('US-46-AC2 at most 20 groups and 50 tags per group', () {
    test('the 21st group is rejected', () async {
      for (var i = 4; i <= maxTagGroups; i++) {
        await tags.createGroup(name: 'Nhóm $i');
      }
      expect((await groups()).length, maxTagGroups);
      await expectLater(
        tags.createGroup(name: 'Nhóm thừa'),
        throwsA(isA<TagLimitException>()),
      );
      await expectLater(
        tags.saveGroup(
          const TagGroupEdit(
            name: 'Nhóm thừa',
            color: TagColor.blue,
            singleSelect: false,
            forQuestions: true,
            forExamSets: true,
            tags: [],
          ),
        ),
        throwsA(isA<TagLimitException>()),
      );
      expect((await groups()).length, maxTagGroups);
    });

    test('the 51st tag is rejected', () async {
      final level = await groupNamed('Mức độ');
      for (var i = 5; i <= maxTagsPerGroup; i++) {
        await tags.createTag(level.group.id, 'Tag $i');
      }
      expect((await groupNamed('Mức độ')).tags, hasLength(maxTagsPerGroup));
      await expectLater(
        tags.createTag(level.group.id, 'Tag thừa'),
        throwsA(isA<TagLimitException>()),
      );
      final full = await groupNamed('Mức độ');
      await expectLater(
        tags.saveGroup(
          editOf(full).copyWith(
            tags: [
              ...editOf(full).tags,
              const TagEdit(name: 'X'),
            ],
          ),
        ),
        throwsA(isA<TagLimitException>()),
      );
      expect((await groupNamed('Mức độ')).tags, hasLength(maxTagsPerGroup));
    });
  });

  group('US-46-AC3 the dragged order is the order everywhere', () {
    test('reordering groups', () async {
      final ids = [for (final g in (await groups()).values) g.group.id];
      await tags.reorderGroups([ids[2], ids[0], ids[1]]);
      expect((await groups()).keys, ['Mức độ', 'Khối lớp', 'Môn học']);
      // A new group still goes last.
      await tags.createGroup(name: 'Chương');
      expect((await groups()).keys.last, 'Chương');
    });

    test('reordering tags in a group', () async {
      final level = await groupNamed('Mức độ');
      final ids = [for (final t in level.tags) t.id];
      await tags.reorderTags(level.group.id, ids.reversed.toList());
      expect((await groupNamed('Mức độ')).tags.map((t) => t.name), [
        'Vận dụng cao',
        'Vận dụng',
        'Thông hiểu',
        'Nhận biết',
      ]);
    });

    test('a reorder must name every group or tag exactly once', () async {
      final ids = [for (final g in (await groups()).values) g.group.id];
      await expectLater(
        tags.reorderGroups(ids.sublist(1)),
        throwsA(isA<ArgumentError>()),
      );
      expect((await groups()).keys, ['Khối lớp', 'Môn học', 'Mức độ']);
    });
  });

  group('US-46-AC4 usage counts for the delete dialogs', () {
    setUp(() async {
      final understand = await tagId('Mức độ', 'Thông hiểu');
      final math = await tagId('Môn học', 'Toán');
      final physics = await tagId('Môn học', 'Vật lý');
      for (var i = 0; i < 3; i++) {
        await bank.addBankQuestion(
          content: 'Câu $i',
          options: _options,
          tagIds: {understand, math, if (i == 0) physics},
        );
      }
      final set = await examSets.createExamSet(title: 'Đề');
      await tags.setExamSetTags(set.id, {math, physics});
      await examSets.createExamSet(title: 'Đề 2');
    });

    test('per tag: questions and exam sets carrying it', () async {
      expect(
        await tags.tagUsage(await tagId('Mức độ', 'Thông hiểu')),
        const TagUsage(questions: 3, examSets: 0),
      );
      expect(
        await tags.tagUsage(await tagId('Môn học', 'Toán')),
        const TagUsage(questions: 3, examSets: 1),
      );
      expect(
        await tags.tagUsage(await tagId('Mức độ', 'Vận dụng')),
        const TagUsage(questions: 0, examSets: 0),
      );
    });

    test('per group: each question or exam set counted once', () async {
      final subject = await groupNamed('Môn học');
      expect(
        await tags.groupUsage(subject.group.id),
        const TagUsage(questions: 3, examSets: 1),
      );
    });

    test(
      'question counts of every tag of a group, for the edit screen',
      () async {
        final subject = await groupNamed('Môn học');
        final counts = await tags
            .watchTagQuestionCounts(subject.group.id)
            .first;
        expect(counts[await tagId('Môn học', 'Toán')], 3);
        expect(counts[await tagId('Môn học', 'Vật lý')], 1);
        expect(counts[await tagId('Môn học', 'Ngữ văn')] ?? 0, 0);
      },
    );
  });

  group('switching to "Chỉ 1 tag" while items have several', () {
    test('counts the items and can keep them as they are', () async {
      final math = await tagId('Môn học', 'Toán');
      final physics = await tagId('Môn học', 'Vật lý');
      final q = await bank.addBankQuestion(
        content: 'Câu',
        options: _options,
        tagIds: {math, physics},
      );
      final set = await examSets.createExamSet(title: 'Đề');
      await tags.setExamSetTags(set.id, {math, physics});
      final subject = await groupNamed('Môn học');
      expect(
        await tags.itemsWithSeveralTags(subject.group.id),
        const TagUsage(questions: 1, examSets: 1),
      );
      final single = editOf(subject).copyWith(singleSelect: true);
      await expectLater(
        tags.saveGroup(single),
        throwsA(isA<TagRuleException>()),
      );
      await tags.saveGroup(single, keepSeveralTags: true);
      expect((await groupNamed('Môn học')).group.singleSelect, isTrue);
      expect((await bank.getBankQuestion(q.id))!.tagIds, {math, physics});
      // The rule applies to the next tagging.
      await expectLater(
        tags.setExamSetTags(set.id, {math, physics}),
        throwsA(isA<TagRuleException>()),
      );
    });
  });
}
