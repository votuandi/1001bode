import 'package:drift/drift.dart';

import '../../domain/exam_header.dart';
import '../../domain/grading_feedback_settings.dart';
import '../database.dart';

/// App-wide settings kept on this device only (rule 7).
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  /// The only row of `print_header`.
  static const _headerId = 1;

  /// The only row of `app_setting`.
  static const _appSettingId = 1;

  SimpleSelectStatement<$AppSettingsTable, AppSettingRow> get _appQuery =>
      _db.select(_db.appSettings)..where((t) => t.id.equals(_appSettingId));

  /// Sound and vibration after a sheet is graded; both on until changed.
  Future<GradingFeedbackSettings> getGradingFeedback() async =>
      _toFeedback(await _appQuery.getSingleOrNull());

  /// [getGradingFeedback], updated on every save.
  Stream<GradingFeedbackSettings> watchGradingFeedback() =>
      _appQuery.watchSingleOrNull().map(_toFeedback);

  Future<void> saveGradingFeedback(GradingFeedbackSettings settings) => _db
      .into(_db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(
          id: const Value(_appSettingId),
          gradingSound: Value(settings.sound),
          gradingVibration: Value(settings.vibration),
        ),
      );

  static GradingFeedbackSettings _toFeedback(AppSettingRow? row) => row == null
      ? const GradingFeedbackSettings()
      : GradingFeedbackSettings(
          sound: row.gradingSound,
          vibration: row.gradingVibration,
        );

  SimpleSelectStatement<$PrintHeadersTable, PrintHeaderRow> get _headerQuery =>
      _db.select(_db.printHeaders)..where((t) => t.id.equals(_headerId));

  /// School details for the exam header; all empty until first saved.
  Future<PrintHeader> getPrintHeader() async =>
      _toHeader(await _headerQuery.getSingleOrNull());

  /// [getPrintHeader], updated on every save.
  Stream<PrintHeader> watchPrintHeader() =>
      _headerQuery.watchSingleOrNull().map(_toHeader);

  /// Stores [header] trimmed, blank fields as null.
  Future<void> savePrintHeader(PrintHeader header) {
    final h = header.normalized();
    return _db
        .into(_db.printHeaders)
        .insertOnConflictUpdate(
          PrintHeadersCompanion.insert(
            id: const Value(_headerId),
            department: Value(h.department),
            school: Value(h.school),
            groupName: Value(h.group),
            schoolYear: Value(h.schoolYear),
          ),
        );
  }

  static PrintHeader _toHeader(PrintHeaderRow? row) => row == null
      ? const PrintHeader()
      : PrintHeader(
          department: row.department,
          school: row.school,
          group: row.groupName,
          schoolYear: row.schoolYear,
        );
}
