import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/backup.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/domain/backup.dart';
import 'package:bode1001/features/settings/backup_platform.dart';
import 'package:bode1001/features/settings/backup_screen.dart';
import 'package:bode1001/features/settings/settings_home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

final _now = DateTime(2026, 12, 19, 10);

const _picked = BackupSummary(
  examSetCount: 3,
  variantCount: 12,
  submissionCount: 120,
);

/// Answers like the real service without touching files.
class _FakeBackups implements BackupService {
  BackupSummary current = const BackupSummary(
    examSetCount: 2,
    variantCount: 4,
    submissionCount: 40,
  );
  int sheetsSince = 0;
  int missingImages = 0;
  final discardedBackups = <String>[];
  Object? prepareError;
  Object? restoreError;
  final restored = <PreparedRestore>[];
  final discarded = <PreparedRestore>[];
  final prepared = <String>[];

  @override
  Future<BackupSummary> currentSummary() async => current;

  @override
  Future<int> sheetsGradedSince(DateTime? since) async => sheetsSince;

  @override
  Future<BackupFile> createBackup() async => BackupFile(
    path: '/tmp/${backupFileName(_now)}',
    fileName: backupFileName(_now),
    record: BackupRecord(
      createdAt: _now,
      sizeBytes: 12 * 1024 * 1024,
      summary: current,
    ),
    missingImages: missingImages,
  );

  @override
  Future<void> discardBackup(BackupFile backup) async =>
      discardedBackups.add(backup.fileName);

  @override
  Future<PreparedRestore> prepareRestore(String zipPath) async {
    prepared.add(zipPath);
    if (prepareError case final e?) throw e;
    return PreparedRestore.forTest(
      summary: _picked,
      createdAt: DateTime(2026, 12, 14, 9),
    );
  }

  @override
  Future<void> discard(PreparedRestore prepared) async =>
      discarded.add(prepared);

  @override
  Future<void> restore(PreparedRestore prepared) async {
    if (restoreError case final e?) throw e;
    restored.add(prepared);
  }
}

class _MemoryPreferences implements BackupPreferencesStore {
  BackupPreferences value = const BackupPreferences();

  @override
  Future<BackupPreferences> load() async => value;

  @override
  Future<void> save(BackupPreferences preferences) async => value = preferences;
}

class _Harness {
  final backups = _FakeBackups();
  late _MemoryPreferences preferences = _MemoryPreferences();
  final shared = <String>[];

  /// What the share sheet reports: true when a target was chosen.
  bool shareResult = true;
  Object? shareError;
  String? pickResult = '/sdcard/Download/1001bode_saoluu_2026-12-14.zip';
}

Future<_Harness> _open(
  WidgetTester tester, {
  void Function(_Harness h)? setup,
}) async {
  final h = _Harness();
  setup?.call(h);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...testDatabaseOverrides(),
        backupServiceProvider.overrideWithValue(h.backups),
        backupPreferencesStoreProvider.overrideWithValue(h.preferences),
        backupFilePickerProvider.overrideWithValue(() async => h.pickResult),
        backupSharerProvider.overrideWithValue((path, name, origin) async {
          h.shared.add(name);
          if (h.shareError case final e?) throw e;
          return h.shareResult;
        }),
        clockProvider.overrideWithValue(() => _now),
      ],
      child: const BodeApp(),
    ),
  );
  await settle(tester);
  await tester.tap(find.text('Cài đặt'));
  await settle(tester);
  await tester.scrollUntilVisible(
    find.byKey(const Key('settingsBackup')),
    100,
    scrollable: find.descendant(
      of: find.byType(SettingsHomeScreen),
      matching: find.byType(Scrollable),
    ),
  );
  await settle(tester);
  await tester.tap(find.byKey(const Key('settingsBackup')));
  await settle(tester);
  expect(find.byType(BackupScreen), findsOneWidget);
  return h;
}

