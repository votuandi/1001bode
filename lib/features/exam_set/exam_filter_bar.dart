import 'package:material_ui/material_ui.dart';

import '../../domain/exam_list.dart';
import '../../domain/exam_set.dart';
import '../../domain/tag.dart';
import '../../domain/tag_list.dart';
import '../question_bank/bank_filter_sheet.dart';

class ExamFilterBar extends StatelessWidget {
  const ExamFilterBar({
    super.key,
    required this.groups,
    required this.prefs,
    required this.sets,
    required this.onChanged,
    this.filterOnly = false,
  });
  final List<TagGroupWithTags> groups;
  final ExamListPrefs prefs;
  final List<ExamSetSummary> sets;
  final ValueChanged<ExamListPrefs> onChanged;
  final bool filterOnly;

  @override
  Widget build(BuildContext context) => TagFilterBar(
    groups: groups,
    tagIds: prefs.tagIds,
    groupById: prefs.groupById,
    onGroup: filterOnly
        ? null
        : (id) => onChanged(prefs.copyWith(groupById: () => id)),
    onRemove: (id) =>
        onChanged(prefs.copyWith(tagIds: {...prefs.tagIds}..remove(id))),
    onOpen: () async {
      final chosen = await showTagFilterSheet<ExamSort, ExamListPrefs>(
        context,
        prefs: prefs,
        groups: groups,
        exam: true,
        filterOnly: filterOnly,
        sorts: ExamSort.values,
        sortLabel: (l10n, sort) => switch (sort) {
          ExamSort.recentlyEdited => l10n.bankSortRecent,
          ExamSort.newest => l10n.examSortNewest,
          ExamSort.alphabetical => l10n.bankSortAz,
          ExamSort.mostGraded => l10n.examSortGraded,
        },
        countFor: (p) {
          final matches = tagMatcher(groups, p.tagIds);
          return sets.where((s) => matches(s.tagIds)).length;
        },
      );
      if (context.mounted && chosen != null) onChanged(chosen);
    },
  );
}
