/// Backup and restore of every exam set and graded sheet (US-32).
///
/// A backup is one `.zip` the teacher shares where they want; the app itself
/// never sends it anywhere (AGENTS.md rule 7).
library;

/// What a backup holds, or what is on this phone now.
class BackupSummary {
  const BackupSummary({
    required this.examSetCount,
    required this.variantCount,
    required this.submissionCount,
  });

  final int examSetCount;
  final int variantCount;
  final int submissionCount;

  Map<String, Object?> toJson() => {
    'examSets': examSetCount,
    'variants': variantCount,
    'submissions': submissionCount,
  };

  static BackupSummary fromJson(Map<String, Object?> json) => BackupSummary(
    examSetCount: json['examSets']! as int,
    variantCount: json['variants']! as int,
    submissionCount: json['submissions']! as int,
  );

  @override
  bool operator ==(Object other) =>
      other is BackupSummary &&
      other.examSetCount == examSetCount &&
      other.variantCount == variantCount &&
      other.submissionCount == submissionCount;

  @override
  int get hashCode => Object.hash(examSetCount, variantCount, submissionCount);

  @override
  String toString() =>
      'BackupSummary($examSetCount sets, $variantCount variants, '
      '$submissionCount sheets)';
}

/// The last backup made on this phone.
class BackupRecord {
  const BackupRecord({
    required this.createdAt,
    required this.sizeBytes,
    required this.summary,
  });

  final DateTime createdAt;
  final int sizeBytes;
  final BackupSummary summary;

  Map<String, Object?> toJson() => {
    'createdAt': createdAt.toUtc().toIso8601String(),
    'sizeBytes': sizeBytes,
    'summary': summary.toJson(),
  };

  static BackupRecord fromJson(Map<String, Object?> json) => BackupRecord(
    createdAt: DateTime.parse(json['createdAt']! as String).toLocal(),
    sizeBytes: json['sizeBytes']! as int,
    summary: BackupSummary.fromJson(
      (json['summary']! as Map<String, Object?>).cast<String, Object?>(),
    ),
  );
}

/// What the backup screen remembers on this phone (not part of a backup).
class BackupPreferences {
  const BackupPreferences({this.last, this.remind = true});

  final BackupRecord? last;

  /// "Nhắc sao lưu mỗi 14 ngày"; on by default.
  final bool remind;

  BackupPreferences copyWith({BackupRecord? last, bool? remind}) =>
      BackupPreferences(last: last ?? this.last, remind: remind ?? this.remind);
}

/// Days without a backup before the reminder shows.
const backupReminderDays = 14;

/// The reminder line of the backup screen.
class BackupReminder {
  const BackupReminder({
    required this.daysSinceBackup,
    required this.newSheets,
  });

  /// Null when this phone never made a backup.
  final int? daysSinceBackup;

  /// Sheets graded since the last backup (all sheets when there was none).
  final int newSheets;
}

/// The reminder to show, or null: shown when reminders are on, the last
/// backup is at least [backupReminderDays] old (or there is none) and sheets
/// were graded since then.
BackupReminder? backupReminder({
  required BackupPreferences preferences,
  required int sheetsSinceLastBackup,
  required DateTime now,
}) {
  if (!preferences.remind || sheetsSinceLastBackup == 0) return null;
  final last = preferences.last;
  if (last == null) {
    return BackupReminder(
      daysSinceBackup: null,
      newSheets: sheetsSinceLastBackup,
    );
  }
  final days = now.difference(last.createdAt).inDays;
  if (days < backupReminderDays) return null;
  return BackupReminder(
    daysSinceBackup: days,
    newSheets: sheetsSinceLastBackup,
  );
}

/// `1001bode_saoluu_2026-12-14.zip`, from the local date of [at].
String backupFileName(DateTime at) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '1001bode_saoluu_${at.year}-${two(at.month)}-${two(at.day)}.zip';
}

/// The chosen file is no backup of this app, or it is damaged.
class BackupInvalidException implements Exception {
  const BackupInvalidException(this.reason);

  /// For debugging only; never shown and never logged off the device.
  final String reason;

  @override
  String toString() => 'BackupInvalidException: $reason';
}

/// The backup was made by a newer app whose data this app cannot read.
class BackupTooNewException implements Exception {
  const BackupTooNewException({
    required this.backupVersion,
    required this.appVersion,
  });

  final int backupVersion;
  final int appVersion;

  @override
  String toString() =>
      'BackupTooNewException: schema $backupVersion > $appVersion';
}

/// Restoring stopped part way; the data on the phone is unchanged.
class RestoreFailedException implements Exception {
  const RestoreFailedException(this.cause);

  final Object cause;

  @override
  String toString() => 'RestoreFailedException: $cause';
}
