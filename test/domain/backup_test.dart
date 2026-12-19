import 'package:bode1001/domain/backup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 19, 10);
  BackupPreferences backedUp(int daysAgo, {bool remind = true}) =>
      BackupPreferences(
        remind: remind,
        last: BackupRecord(
          createdAt: now.subtract(Duration(days: daysAgo)),
          sizeBytes: 1,
          summary: const BackupSummary(
            examSetCount: 0,
            variantCount: 0,
            submissionCount: 0,
          ),
        ),
      );

  BackupReminder? remind(BackupPreferences p, int sheets) =>
      backupReminder(preferences: p, sheetsSinceLastBackup: sheets, now: now);

  test('reminds from day 14 when sheets were graded since', () {
    expect(remind(backedUp(13), 5), isNull);
    final r = remind(backedUp(14), 5)!;
    expect((r.daysSinceBackup, r.newSheets), (14, 5));
  });

  test('no reminder without new sheets or when switched off', () {
    expect(remind(backedUp(30), 0), isNull);
    expect(remind(backedUp(30, remind: false), 5), isNull);
    expect(remind(const BackupPreferences(), 0), isNull);
  });

  test('never backed up with graded sheets reminds without days', () {
    final r = remind(const BackupPreferences(), 3)!;
    expect((r.daysSinceBackup, r.newSheets), (null, 3));
  });

  test('file name carries the local date', () {
    expect(
      backupFileName(DateTime(2026, 1, 5, 23, 59)),
      '1001bode_saoluu_2026-01-05.zip',
    );
  });
}
