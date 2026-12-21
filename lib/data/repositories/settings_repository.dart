import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/bank_list.dart';
import '../../domain/exam_header.dart';
import '../../domain/exam_list.dart';
import '../../domain/grading_feedback_settings.dart';
import '../../domain/new_exam_set_defaults.dart';
import '../../domain/scoring.dart';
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

  /// Sound, vibration and auto-advance after a sheet is graded; all on until
  /// changed.
  Future<GradingFeedbackSettings> getGradingFeedback() async =>
      _toFeedback(await _appQuery.getSingleOrNull());

  /// [getGradingFeedback], updated on every save.
  Stream<GradingFeedbackSettings> watchGradingFeedback() =>
      _appQuery.watchSingleOrNull().map(_toFeedback);

  Future<void> saveGradingFeedback(GradingFeedbackSettings settings) =>
      _saveAppSettings(
        AppSettingsCompanion(
          gradingSound: Value(settings.sound),
          gradingVibration: Value(settings.vibration),
          gradingAutoAdvance: Value(settings.autoAdvance),
        ),
      );

  /// "Mặc định cho bộ đề mới" (US-34); 10 điểm, làm tròn 0,25, 4 mã, 12 pt
  /// until changed.
  Future<NewExamSetDefaults> getNewExamSetDefaults() async =>
      _toDefaults(await _appQuery.getSingleOrNull());

  /// [getNewExamSetDefaults], updated on every save.
  Stream<NewExamSetDefaults> watchNewExamSetDefaults() =>
      _appQuery.watchSingleOrNull().map(_toDefaults);

  Future<void> saveNewExamSetDefaults(NewExamSetDefaults defaults) =>
      _saveAppSettings(
        AppSettingsCompanion(
          defaultMaxScore: Value(defaults.maxScore),
          defaultRoundingStep: Value(defaults.rounding.step),
          defaultVariantCount: Value(defaults.variantCount),
          defaultPdfFontSize: Value(defaults.pdfFontSize),
        ),
      );

  /// Writes [row] into the only app_setting row, leaving the columns it does
  /// not set as they are.
  Future<void> _saveAppSettings(AppSettingsCompanion row) => _db
      .into(_db.appSettings)
      .insert(
        row.copyWith(id: const Value(_appSettingId)),
        onConflict: DoUpdate((_) => row),
      );

  Stream<ExamListPrefs> watchExamListPrefs() =>
      _appQuery.watchSingleOrNull().map(
        (row) => row == null
            ? const ExamListPrefs()
            : ExamListPrefs(
                tagIds: (jsonDecode(row.examFilterTagIds) as List<dynamic>)
                    .cast<String>()
                    .toSet(),
                sort: row.examSort,
                groupById: row.examGroupBy,
              ),
      );

  Future<void> saveExamListPrefs(ExamListPrefs prefs) => _saveAppSettings(
    AppSettingsCompanion(
      examFilterTagIds: Value(jsonEncode(prefs.tagIds.toList()..sort())),
      examSort: Value(prefs.sort),
      examGroupBy: Value(prefs.groupById),
    ),
  );

  /// Filter, sort and grouping of the question bank (US-48-AC3); every
  /// question, last edited first, not grouped until changed.
  Future<BankListPrefs> getBankListPrefs() async =>
      _toBankListPrefs(await _appQuery.getSingleOrNull());

  /// [getBankListPrefs], updated on every save.
  Stream<BankListPrefs> watchBankListPrefs() =>
      _appQuery.watchSingleOrNull().map(_toBankListPrefs);

  Future<void> saveBankListPrefs(BankListPrefs prefs) => _saveAppSettings(
    AppSettingsCompanion(
      bankFilterTagIds: Value(jsonEncode(prefs.tagIds.toList()..sort())),
      bankSort: Value(prefs.sort),
      bankGroupBy: Value(prefs.groupById),
    ),
  );

  static BankListPrefs _toBankListPrefs(AppSettingRow? row) => row == null
      ? const BankListPrefs()
      : BankListPrefs(
          tagIds: {
            for (final id in jsonDecode(row.bankFilterTagIds) as List<dynamic>)
              id as String,
          },
          sort: row.bankSort,
          groupById: row.bankGroupBy,
        );

  /// "Gửi báo lỗi tự động" (US-35); on until the teacher turns it off.
  Future<bool> getCrashReportsEnabled() async =>
      (await _appQuery.getSingleOrNull())?.crashReports ?? true;

  /// [getCrashReportsEnabled], updated on every save.
  Stream<bool> watchCrashReportsEnabled() =>
      _appQuery.watchSingleOrNull().map((row) => row?.crashReports ?? true);

  Future<void> saveCrashReportsEnabled(bool enabled) =>
      _saveAppSettings(AppSettingsCompanion(crashReports: Value(enabled)));

  /// Whether the intro screens were seen (finished or skipped, US-33-AC1);
  /// false on a fresh install.
  Future<bool> isOnboardingDone() async =>
      (await _appQuery.getSingleOrNull())?.onboardingDone ?? false;

  /// After this the intro screens only open from "Xem hướng dẫn".
  Future<void> markOnboardingDone() => _db
      .into(_db.appSettings)
      .insert(
        AppSettingsCompanion.insert(
          id: const Value(_appSettingId),
          onboardingDone: const Value(true),
        ),
        onConflict: DoUpdate(
          (_) => const AppSettingsCompanion(onboardingDone: Value(true)),
        ),
      );

  static GradingFeedbackSettings _toFeedback(AppSettingRow? row) => row == null
      ? const GradingFeedbackSettings()
      : GradingFeedbackSettings(
          sound: row.gradingSound,
          vibration: row.gradingVibration,
          autoAdvance: row.gradingAutoAdvance,
        );

  static NewExamSetDefaults _toDefaults(AppSettingRow? row) => row == null
      ? const NewExamSetDefaults()
      : NewExamSetDefaults(
          maxScore: row.defaultMaxScore,
          rounding: ScoreRounding.fromStep(row.defaultRoundingStep),
          variantCount: row.defaultVariantCount,
          pdfFontSize: row.defaultPdfFontSize,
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
