import 'package:drift/drift.dart';

import '../../domain/roster.dart';
import '../database.dart';
import '../ids.dart';

class RosterRepository {
  RosterRepository(this.db);
  final AppDatabase db;

  Stream<List<ClassList>> watchClasses() => db
      .customSelect(
        'SELECT c.id,c.name,p.student_code,p.full_name FROM school_classes c LEFT JOIN pupils p ON c.id=p.class_id ORDER BY c.name,c.id,p.student_code',
        readsFrom: {db.schoolClasses, db.pupils},
      )
      .watch()
      .map((rows) {
        final classes = <String, ClassList>{};
        for (final row in rows) {
          final id = row.read<String>('id');
          final group = classes.putIfAbsent(
            id,
            () =>
                (id: id, name: row.read<String>('name'), students: <Student>[]),
          );
          final code = row.readNullable<String>('student_code');
          if (code != null) {
            group.students.add((code, row.read<String>('full_name')));
          }
        }
        return classes.values.toList();
      });

  Selectable<QueryRow> _query(String examId) => db.customSelect(
    'SELECT p.student_code,p.full_name FROM exam_classes e LEFT JOIN pupils p ON e.class_id=p.class_id WHERE e.exam_set_id=? ORDER BY p.student_code',
    variables: [Variable.withString(examId)],
    readsFrom: {db.examClasses, db.pupils},
  );

  Roster _roster(List<QueryRow> rows) {
    final names = <String, String>{};
    for (final row in rows) {
      final code = row.readNullable<String>('student_code');
      if (code == null) continue;
      if (names.containsKey(code)) throw const OverlappingClasses();
      names[code] = row.read<String>('full_name');
    }
    return (linked: rows.isNotEmpty, names: names);
  }

  Stream<Roster> watchRoster(String examId) =>
      _query(examId).watch().map(_roster);
  Future<Roster> roster(String examId) async =>
      _roster(await _query(examId).get());

  // Snapshot only matched sheets. An unmatched SBD has no owner, even when
  // it was read successfully. Comparing class ids also catches namesakes.
  Future<Map<String, ScoreOwner>> _owners(
    String key, {
    required bool byClass,
  }) async {
    final rows = await db
        .customSelect(
          'SELECT s.id,p.class_id,p.student_code,p.full_name FROM submission s '
          'JOIN variant v ON v.id=s.variant_id '
          'JOIN exam_classes e ON e.exam_set_id=v.exam_set_id '
          'JOIN pupils p ON p.class_id=e.class_id AND p.student_code=s.student_code '
          'WHERE ${byClass ? "e.class_id" : "e.exam_set_id"}=?',
          variables: [Variable.withString(key)],
        )
        .get();
    return {
      for (final row in rows)
        row.read<String>('id'): (
          classId: row.read<String>('class_id'),
          code: row.read<String>('student_code'),
          name: row.read<String>('full_name'),
        ),
    };
  }

  void _verifyOwners(
    Map<String, ScoreOwner> before,
    Map<String, ScoreOwner> after,
    ScoreReassignment? approved,
  ) {
    final changes = {
      for (final sheet in {...before.keys, ...after.keys})
        if (before[sheet] != after[sheet])
          (sheet: sheet, before: before[sheet], after: after[sheet]),
    };
    if (changes.isNotEmpty &&
        (approved == null || !approved.changes.containsAll(changes))) {
      throw ScoreReassignment(changes);
    }
  }

  Future<String> save(
    String? id,
    String name,
    List<Student> students, {
    ScoreReassignment? approved,
  }) => db.transaction(() async {
    if (name.trim().isEmpty ||
        !students.every(validStudent) ||
        duplicateCodes(students).isNotEmpty) {
      throw const FormatException();
    }
    final key = id ?? newId();
    final before = await _owners(key, byClass: true);
    await db
        .into(db.schoolClasses)
        .insertOnConflictUpdate(
          SchoolClassesCompanion.insert(id: key, name: name.trim()),
        );
    await (db.delete(db.pupils)..where((p) => p.classId.equals(key))).go();
    await db.batch((batch) {
      batch.insertAll(db.pupils, [
        for (final student in students)
          PupilsCompanion.insert(
            classId: key,
            studentCode: student.$1,
            fullName: student.$2.trim(),
          ),
      ]);
    });
    // Keep every linked exam unambiguous even after later roster edits.
    final links = await (db.select(
      db.examClasses,
    )..where((t) => t.classId.equals(key))).get();
    for (final link in links) {
      await roster(link.examSetId);
    }
    _verifyOwners(before, await _owners(key, byClass: true), approved);
    return key;
  });

  Future<void> link(
    String examId,
    Set<String> ids, {
    ScoreReassignment? approved,
  }) => db.transaction(() async {
    final before = await _owners(examId, byClass: false);
    await (db.delete(
      db.examClasses,
    )..where((e) => e.examSetId.equals(examId))).go();
    for (final id in ids) {
      await db
          .into(db.examClasses)
          .insert(ExamClassesCompanion.insert(examSetId: examId, classId: id));
    }
    await roster(examId);
    _verifyOwners(before, await _owners(examId, byClass: false), approved);
  });
}
