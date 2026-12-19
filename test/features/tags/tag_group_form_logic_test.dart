import 'package:bode1001/domain/tag.dart';
import 'package:bode1001/features/tags/tag_group_form_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('US-46-AC1 group name', () {
    test('blank is required', () {
      expect(groupNameError('  ', const []), TagNameError.required);
    });

    test('another group with the name in any case is taken', () {
      expect(
        groupNameError(' môn HỌC ', ['Khối lớp', 'Môn học']),
        TagNameError.taken,
      );
      expect(groupNameError('Chương', ['Khối lớp', 'Môn học']), isNull);
    });
  });

  group('US-46-AC1 tag rows', () {
    test('repeated names (case ignored) mark the later rows', () {
      expect(
        tagRowErrors([
          (id: 'a', name: 'Chương 1'),
          (id: null, name: 'chương 1 '),
          (id: null, name: 'Chương 2'),
          (id: null, name: 'CHƯƠNG 2'),
        ]),
        [null, TagNameError.taken, null, TagNameError.taken],
      );
    });

    test('a saved tag cannot be blank; a blank new row is dropped', () {
      final rows = <TagRow>[
        (id: 'a', name: ' '),
        (id: null, name: ''),
        (id: null, name: ' Chương 3 '),
      ];
      expect(tagRowErrors(rows), [TagNameError.required, null, null]);
      final edits = tagEditsToSave(rows);
      expect(edits.map((e) => (e.id, e.name)), [('a', ''), (null, 'Chương 3')]);
    });
  });

  test('US-46-AC2 no row past 50 tags', () {
    final rows = <TagRow>[
      for (var i = 0; i < maxTagsPerGroup - 1; i++) (id: null, name: '$i'),
    ];
    expect(canAddTagRow(rows), isTrue);
    expect(canAddTagRow([...rows, (id: null, name: 'x')]), isFalse);
  });
}
