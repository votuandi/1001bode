/// The heading printed at the top of every exam paper (US-19); the PDF
/// (US-20) and the preview in Cài đặt both build it from [buildExamHeader].
library;

/// School details entered once in Cài đặt › Thông tin in trên đề. Every field
/// is optional: a blank one is not printed.
class PrintHeader {
  const PrintHeader({
    this.department,
    this.school,
    this.group,
    this.schoolYear,
  });

  /// "Sở GD&ĐT …" or "Phòng GD&ĐT …".
  final String? department;

  /// "Trường THPT …".
  final String? school;

  /// "Tổ chuyên môn", e.g. "Tổ Toán – Tin".
  final String? group;

  /// "Năm học", e.g. "2026–2027".
  final String? schoolYear;

  /// Trimmed, with blank fields as null; what gets stored.
  PrintHeader normalized() => PrintHeader(
    department: _clean(department),
    school: _clean(school),
    group: _clean(group),
    schoolYear: _clean(schoolYear),
  );

  @override
  bool operator ==(Object other) =>
      other is PrintHeader &&
      other.department == department &&
      other.school == school &&
      other.group == group &&
      other.schoolYear == schoolYear;

  @override
  int get hashCode => Object.hash(department, school, group, schoolYear);
}

/// What a header line shows; the screen or the PDF picks its wording and
/// style (bold school name, "Năm học …", "Thời gian: … phút").
enum HeaderLineKind {
  department,
  school,
  group,
  examPeriod,

  /// "Môn: [text] – Lớp [grade]"; either part may be missing.
  subject,
  schoolYear,

  /// Minutes, as digits.
  duration,
}

/// One printed line of the header.
class HeaderLine {
  const HeaderLine(this.kind, this.text, {this.grade});

  final HeaderLineKind kind;

  /// Trimmed value; empty only for a [HeaderLineKind.subject] line that has
  /// just a grade.
  final String text;

  /// Only on [HeaderLineKind.subject].
  final int? grade;

  @override
  bool operator ==(Object other) =>
      other is HeaderLine &&
      other.kind == kind &&
      other.text == text &&
      other.grade == grade;

  @override
  int get hashCode => Object.hash(kind, text, grade);

  @override
  String toString() => 'HeaderLine($kind, "$text", grade: $grade)';
}

/// The two columns of the header: school on the left, exam on the right.
class ExamHeader {
  const ExamHeader({required this.left, required this.right});

  final List<HeaderLine> left;
  final List<HeaderLine> right;

  bool get isEmpty => left.isEmpty && right.isEmpty;
}

/// Lines of the header in print order. A blank or missing value gives no
/// line at all (US-19-AC1), so nothing leaves an empty row on the paper.
ExamHeader buildExamHeader(
  PrintHeader settings, {
  String? examPeriod,
  String? subject,
  int? grade,
  int? durationMin,
}) {
  final s = settings.normalized();
  final period = _clean(examPeriod);
  final subjectName = _clean(subject);
  return ExamHeader(
    left: [
      if (s.department case final v?) HeaderLine(HeaderLineKind.department, v),
      if (s.school case final v?) HeaderLine(HeaderLineKind.school, v),
      if (s.group case final v?) HeaderLine(HeaderLineKind.group, v),
    ],
    right: [
      if (period != null) HeaderLine(HeaderLineKind.examPeriod, period),
      if (subjectName != null || grade != null)
        HeaderLine(HeaderLineKind.subject, subjectName ?? '', grade: grade),
      if (s.schoolYear case final v?) HeaderLine(HeaderLineKind.schoolYear, v),
      if (durationMin != null)
        HeaderLine(HeaderLineKind.duration, '$durationMin'),
    ],
  );
}

String? _clean(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
