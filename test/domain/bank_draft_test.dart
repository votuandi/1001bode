import 'package:bode1001/domain/bank_draft.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:bode1001/domain/tag.dart';
import 'package:flutter_test/flutter_test.dart';

TagGroupWithTags _group(
  String id,
  List<String> tags, {
  bool singleSelect = false,
  bool forQuestions = true,
}) => TagGroupWithTags(
  TagGroup(
    id: id,
    name: id,
    color: TagColor.values.first,
    singleSelect: singleSelect,
    forQuestions: forQuestions,
    forExamSets: true,
    position: 0,
  ),
  [
    for (final (i, tag) in tags.indexed)
      Tag(id: tag, groupId: id, name: tag, position: i),
  ],
);

final _groups = [
  _group('nhiều', ['a', 'b', 'c']),
  _group('một', ['x', 'y', 'z'], singleSelect: true),
  _group('đề', ['e'], forQuestions: false),
];

/// Tags to go on with when the edit changed [base] into [tags].
Set<String> _now(Set<String> base, Set<String> tags, {Set<String>? stored}) =>
    BankDraft(
      question: const QuestionDraft(),
      tagIds: tags,
      baseTagIds: base,
    ).tagsNow(stored: stored, groups: _groups);

void main() {
  test('a draft kept before the starting tags were stored opens with exactly '
      'its own tags', () {
    final json = const BankDraft(
      question: QuestionDraft(content: 'Đang gõ'),
      tagIds: {'b', 'đã xoá'},
      baseTagIds: {'a', 'b'},
    ).toJson()..remove('base_tags');
    final draft = BankDraft.fromJson(json);
    expect(draft.question.content, 'Đang gõ');
    // The removed tag a does not come back.
    expect(draft.tagsNow(stored: {'a', 'b'}, groups: _groups), {'b'});
    expect(draft.tagsNow(stored: null, groups: _groups), {'b'});
  });

  test('a new question keeps its tags, without the ones that are gone or no '
      'longer for questions', () {
    expect(_now({'a'}, {'a', 'x', 'đã xoá', 'e'}), {'a', 'x'});
  });

  test('a stored question keeps its tags of now when the edit changed '
      'none', () {
    expect(_now({'a'}, {'a'}, stored: {'a', 'b'}), {'a', 'b'});
    // Also a tag taken off in the meantime does not come back.
    expect(_now({'a'}, {'a'}, stored: {}), isEmpty);
  });

  test('tags added and removed by the edit apply to the tags of now', () {
    expect(_now({'a'}, {'b'}, stored: {'a', 'c'}), {'b', 'c'});
    expect(_now({'x'}, {'y'}, stored: {'x', 'c'}), {'y', 'c'});
  });

  test('a one-tag group keeps the tag put on since, never two', () {
    expect(_now({}, {'y'}, stored: {'z'}), {'z'});
    expect(_now({'x'}, {'y'}, stored: {'z'}), {'z'});
  });
}
