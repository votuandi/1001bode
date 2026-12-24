import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:bode1001/data/backup.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/dev_data_repository.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/roster_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/domain/backup.dart';
import 'package:bode1001/domain/bank_draft.dart';
import 'package:bode1001/domain/exam_header.dart';
import 'package:bode1001/domain/grading_feedback_settings.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import '../support/three_part_set.dart';
import 'migrations/generated/schema.dart';

/// One phone: a database and its private support folder.
class _Phone {
  _Phone(this.root)
    : db = AppDatabase(NativeDatabase.memory()),
      temp = Directory('${root.path}/tmp')..createSync(recursive: true),
      support = Directory('${root.path}/support')..createSync(recursive: true);

  final Directory root;
  final Directory temp;
  final Directory support;
  final AppDatabase db;

  late final backups = BackupService(
    db,
    supportDirectory: () async => support,
    temporaryDirectory: () async => temp,
    clock: () => DateTime(2026, 12, 14, 9, 30),
  );

  void writeFile(String path, List<int> bytes) => (File(
    '${support.path}/$path',
  )..createSync(recursive: true)).writeAsBytesSync(bytes);

  /// Every row of every table, by table, in primary-key order.
  Future<Map<String, List<Map<String, Object?>>>> dump() async => {
    for (final table in db.allTables)
      table.actualTableName: [
        for (final row
            in await db
                .customSelect(
                  'SELECT * FROM ${table.actualTableName} ORDER BY '
                  '${table.$primaryKey.map((c) => c.name).join(', ')}',
                )
                .get())
          row.data,
      ],
  };

  /// Every image file, by relative path.
  Map<String, List<int>> files() => {
    for (final folder in ['question_images', 'submission_images'])
      if (Directory('${support.path}/$folder').existsSync())
        for (final f in Directory(
          '${support.path}/$folder',
        ).listSync().whereType<File>())
          '$folder/${f.uri.pathSegments.last}': f.readAsBytesSync(),
  };
}

