import '../../domain/exam_set.dart';

/// Status chips above the exam-set list (S02).
enum ExamSetFilter { all, draft, shuffled }

/// A set counts as shuffled once it has stored variants ("mã đề").
bool isShuffled(ExamSetSummary summary) => summary.variantTotal > 0;

/// How many sets each chip would show.
Map<ExamSetFilter, int> countByFilter(List<ExamSetSummary> sets) {
  final shuffled = sets.where(isShuffled).length;
  return {
    ExamSetFilter.all: sets.length,
    ExamSetFilter.draft: sets.length - shuffled,
    ExamSetFilter.shuffled: shuffled,
  };
}

/// Sets matching [filter] whose title, subject or grade contains [query].
///
/// Case and Vietnamese tone marks are ignored, so "15 phut" finds
/// "Kiểm tra 15 phút". The order of [sets] is kept.
List<ExamSetSummary> filterExamSets(
  List<ExamSetSummary> sets, {
  String query = '',
  ExamSetFilter filter = ExamSetFilter.all,
}) {
  final needle = foldVietnamese(query.trim());
  return [
    for (final summary in sets)
      if (_matchesFilter(summary, filter) &&
          (needle.isEmpty || _haystack(summary.examSet).contains(needle)))
        summary,
  ];
}

bool _matchesFilter(ExamSetSummary summary, ExamSetFilter filter) =>
    switch (filter) {
      ExamSetFilter.all => true,
      ExamSetFilter.draft => !isShuffled(summary),
      ExamSetFilter.shuffled => isShuffled(summary),
    };

String _haystack(ExamSet set) => foldVietnamese(
  [
    set.title,
    ?set.subject,
    if (set.grade case final grade?) 'lop $grade',
  ].join('\n'),
);

const _folds = {
  'a': 'àáạảãâầấậẩẫăằắặẳẵ',
  'e': 'èéẹẻẽêềếệểễ',
  'i': 'ìíịỉĩ',
  'o': 'òóọỏõôồốộổỗơờớợởỡ',
  'u': 'ùúụủũưừứựửữ',
  'y': 'ỳýỵỷỹ',
  'd': 'đ',
};

final Map<String, String> _foldMap = {
  for (final MapEntry(key: base, value: marked) in _folds.entries)
    for (final char in marked.split('')) char: base,
};

/// Lower case without Vietnamese tone marks or đ, for loose matching.
String foldVietnamese(String text) {
  final lower = text.toLowerCase();
  final out = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    out.write(_foldMap[char] ?? char);
  }
  return out.toString();
}
