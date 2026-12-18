import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/export_file_name.dart';
import 'package:flutter_test/flutter_test.dart';

ExamSet _set(String title, {String? subject, int? grade}) => ExamSet(
  id: 'e1',
  shortId: 'ABC123',
  title: title,
  subject: subject,
  grade: grade,
  maxScore: 10,
  roundingStep: 0.25,
  status: ExamSetStatus.locked,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  test('Vietnamese marks fold to plain letters', () {
    expect(
      foldVietnamese('Kiểm tra Đầu năm – ỹ Ỹ ơ Ư'),
      'Kiem tra Dau nam – y Y o U',
    );
  });

  test('title, subject and grade, ASCII only', () {
    expect(
      exportFileStem(_set('Kiểm tra 15 phút', subject: 'Toán', grade: 10)),
      'KiemTra15Phut_Toan_Lop10',
    );
  });

  test('missing subject and grade are left out', () {
    expect(exportFileStem(_set('Ôn tập chương 1')), 'OnTapChuong1');
  });

  test('a title without letters falls back to the short id', () {
    expect(exportFileStem(_set('— ? —', subject: 'Lý')), 'ABC123_Ly');
  });

  test('a long title is cut', () {
    final stem = exportFileStem(_set('Đề kiểm tra ' * 10));
    expect(stem.length, exportTitleMaxLength);
    expect(stem, matches(RegExp(r'^[A-Za-z0-9_]+$')));
  });
}
