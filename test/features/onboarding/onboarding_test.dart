import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/features/onboarding/sample_sheet_try_screen.dart';
import 'package:bode1001/features/pdf/sample_sheet_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

class _Out {
  final previews = <Uint8List>[];
  final printed = <String>[];
  final shared = <String>[];
}

/// Starts the app like `main.dart` on [db]: reads the onboarding flag, then
/// shows the first screen.
Future<ProviderContainer> _start(
  WidgetTester tester,
  AppDatabase db, {
  _Out? out,
}) async {
  final sink = out ?? _Out();
  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      pdfPreviewBuilderProvider.overrideWithValue((bytes) {
        sink.previews.add(bytes);
        return const Placeholder();
      }),
      pdfSharerProvider.overrideWithValue(
        (bytes, name) async => sink.shared.add(name),
      ),
      sampleSheetPrinterProvider.overrideWithValue(
        (bytes, name) async => sink.printed.add(name),
      ),
    ],
  );
  addTearDown(container.dispose);
  await runDb(
    tester,
    () => container.read(showOnboardingAtStartProvider.notifier).load(),
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      // A new key: a second start builds a fresh app on the same data.
      key: UniqueKey(),
      container: container,
      child: const BodeApp(),
    ),
  );
  await settle(tester);
  return container;
}

/// Lets real I/O (Drift, PDF fonts) finish until [done] shows.
Future<void> _waitFor(WidgetTester tester, Finder done) async {
  for (var i = 0; i < 100 && done.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
  await settle(tester);
}

Future<void> _swipe(WidgetTester tester) async {
  await tester.fling(
    find.byKey(const Key('onboardingPages')),
    const Offset(-300, 0),
    1000,
  );
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  setUp(() => db = openTestDatabase());
  tearDown(() => db.close());

  testWidgets('US-33-AC1 the intro opens by itself on the first start only', (
    tester,
  ) async {
    setPhone(tester);
    await _start(tester, db);
    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('Soạn và trộn đề trong vài phút'), findsOneWidget);
    expectNoClippedText(tester);

    await tester.tap(find.byKey(const Key('onboardingSkip')));
    await settle(tester);
    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
    expect(
      await runDb(tester, () => SettingsRepository(db).isOnboardingDone()),
      isTrue,
    );

    // Started again on the same data: straight to the exam sets.
    await _start(tester, db);
    expect(find.text('1/3'), findsNothing);
    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
  });

  testWidgets('swiping to 3/3 and "Dùng thử với bộ đề mẫu" lists the sample '
      'with its label and hint; the hint opens the filled sheet', (
    tester,
  ) async {
    setPhone(tester);
    final out = _Out();
    await _start(tester, db, out: out);
    await tester.tap(find.byKey(const Key('onboardingNext')));
    await settle(tester);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('In đề kèm phiếu trả lời'), findsOneWidget);
    await _swipe(tester);
    expect(find.text('3/3'), findsOneWidget);
    expect(find.text('Chấm cả lớp bằng camera'), findsOneWidget);
    expect(find.text('Tạo bộ đề của tôi'), findsOneWidget);
    expectNoClippedText(tester);

    await tester.tap(find.byKey(const Key('onboardingTrySample')));
    await _waitFor(tester, find.text('Bộ đề mẫu – Toán 10'));
    expect(find.text('Bộ đề mẫu – Toán 10'), findsOneWidget);
    expect(find.byKey(const Key('examSetSampleBadge')), findsOneWidget);
    expect(find.text('Mẫu'), findsOneWidget);
    expect(find.text('In phiếu mẫu rồi thử chấm'), findsOneWidget);
    expect(find.textContaining('8/10'), findsOneWidget);
    expect(
      await runDb(tester, () => SettingsRepository(db).isOnboardingDone()),
      isTrue,
    );

    await tester.tap(find.byKey(const Key('sampleHint')));
    await _waitFor(tester, find.byKey(const Key('sampleSheetTryPreview')));
    expect(find.text('Phiếu mẫu đã tô'), findsOneWidget);
    expect(find.textContaining('8/10 câu, SBD 123456'), findsOneWidget);
    expect(out.previews, isNotEmpty);
    expect(out.previews.last.length, greaterThan(1000));

    await tester.tap(find.byKey(const Key('sampleSheetPrint')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('sampleSheetShareTry')));
    await settle(tester);
    final set = (await runDb(
      tester,
      () => ExamSetRepository(db).findSampleExamSet(),
    ))!;
    expect(out.printed, ['phieu-mau-${set.shortId}.pdf']);
    expect(out.shared, ['phieu-mau-${set.shortId}.pdf']);
  });

  testWidgets('"Tạo bộ đề của tôi" opens the new exam set form', (
    tester,
  ) async {
    setPhone(tester);
    await _start(tester, db);
    await _swipe(tester);
    await _swipe(tester);
    await tester.tap(find.byKey(const Key('onboardingCreateOwn')));
    await settle(tester);
    expect(find.text('Bộ đề mới'), findsWidgets);
  });

  testWidgets('the empty list offers "Dùng thử bộ đề mẫu"', (tester) async {
    setPhone(tester);
    await runDb(tester, () => SettingsRepository(db).markOnboardingDone());
    await _start(tester, db);
    await tester.tap(find.byKey(const Key('examSetTrySample')));
    await _waitFor(tester, find.text('Bộ đề mẫu – Toán 10'));
    expect(find.byKey(const Key('examSetSampleBadge')), findsOneWidget);
    expect(find.byKey(const Key('sampleHint')), findsOneWidget);
  });

  testWidgets('Cài đặt › "Xem hướng dẫn" shows the intro again; "Bỏ qua" '
      'goes back', (tester) async {
    setPhone(tester);
    await runDb(tester, () => SettingsRepository(db).markOnboardingDone());
    await _start(tester, db);
    await tester.tap(find.text('Cài đặt'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('settingsViewGuide')),
      100,
    );
    await tester.ensureVisible(find.byKey(const Key('settingsViewGuide')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('settingsViewGuide')));
    await settle(tester);
    expect(find.text('1/3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboardingSkip')));
    await settle(tester);
    expect(find.byKey(const Key('settingsViewGuide')), findsOneWidget);
  });

  testWidgets('the intro fits a narrow phone at 2× text', (tester) async {
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    await _start(tester, db);
    expectNoClippedText(tester);
    await _swipe(tester);
    await _swipe(tester);
    expectNoClippedText(tester);
    expect(tester.takeException(), isNull);
  });
}
