import 'dart:io';

import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'migrations/generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  group('US-08-AC3 migration from an empty database to v1', () {
    test('schemaVersion is 1', () {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      expect(db.schemaVersion, 1);
    });

    test(
      'an empty database migrates to exactly the frozen v1 schema',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        // Opens the empty database (runs onCreate), then compares every table,
        // index and constraint with drift_schemas/app_database/drift_schema_v1.json.
        await verifier.migrateAndValidate(db, 1);
      },
    );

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
    expect(version.data.values.single, 1);
  });
}
