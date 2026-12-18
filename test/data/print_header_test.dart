import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/domain/exam_header.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository settings;
  late ExamSetRepository examSets;

  setUp(() {
    db = openTestDatabase();
    settings = SettingsRepository(db);
    examSets = ExamSetRepository(db);
  });
  tearDown(() => db.close());

  group('US-19 print header settings', () {
    test('empty until saved', () async {
      expect(await settings.getPrintHeader(), const PrintHeader());
    });

    test('saving stores trimmed values and blank fields as null', () async {
      await settings.savePrintHeader(
        const PrintHeader(
          department: ' Sở GD&ĐT Đồng Tháp ',
          school: 'Trường THPT A',
          group: '   ',
          schoolYear: '2026–2027',
        ),
      );
      expect(
        await settings.getPrintHeader(),
        const PrintHeader(
          department: 'Sở GD&ĐT Đồng Tháp',
          school: 'Trường THPT A',
          schoolYear: '2026–2027',
        ),
      );
      final rows = await db.select(db.printHeaders).get();
      expect(rows.single.groupName, isNull);
    });

    test('saving again replaces the one row, and can clear a field', () async {
      await settings.savePrintHeader(const PrintHeader(school: 'Trường A'));
      await settings.savePrintHeader(const PrintHeader(group: 'Tổ Toán'));
      expect(
        await settings.getPrintHeader(),
        const PrintHeader(group: 'Tổ Toán'),
      );
      expect(await db.select(db.printHeaders).get(), hasLength(1));
    });

    test('watch emits the saved header', () async {
      final next = settings.watchPrintHeader().firstWhere(
        (h) => h.school == 'Trường B',
      );
      await settings.savePrintHeader(const PrintHeader(school: 'Trường B'));
      expect((await next).school, 'Trường B');
    });
  });

  group('US-19 exam period of an exam set', () {
    test('kept on create, edit and duplicate', () async {
      final set = await examSets.createExamSet(
        title: 'Đề 1',
        examPeriod: 'Kiểm tra 15 phút',
      );
      expect(
        (await examSets.getExamSet(set.id))!.examPeriod,
        'Kiểm tra 15 phút',
      );

      await examSets.saveExamSetInfo(
        set.copyWith(examPeriod: 'Kiểm tra giữa kỳ I'),
      );
      expect(
        (await examSets.getExamSet(set.id))!.examPeriod,
        'Kiểm tra giữa kỳ I',
      );

      final copy = await examSets.duplicateExamSet(set.id, title: 'Đề 2');
      expect(
        (await examSets.getExamSet(copy.id))!.examPeriod,
        'Kiểm tra giữa kỳ I',
      );
    });
  });
}
