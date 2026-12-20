import 'package:bode1001/domain/bank_list.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_bank.dart';
import 'package:bode1001/domain/tag.dart';
import 'package:flutter_test/flutter_test.dart';

TagGroupWithTags _group(
  String id,
  List<String> tagIds, {
  bool forQuestions = true,
}) => TagGroupWithTags(
  TagGroup(
    id: id,
    name: id,
    color: TagColor.blue,
    singleSelect: false,
    forQuestions: forQuestions,
    forExamSets: true,
    position: 0,
  ),
  [
    for (final (i, t) in tagIds.indexed)
      Tag(id: t, groupId: id, name: t, position: i),
  ],
);

final _base = DateTime.utc(2026, 12, 1);

BankQuestionSummary _q(
  String id,
  String content, {
  Set<String> tags = const {},
  int created = 0,
  int edited = 0,
  int used = 0,
}) => BankQuestionSummary(
  question: BankQuestion(
    id: id,
    type: QuestionType.mcq4,
    content: content,
    lockOptionOrder: false,
    contentHash: id,
    createdAt: _base.add(Duration(hours: created)),
    updatedAt: _base.add(Duration(hours: edited)),
  ),
  tagIds: tags,
  correctIndex: 0,
  examSetCount: used,
);

List<String> _ids(BankListView view) => [
  for (final s in view.sections)
    for (final q in s.items) q.question.id,
];

