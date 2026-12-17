import '../domain/tag.dart';
import 'database.dart';
import 'ids.dart';

/// A suggested tag group created on first install (US-45).
class DefaultTagGroup {
  const DefaultTagGroup({
    required this.name,
    required this.color,
    required this.singleSelect,
    required this.forExamSets,
    required this.tags,
  });

  final String name;
  final TagColor color;
  final bool singleSelect;
  final bool forExamSets;
  final List<String> tags;
}

/// Groups and tags as in mockup K07. They are ordinary user data afterwards:
/// the teacher may rename or delete them.
const defaultTagGroups = [
  DefaultTagGroup(
    name: 'Khối lớp',
    color: TagColor.blue,
    singleSelect: true,
    forExamSets: true,
    tags: ['Lớp 6', 'Lớp 7', 'Lớp 8', 'Lớp 9', 'Lớp 10', 'Lớp 11', 'Lớp 12'],
  ),
  DefaultTagGroup(
    name: 'Môn học',
    color: TagColor.teal,
    singleSelect: false,
    forExamSets: true,
    tags: ['Toán', 'Vật lý', 'Hoá học', 'Ngữ văn', 'Địa lý', 'Tiếng Anh'],
  ),
  DefaultTagGroup(
    name: 'Mức độ',
    color: TagColor.amber,
    singleSelect: true,
    forExamSets: false,
    tags: ['Nhận biết', 'Thông hiểu', 'Vận dụng', 'Vận dụng cao'],
  ),
];

/// Inserts [defaultTagGroups] after any existing groups. Called when the
/// database is created or upgraded to v2, and after the dev wipe.
Future<void> seedDefaultTagGroups(AppDatabase db) async {
  final existing = await db.select(db.tagGroups).get();
  var position = existing.length;
  for (final group in defaultTagGroups) {
    final groupId = newId();
    await db
        .into(db.tagGroups)
        .insert(
          TagGroupsCompanion.insert(
            id: groupId,
            name: group.name,
            color: group.color,
            singleSelect: group.singleSelect,
            forQuestions: true,
            forExamSets: group.forExamSets,
            position: position++,
          ),
        );
    for (final (index, name) in group.tags.indexed) {
      await db
          .into(db.tags)
          .insert(
            TagsCompanion.insert(
              id: newId(),
              groupId: groupId,
              name: name,
              position: index,
            ),
          );
    }
  }
}
