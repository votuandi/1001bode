import 'package:bode1001/domain/exam_header.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const full = PrintHeader(
    department: 'Sở GD&ĐT Đồng Tháp',
    school: 'Trường THPT Cao Lãnh',
    group: 'Tổ Toán – Tin',
    schoolYear: '2026–2027',
  );

  group('US-19-AC1 a blank field leaves no line', () {
    test('every field filled gives every line, in print order', () {
      final header = buildExamHeader(
        full,
        examPeriod: 'Kiểm tra 15 phút',
        subject: 'Toán',
        grade: 10,
        durationMin: 15,
      );
      expect(header.left, const [
        HeaderLine(HeaderLineKind.department, 'Sở GD&ĐT Đồng Tháp'),
        HeaderLine(HeaderLineKind.school, 'Trường THPT Cao Lãnh'),
        HeaderLine(HeaderLineKind.group, 'Tổ Toán – Tin'),
      ]);
      expect(header.right, const [
        HeaderLine(HeaderLineKind.examPeriod, 'Kiểm tra 15 phút'),
        HeaderLine(HeaderLineKind.subject, 'Toán', grade: 10),
        HeaderLine(HeaderLineKind.schoolYear, '2026–2027'),
        HeaderLine(HeaderLineKind.duration, '15'),
      ]);
    });

    test('empty and blank-only fields are left out, not kept as gaps', () {
      final header = buildExamHeader(
        const PrintHeader(
          department: '',
          school: 'Trường THCS A',
          group: '   ',
          schoolYear: null,
        ),
        examPeriod: '  ',
        subject: null,
        grade: null,
        durationMin: null,
      );
      expect(header.left, const [
        HeaderLine(HeaderLineKind.school, 'Trường THCS A'),
      ]);
      expect(header.right, isEmpty);
    });

    test('values are trimmed', () {
      final header = buildExamHeader(
        const PrintHeader(school: '  Trường THPT B  '),
      );
      expect(header.left.single.text, 'Trường THPT B');
    });

    test('subject line keeps the grade, or the grade alone', () {
      expect(buildExamHeader(const PrintHeader(), grade: 7).right, const [
        HeaderLine(HeaderLineKind.subject, '', grade: 7),
      ]);
      expect(buildExamHeader(const PrintHeader(), subject: 'Văn').right, const [
        HeaderLine(HeaderLineKind.subject, 'Văn'),
      ]);
    });

    test('nothing at all gives an empty header', () {
      expect(buildExamHeader(const PrintHeader()).isEmpty, isTrue);
      expect(buildExamHeader(full).isEmpty, isFalse);
    });
  });

  group('PrintHeader.normalized', () {
    test('turns blank fields into null and trims the rest', () {
      expect(
        const PrintHeader(
          department: ' ',
          school: ' X ',
          group: '',
          schoolYear: '2026',
        ).normalized(),
        const PrintHeader(school: 'X', schoolYear: '2026'),
      );
    });
  });
}
