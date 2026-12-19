import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/domain/grading_feedback_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

/// Scrolls the Settings list until [key] is on screen, either way.
Future<void> _reveal(WidgetTester tester, String key) async {
  final tile = find.byKey(Key(key));
  if (tile.evaluate().isEmpty) await tester.scrollUntilVisible(tile, 100);
  await tester.ensureVisible(tile);
  await tester.pump();
}

Future<bool> _isOn(WidgetTester tester, String key) async {
  await _reveal(tester, key);
  return tester.widget<SwitchListTile>(find.byKey(Key(key))).value;
}

Future<void> _toggle(WidgetTester tester, String key) async {
  await _reveal(tester, key);
  await tester.tap(find.byKey(Key(key)));
  await settle(tester);
}

void main() {
  // Real glyph widths: the test font draws every glyph 1 em wide.
  setUpAll(loadAppFonts);

  for (final (size, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 640), 2.0),
  ]) {
    testWidgets('US-25-AC4 Cài đặt › Chấm bài turns sound and vibration off '
        'and on, saved at once (${size.width.toInt()} dp, $scale×)', (
      tester,
    ) async {
      setPhone(tester, logicalSize: size, textScale: scale);
      final db = openTestDatabase();
      addTearDown(db.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const BodeApp(),
        ),
      );
      await settle(tester);
      await tester.tap(find.text('Cài đặt'));
      await settle(tester);

      final header = find.text('CHẤM BÀI');
      await tester.scrollUntilVisible(header, 100);
      expect(header, findsOneWidget);
      expect(await _isOn(tester, 'settingsGradingSound'), isTrue);
      expect(find.text('Âm báo khi chấm xong'), findsOneWidget);
      expect(await _isOn(tester, 'settingsGradingVibration'), isTrue);
      expect(find.text('Rung'), findsOneWidget);
      expectNoClippedText(tester);

      await _toggle(tester, 'settingsGradingSound');
      expect(await _isOn(tester, 'settingsGradingSound'), isFalse);
      expect(
        await runDb(tester, () => SettingsRepository(db).getGradingFeedback()),
        const GradingFeedbackSettings(sound: false),
      );

      await _toggle(tester, 'settingsGradingVibration');
      expect(
        await runDb(tester, () => SettingsRepository(db).getGradingFeedback()),
        const GradingFeedbackSettings(sound: false, vibration: false),
      );

      await _toggle(tester, 'settingsGradingSound');
      expect(
        await runDb(tester, () => SettingsRepository(db).getGradingFeedback()),
        const GradingFeedbackSettings(vibration: false),
      );
    });
  }
}