void main() {
  final groups = [
    _group('lop', ['l10', 'l11']),
    _group('mon', ['toan', 'ly']),
    _group('chuong', ['c1', 'c2']),
  ];

  group('US-48-AC1 search ignores tone marks and case', () {
    final all = [
      _q('a', 'Tập nghiệm của BẤT PHƯƠNG TRÌNH 2x − 4 > 0 là'),
      _q('b', 'Giải bất  phương trình bậc hai'),
      _q('c', 'Phương trình đường thẳng'),
      // Decomposed form (combining marks), as some keyboards produce.
      _q('d', 'Ba\u0302\u0301t phu\u031bo\u031b\u0300ng tri\u0300nh'),
      _q('e', 'Đạo hàm'),
    ];

    String ids(String query) => (_ids(
      buildBankList(
        all,
        prefs: const BankListPrefs(sort: BankSort.oldest),
        groups: groups,
        query: query,
      ),
    )..sort()).join();

    test('without marks finds marked text', () {
      expect(ids('bat phuong trinh'), 'abd');
    });

    test('marks and capitals in the query do not matter', () {
      expect(ids('Bất Phương Trình'), 'abd');
      expect(ids('  BAT   phuong  '), 'abd');
    });

    test('đ matches d and an empty query matches everything', () {
      expect(ids('dao ham'), 'e');
      expect(ids('ĐẠO'), 'e');
      expect(ids(''), 'abcde');
    });

    test('bankSearchKey folds marks, case and spaces', () {
      expect(bankSearchKey('  Hoá  HỌC\nlớp 10 '), 'hoa hoc lop 10');
    });
  });

  group('tag filter', () {
    final all = [
      _q('a', 'a', tags: {'l10', 'toan'}),
      _q('b', 'b', tags: {'l10', 'ly'}),
      _q('c', 'c', tags: {'l11', 'toan'}),
      _q('d', 'd', tags: {'toan'}),
    ];

    Set<String> ids(Set<String> tags) => _ids(
      buildBankList(
        all,
        prefs: BankListPrefs(tagIds: tags),
        groups: groups,
      ),
    ).toSet();

    test('one of the tags within a group', () {
      expect(ids({'l10', 'l11'}), {'a', 'b', 'c'});
      expect(ids({'toan', 'ly'}), {'a', 'b', 'c', 'd'});
    });

    test('every group across groups', () {
      expect(ids({'l10', 'toan'}), {'a'});
      expect(ids({'l10', 'l11', 'toan'}), {'a', 'c'});
      expect(ids({'l11', 'ly'}), isEmpty);
    });

    test('matched counts filtered questions, total counts the bank', () {
      final view = buildBankList(
        all,
        prefs: const BankListPrefs(tagIds: {'toan'}),
        groups: groups,
        query: 'a',
      );
      expect(view.total, 4);
      expect(view.matched, 1);
    });
  });

  group('sort', () {
    final all = [
      _q('a', 'Ổn định', created: 2, edited: 5, used: 1),
      _q('b', 'an toàn', created: 1, edited: 9, used: 3),
      _q('c', 'Ô tô', created: 3, edited: 1, used: 3),
      _q('d', 'Bé', created: 0, edited: 3, used: 0),
    ];

    List<String> order(BankSort sort) => _ids(
      buildBankList(
        all,
        prefs: BankListPrefs(sort: sort),
        groups: groups,
      ),
    );

    test('Mới sửa: last edited first', () {
      expect(order(BankSort.recentlyEdited), ['b', 'a', 'd', 'c']);
    });

    test('Cũ nhất: first added first', () {
      expect(order(BankSort.oldest), ['d', 'b', 'a', 'c']);
    });

    test('A → Z: by letters, ignoring case and marks', () {
      expect(order(BankSort.alphabetical), ['b', 'd', 'c', 'a']);
    });

    test('Dùng nhiều nhất: most exam sets first, then last edited', () {
      expect(order(BankSort.mostUsed), ['b', 'c', 'a', 'd']);
    });
  });

  group('grouping by a tag group', () {
    final all = [
      _q('a', 'a', tags: {'c2'}, edited: 4),
      _q('b', 'b', tags: {'c1', 'c2'}, edited: 3),
      _q('c', 'c', tags: {'toan'}, edited: 2),
      _q('d', 'd', tags: {'c1'}, edited: 1),
      _q('e', 'e', edited: 0),
    ];

    test('sections in tag order, both sections for two tags, '
        '"Chưa gắn tag" last', () {
      final view = buildBankList(
        all,
        prefs: const BankListPrefs(groupById: 'chuong'),
        groups: groups,
      );
      expect(view.groupBy!.group.id, 'chuong');
      expect(view.matched, 5);
      expect([for (final s in view.sections) s.tag?.id], ['c1', 'c2', null]);
      expect(
        [
          for (final s in view.sections)
            [for (final q in s.items) q.question.id],
        ],
        [
          ['b', 'd'],
          ['a', 'b'],
          ['c', 'e'],
        ],
      );
    });

    test('empty sections are left out', () {
      final view = buildBankList(
        all,
        prefs: const BankListPrefs(groupById: 'chuong', tagIds: {'toan'}),
        groups: groups,
      );
      expect([for (final s in view.sections) s.tag?.id], [null]);
    });

    test('no grouping: one section; nothing matched: no section', () {
      expect(
        buildBankList(
          all,
          prefs: const BankListPrefs(),
          groups: groups,
        ).sections.single.tag,
        isNull,
      );
      expect(
        buildBankList(
          all,
          prefs: const BankListPrefs(),
          groups: groups,
          query: 'không có',
        ).sections,
        isEmpty,
      );
    });
  });

  group('pruned preferences', () {
    test('drop deleted tags, groups not for questions and a deleted '
        'grouping', () {
      final withExamOnly = [
        ...groups,
        _group('ky', ['hk1'], forQuestions: false),
      ];
      const prefs = BankListPrefs(
        tagIds: {'l10', 'gone', 'hk1'},
        sort: BankSort.mostUsed,
        groupById: 'gone-group',
      );
      expect(
        prefs.pruned(withExamOnly),
        const BankListPrefs(tagIds: {'l10'}, sort: BankSort.mostUsed),
      );
      expect(
        const BankListPrefs(groupById: 'ky').pruned(withExamOnly),
        const BankListPrefs(),
      );
      expect(
        const BankListPrefs(groupById: 'mon').pruned(withExamOnly).groupById,
        'mon',
      );
    });
  });

  test('US-48-AC2 2,000 questions filter, sort and group under 300 ms', () {
    final tags = ['l10', 'l11', 'toan', 'ly', 'c1', 'c2'];
    final all = [
      for (var i = 0; i < 2000; i++)
        _q(
          'q$i',
          'Câu hỏi số $i về bất phương trình',
          tags: {tags[i % 2], tags[2 + i % 2], tags[4 + (i ~/ 2) % 2]},
          created: i,
          edited: (i * 7) % 2000,
          used: i % 5,
        ),
    ];
    for (final sort in BankSort.values) {
      final watch = Stopwatch()..start();
      final view = buildBankList(
        all,
        prefs: BankListPrefs(
          tagIds: const {'l10', 'toan', 'ly'},
          sort: sort,
          groupById: 'chuong',
        ),
        groups: groups,
        query: 'bat phuong',
      );
      watch.stop();
      expect(view.matched, 1000);
      expect(watch.elapsedMilliseconds, lessThan(300), reason: '$sort');
    }
  });
}
