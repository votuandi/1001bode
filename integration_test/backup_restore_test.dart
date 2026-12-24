import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/backup.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/features/settings/backup_platform.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// One phone: its database file and private folders.
class _Phone {
  _Phone(this.root);

  final Directory root;
  File get database => File('${root.path}/bode1001.sqlite');
  Directory get support => Directory('${root.path}/support');
  Directory get temp => Directory('${root.path}/tmp');
}

/// Starts the app on [phone]. [pick] is the file the picker returns;
/// [shared] receives the path of every shared backup.
Future<void> _start(
  WidgetTester tester,
  _Phone phone, {
  String? pick,
  List<String>? shared,
  List<String>? sent,
}) async {
  await phone.support.create(recursive: true);
  await phone.temp.create(recursive: true);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase(
            DatabaseConnection(
              NativeDatabase(phone.database),
              closeStreamsSynchronously: true,
            ),
          );
          ref.onDispose(db.close);
          return db;
        }),
        backupServiceProvider.overrideWith(
          (ref) => BackupService(
            ref.watch(appDatabaseProvider),
            supportDirectory: () async => phone.support,
            temporaryDirectory: () async => phone.temp,
          ),
        ),
        backupPreferencesStoreProvider.overrideWithValue(
          BackupPreferencesStore(directory: () async => phone.support),
        ),
        backupFilePickerProvider.overrideWithValue(() async => pick),
        backupSharerProvider.overrideWithValue((path, name, origin) async {
          // The teacher saves the file elsewhere; the app's zip is deleted.
          final kept = File('${phone.root.path}/sent_$name');
          await File(path).copy(kept.path);
          shared?.add(path);
          sent?.add(kept.path);
          return true;
        }),
      ],
      child: const BodeApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Waits for real file and database work.
Future<void> _waitFor(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

Future<void> _openBackupScreen(WidgetTester tester) async {
  await tester.tap(find.text('Cài đặt'));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.byKey(const Key('settingsBackup')),
    100,
    scrollable: find.byType(Scrollable).first,
  );
  // Scrolling stops at the edge, where the tab bar takes the tap.
  await tester.ensureVisible(find.byKey(const Key('settingsBackup')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('settingsBackup')));
  await _waitFor(
    tester,
    () => find.byKey(const Key('backupNow')).evaluate().isNotEmpty,
  );
}

Future<void> _pickDevAction(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Menu dev'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-32: back up on one phone, restore on another, data stays '
      'after reopening; a wrong file changes nothing', (tester) async {
    final root = await Directory.systemTemp.createTemp('bode_backup_it');
    addTearDown(() => root.delete(recursive: true));
    final oldPhone = _Phone(Directory('${root.path}/old'));
    final newPhone = _Phone(Directory('${root.path}/new'));
    final shared = <String>[];
    final sent = <String>[];

    // Old phone: sample data (2 sets, 1 variant, 1 graded sheet), back up.
    await _start(tester, oldPhone, shared: shared, sent: sent);
    await _pickDevAction(tester, 'Tạo dữ liệu mẫu');
    expect(find.text('Giữa kỳ I – Vật lý 11'), findsOneWidget);
    await _openBackupScreen(tester);
    expect(find.text('Chưa có'), findsOneWidget);
    await tester.tap(find.byKey(const Key('backupNow')));
    await _waitFor(tester, () => shared.isNotEmpty);
    expect(shared.single, endsWith('.zip'));
    // Kept for the app the teacher chose; cleaned once it is an hour old.
    expect(File(shared.single).existsSync(), isTrue);
    expect(File(sent.single).existsSync(), isTrue);
    expect(find.textContaining('2 bộ đề, 1 bài'), findsOneWidget);

    // A file that is no backup: error, nothing changes.
    final notes = File('${root.path}/ghi_chu.zip')..writeAsStringSync('xin');
    await _start(tester, newPhone, pick: notes.path);
    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
    await _openBackupScreen(tester);
    await tester.tap(find.byKey(const Key('restorePick')));
    await _waitFor(
      tester,
      () => find.byKey(const Key('restoreError')).evaluate().isNotEmpty,
    );
    expect(find.text('File không hợp lệ hoặc bị hỏng.'), findsOneWidget);

    // New phone: choose the backup, confirm, see the sets.
    await _start(tester, newPhone, pick: sent.single);
    await _openBackupScreen(tester);
    await tester.tap(find.byKey(const Key('restorePick')));
    await _waitFor(
      tester,
      () => find.byKey(const Key('restoreAction')).evaluate().isNotEmpty,
    );
    expect(find.textContaining('2 bộ đề · 1 mã đề · 1 bài'), findsOneWidget);
    await tester.tap(find.byKey(const Key('restoreAction')));
    await tester.pumpAndSettle();
    expect(find.text('Khôi phục từ bản sao lưu?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Khôi phục'),
      ),
    );
    await _waitFor(
      tester,
      () => find.text('Giữa kỳ I – Vật lý 11').evaluate().isNotEmpty,
    );
    expect(find.text('Kiểm tra 15 phút – Hàm số'), findsOneWidget);
    expect(find.text('Giữa kỳ I – Vật lý 11'), findsOneWidget);

    // Close and reopen the new phone: the restored data is still there.
    await _start(tester, newPhone);
    expect(find.text('Kiểm tra 15 phút – Hàm số'), findsOneWidget);
    expect(find.text('Giữa kỳ I – Vật lý 11'), findsOneWidget);
  });
}
