import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/roster_repository.dart';
import 'package:bode1001/domain/roster.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';

void main() {
  test('US-41 preserves the previous list if a class edit would make names ambiguous', () async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final repo = RosterRepository(db);
    final exams = ExamSetRepository(db);
    final a = await repo.save(null, '10A1', [('012345', 'An')]);
    final b = await repo.save(null, '10A2', [('012346', 'Bình')]);
    final set = await exams.createExamSet(title: 'Đề', classIds: {a, b});
    await expectLater(
      repo.save(b, '10A2', [('012345', 'Bình')]),
      throwsA(isA<OverlappingClasses>()),
    );
    expect((await repo.roster(set.id)).names, {
      '012345': 'An',
      '012346': 'Bình',
    });
    final deleted = await exams.deleteExamSet(set.id);
    await exams.restoreExamSet(deleted!);
    expect((await exams.getExamSetSummary(set.id))!.classIds, {a, b});
  });
}
