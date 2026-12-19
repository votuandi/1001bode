import 'package:bode1001/domain/tag.dart';
import 'package:bode1001/domain/tag_selection.dart';
import 'package:flutter_test/flutter_test.dart';

TagGroupWithTags _group(
  String id,
  List<String> tagIds, {
  bool single = false,
}) => TagGroupWithTags(
  TagGroup(
    id: id,
    name: id,
    color: TagColor.blue,
    singleSelect: single,
    forQuestions: true,
    forExamSets: true,
    position: 0,
  ),
  [
    for (final (i, t) in tagIds.indexed)
      Tag(id: t, groupId: id, name: t, position: i),
  ],
);

final _grade = _group('grade', ['g10', 'g11', 'g12'], single: true);
final _subject = _group('subject', ['math', 'physics', 'chem']);

void main() {
  group('TagSelection.fromItems', () {
    test('one item: its tags are all, the rest none', () {
      final s = TagSelection.fromItems([
        {'g10', 'math'},
      ]);
      expect(s.markOf('g10'), TagMark.all);
      expect(s.markOf('math'), TagMark.all);
      expect(s.markOf('physics'), TagMark.none);
      expect(s.count, 2);
    });

    test('several items: tags on only some are partial', () {
      final s = TagSelection.fromItems([
        {'math', 'g10'},
        {'math'},
        {'math', 'physics'},
      ]);
      expect(s.markOf('math'), TagMark.all);
      expect(s.markOf('g10'), TagMark.partial);
      expect(s.markOf('physics'), TagMark.partial);
      expect(s.markOf('chem'), TagMark.none);
      expect(s.count, 3);
    });

    test('no items: nothing selected', () {
      final s = TagSelection.fromItems(const []);
      expect(s.markOf('math'), TagMark.none);
      expect(s.count, 0);
    });
  });

  group('toggle', () {
    test('multi-select group: tags add up', () {
      var s = TagSelection.fromItems([
        {'math'},
      ]);
      s = s.toggle(_subject, 'physics');
      expect(s.markOf('math'), TagMark.all);
      expect(s.markOf('physics'), TagMark.all);
      s = s.toggle(_subject, 'math');
      expect(s.markOf('math'), TagMark.none);
      expect(s.count, 1);
    });

    test('single-select group works as a radio', () {
      var s = TagSelection.fromItems([
        {'g10'},
      ]);
      s = s.toggle(_grade, 'g11');
      expect(s.markOf('g11'), TagMark.all);
      expect(s.markOf('g10'), TagMark.none);
      s = s.toggle(_grade, 'g11');
      expect(s.markOf('g11'), TagMark.none);
    });

    test('partial becomes all on the first tap, then none', () {
      var s = TagSelection.fromItems([
        {'physics'},
        <String>{},
      ]);
      expect(s.markOf('physics'), TagMark.partial);
      s = s.toggle(_subject, 'physics');
      expect(s.markOf('physics'), TagMark.all);
      s = s.toggle(_subject, 'physics');
      expect(s.markOf('physics'), TagMark.none);
    });

    test('radio clears partial tags of the same group', () {
      var s = TagSelection.fromItems([
        {'g10'},
        {'g11'},
      ]);
      s = s.toggle(_grade, 'g12');
      expect(s.markOf('g10'), TagMark.none);
      expect(s.markOf('g11'), TagMark.none);
      expect(s.markOf('g12'), TagMark.all);
    });
  });

  group('result', () {
    test('unchanged selection changes no item', () {
      final items = [
        {'math', 'g10'},
        {'math'},
      ];
      final r = TagSelection.fromItems(items).result;
      expect(r.add, isEmpty);
      expect(r.remove, isEmpty);
      expect(items.map(r.applyTo).toList(), items);
    });

    test('partial left alone stays on the items that had it', () {
      final items = [
        {'physics'},
        {'chem'},
      ];
      final r = TagSelection.fromItems(items)
          .toggle(_subject, 'math')
          .toggle(_subject, 'chem')
          .result;
      expect(r.add, {'math', 'chem'});
      expect(r.remove, isEmpty);
      expect(items.map(r.applyTo).toList(), [
        {'physics', 'math', 'chem'},
        {'chem', 'math'},
      ]);
    });

    test('a tag set to none is removed from every item', () {
      final items = [
        {'g10', 'math'},
        {'g11', 'math'},
      ];
      final r = TagSelection.fromItems(items)
          .toggle(_grade, 'g12')
          .toggle(_subject, 'math')
          .result;
      expect(r.add, {'g12'});
      expect(r.remove, containsAll(['g10', 'g11', 'math']));
      expect(items.map(r.applyTo).toList(), [
        {'g12'},
        {'g12'},
      ]);
    });

    test('a new tag can be selected', () {
      final s = TagSelection.fromItems([<String>{}])
          .toggle(_group('subject', ['geo']), 'geo');
      expect(s.result.add, {'geo'});
      expect(s.count, 1);
    });
  });
}
