import 'dart:io';

import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/domain/grading_feedback_settings.dart';
import 'package:bode1001/domain/new_exam_set_defaults.dart';
import 'package:bode1001/domain/scoring.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('US-34-AC1 every setting is still there after the app is closed and '
      'opened again', () async {
    final dir = await Directory.systemTemp.createTemp('bode_settings');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/bode1001.sqlite');

    const defaults = NewExamSetDefaults(
      maxScore: 100,
      rounding: ScoreRounding.none,
      variantCount: 6,
      pdfFontSize: 13,
    );
    const feedback = GradingFeedbackSettings(
      sound: false,
      vibration: true,
      autoAdvance: false,
    );
    final first = AppDatabase(NativeDatabase(file));
    final before = SettingsRepository(first);
    await before.saveNewExamSetDefaults(defaults);
    await before.saveGradingFeedback(feedback);
    await before.markOnboardingDone();
    await first.close();

    final second = AppDatabase(NativeDatabase(file));
    addTearDown(second.close);
    final after = SettingsRepository(second);
    expect(await after.getNewExamSetDefaults(), defaults);
    expect(await after.getGradingFeedback(), feedback);
    expect(await after.isOnboardingDone(), isTrue);
  });

  test('saving one group leaves the others as they are', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = SettingsRepository(db);
    expect(await repo.getNewExamSetDefaults(), const NewExamSetDefaults());

    await repo.saveGradingFeedback(
      const GradingFeedbackSettings(autoAdvance: false),
    );
    await repo.saveNewExamSetDefaults(
      const NewExamSetDefaults(variantCount: 2),
    );
    expect(
      await repo.getGradingFeedback(),
      const GradingFeedbackSettings(autoAdvance: false),
    );
    await repo.saveGradingFeedback(const GradingFeedbackSettings(sound: false));
    expect(
      await repo.getNewExamSetDefaults(),
      const NewExamSetDefaults(variantCount: 2),
    );
  });

  test('US-34-AC2 changing the defaults leaves sets already made as they '
      'are', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final settings = SettingsRepository(db);
    final sets = ExamSetRepository(db);

    final old = await sets.createExamSet(
      title: 'Đề cũ',
      variantCount: 4,
      pdfFontSize: 12,
    );
    final legacy = await sets.createExamSet(title: 'Đề trước US-34');
    await settings.saveNewExamSetDefaults(
      const NewExamSetDefaults(
        maxScore: 100,
        rounding: ScoreRounding.tenth,
        variantCount: 8,
        pdfFontSize: 11,
      ),
    );

    final oldNow = (await sets.getExamSet(old.id))!;
    expect(oldNow.maxScore, 10);
    expect(oldNow.roundingStep, 0.25);
    expect(oldNow.firstVariantCount, 4);
    expect(oldNow.paperFontSize, 12);
    final legacyNow = (await sets.getExamSet(legacy.id))!;
    expect(legacyNow.firstVariantCount, 4);
    expect(legacyNow.paperFontSize, 12);

    final copy = await sets.duplicateExamSet(old.id, title: 'Bản sao');
    expect(copy.firstVariantCount, 4);
    expect(copy.paperFontSize, 12);
  });
}
