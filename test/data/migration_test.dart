import 'dart:io';

import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/bank_list.dart';
import 'package:bode1001/domain/exam_header.dart';
import 'package:bode1001/domain/exam_list.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/grading_feedback_settings.dart';
import 'package:bode1001/domain/new_exam_set_defaults.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_bank.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'migrations/generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));
  test('US-44 v16 gains an empty queue for sheets without codes', () async {
    final schema = await verifier.schemaAt(16);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 21);
    expect(await db.select(db.pendingSheets).get(), isEmpty);
  });
  test("US-41 v15 gains empty classes", () async {
    final schema = await verifier.schemaAt(15);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 21);
    expect(await db.select(db.schoolClasses).get(), isEmpty);
  });

  test('US-40 upgrades v14 without grouping existing questions', () async {
    final schema = await verifier.schemaAt(14);
    schema.rawDatabase.execute(
      "INSERT INTO exam_set (id,short_id,title,status,created_at,updated_at) VALUES ('s','ABCDEF','Đề','draft',0,0)",
    );
    schema.rawDatabase.execute(
      "INSERT INTO question (id,exam_set_id,position,type,content,lock_option_order) VALUES ('q','s',0,'mcq4','Câu cũ',0)",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 21);
    final q = await db.select(db.questions).getSingle();
    expect(q.passage, isNull);
    expect(q.shuffleWithinGroup, isFalse);
    expect(q.content, 'Câu cũ');
  });

  group('US-08-AC3 migration from an empty database', () {
    test('schemaVersion is 21', () {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      expect(db.schemaVersion, 21);
    });

    test(
      'an empty database migrates to exactly the frozen v20 schema',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        // Opens the empty database (runs onCreate), then compares every table,
        // index and constraint with test/data/drift_schemas/drift_schema_v20.json.
        await verifier.migrateAndValidate(db, 21);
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
    expect(version.data.values.single, 21);
  });

  group('US-45-AC1 migration v1 → v20 on a database with data', () {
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
      await verifier.migrateAndValidate(db, 21);
      return db;
    }

    test('the upgraded schema equals the frozen v20 schema', () async {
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

  group('US-09 migration v2 → v20 on a database with data', () {
    Future<AppDatabase> migratedV2WithData() async {
      final schema = await verifier.schemaAt(2);
      final raw = schema.rawDatabase;
      raw.execute(
        "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
        "status, created_at) VALUES ('e1', 'ABCDEF', 'Đề cũ', 10, 0.25, "
        "'locked', 1765000000), ('e2', 'BCDEFG', 'Đề mới', 10, 0.25, "
        "'draft', 1766000000)",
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
      raw.execute(
        'INSERT INTO tag_group (id, name, color, single_select, '
        'for_questions, for_exam_sets, position) VALUES '
        "('g1', 'Khối lớp', 'blue', 1, 1, 1, 0)",
      );
      raw.execute(
        "INSERT INTO tag (id, group_id, name, position) VALUES "
        "('t1', 'g1', 'Lớp 10', 0)",
      );
      raw.execute(
        "INSERT INTO exam_set_tag (exam_set_id, tag_id) VALUES ('e1', 't1')",
      );
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 21);
      return db;
    }

    test('the upgraded schema equals the frozen v20 schema', () async {
      final db = await migratedV2WithData();
      addTearDown(db.close);
      await db.validateDatabaseSchema();
    });

    test('rebuilding exam_set keeps every child row and sets updated_at to '
        'created_at', () async {
      final db = await migratedV2WithData();
      addTearDown(db.close);
      final sets = await ExamSetRepository(db).watchExamSets().first;
      expect(sets.map((e) => e.id), ['e2', 'e1']);
      final old = sets.last;
      expect(old.updatedAt, old.createdAt);
      expect(old.questionCount, isNull);
      expect(
        await ExamSetRepository(db).watchQuestions('e1').first,
        hasLength(1),
      );
      expect(
        await VariantRepository(db).watchVariants('e1').first,
        hasLength(1),
      );
      expect(
        await SubmissionRepository(db).watchForExamSet('e1').first,
        hasLength(1),
      );
      final tags = await db
          .customSelect("SELECT COUNT(*) AS c FROM exam_set_tag")
          .getSingle();
      expect(tags.read<int>('c'), 1);
    });
  });

  group('US-14-AC1 migration v3 → v20 on a database with data', () {
    Future<AppDatabase> migratedV3WithData() async {
      final schema = await verifier.schemaAt(3);
      final raw = schema.rawDatabase;
      raw.execute(
        "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
        "status, created_at, updated_at) VALUES ('e1', 'ABCDEF', 'Đề cũ', 10, "
        "0.25, 'draft', 1765000000, 1765000000)",
      );
      raw.execute(
        "INSERT INTO question (id, exam_set_id, position, type, content, "
        "lock_option_order) VALUES ('q1', 'e1', 0, 'mcq4', 'Câu cũ', 1)",
      );
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 21);
      return db;
    }

    test(
      'old questions keep their answer lock; the new flags start off',
      () async {
        final db = await migratedV3WithData();
        addTearDown(db.close);
        final q = (await ExamSetRepository(db).getQuestions('e1')).single;
        expect(q.question.lockOptionOrder, isTrue);
        expect(q.question.keepPosition, isFalse);
        expect(q.question.optionLockHintDone, isFalse);
      },
    );
  });
  group('US-19 migration v4 → v20 on a database with data', () {
    Future<AppDatabase> migratedV4WithData() async {
      final schema = await verifier.schemaAt(4);
      final raw = schema.rawDatabase;
      raw.execute(
        "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
        "status, created_at, updated_at) VALUES ('e1', 'ABCDEF', 'Đề cũ', 10, "
        "0.25, 'locked', 1765000000, 1765000000)",
      );
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 21);
      return db;
    }

    test('old sets keep their data and have no exam period', () async {
      final db = await migratedV4WithData();
      addTearDown(db.close);
      final set = (await ExamSetRepository(db).getExamSet('e1'))!;
      expect(set.title, 'Đề cũ');
      expect(set.examPeriod, isNull);
    });

    test('the print header starts empty and can be saved', () async {
      final db = await migratedV4WithData();
      addTearDown(db.close);
      final settings = SettingsRepository(db);
      expect(await settings.getPrintHeader(), const PrintHeader());
      await settings.savePrintHeader(const PrintHeader(school: 'Trường A'));
      expect(
        await settings.getPrintHeader(),
        const PrintHeader(school: 'Trường A'),
      );
    });
  });

  group('US-21-AC4 migration v5 → v20 on a database with data', () {
    test('old sets are not published until exported', () async {
      final schema = await verifier.schemaAt(5);
      schema.rawDatabase.execute(
        "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
        "status, created_at, updated_at) VALUES ('e1', 'ABCDEF', 'Đề cũ', 10, "
        "0.25, 'locked', 1765000000, 1765000000)",
      );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 21);
      final repo = ExamSetRepository(db);
      final set = (await repo.getExamSet('e1'))!;
      expect(set.title, 'Đề cũ');
      expect(set.publishedAt, isNull);
      await repo.markPublished('e1');
      expect((await repo.getExamSet('e1'))!.published, isTrue);
    });
  });

  group('US-25-AC4 migration v6 → v20 on a database with data', () {
    test('grading sound and vibration start on and can be turned off', () async {
      final schema = await verifier.schemaAt(6);
      schema.rawDatabase.execute(
        "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
        "status, created_at, updated_at) VALUES ('e1', 'ABCDEF', 'Đề cũ', 10, "
        "0.25, 'locked', 1765000000, 1765000000)",
      );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 21);
      expect((await ExamSetRepository(db).getExamSet('e1'))!.title, 'Đề cũ');
      final settings = SettingsRepository(db);
      expect(
        await settings.getGradingFeedback(),
        const GradingFeedbackSettings(),
      );
      await settings.saveGradingFeedback(
        const GradingFeedbackSettings(sound: false, vibration: false),
      );
      expect(
        await settings.getGradingFeedback(),
        const GradingFeedbackSettings(sound: false, vibration: false),
      );
    });
  });

  group('US-27-AC1 migration v7 → v20 on a database with data', () {
    test('old sheets keep their result as the machine result', () async {
      final schema = await verifier.schemaAt(7);
      final raw = schema.rawDatabase;
      raw.execute(
        "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
        "status, created_at, updated_at) VALUES ('e1', 'ABCDEF', 'Đề cũ', 10, "
        "0.25, 'locked', 1765000000, 1765000000)",
      );
      raw.execute(
        'INSERT INTO variant (id, exam_set_id, code, seed, question_order, '
        "option_orders, answer_key, content_hash) VALUES ('v1', 'e1', 101, 7, "
        "'[0,1,2]', '[[0,1,2,3],[0,1,2,3],[0,1,2,3]]', '[0,1,2]', 'h')",
      );
      // Q1 A clearly, Q2 blank, Q3 B and C both dark.
      raw.execute(
        'INSERT INTO submission (id, variant_id, student_code, raw_marks, '
        "score, correct_count, status, scanned_at) VALUES ('s1', 'v1', "
        "'000001', '[[0.92,0.05,0.04,0.06],[0.05,0.06,0.04,0.05],"
        "[0.05,0.9,0.91,0.04]]', 3.25, 1, 'needsReview', 1765000000)",
      );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 21);
      final sheet = (await SubmissionRepository(db).getForReview('s1'))!;
      final s = sheet.submission;
      expect(s.rawMarks.first, [0.92, 0.05, 0.04, 0.06]);
      expect(s.studentCode, '000001');
      expect(s.machineStudentCode, '000001');
      expect(s.machineStatus, SubmissionStatus.needsReview);
      expect(s.manualAnswers, isNull);
      expect(s.machineAnswers, const [
        SheetAnswer(choice: 0),
        SheetAnswer(),
        SheetAnswer(multiple: true),
      ]);
      expect(sheet.variant.code, 101);
      expect(s.status, SubmissionStatus.needsReview);
      expect(s.score, 3.25);
      expect(s.correctCount, 1);
    });

    Future<Submission> migratedSheet({
      required String rawMarks,
      required double score,
      required int correctCount,
      required String status,
    }) async {
      final schema = await verifier.schemaAt(7);
      final raw = schema.rawDatabase;
      raw.execute(
        "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
        "status, created_at, updated_at) VALUES ('e1', 'ABCDEF', 'Đề cũ', 10, "
        "0.25, 'locked', 1765000000, 1765000000)",
      );
      raw.execute(
        'INSERT INTO variant (id, exam_set_id, code, seed, question_order, '
        "option_orders, answer_key, content_hash) VALUES ('v1', 'e1', 101, 7, "
        "'[0,1,2]', '[[0,1,2,3],[0,1,2,3],[0,1,2,3]]', '[0,1,2]', 'h')",
      );
      raw.execute(
        'INSERT INTO submission (id, variant_id, student_code, raw_marks, '
        "score, correct_count, status, scanned_at) VALUES ('s1', 'v1', "
        "'000001', '$rawMarks', $score, $correctCount, '$status', 1765000000)",
      );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 21);
      return (await SubmissionRepository(db).getForReview('s1'))!.submission;
    }

    test('a question no longer sure is "cần xem lại" and the score follows '
        'it (rule 2)', () async {
      // The camera counted Q3 (C, faint) right; read again it is unsure.
      final s = await migratedSheet(
        rawMarks:
            '[[0.92,0.05,0.04,0.06],[0.05,0.06,0.04,0.05],'
            '[0.05,0.06,0.45,0.04]]',
        score: 6.75,
        correctCount: 2,
        status: 'auto',
      );
      expect(s.machineAnswers![2], const SheetAnswer(needsReview: true));
      expect(s.status, SubmissionStatus.needsReview);
      expect(s.machineStatus, SubmissionStatus.needsReview);
      expect(s.correctCount, 1);
      expect(s.score, 3.25);
    });

    test('a result that the answers read again do not give is flagged and '
        'regraded', () async {
      // Stored as 2 right, but the marks clearly give only Q1 right.
      final s = await migratedSheet(
        rawMarks:
            '[[0.92,0.05,0.04,0.06],[0.05,0.06,0.04,0.05],'
            '[0.9,0.06,0.04,0.05]]',
        score: 6.75,
        correctCount: 2,
        status: 'auto',
      );
      expect(s.status, SubmissionStatus.needsReview);
      expect(s.machineStatus, SubmissionStatus.needsReview);
      expect(s.correctCount, 1);
      expect(s.score, 3.25);
    });

    test('a sheet read again the same keeps its status and score', () async {
      final s = await migratedSheet(
        rawMarks:
            '[[0.92,0.05,0.04,0.06],[0.05,0.88,0.04,0.05],'
            '[0.9,0.06,0.04,0.05]]',
        score: 6.75,
        correctCount: 2,
        status: 'auto',
      );
      expect(s.status, SubmissionStatus.auto);
      expect(s.machineStatus, SubmissionStatus.auto);
      expect(s.correctCount, 2);
      expect(s.score, 6.75);
    });
  });

  group('US-28 migration v8 → v20 on a database with data', () {
    test('old questions are not "cho điểm mọi bài" and the log starts '
        'empty', () async {
      final schema = await verifier.schemaAt(8);
      final raw = schema.rawDatabase;
      raw.execute(
        "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
        "status, created_at, updated_at) VALUES ('e1', 'ABCDEF', 'Đề cũ', 10, "
        "0.25, 'locked', 1765000000, 1765000000)",
      );
      raw.execute(
        'INSERT INTO question (id, exam_set_id, position, type, content) '
        "VALUES ('q1', 'e1', 0, 'mcq4', 'Câu 1')",
      );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 21);
      final questions = await ExamSetRepository(db).getQuestions('e1');
      expect(questions.single.question.content, 'Câu 1');
      expect(questions.single.question.scoreAll, isFalse);
      final log = await db.select(db.answerChanges).get();
      expect(log, isEmpty);
    });
  });

  group('US-33 migration v9 → v20 on a database with data', () {
    test('old sets are not samples and the intro screens stay closed', () async {
      final schema = await verifier.schemaAt(9);
      schema.rawDatabase.execute(
        "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
        "status, created_at, updated_at) VALUES ('e1', 'ABCDEF', 'Đề cũ', 10, "
        "0.25, 'locked', 1765000000, 1765000000)",
      );
      schema.rawDatabase.execute(
        'INSERT INTO app_setting (id, grading_sound, grading_vibration) '
        'VALUES (1, 0, 1)',
      );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 21);
      final repo = ExamSetRepository(db);
      expect((await repo.getExamSet('e1'))!.isSample, isFalse);
      expect(await repo.countOwnExamSets(), 1);
      final settings = SettingsRepository(db);
      expect(await settings.isOnboardingDone(), isTrue);
      expect(
        await settings.getGradingFeedback(),
        const GradingFeedbackSettings(sound: false),
      );
    });

    test('an upgrade without settings row skips the intro too', () async {
      final schema = await verifier.schemaAt(6);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 21);
      final settings = SettingsRepository(db);
      expect(await settings.isOnboardingDone(), isTrue);
      expect(
        await settings.getGradingFeedback(),
        const GradingFeedbackSettings(),
      );
    });
  });

  group('US-34 migration v10 → v20 on a database with data', () {
    test('old sets keep their score settings and the old fixed variant count '
        'and font size; settings start at the old defaults', () async {
      final schema = await verifier.schemaAt(10);
      schema.rawDatabase.execute(
        "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
        "status, created_at, updated_at) VALUES ('e1', 'ABCDEF', 'Đề cũ', 20, "
        "0.1, 'draft', 1765000000, 1765000000)",
      );
      schema.rawDatabase.execute(
        'INSERT INTO app_setting (id, grading_sound, grading_vibration, '
        'onboarding_done) VALUES (1, 0, 1, 1)',
      );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 21);
      final set = (await ExamSetRepository(db).getExamSet('e1'))!;
      expect(set.maxScore, 20);
      expect(set.roundingStep, 0.1);
      expect(set.variantCount, isNull);
      expect(set.firstVariantCount, 4);
      expect(set.paperFontSize, 12);
      final settings = SettingsRepository(db);
      expect(
        await settings.getGradingFeedback(),
        const GradingFeedbackSettings(sound: false),
      );
      expect(
        await settings.getNewExamSetDefaults(),
        const NewExamSetDefaults(),
      );
      expect(await settings.isOnboardingDone(), isTrue);
    });
  });

  group('US-35 migration v11 → v20 on a database with data', () {
    test('crash reports start on and other settings stay', () async {
      final schema = await verifier.schemaAt(11);
      schema.rawDatabase.execute(
        'INSERT INTO app_setting (id, grading_sound, grading_vibration, '
        'onboarding_done) VALUES (1, 0, 1, 1)',
      );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 21);
      final settings = SettingsRepository(db);
      expect(await settings.getCrashReportsEnabled(), isTrue);
      expect(
        await settings.getGradingFeedback(),
        const GradingFeedbackSettings(sound: false),
      );
      expect(await settings.isOnboardingDone(), isTrue);
    });
  });

  group('US-48 migration v12 → v20 on a database with data', () {
    Future<AppDatabase> migratedV12() async {
      final schema = await verifier.schemaAt(12);
      final raw = schema.rawDatabase;
      raw.execute(
        "INSERT INTO bank_question (id, type, content, lock_option_order, "
        "content_hash, created_at) VALUES ('b1', 'mcq4', 'Câu kho', 0, 'h', "
        '1765000000)',
      );
      raw.execute(
        'INSERT INTO bank_option (id, bank_question_id, original_index, '
        "content, is_correct) VALUES ('bo1', 'b1', 0, 'A', 1)",
      );
      raw.execute(
        "INSERT INTO tag_group (id, name, color, single_select, "
        "for_questions, for_exam_sets, position) VALUES ('g1', 'Chương', "
        "'blue', 0, 1, 0, 9)",
      );
      raw.execute(
        "INSERT INTO tag (id, group_id, name, position) VALUES ('t1', 'g1', "
        "'Chương 1', 0)",
      );
      raw.execute(
        'INSERT INTO bank_question_tag (bank_question_id, tag_id) '
        "VALUES ('b1', 't1')",
      );
      raw.execute(
        'INSERT INTO app_setting (id, grading_sound, crash_reports) '
        'VALUES (1, 0, 0)',
      );
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 21);
      return db;
    }

    test('bank questions keep options and tags, edited time = created '
        'time', () async {
      final db = await migratedV12();
      addTearDown(db.close);
      final bank = QuestionBankRepository(db);
      final q = (await bank.getBankQuestion('b1'))!;
      expect(q.question.content, 'Câu kho');
      expect(q.question.updatedAt, q.question.createdAt);
      expect(q.options.single.isCorrect, isTrue);
      expect(q.tagIds, {'t1'});
    });

    test('the bank list starts unfiltered and other settings stay', () async {
      final db = await migratedV12();
      addTearDown(db.close);
      final settings = SettingsRepository(db);
      expect(await settings.getBankListPrefs(), const BankListPrefs());
      expect(await settings.getCrashReportsEnabled(), isFalse);
      expect(
        await settings.getGradingFeedback(),
        const GradingFeedbackSettings(sound: false),
      );
    });
  });

  test(
    'US-52-AC3 v13 preserves independent bank and exam preferences',
    () async {
      final schema = await verifier.schemaAt(13);
      schema.rawDatabase.execute(
        "INSERT INTO app_setting (id, bank_sort) VALUES (1, 'oldest')",
      );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 21);
      final settings = SettingsRepository(db);
      expect((await settings.watchExamListPrefs().first).tagIds, isEmpty);
      await settings.saveExamListPrefs(
        const ExamListPrefs(
          tagIds: {'t'},
          groupById: 'g',
          sort: ExamSort.newest,
        ),
      );
      expect((await settings.getBankListPrefs()).sort, BankSort.oldest);
      await settings.saveBankListPrefs(const BankListPrefs(tagIds: {'other'}));
      final saved = await SettingsRepository(db).watchExamListPrefs().first;
      expect(saved.tagIds, {'t'});
      expect(saved.groupById, 'g');
      expect(saved.sort, ExamSort.newest);
    },
  );

  group('US-54-AC1 migration v17 → v20 on a database with data', () {
    test('sets, questions, answer keys, orders and scores stay as they '
        'were', () async {
      final schema = await verifier.schemaAt(17);
      final raw = schema.rawDatabase;
      for (final sql in [
        "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
            "status, created_at, updated_at, question_count) VALUES ('e1', "
            "'ABCDEF', 'Đề cũ', 10, 0.25, 'locked', 1765000000, 1765000001, 2)",
        "INSERT INTO question (id, exam_set_id, position, type, content, "
            "lock_option_order) VALUES ('q1', 'e1', 0, 'mcq4', 'Câu 1', 0), "
            "('q2', 'e1', 1, 'mcq4', 'Câu 2', 1)",
        "INSERT INTO option (id, question_id, original_index, content, "
            "is_correct) VALUES ('o1', 'q1', 0, 'A', 0), "
            "('o2', 'q1', 1, 'B', 1), ('o3', 'q1', 2, 'C', 0), "
            "('o4', 'q1', 3, 'D', 0)",
        "INSERT INTO variant (id, exam_set_id, code, seed, question_order, "
            "option_orders, answer_key, content_hash) VALUES ('v1', 'e1', "
            "101, 7, '[1,0]', '[[0,1,2,3],[2,1,0,3]]', '[3,1]', 'h')",
        "INSERT INTO submission (id, variant_id, student_code, raw_marks, "
            "score, correct_count, status, scanned_at, machine_answers, "
            "machine_student_code, machine_status, manual_answers) VALUES "
            "('s1', 'v1', '000001', '[[0.1,0,0,0.9],[0.9,0.1,0,0]]', 7.25, "
            "1, 'edited', 1765000002, '[3,0]', '000009', 'auto', '[3,-1]')",
        "INSERT INTO pending_sheets (id, exam_set_id, raw_marks, "
            "machine_answers, scanned_at, blank_code) VALUES ('p1', 'e1', "
            "'[[0,1,0,0]]', '[1]', 1765000003, 1)",
        "INSERT INTO bank_question (id, type, content, lock_option_order, "
            "content_hash, created_at, updated_at) VALUES ('b1', 'mcq4', "
            "'Câu kho', 0, 'hb', 1765000000, 1765000000)",
      ]) {
        raw.execute(sql);
      }
      const tables = [
        'exam_set',
        'question',
        'option',
        'variant',
        'submission',
        'pending_sheets',
        'bank_question',
      ];
      final before = {
        for (final t in tables)
          t: [
            for (final row in raw.select('SELECT * FROM $t ORDER BY id'))
              Map<String, Object?>.of(row),
          ],
      };

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 21);

      for (final t in tables) {
        final rows = await db
            .customSelect('SELECT * FROM $t ORDER BY id')
            .get();
        expect(rows, hasLength(before[t]!.length));
        for (final (i, old) in before[t]!.indexed) {
          expect(
            {for (final column in old.keys) column: rows[i].data[column]},
            old,
            reason: t,
          );
        }
      }
      final set = (await ExamSetRepository(db).getExamSet('e1'))!;
      expect(set.kind, ExamSetKind.mcq4);
      expect(set.partPoints, isNull);
      final questions = await ExamSetRepository(db).getQuestions('e1');
      expect(questions.map((q) => q.question.type), [
        QuestionType.mcq4,
        QuestionType.mcq4,
      ]);
      expect(questions.first.question.shortAnswers, isEmpty);
      final sheet = (await SubmissionRepository(db).getForReview('s1'))!;
      expect(sheet.variant.answerKey, [3, 1]);
      expect(sheet.variant.trueFalse, isNull);
      expect(sheet.variant.shortAnswer, isNull);
      expect(sheet.submission.score, 7.25);
      expect(sheet.submission.partMarks, isNull);
      expect(sheet.submission.partAnswers, isNull);
    });

    test('hashes stored before still match', () async {
      // SHA-256 of the payload the code before US-54 built.
      expect(
        questionContentHash('Câu 1', const [
          OptionDraft(content: 'A', isCorrect: true),
          OptionDraft(content: 'B'),
        ]),
        '682e2bc0dfbb29937a6a7fbcb6d7fb160c90e9db9a1fc3ce55c4c9adaef8f0e2',
      );
      expect(
        examContentHash(const [
          QuestionWithOptions(
            Question(
              id: 'q',
              examSetId: 'e',
              position: 0,
              type: QuestionType.mcq4,
              content: 'Câu 1',
              lockOptionOrder: false,
            ),
            [
              AnswerOption(
                id: 'o',
                questionId: 'q',
                originalIndex: 0,
                content: 'A',
                isCorrect: true,
              ),
            ],
          ),
        ]),
        '73e4075504e530b69dfc97649db4bd7b4b8bf9e18afee1f8734e34798af1dcdb',
      );
    });
  });

  test('US-56 migration v18 → v19 keeps every Đúng and Sai, none becomes '
      'undecided', () async {
    final schema = await verifier.schemaAt(18);
    for (final sql in [
      "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
          "status, created_at, updated_at, kind, part_points) VALUES ('e1', "
          "'ABCDEF', 'Đề', 10, 0.25, 'draft', 1765000000, 1765000000, "
          "'threeParts', '[0.25,1.0,0.5]')",
      "INSERT INTO question (id, exam_set_id, position, type, content) "
          "VALUES ('q1', 'e1', 0, 'true_false', 'Câu 1')",
      "INSERT INTO option (id, question_id, original_index, content, "
          "is_correct) VALUES ('o1', 'q1', 0, 'a', 1), ('o2', 'q1', 1, 'b', "
          "0), ('o3', 'q1', 2, 'c', 0), ('o4', 'q1', 3, 'd', 1)",
      "INSERT INTO bank_question (id, type, content, content_hash, "
          "created_at, updated_at) VALUES ('b1', 'true_false', 'Câu kho', "
          "'h', 1765000000, 1765000000)",
      "INSERT INTO bank_option (id, bank_question_id, original_index, "
          "content, is_correct) VALUES ('b2', 'b1', 0, 'a', 0)",
    ]) {
      schema.rawDatabase.execute(sql);
    }
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 21);
    final [row] = await ExamSetRepository(db).getQuestions('e1');
    expect(row.options.map((o) => o.isCorrect), [true, false, false, true]);
    expect(row.options.any((o) => o.undecided), isFalse);
    final bank = QuestionBankRepository(db);
    final stored = (await bank.getBankQuestion('b1'))!;
    expect(stored.options.single.undecided, isFalse);
    expect(await bank.getDraft(null), isNull);
  });

  test('US-57 migration v19 → v20 keeps accepted answers, the kept bank '
      'question, and adds no unfinished answer', () async {
    final schema = await verifier.schemaAt(19);
    for (final sql in [
      "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
          "status, created_at, updated_at, kind, part_points) VALUES ('e1', "
          "'ABCDEF', 'Đề', 10, 0.25, 'draft', 1765000000, 1765000000, "
          "'threeParts', '[0.25,1.0,0.5]')",
      "INSERT INTO question (id, exam_set_id, position, type, content, "
          "short_answers) VALUES ('q1', 'e1', 0, 'short_answer', 'Câu 1', "
          "'[\"0,5\",\"0,50\"]')",
      "INSERT INTO bank_question (id, type, content, content_hash, "
          "created_at, updated_at, short_answers) VALUES ('b1', "
          "'short_answer', 'Câu kho', 'h', 1765000000, 1765000000, '[\"7\"]')",
      "INSERT INTO bank_draft (id, draft) VALUES ('new', "
          '\'{"type":"mcq4","content":"Đang gõ","options":["1","","",""],'
          '"correct":0,"verdicts":[null,null,null,null],"image":null,'
          '"option_images":[null,null,null,null],"lock_option_order":false,'
          '"lock_hint_done":false,"tags":[],"base_tags":[]}\')',
    ]) {
      schema.rawDatabase.execute(sql);
    }
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 21);
    final [row] = await ExamSetRepository(db).getQuestions('e1');
    expect(row.question.shortAnswers, ['0,5', '0,50']);
    expect(row.question.unfinishedAnswers, isEmpty);
    final bank = QuestionBankRepository(db);
    final stored = (await bank.getBankQuestion('b1'))!.question;
    expect(stored.shortAnswers, ['7']);
    expect(stored.unfinishedAnswers, isEmpty);
    final kept = (await bank.getDraft(null))!.question;
    expect(kept.content, 'Đang gõ');
    expect(kept.shortAnswers, isEmpty);
  });

  test('US-58 migration v20 → v21 keeps a "3 phần" set without counts '
      'readable and leaves "4 đáp án" sets alone', () async {
    final schema = await verifier.schemaAt(20);
    for (final sql in [
      "INSERT INTO exam_set (id, short_id, title, max_score, rounding_step, "
          "status, created_at, updated_at, kind, part_points, question_count) "
          "VALUES ('e1', 'ABCDEF', 'Đề', 10, 0.25, 'draft', 1765000000, "
          "1765000000, 'threeParts', '[0.25,1.0,0.5]', NULL), "
          "('e2', 'ABCDEG', 'Cũ', 8, 0.25, 'draft', 1765000000, 1765000000, "
          "'mcq4', NULL, 20)",
      "INSERT INTO question (id, exam_set_id, position, type, content) "
          "VALUES ('q1', 'e1', 0, 'short_answer', 'Câu 1')",
    ]) {
      schema.rawDatabase.execute(sql);
    }
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 21);
    final sets = ExamSetRepository(db);
    final three = (await sets.getExamSet('e1'))!;
    expect(three.partCounts, isNull);
    expect(three.partPoints!.part2, 1);
    // Still writable: the sheet's own limits apply, in part order.
    await sets.addQuestion('e1', content: 'Câu I', options: const []);
    expect((await sets.getQuestions('e1')).map((q) => q.question.content), [
      'Câu I',
      'Câu 1',
    ]);
    final old = (await sets.getExamSet('e2'))!;
    expect(old.kind, ExamSetKind.mcq4);
    expect(old.partCounts, isNull);
    expect((old.questionCount, old.maxScore), (20, 8));
  });
}
