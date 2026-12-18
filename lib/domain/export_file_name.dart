import 'exam_set.dart';

const _marks = {
  'a': 'àáảãạăằắẳẵặâầấẩẫậ',
  'e': 'èéẻẽẹêềếểễệ',
  'i': 'ìíỉĩị',
  'o': 'òóỏõọôồốổỗộơờớởỡợ',
  'u': 'ùúủũụưừứửữự',
  'y': 'ỳýỷỹỵ',
  'd': 'đ',
};

final _plain = {
  for (final MapEntry(key: base, value: marked) in _marks.entries)
    for (final rune in marked.runes) ...{
      String.fromCharCode(rune): base,
      String.fromCharCode(rune).toUpperCase(): base.toUpperCase(),
    },
};

/// [text] without Vietnamese marks: "Kiểm tra Đầu" → "Kiem tra Dau".
String foldVietnamese(String text) =>
    text.split('').map((c) => _plain[c] ?? c).join();

/// Words of [text] in ASCII, each starting with a capital:
/// "Kiểm tra 15 phút" → "KiemTra15Phut".
String _camel(String? text) =>
    foldVietnamese(text ?? '')
        .split(RegExp('[^A-Za-z0-9]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join();

/// Longest title part of a file name, so the name stays readable in a
/// share sheet.
const exportTitleMaxLength = 32;

/// Start of every exported file name (US-21): title, subject and grade in
/// plain ASCII, e.g. "KiemTra15Phut_Toan_Lop10", then "_ma101.pdf". Falls
/// back to the set's short id when the title has no letter or digit.
String exportFileStem(ExamSet set) {
  var title = _camel(set.title);
  if (title.length > exportTitleMaxLength) {
    title = title.substring(0, exportTitleMaxLength);
  }
  return [
    if (title.isEmpty) set.shortId else title,
    if (_camel(set.subject) case final s when s.isNotEmpty) s,
    if (set.grade case final g?) 'Lop$g',
  ].join('_');
}
