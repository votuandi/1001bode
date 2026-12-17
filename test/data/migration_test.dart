import 'dart:io';

import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'migrations/generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  group('US-08-AC3 migration from an empty database', () {
    test('schemaVersion is 2', () {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      expect(db.schemaVersion, 2);
    });

    test('an empty database migrates to exactly the frozen v2 schema', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      // Opens the empty database (runs onCreate), then compares every table,
      // index and constraint with test/data/drift_schemas/drift_schema_v2.json.
      await verifier.migrateAndValidate(db, 2);
    });

    test('the code schema matches what onCreate built', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.validateDatabaseSchema();
    });
  });

  test('data survives closing and reopening the database file', () async {
    final dir = await Directory.systemTemp.createTemp('bode_db');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/bode1001.sqlite');

    final first = AppDatabase(NativeDatabase(file));
    final set = await ExamSetRepository(first).createExamSet(title: 'Còn đó');
    await first.close();

    final second = AppDatabase(NativeDatabase(file));
    addTearDown(second.close);
    final listed = await ExamSetRepository(second).watchExamSets().first;
    expect(listed.map((e) => e.id), [set.id]);
    final version = await second
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.data.values.single, 2);
  });

  group('US-45-AC1 migration v1 → v2 on a database with data', () {
    Future<AppDatabase> migratedV1WithData() async {
      final schema = await verifier.schemaAt(1);
      final raw = schema.rawDatabase;
      raw.execute(
        "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
        "status, created_at) VALUES ('e1', 'ABCDEF', 'Đề cũ', 10, 0.25, "
        "'locked', 1765000000)",
      );
      raw.execute(
        "INSERT INTO question (id, exam_set_id, position, type, content, "
        "lock_option_order) VALUES ('q1', 'e1', 0, 'mcq4', 'Câu cũ', 0)",
      );
      for (var i = 0; i < 4; i++) {
        raw.execute(
          'INSERT INTO option (id, question_id, original_index, content, '
          "is_correct) VALUES ('o$i', 'q1', $i, 'Đáp án $i', ${i == 2 ? 1 : 0})",
        );
      }
      raw.execute(
        'INSERT INTO variant (id, exam_set_id, code, seed, question_order, '
        "option_orders, answer_key, content_hash) VALUES ('v1', 'e1', 101, 7, "
        "'[0]', '[[2,0,1,3]]', '[0]', 'h')",
      );
      raw.execute(
        'INSERT INTO submission (id, variant_id, student_code, raw_marks, '
        "score, correct_count, status, scanned_at) VALUES ('s1', 'v1', "
        "'000001', '[[0.9,0.1,0.0,0.0]]', 10, 1, 'auto', 1765000000)",
      );
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 2);
      return db;
    }

    test('the upgraded schema equals the frozen v2 schema', () async {
      final db = await migratedV1WithData();
      addTearDown(db.close);
      await db.validateDatabaseSchema();
    });

    test('every v1 row is still there, untouched', () async {
      final db = await migratedV1WithData();
      addTearDown(db.close);
      final [set] = await ExamSetRepository(db).watchExamSets().first;
      expect((set.id, set.title, set.shortId), ('e1', 'Đề cũ', 'ABCDEF'));
      final [question] = await ExamSetRepository(db).watchQuestions('e1').first;
      expect(question.question.content, 'Câu cũ');
      expect(question.question.sourceBankId, isNull);
      expect(question.options.map((o) => o.isCorrect), [
        false,
        false,
        true,
        false,
      ]);
      final [variant] = await VariantRepository(db).watchVariants('e1').first;
      expect(variant.optionOrders, [
        [2, 0, 1, 3],
      ]);
      final [submission] = await SubmissionRepository(db)
          .watchForExamSet('e1')
          .first;
      expect(submission.studentCode, '000001');
    });

    test('the suggested tag groups are created once', () async {
      final db = await migratedV1WithData();
      addTearDown(db.close);
      final groups = await TagRepository(db).watchTagGroups().first;
      expect(groups.map((g) => g.group.name), [
        'Khối lớp',
        'Môn học',
        'Mức độ',
      ]);
    });
  });
}
