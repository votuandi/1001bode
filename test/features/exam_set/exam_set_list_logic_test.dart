import 'package:bode1001/domain/exam_list.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/features/exam_set/edited_ago.dart';
import 'package:bode1001/features/exam_set/exam_set_list_filter.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

ExamSetSummary _set(
  String title, {
  String? subject,
  int? grade,
  int variants = 0,
  int graded = 0,
  int year = 2026,
}) => ExamSetSummary(
  examSet: ExamSet(
    id: title,
    shortId: 'ABCDEF',
    title: title,
    subject: subject,
    grade: grade,
    maxScore: 10,
    roundingStep: 0.25,
    status: variants > 0 ? ExamSetStatus.locked : ExamSetStatus.draft,
    createdAt: DateTime(year),
    updatedAt: DateTime(2026),
  ),
  questionTotal: 0,
  variantTotal: variants,
  submissionTotal: graded,
);

void main() {
  test('US-52 sort by creation, folded title or submission count', () {
    final rows = [_set('Z', graded: 3), _set('Á', year: 2027), _set('B')];
    String first(ExamSort sort) => sortExamSets(rows, sort).first.examSet.title;
    expect(first(ExamSort.recentlyEdited), 'Z');
    expect(first(ExamSort.newest), 'Á');
    expect(first(ExamSort.alphabetical), 'Á');
    expect(first(ExamSort.mostGraded), 'Z');
  });

  group('filterExamSets', () {
    final sets = [
      _set('Kiểm tra 15 phút – Chương 1', subject: 'Toán', grade: 10),
      _set('Kiểm tra 15 PHÚT – Chương 2', subject: 'Vật lý', variants: 2),
      _set('Ôn tập chương 3', subject: 'Hoá học', grade: 12),
    ];
    List<String> titles(List<ExamSetSummary> list) => [
      for (final s in list) s.examSet.title,
    ];

    test('empty query keeps everything in order', () {
      expect(titles(filterExamSets(sets)), titles(sets));
      expect(titles(filterExamSets(sets, query: '   ')), titles(sets));
    });

    test('matches part of the name, ignoring case and tone marks', () {
      final expected = [
        'Kiểm tra 15 phút – Chương 1',
        'Kiểm tra 15 PHÚT – Chương 2',
      ];
      expect(titles(filterExamSets(sets, query: '15 phút')), expected);
      expect(titles(filterExamSets(sets, query: '15 phut')), expected);
      expect(titles(filterExamSets(sets, query: 'ON TAP')), [
        'Ôn tập chương 3',
      ]);
    });

    test('matches subject and grade', () {
      expect(titles(filterExamSets(sets, query: 'hoá')), ['Ôn tập chương 3']);
      expect(titles(filterExamSets(sets, query: 'lớp 10')), [
        'Kiểm tra 15 phút – Chương 1',
      ]);
    });

    test('status filter and counts', () {
      expect(titles(filterExamSets(sets, filter: ExamSetFilter.shuffled)), [
        'Kiểm tra 15 PHÚT – Chương 2',
      ]);
      expect(
        titles(filterExamSets(sets, query: '15', filter: ExamSetFilter.draft)),
        ['Kiểm tra 15 phút – Chương 1'],
      );
      expect(countByFilter(sets), {
        ExamSetFilter.all: 3,
        ExamSetFilter.draft: 2,
        ExamSetFilter.shuffled: 1,
      });
    });

    test('foldVietnamese drops tone marks and đ', () {
      expect(foldVietnamese('Đề KIỂM TRA ưu tiên'), 'de kiem tra uu tien');
    });
  });

  group('formatEditedAgo', () {
    final l10n = lookupAppLocalizations(const Locale('vi'));
    final now = DateTime(2026, 12, 17, 10, 30);
    String ago(DateTime at) => formatEditedAgo(l10n, at, now);

    test('recent edits', () {
      expect(ago(now.subtract(const Duration(seconds: 30))), 'vừa xong');
      expect(ago(now.subtract(const Duration(minutes: 5))), '5 phút trước');
      expect(ago(now.subtract(const Duration(hours: 2))), '2 giờ trước');
      expect(ago(DateTime(2026, 12, 17, 0, 1)), '10 giờ trước');
    });

    test('yesterday by calendar day, then the date', () {
      expect(ago(DateTime(2026, 12, 16, 23, 50)), 'hôm qua');
      expect(ago(DateTime(2026, 12, 16, 8)), 'hôm qua');
      expect(ago(DateTime(2026, 12, 8, 9)), '08/12');
      expect(ago(DateTime(2025, 12, 31, 9)), '31/12/2025');
    });
  });
}
