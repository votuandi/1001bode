import 'bank_list.dart';
import 'exam_set.dart';
import 'tag.dart';
import 'tag_list.dart';

enum ExamSort { recentlyEdited, newest, alphabetical, mostGraded }

class ExamListPrefs extends TagListPrefs<ExamSort, ExamListPrefs> {
  const ExamListPrefs({
    super.tagIds,
    super.sort = ExamSort.recentlyEdited,
    super.groupById,
  });

  @override
  ExamListPrefs copyWith({
    Set<String>? tagIds,
    ExamSort? sort,
    String? Function()? groupById,
  }) => ExamListPrefs(
    tagIds: tagIds ?? this.tagIds,
    sort: sort ?? this.sort,
    groupById: groupById == null ? this.groupById : groupById(),
  );

  ExamListPrefs pruned(List<TagGroupWithTags> groups) =>
      pruneGroups(groups.where((g) => g.group.forExamSets));
}

List<ExamSetSummary> sortExamSets(List<ExamSetSummary> rows, ExamSort sort) {
  // Repository order is last edit, then title and ID. Keep it for ties.
  if (sort == ExamSort.recentlyEdited) return rows;
  final indexed = rows.indexed.toList()
    ..sort((a, b) {
      final x = a.$2, y = b.$2;
      final order = switch (sort) {
        ExamSort.newest => y.examSet.createdAt.compareTo(x.examSet.createdAt),
        ExamSort.alphabetical => bankSearchKey(
          x.examSet.title,
        ).compareTo(bankSearchKey(y.examSet.title)),
        ExamSort.mostGraded => y.submissionTotal.compareTo(x.submissionTotal),
        ExamSort.recentlyEdited => 0,
      };
      return order != 0 ? order : a.$1.compareTo(b.$1);
    });
  return [for (final pair in indexed) pair.$2];
}