/// Puts a row in every table and an image on a question, an option, a bank
/// question and a graded sheet.
Future<void> _fill(_Phone phone) async {
  final db = phone.db;
  await DevDataRepository(db).createSampleData();
  final settings = SettingsRepository(db);
  await settings.savePrintHeader(
    const PrintHeader(school: 'Trường THPT Thử', schoolYear: '2026–2027'),
  );
  await settings.saveGradingFeedback(
    const GradingFeedbackSettings(sound: false, vibration: true),
  );
  final question = await db
      .customSelect(
        "SELECT q.id, q.exam_set_id FROM question q JOIN exam_set e "
        "ON e.id = q.exam_set_id WHERE e.status = 'locked' LIMIT 1",
      )
      .getSingle();
  final setId = question.read<String>('exam_set_id');
  // US-41-AC3: compare all three tables after restoring on another phone.
  final classes = RosterRepository(db);
  final id = await classes.save(null, '10A1', [('012345', 'An')]);
  await classes.link(setId, {id});

  await db.customStatement(
    'INSERT INTO answer_change (id, exam_set_id, question_id, position, '
    'from_answer, to_answer, changed_at, regraded_count, changed_score_count) '
    "VALUES ('ac1', ?, ?, 0, 1, 2, 1765000000, 1, 1)",
    [setId, question.read<String>('id')],
  );
  await db.customStatement(
    'INSERT INTO exam_set_tag (exam_set_id, tag_id) '
    'SELECT ?, id FROM tag LIMIT 1',
    [setId],
  );
  await db
      .into(db.pendingSheets)
      .insert(
        PendingSheet(
          id: 'pending',
          examSetId: setId,
          studentCode: null,
          rawMarks: const [],
          machineAnswers: const [],
          scannedAt: DateTime(2026),
          blankCode: true,
        ),
      );
  const draftImage = 'question_images/draft.jpg';
  await QuestionBankRepository(db).saveDraft(
    null,
    const BankDraft(
      question: QuestionDraft(
        type: QuestionType.trueFalse,
        content: 'Đang soạn dở',
        verdicts: [true, null, false, null],
        imagePath: draftImage,
      ),
      tagIds: {},
    ),
  );
  phone.writeFile(draftImage, utf8.encode('ảnh nháp'));
  final images = {
    'pending_sheets': 'submission_images/pending.jpg',
    'question': 'question_images/q1.jpg',
    'option': 'question_images/o1.jpg',
    'bank_question': 'question_images/b1.jpg',
    'submission': 'submission_images/s1.jpg',
  };
  for (final MapEntry(key: table, value: path) in images.entries) {
    await db.customStatement(
      'UPDATE $table SET image_path = ? WHERE rowid = '
      '(SELECT MIN(rowid) FROM $table)',
      [path],
    );
    phone.writeFile(path, utf8.encode('ảnh $path'));
  }
  for (final table in db.allTables) {
    final count = await db
        .customSelect('SELECT COUNT(*) AS n FROM ${table.actualTableName}')
        .getSingle();
    expect(
      count.read<int>('n'),
      greaterThan(0),
      reason: '${table.actualTableName} needs a row in this test',
    );
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory root;
  late _Phone source;
  late _Phone target;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('bode_backup');
    source = _Phone(Directory('${root.path}/a'));
    target = _Phone(Directory('${root.path}/b'));
  });

  tearDown(() async {
    await source.db.close();
    await target.db.close();
    await root.delete(recursive: true);
  });

  group('US-32-AC1 backup then restore gives identical data', () {
    test('every table and every image file match', () async {
      await _fill(source);
      // The other phone has data of its own that must disappear.
      await ExamSetRepository(target.db).createExamSet(title: 'Sẽ bị thay');
      target.writeFile('question_images/old.jpg', [1, 2, 3]);

      final backup = await source.backups.createBackup();
      expect(backup.fileName, '1001bode_saoluu_2026-12-14.zip');
      expect(File(backup.path).lengthSync(), backup.record.sizeBytes);
      expect(
        backup.record.summary,
        const BackupSummary(
          examSetCount: 2,
          variantCount: 1,
          submissionCount: 1,
        ),
      );

      final prepared = await target.backups.prepareRestore(backup.path);
      expect(prepared.summary, backup.record.summary);
      expect(prepared.createdAt, DateTime(2026, 12, 14, 9, 30));
      await target.backups.restore(prepared);

      expect(await target.dump(), await source.dump());
      expect(target.files(), source.files());
      expect(Directory('${target.temp.path}/restore').existsSync(), isFalse);
    });

    test('US-54-AC5 a "3 phần" set, its variant, sheet and bank copies '
        'match', () async {
      final (set, _) = await addGradedThreePartSet(source.db);
      source.writeFile('question_images/tf_b.jpg', [4, 5, 6]);
      final questions = await ExamSetRepository(source.db).getQuestions(set.id);
      await QuestionBankRepository(source.db).saveFromExamSet(
        set.id,
        {for (final q in questions) q.question.id},
        tagIds: const {},
        includeDuplicates: true,
      );
      final backup = await source.backups.createBackup();
      expect(backup.missingImages, 0);
      await target.backups.restore(
        await target.backups.prepareRestore(backup.path),
      );
      expect(await target.dump(), await source.dump());
      expect(target.files(), source.files());
    });

    test('US-59 a shuffled "3 phần" set matches, every part of every '
        'variant', () async {
      await addShuffledThreePartSet(source.db, variants: 4);
      final backup = await source.backups.createBackup();
      await target.backups.restore(
        await target.backups.prepareRestore(backup.path),
      );
      expect(await target.dump(), await source.dump());
    });

    for (final (name, damage) in [
      ('no Phần II', 'UPDATE variant SET true_false = NULL'),
      ('no Phần III', 'UPDATE variant SET short_answer = NULL'),
      (
        'the questions of Phần II and III swapped',
        "UPDATE question SET position = 9 - position WHERE position > 1",
      ),
      (
        'a missing Phần III question',
        "DELETE FROM question WHERE id = (SELECT id FROM question WHERE "
            "type = 'short_answer' LIMIT 1)",
      ),
      (
        'a Phần II answer that is not the one written',
        'UPDATE option SET is_correct = 1 - is_correct WHERE question_id IN '
            "(SELECT id FROM question WHERE type = 'true_false')",
      ),
      (
        'a Phần III answer that is not the one written',
        "UPDATE question SET short_answers = '[\"7\"]' "
            "WHERE type = 'short_answer'",
      ),
      (
        'fewer questions than the locked structure says',
        "UPDATE exam_set SET part_counts = '[2,2,3]', question_count = 7, "
            'max_score = 4',
      ),
    ]) {
      test('US-59 a backup whose variants have $name is refused', () async {
        await addShuffledThreePartSet(source.db);
        await source.db.customStatement(damage);
        final backup = await source.backups.createBackup();
        await expectLater(
          target.backups.prepareRestore(backup.path),
          throwsA(isA<BackupInvalidException>()),
        );
      });
    }

    test('US-59 a "4 đáp án" variant with parts is refused', () async {
      await _fill(source);
      await source.db.customStatement(
        "UPDATE variant SET short_answer = '[[],[]]'",
      );
      final backup = await source.backups.createBackup();
      await expectLater(
        target.backups.prepareRestore(backup.path),
        throwsA(isA<BackupInvalidException>()),
      );
    });

    for (final (name, damage) in [
      (
        'a true/false question with three statements',
        "DELETE FROM option WHERE id = (SELECT o.id FROM option o JOIN "
            "question q ON q.id = o.question_id WHERE q.type = 'true_false' "
            'LIMIT 1)',
      ),
      (
        'an impossible short answer',
        "UPDATE question SET short_answers = '[\"12345\"]' "
            "WHERE type = 'short_answer'",
      ),
      (
        'an unknown question type',
        "UPDATE question SET type = 'essay' WHERE type = 'short_answer'",
      ),
      (
        'other question types in a "4 đáp án" set (US-58)',
        "UPDATE exam_set SET kind = 'mcq4', part_points = NULL, "
            'part_counts = NULL',
      ),
      (
        'a "3 phần" set without points',
        'UPDATE exam_set SET part_points = NULL',
      ),
      (
        'more questions in a part than the sheet holds',
        "UPDATE exam_set SET part_counts = '[3,9,3]', question_count = 15, "
            'max_score = 11.25',
      ),
      (
        'a max score that is not the total of the parts',
        'UPDATE exam_set SET max_score = 9',
      ),
    ]) {
      test('US-54-AC2 a backup with $name is refused', () async {
        await addThreePartSet(source.db);
        await source.db.customStatement(damage);
        final backup = await source.backups.createBackup();
        await expectLater(
          target.backups.prepareRestore(backup.path),
          throwsA(isA<BackupInvalidException>()),
        );
      });
    }

    test('screens watching the database see the restored sets', () async {
      await _fill(source);
      final backup = await source.backups.createBackup();
      final sets = ExamSetRepository(target.db).watchExamSets();
      final seen = <int>[];
      final sub = sets.listen((s) => seen.add(s.length));
      final prepared = await target.backups.prepareRestore(backup.path);
      await target.backups.restore(prepared);
      await pumpEventQueue();
      await sub.cancel();
      expect(seen.last, 2);
    });

    test('an unreadable kept question (US-56) does not stop a backup or a '
        'restore', () async {
      await _fill(source);
      await source.db.customStatement(
        "UPDATE bank_draft SET draft = "
        '\'{"type":"loại lạ","image":"question_images/draft.jpg"}\'',
      );
      final backup = await source.backups.createBackup();
      final staged = await target.backups.prepareRestore(backup.path);
      await target.backups.restore(staged);
      expect(await target.dump(), await source.dump());
      expect(target.files().keys, contains('question_images/draft.jpg'));
    });

    test('a backup holds only the pictures rows still point to', () async {
      await _fill(source);
      source.writeFile('submission_images/deleted.jpg', [9]);
      final backup = await source.backups.createBackup();
      final names = ZipDecoder()
          .decodeBytes(File(backup.path).readAsBytesSync())
          .files
          .map((f) => f.name)
          .toSet();
      expect(names, {
        'backup.json',
        'database.sqlite',
        'question_images/q1.jpg',
        'question_images/o1.jpg',
        'question_images/b1.jpg',
        'question_images/draft.jpg',
        'submission_images/s1.jpg',
        'submission_images/pending.jpg',
      });
    });

    test(
      'a picture missing on disk is counted, not skipped silently',
      () async {
        await _fill(source);
        File('${source.support.path}/submission_images/s1.jpg').deleteSync();
        final backup = await source.backups.createBackup();
        expect(backup.missingImages, 1);
        final names = ZipDecoder()
            .decodeBytes(File(backup.path).readAsBytesSync())
            .files
            .map((f) => f.name);
        expect(names, isNot(contains('submission_images/s1.jpg')));
      },
    );

    test('a complete backup reports no missing picture', () async {
      await _fill(source);
      final backup = await source.backups.createBackup();
      expect(backup.missingImages, 0);
    });

    test('the zip stays after it was made: the share target may still read '
        'it', () async {
      await _fill(source);
      final backup = await source.backups.createBackup();
      await source.backups.deleteStaleBackups();
      expect(File(backup.path).existsSync(), isTrue);
    });

    test('a zip older than an hour is cleaned, a recent one is kept', () async {
      await _fill(source);
      final backup = await source.backups.createBackup();
      // The phone's clock reads 2026-12-14 09:30.
      File(backup.path).setLastModifiedSync(DateTime(2026, 12, 14, 9, 30 - 20));
      await source.backups.deleteStaleBackups();
      expect(File(backup.path).existsSync(), isTrue);
      File(backup.path).setLastModifiedSync(DateTime(2026, 12, 14, 8, 29));
      await source.backups.deleteStaleBackups();
      expect(File(backup.path).existsSync(), isFalse);
    });

    test('cleaning with no backup folder does nothing', () async {
      await source.backups.deleteStaleBackups();
      expect(Directory('${source.temp.path}/backup').existsSync(), isFalse);
    });

    test('the next backup replaces the previous zip', () async {
      await _fill(source);
      final first = await source.backups.createBackup();
      final renamed = File(first.path).renameSync('${first.path}.old');
      final second = await source.backups.createBackup();
      expect(renamed.existsSync(), isFalse);
      expect(File(second.path).existsSync(), isTrue);
    });

    test('the phone counts sheets graded after a moment', () async {
      await _fill(source);
      expect(await source.backups.sheetsGradedSince(null), 1);
      expect(
        await source.backups.sheetsGradedSince(
          DateTime.now().add(const Duration(days: 1)),
        ),
        0,
      );
    });
  });

  group('US-32-AC2 a failed restore leaves the old data alone', () {
    Future<(Map<String, Object?>, Map<String, List<int>>)> snapshot() async =>
        (await target.dump(), target.files());

    Future<void> expectUnchanged(
      (Map<String, Object?>, Map<String, List<int>>) before,
    ) async {
      expect(await target.dump(), before.$1);
      expect(target.files(), before.$2);
    }

    setUp(() async {
      await ExamSetRepository(target.db).createExamSet(title: 'Dữ liệu cũ');
      target.writeFile('question_images/old.jpg', [1, 2, 3]);
      await target.db.customStatement(
        "UPDATE question SET image_path = 'question_images/old.jpg'",
      );
    });

    test('a file that is no backup is rejected', () async {
      final before = await snapshot();
      final file = File('${root.path}/notes.zip')..writeAsStringSync('hello');
      await expectLater(
        target.backups.prepareRestore(file.path),
        throwsA(isA<BackupInvalidException>()),
      );
      await expectUnchanged(before);
      expect(Directory('${target.temp.path}/restore').existsSync(), isFalse);
    });

    test('a zip without the manifest is rejected', () async {
      final before = await snapshot();
      final zip = File('${root.path}/other.zip')
        ..writeAsBytesSync(
          ZipEncoder().encodeBytes(
            Archive()..add(ArchiveFile.string('readme.txt', 'xin chào')),
          ),
        );
      await expectLater(
        target.backups.prepareRestore(zip.path),
        throwsA(isA<BackupInvalidException>()),
      );
      await expectUnchanged(before);
    });

    test('a damaged database inside the zip is rejected', () async {
      await _fill(source);
      final backup = await source.backups.createBackup();
      final archive = ZipDecoder().decodeBytes(
        File(backup.path).readAsBytesSync(),
      );
      final broken = Archive();
      for (final f in archive.files) {
        broken.add(
          f.name == 'database.sqlite'
              ? ArchiveFile.bytes(f.name, f.content.sublist(0, 2048))
              : ArchiveFile.bytes(f.name, f.content),
        );
      }
      final zip = File('${root.path}/broken.zip')
        ..writeAsBytesSync(ZipEncoder().encodeBytes(broken));
      final before = await snapshot();
      await expectLater(
        target.backups.prepareRestore(zip.path),
        throwsA(isA<BackupInvalidException>()),
      );
      await expectUnchanged(before);
    });

    test('a failure after the old rows were deleted rolls back', () async {
      await _fill(source);
      final backup = await source.backups.createBackup();
      final prepared = await target.backups.prepareRestore(backup.path);
      // The last table copied disappears from the staged file, so the copy
      // fails after every old row was already deleted in the transaction.
      final staged = sql.sqlite3.open(prepared.databasePath);
      staged.execute('DROP TABLE answer_change');
      staged.close();
      final before = await snapshot();

      await expectLater(
        target.backups.restore(prepared),
        throwsA(isA<RestoreFailedException>()),
      );
      await expectUnchanged(before);
      // The database still works and is not left attached to the backup.
      await ExamSetRepository(target.db).createExamSet(title: 'Vẫn dùng được');
      expect(Directory('${target.temp.path}/restore').existsSync(), isFalse);
    });

    test('a picture that cannot be written stops before any row', () async {
      await _fill(source);
      final backup = await source.backups.createBackup();
      final prepared = await target.backups.prepareRestore(backup.path);
      // A file where the folder of graded sheet pictures should be.
      File('${target.support.path}/submission_images').writeAsBytesSync([0]);
      final before = await snapshot();

      await expectLater(
        target.backups.restore(prepared),
        throwsA(isA<RestoreFailedException>()),
      );
      await expectUnchanged(before);
    });
  });

  group('US-32-AC3 schema versions', () {
    late SchemaVerifier verifier;

    setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

    /// A backup zip around [database], as an app of [version] would write.
    File zipOf(File database, int version) {
      final zip = File('${root.path}/v$version.zip');
      final manifest = {
        'app': '1001bode',
        'format': 1,
        'schemaVersion': version,
        'createdAt': '2026-12-01T03:00:00.000Z',
        'summary': {'examSets': 1, 'variants': 1, 'submissions': 1},
      };
      zip.writeAsBytesSync(
        ZipEncoder().encodeBytes(
          Archive()
            ..add(ArchiveFile.string('backup.json', jsonEncode(manifest)))
            ..add(
              ArchiveFile.bytes('database.sqlite', database.readAsBytesSync()),
            ),
        ),
      );
      return zip;
    }

    test('a v1 backup is migrated and restored', () async {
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
      expect(raw.userVersion, 1);
      final file = File('${root.path}/v1.sqlite');
      raw.execute("VACUUM INTO '${file.path}'");

      final prepared = await target.backups.prepareRestore(zipOf(file, 1).path);
      expect(
        prepared.summary,
        const BackupSummary(
          examSetCount: 1,
          variantCount: 1,
          submissionCount: 1,
        ),
      );
      await target.backups.restore(prepared);

      final sets = await ExamSetRepository(target.db).watchExamSets().first;
      expect(sets.map((s) => s.title), ['Đề cũ']);
      // The v8 step filled the machine result of the old sheet.
      final sheet = await target.db
          .customSelect('SELECT machine_status FROM submission')
          .getSingle();
      expect(sheet.read<String?>('machine_status'), isNotNull);
      // The live database still has the current schema.
      await target.db.validateDatabaseSchema();
    });

    test('a backup from a newer app is refused', () async {
      await ExamSetRepository(target.db).createExamSet(title: 'Dữ liệu cũ');
      final before = await target.dump();
      final newer = File('${root.path}/v99.sqlite');
      final raw = sql.sqlite3.open(newer.path)
        ..execute('CREATE TABLE exam_set (id TEXT PRIMARY KEY)')
        ..userVersion = 99;
      raw.close();

      await expectLater(
        target.backups.prepareRestore(zipOf(newer, 99).path),
        throwsA(
          isA<BackupTooNewException>()
              .having((e) => e.backupVersion, 'backupVersion', 99)
              .having(
                (e) => e.appVersion,
                'appVersion',
                target.db.schemaVersion,
              ),
        ),
      );
      expect(await target.dump(), before);
    });

    test('a newer database behind an older manifest is refused', () async {
      final current = target.db.schemaVersion;
      final newer = File('${root.path}/v${current + 1}.sqlite');
      sql.sqlite3.open(newer.path)
        ..execute('CREATE TABLE exam_set (id TEXT PRIMARY KEY)')
        ..userVersion = current + 1
        ..close();
      await expectLater(
        target.backups.prepareRestore(zipOf(newer, current).path),
        throwsA(isA<BackupTooNewException>()),
      );
    });
  });

  group('backup preferences', () {
    test('are kept on this phone across opens', () async {
      final store = BackupPreferencesStore(
        directory: () async => source.support,
      );
      expect((await store.load()).last, isNull);
      expect((await store.load()).remind, isTrue);
      final record = BackupRecord(
        createdAt: DateTime(2026, 12, 2, 8),
        sizeBytes: 12 * 1024 * 1024,
        summary: const BackupSummary(
          examSetCount: 3,
          variantCount: 12,
          submissionCount: 120,
        ),
      );
      await store.save(BackupPreferences(last: record, remind: false));
      final again = await BackupPreferencesStore(
        directory: () async => source.support,
      ).load();
      expect(again.remind, isFalse);
      expect(again.last!.createdAt, record.createdAt);
      expect(again.last!.summary, record.summary);
    });

    test('a damaged preferences file reads as defaults', () async {
      File('${source.support.path}/backup_preferences.json')
        ..createSync(recursive: true)
        ..writeAsStringSync('{');
      final prefs = await BackupPreferencesStore(
        directory: () async => source.support,
      ).load();
      expect(prefs.last, isNull);
      expect(prefs.remind, isTrue);
    });
  });
}
