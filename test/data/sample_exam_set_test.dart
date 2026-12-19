import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/sample_exam_set_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/sample_exam_set.dart';
import 'package:bode1001/domain/scoring.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';

void main() {
  late AppDatabase db;
  late ExamSetRepository examSets;
  late SampleExamSetRepository samples;

  setUp(() {
    db = openTestDatabase();
    examSets = ExamSetRepository(db);
    samples = SampleExamSetRepository(db);
  });
  tearDown(() => db.close());

  test('the sample set has 10 questions shuffled into 101 and 102, locked '
      'and labelled as sample', () async {
    final set = await samples.ensureSampleExamSet(title: 'Bộ đề mẫu – Toán 10');
    expect(set.isSample, isTrue);
    expect(set.status, ExamSetStatus.locked);
    expect(set.subject, sampleSubject);
    expect(set.grade, sampleGrade);
    final questions = await examSets.getQuestions(set.id);
    expect(questions, hasLength(10));
    final variants = await VariantRepository(db).watchVariants(set.id).first;
    expect(variants.map((v) => v.code), [101, 102]);
    for (final v in variants) {
      expect(v.answerKey, hasLength(10));
    }
  });

  test('opening the intro again does not add a second sample', () async {
    final first = await samples.ensureSampleExamSet(title: 'Mẫu');
    final second = await samples.ensureSampleExamSet(title: 'Mẫu');
    expect(second.id, first.id);
    expect(await examSets.watchExamSets().first, hasLength(1));
  });

  group('US-33-AC2', () {
    test('the sample set is deleted like any set', () async {
      final set = await samples.ensureSampleExamSet(title: 'Mẫu');
      final deleted = await examSets.deleteExamSet(set.id);
      expect(deleted, isNotNull);
      expect(await examSets.getExamSet(set.id), isNull);
      expect(await examSets.findSampleExamSet(), isNull);
      expect(await VariantRepository(db).watchVariants(set.id).first, isEmpty);
      // Undo brings it back still marked as the sample.
      await examSets.restoreExamSet(deleted!);
      expect((await examSets.getExamSet(set.id))!.isSample, isTrue);
    });

    test('the sample set is not counted for the free-tier limit', () async {
      await samples.ensureSampleExamSet(title: 'Mẫu');
      expect(await examSets.countOwnExamSets(), 0);
      await examSets.createExamSet(title: 'Đề của tôi');
      expect(await examSets.countOwnExamSets(), 1);
    });

    test('a copy of the sample set is the teacher\'s own', () async {
      final set = await samples.ensureSampleExamSet(title: 'Mẫu');
      final copy = await examSets.duplicateExamSet(set.id, title: 'Bản sao');
      expect(copy.isSample, isFalse);
      expect(await examSets.countOwnExamSets(), 1);
    });
  });

  test('US-33-AC3 the filled sample sheet grades 8/10 against the stored '
      'key of 101', () async {
    final set = await samples.ensureSampleExamSet(title: 'Mẫu');
    final variant = (await VariantRepository(db)
        .findByCode(set.id, sampleSheetVariantCode))!;
    final choices = sampleSheetChoices(variant.answerKey);
    final grade = gradeSheet(
      answers: [for (final c in choices) SheetAnswer(choice: c)],
      answerKey: variant.answerKey,
      maxScore: set.maxScore,
      rounding: ScoreRounding.fromStep(set.roundingStep),
    );
    expect(grade.correctCount, 8);
    expect(grade.score, 8);
    expect(sampleCorrectCount, 8);
  });

  group('US-33-AC1 onboarding flag', () {
    test('a fresh install has not seen the intro', () async {
      expect(await SettingsRepository(db).isOnboardingDone(), isFalse);
    });

    test('once seen it stays seen and keeps the grading settings', () async {
      final settings = SettingsRepository(db);
      await settings.markOnboardingDone();
      expect(await settings.isOnboardingDone(), isTrue);
      await settings.markOnboardingDone();
      expect(await settings.isOnboardingDone(), isTrue);
      final feedback = await settings.getGradingFeedback();
      expect(feedback.sound, isTrue);
      expect(feedback.vibration, isTrue);
    });

    test('saving grading settings does not reopen the intro', () async {
      final settings = SettingsRepository(db);
      await settings.markOnboardingDone();
      await settings.saveGradingFeedback(
        (await settings.getGradingFeedback()).copyWith(sound: false),
      );
      expect(await settings.isOnboardingDone(), isTrue);
      expect((await settings.getGradingFeedback()).sound, isFalse);
    });
  });
}
