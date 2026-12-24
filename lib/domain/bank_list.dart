import 'export_file_name.dart' show foldVietnamese;
import 'question_bank.dart';
import 'tag.dart';
import 'tag_list.dart';

/// Order of the question-bank list (K01, US-48).
enum BankSort {
  /// "Mới sửa": last edited first.
  recentlyEdited,

  /// "Cũ nhất": first added first.
  oldest,

  /// "A → Z": by content, ignoring case and tone marks.
  alphabetical,

  /// "Dùng nhiều nhất": used in the most exam sets first.
  mostUsed,
}

/// The filter, sort and grouping of the question bank; kept between app
/// starts (US-48-AC3). The search text is not part of it.
class BankListPrefs extends TagListPrefs<BankSort, BankListPrefs> {
  const BankListPrefs({
    super.tagIds,
    super.sort = BankSort.recentlyEdited,
    super.groupById,
  });

  @override
  BankListPrefs copyWith({
    Set<String>? tagIds,
    BankSort? sort,
    String? Function()? groupById,
  }) => BankListPrefs(
    tagIds: tagIds ?? this.tagIds,
    sort: sort ?? this.sort,
    groupById: groupById == null ? this.groupById : groupById(),
  );

  BankListPrefs pruned(List<TagGroupWithTags> groups) =>
      pruneGroups(groups.where((g) => g.group.forQuestions));

  @override
  bool operator ==(Object other) =>
      other is BankListPrefs &&
      other.sort == sort &&
      other.groupById == groupById &&
      other.tagIds.length == tagIds.length &&
      other.tagIds.containsAll(tagIds);

  @override
  int get hashCode =>
      Object.hash(sort, groupById, Object.hashAllUnordered(tagIds));

  @override
  String toString() => 'BankListPrefs($tagIds, $sort, $groupById)';
}

/// One row of the question bank list: the question with what its card shows.
class BankQuestionSummary {
  BankQuestionSummary({
    required this.question,
    required this.tagIds,
    required this.correctIndex,
    this.verdicts = const [],
    required this.examSetCount,
  }) : searchKey = bankSearchKey(question.content);

  final BankQuestion question;
  final Set<String> tagIds;

  /// 0–3 for A–D; null when no answer is marked correct.
  final int? correctIndex;

  /// Đúng (true) or Sai of statements a–d of a true/false question, null
  /// where not chosen; empty for the other types.
  final List<bool?> verdicts;

  /// Exam sets holding a copy of this question.
  final int examSetCount;

  /// [bankSearchKey] of the content, worked out once.
  final String searchKey;
}

/// Lower case without Vietnamese tone marks, with runs of white space as one
/// space: "Bất  Phương trình" → "bat phuong trinh". Combining marks (text
/// typed or pasted in decomposed form) are dropped as well.
String bankSearchKey(String text) =>
    foldVietnamese(text.replaceAll(_combiningMarks, ''))
        .toLowerCase()
        .replaceAll(_spaces, ' ')
        .trim();

final _combiningMarks = RegExp('[\u0300-\u036f]');
final _spaces = RegExp(r'\s+');

/// One section of the grouped list. [tag] is null for "Chưa gắn tag", and
/// for the single section of an ungrouped list.
typedef BankSection = TagSection<BankQuestionSummary>;

/// What the question bank screen shows.
class BankListView {
  const BankListView({
    required this.total,
    required this.matched,
    required this.groupBy,
    required this.sections,
  });

  /// Questions in the bank.
  final int total;

  /// Questions passing the filter and search (each counted once, even when
  /// it shows in two sections).
  final int matched;

  /// The group splitting the list; null when not grouped.
  final TagGroupWithTags? groupBy;
  final List<BankSection> sections;
}

/// Filters [all] by [prefs] and [query], sorts and groups the result.
///
/// Tags of one group are alternatives ("một trong"); tags of different
/// groups must all match ("tất cả"). The query matches the content without
/// regard to case or tone marks. When grouped, sections follow the tag order
/// of the group, a question with two tags of the group shows in both, empty
/// sections are left out and "Chưa gắn tag" comes last. [prefs] should be
/// [BankListPrefs.pruned] first.
BankListView buildBankList(
  List<BankQuestionSummary> all, {
  required BankListPrefs prefs,
  required List<TagGroupWithTags> groups,
  String query = '',
}) {
  final matches = tagMatcher(groups, prefs.tagIds);
  final needle = bankSearchKey(query);

  final matched = [
    for (final q in all)
      if (matches(q.tagIds) && (needle.isEmpty || q.searchKey.contains(needle)))
        q,
  ]..sort(_comparator(prefs.sort));

  final groupBy = groups
      .where((g) => g.group.id == prefs.groupById)
      .firstOrNull;
  return BankListView(
    total: all.length,
    matched: matched.length,
    groupBy: groupBy,
    sections: tagSections(matched, groupBy, (q) => q.tagIds),
  );
}

int Function(BankQuestionSummary, BankQuestionSummary) _comparator(
  BankSort sort,
) {
  int edited(BankQuestionSummary a, BankQuestionSummary b) =>
      b.question.updatedAt.compareTo(a.question.updatedAt);
  int byId(BankQuestionSummary a, BankQuestionSummary b) =>
      a.question.id.compareTo(b.question.id);
  return switch (sort) {
    BankSort.recentlyEdited => (a, b) {
      final c = edited(a, b);
      return c != 0 ? c : byId(a, b);
    },
    BankSort.oldest => (a, b) {
      final c = a.question.createdAt.compareTo(b.question.createdAt);
      return c != 0 ? c : byId(a, b);
    },
    BankSort.alphabetical => (a, b) {
      var c = a.searchKey.compareTo(b.searchKey);
      if (c == 0) c = a.question.content.compareTo(b.question.content);
      return c != 0 ? c : byId(a, b);
    },
    BankSort.mostUsed => (a, b) {
      var c = b.examSetCount.compareTo(a.examSetCount);
      if (c == 0) c = edited(a, b);
      return c != 0 ? c : byId(a, b);
    },
  };
}