String _textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('no backup yet: "Chưa có" and no reminder without sheets', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text('Lần sao lưu gần nhất'), findsOneWidget);
    expect(_textOf(tester, 'backupLastDetail'), 'Chưa có');
    expect(find.byKey(const Key('backupReminder')), findsNothing);
    expect(find.text('Chọn file sao lưu'), findsOneWidget);
    expect(find.text('Nhắc sao lưu mỗi 14 ngày'), findsOneWidget);
  });

  testWidgets('"Sao lưu ngay" shares the zip and records the backup', (
    tester,
  ) async {
    final h = await _open(tester);
    await tester.tap(find.byKey(const Key('backupNow')));
    await settle(tester);
    expect(h.shared, ['1001bode_saoluu_2026-12-19.zip']);
    expect(h.preferences.value.last!.createdAt, _now);
    expect(
      _textOf(tester, 'backupLastDetail'),
      '19/12/2026 · 12,0 MB · 2 bộ đề, 40 bài',
    );
    expect(h.backups.discardedBackups, ['1001bode_saoluu_2026-12-19.zip']);
  });

  testWidgets('closing the share sheet records no backup, zip is deleted', (
    tester,
  ) async {
    final h = await _open(tester, setup: (h) => h.shareResult = false);
    await tester.tap(find.byKey(const Key('backupNow')));
    await settle(tester);
    expect(h.shared, ['1001bode_saoluu_2026-12-19.zip']);
    expect(h.preferences.value.last, isNull);
    expect(_textOf(tester, 'backupLastDetail'), 'Chưa có');
    expect(h.backups.discardedBackups, ['1001bode_saoluu_2026-12-19.zip']);
  });

  testWidgets('a share that fails says so and deletes the zip', (tester) async {
    final h = await _open(
      tester,
      setup: (h) => h.shareError = Exception('no share'),
    );
    await tester.tap(find.byKey(const Key('backupNow')));
    await settle(tester);
    expect(find.text('Không sao lưu được. Hãy thử lại.'), findsOneWidget);
    expect(h.preferences.value.last, isNull);
    expect(h.backups.discardedBackups, ['1001bode_saoluu_2026-12-19.zip']);
  });

  testWidgets('pictures missing from the phone are reported', (tester) async {
    final h = await _open(tester, setup: (h) => h.backups.missingImages = 2);
    await tester.tap(find.byKey(const Key('backupNow')));
    await settle(tester);
    expect(
      find.text(
        'Đã sao lưu, nhưng 2 ảnh không còn trên máy nên không có '
        'trong bản sao lưu.',
      ),
      findsOneWidget,
    );
    expect(h.preferences.value.last!.createdAt, _now);
  });

  testWidgets('reminder after 14 days with new sheets', (tester) async {
    await _open(
      tester,
      setup: (h) {
        h.backups.sheetsSince = 38;
        h.preferences.value = BackupPreferences(
          last: BackupRecord(
            createdAt: _now.subtract(const Duration(days: 15)),
            sizeBytes: 1000,
            summary: _picked,
          ),
        );
      },
    );
    expect(
      find.text('Đã 15 ngày chưa sao lưu và có 38 bài mới được chấm.'),
      findsOneWidget,
    );
  });

  testWidgets('no reminder when it is switched off', (tester) async {
    final h = await _open(
      tester,
      setup: (h) {
        h.backups.sheetsSince = 5;
      },
    );
    expect(
      find.text('Chưa sao lưu lần nào và có 5 bài đã chấm.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('backupRemind')));
    await settle(tester);
    expect(find.byKey(const Key('backupReminder')), findsNothing);
    expect(h.preferences.value.remind, isFalse);
  });

  testWidgets('pick, preview, confirm, restore and land on Bộ đề', (
    tester,
  ) async {
    final h = await _open(tester);
    await tester.tap(find.byKey(const Key('restorePick')));
    await settle(tester);
    expect(
      tester
          .widget<Semantics>(find.byKey(const Key('restoreFileName')))
          .properties
          .label,
      '1001bode_saoluu_2026-12-14.zip',
    );
    expect(
      find.text('3 bộ đề · 12 mã đề · 120 bài · 14/12/2026'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('restoreAction')));
    await settle(tester);
    expect(find.text('Khôi phục từ bản sao lưu?'), findsOneWidget);
    expect(
      find.text(
        'Dữ liệu hiện tại trên máy này (2 bộ đề, 40 bài) sẽ bị thay thế '
        'bằng bản sao lưu ngày 14/12/2026.',
      ),
      findsOneWidget,
    );
    // Cancel keeps everything.
    await tester.tap(find.text('Huỷ'));
    await settle(tester);
    expect(h.backups.restored, isEmpty);

    await tester.tap(find.byKey(const Key('restoreAction')));
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Khôi phục'),
      ),
    );
    await settle(tester);
    expect(h.backups.restored, hasLength(1));
    expect(find.text('Đã khôi phục dữ liệu từ bản sao lưu.'), findsOneWidget);
    expect(find.byKey(const Key('backupNow')), findsNothing);
  });

  testWidgets('a file that is no backup shows the error', (tester) async {
    final h = await _open(
      tester,
      setup: (h) =>
          h.backups.prepareError = const BackupInvalidException('test'),
    );
    await tester.tap(find.byKey(const Key('restorePick')));
    await settle(tester);
    expect(find.text('File không hợp lệ hoặc bị hỏng.'), findsOneWidget);
    expect(find.byKey(const Key('restoreAction')), findsNothing);
    expect(h.backups.restored, isEmpty);
  });

  testWidgets('a backup from a newer app asks to update (US-32-AC3)', (
    tester,
  ) async {
    await _open(
      tester,
      setup: (h) => h.backups.prepareError = const BackupTooNewException(
        backupVersion: 10,
        appVersion: 9,
      ),
    );
    await tester.tap(find.byKey(const Key('restorePick')));
    await settle(tester);
    expect(
      find.text(
        'File sao lưu được tạo từ phiên bản app mới hơn. '
        'Hãy cập nhật app rồi thử lại.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a restore that fails says the data is unchanged (AC2)', (
    tester,
  ) async {
    await _open(
      tester,
      setup: (h) => h.backups.restoreError = RestoreFailedException(
        const FileSystemException('full'),
      ),
    );
    await tester.tap(find.byKey(const Key('restorePick')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('restoreAction')));
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Khôi phục'),
      ),
    );
    await settle(tester);
    expect(
      find.text('Không khôi phục được. Dữ liệu trên máy vẫn giữ nguyên.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('restorePick')), findsOneWidget);
  });

  testWidgets('leaving the screen drops the checked file', (tester) async {
    final h = await _open(tester);
    await tester.tap(find.byKey(const Key('restorePick')));
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(h.backups.discarded, hasLength(1));
    expect(h.backups.restored, isEmpty);
  });

  testWidgets('choosing nothing changes nothing', (tester) async {
    final h = await _open(tester, setup: (h) => h.pickResult = null);
    await tester.tap(find.byKey(const Key('restorePick')));
    await settle(tester);
    expect(h.backups.prepared, isEmpty);
    expect(find.byKey(const Key('restoreError')), findsNothing);
  });

  testWidgets('fits a narrow phone with the largest text', (tester) async {
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    await _open(
      tester,
      setup: (h) {
        h.backups.sheetsSince = 38;
      },
    );
    expect(tester.takeException(), isNull);
    expectNoClippedText(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('restorePick')),
      100,
      scrollable: find.descendant(
        of: find.byType(BackupScreen),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.drag(
      find.descendant(
        of: find.byType(BackupScreen),
        matching: find.byType(Scrollable),
      ),
      const Offset(0, -200),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('restorePick')));
    await settle(tester);
    expect(find.byKey(const Key('restoreFile')), findsOneWidget);
    expect(tester.takeException(), isNull);
    expectNoClippedText(tester);
  });
}
