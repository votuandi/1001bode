import 'package:bode1001/domain/student_code_conflicts.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:flutter_test/flutter_test.dart';

Submission sheet(String id, String? code) => Submission(
  id: id,
  variantId: 'v1',
  studentCode: code,
  rawMarks: const [],
  status: SubmissionStatus.auto,
  scannedAt: DateTime(2026, 12, 19),
);

void main() {
  group('findStudentCodeConflicts', () {
    test('no conflict when every student number is new', () {
      final conflicts = findStudentCodeConflicts(
        all: [sheet('old', '000001'), sheet('a', '000002')],
        batchIds: ['a'],
      );
      expect(conflicts, isEmpty);
    });

    test('a batch sheet with a student number saved before conflicts', () {
      final conflicts = findStudentCodeConflicts(
        all: [sheet('old', '012345'), sheet('a', '012345')],
        batchIds: ['a'],
      );
      expect(conflicts, hasLength(1));
      expect(conflicts.single.studentCode, '012345');
      expect([for (final s in conflicts.single.earlier) s.id], ['old']);
      expect([for (final s in conflicts.single.added) s.id], ['a']);
    });

    test('two sheets of the same batch with one student number conflict', () {
      final conflicts = findStudentCodeConflicts(
        all: [sheet('b', '000007'), sheet('a', '000007')],
        batchIds: ['a', 'b'],
      );
      expect(conflicts, hasLength(1));
      expect(conflicts.single.earlier, isEmpty);
      // In grading order, not in the order of [all].
      expect([for (final s in conflicts.single.added) s.id], ['a', 'b']);
    });

    test('sheets without a student number never conflict', () {
      final conflicts = findStudentCodeConflicts(
        all: [sheet('old', null), sheet('a', null), sheet('b', null)],
        batchIds: ['a', 'b'],
      );
      expect(conflicts, isEmpty);
    });

    test('earlier duplicates outside the batch are not asked again', () {
      final conflicts = findStudentCodeConflicts(
        all: [sheet('x', '000009'), sheet('y', '000009'), sheet('a', '1')],
        batchIds: ['a'],
      );
      expect(conflicts, isEmpty);
    });

    test('conflicts come in the order the batch graded them', () {
      final conflicts = findStudentCodeConflicts(
        all: [
          sheet('o1', '000001'),
          sheet('o2', '000002'),
          sheet('a', '000002'),
          sheet('b', '000001'),
        ],
        batchIds: ['a', 'b'],
      );
      expect([for (final c in conflicts) c.studentCode], ['000002', '000001']);
    });

    test('batch sheets missing from [all] are ignored', () {
      final conflicts = findStudentCodeConflicts(
        all: [sheet('old', '000001')],
        batchIds: ['gone'],
      );
      expect(conflicts, isEmpty);
    });
  });

  group('submissionsToDrop', () {
    final withEarlier = StudentCodeConflict(
      studentCode: '012345',
      earlier: [sheet('old', '012345')],
      added: [sheet('a', '012345'), sheet('b', '012345')],
    );
    final batchOnly = StudentCodeConflict(
      studentCode: '000007',
      earlier: const [],
      added: [sheet('c', '000007'), sheet('d', '000007')],
    );

    test('replace keeps only the last sheet of the batch', () {
      expect(
        submissionsToDrop([
          withEarlier,
          batchOnly,
        ], DuplicateStudentChoice.replaceWithNew),
        {'old', 'a', 'c'},
      );
    });

    test('keep old drops the batch sheets, or all but the first', () {
      expect(
        submissionsToDrop([
          withEarlier,
          batchOnly,
        ], DuplicateStudentChoice.keepOld),
        {'a', 'b', 'd'},
      );
    });

    test('keep both drops nothing', () {
      expect(
        submissionsToDrop([
          withEarlier,
          batchOnly,
        ], DuplicateStudentChoice.keepBoth),
        isEmpty,
      );
    });
  });
}
