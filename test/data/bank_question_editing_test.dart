import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_bank.dart';
import 'package:bode1001/domain/tag.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';

const _options = [
  OptionDraft(content: '(−∞; 2)'),
  OptionDraft(content: '(2; +∞)', isCorrect: true),
  OptionDraft(content: '[2; +∞)'),
  OptionDraft(content: '(−∞; −2)'),
];

void main() {
  late AppDatabase db;
  late QuestionBankRepository bank;
  late ExamSetRepository examSets;
  late Map<String, TagGroupWithTags> groups;
  var now = DateTime(2026, 12, 20, 8);

  String tagId(String group, String name) =>
      groups[group]!.tags.firstWhere((t) => t.name == name).id;

  setUp(() async {
    db = openTestDatabase();
    now = DateTime(2026, 12, 20, 8);
    bank = QuestionBankRepository(
      db,
      clock: () => now = now.add(const Duration(minutes: 1)),
    );
    examSets = ExamSetRepository(db);
    groups = {
      for (final g in await TagRepository(db).watchTagGroups().first)
        g.group.name: g,
    };
  });
  tearDown(() => db.close());

  group('US-49-AC2 duplicates by content_hash', () {
    test('extra spaces and letter case still match', () async {
      await bank.addBankQuestion(
        content: 'Tập nghiệm của bất phương trình 2x − 4 > 0 là:',
        options: _options,
      );
      final found = await bank.findDuplicates(
        '  tập nghiệm của  BẤT phương trình 2x − 4 > 0 LÀ: ',
        const [
          OptionDraft(content: '(−∞;  2)'),
          OptionDraft(content: ' (2; +∞)', isCorrect: true),
          OptionDraft(content: '[2; +∞)'),
          OptionDraft(content: '(−∞; −2)'),
        ],
      );
      expect(found, hasLength(1));
    });

    test('a question being edited is not its own duplicate', () async {
      final q = await bank.addBankQuestion(content: 'Câu', options: _options);
      final other = await bank.addBankQuestion(
        content: ' câu ',
        options: _options,
      );
      final found = await bank.findDuplicates('Câu', _options, excludeId: q.id);
      expect(found.map((b) => b.id), [other.id]);
    });
  });

  group('US-49-AC3 duplicating a bank question', () {
    test('makes a new question with the same content and tags', () async {
      final tagIds = {
        tagId('Khối lớp', 'Lớp 10'),
        tagId('Mức độ', 'Nhận biết'),
      };
      final source = await bank.addBankQuestion(
        content: 'Gốc',
        imagePath: 'images/q.jpg',
        lockOptionOrder: true,
        options: const [
          OptionDraft(content: 'A', imagePath: 'images/a.jpg'),
          OptionDraft(content: 'B', isCorrect: true),
          OptionDraft(content: 'C'),
          OptionDraft(content: 'D'),
        ],
        tagIds: tagIds,
      );
      final set = await examSets.createExamSet(title: 'Đề');
      await bank.copyToExamSet(source.id, set.id);

      final copy = await bank.duplicateBankQuestion(source.id);
      expect(copy.id, isNot(source.id));

      final stored = (await bank.getBankQuestion(copy.id))!;
      expect(stored.question.content, 'Gốc');
      expect(stored.question.imagePath, 'images/q.jpg');
      expect(stored.question.lockOptionOrder, isTrue);
      expect(stored.question.contentHash, source.contentHash);
      expect(stored.options.map((o) => o.content), ['A', 'B', 'C', 'D']);
      expect(stored.options.map((o) => o.isCorrect), [
        false,
        true,
        false,
        false,
      ]);
      expect(stored.options.first.imagePath, 'images/a.jpg');
      expect(stored.tagIds, tagIds);
      // The copy is new: no exam set uses it yet.
      expect(await bank.countExamSetsUsing(copy.id), 0);
      expect(await bank.countExamSetsUsing(source.id), 1);

      // The source is untouched.
      final original = (await bank.getBankQuestion(source.id))!;
      expect(original.tagIds, tagIds);
      expect(original.options, hasLength(4));
    });

    test('a missing question throws and stores nothing', () async {
      await expectLater(
        bank.duplicateBankQuestion('missing'),
        throwsA(isA<StateError>()),
      );
      expect(await bank.watchBankQuestions().first, isEmpty);
    });
  });

  group('saving from the bank editor', () {
    test('updating replaces the tags when given', () async {
      final q = await bank.addBankQuestion(
        content: 'Câu',
        options: _options,
        tagIds: {tagId('Khối lớp', 'Lớp 10')},
      );
      await bank.updateBankQuestion(
        q,
        _options,
        tagIds: {tagId('Khối lớp', 'Lớp 11')},
      );
      expect((await bank.getBankQuestion(q.id))!.tagIds, {
        tagId('Khối lớp', 'Lớp 11'),
      });
      await bank.updateBankQuestion(q, _options);
      expect((await bank.getBankQuestion(q.id))!.tagIds, {
        tagId('Khối lớp', 'Lớp 11'),
      });
    });

    test('last saved tags come from the question saved last', () async {
      expect(await bank.lastSavedTagIds(), isEmpty);
      final first = await bank.addBankQuestion(
        content: 'Một',
        options: _options,
        tagIds: {tagId('Khối lớp', 'Lớp 10')},
      );
      await bank.addBankQuestion(
        content: 'Hai',
        options: _options,
        tagIds: {tagId('Khối lớp', 'Lớp 12'), tagId('Mức độ', 'Vận dụng')},
      );
      expect(await bank.lastSavedTagIds(), {
        tagId('Khối lớp', 'Lớp 12'),
        tagId('Mức độ', 'Vận dụng'),
      });

      await bank.updateBankQuestion(first, _options);
      expect(await bank.lastSavedTagIds(), {tagId('Khối lớp', 'Lớp 10')});
    });
  });
}
