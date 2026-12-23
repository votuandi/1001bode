import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/images/illustration_cropper.dart';
import '../core/images/illustration_picker.dart';
import '../domain/answer_fix.dart';
import '../domain/backup.dart';
import '../domain/bank_list.dart';
import '../domain/exam_header.dart';
import '../domain/exam_list.dart';
import '../domain/exam_set.dart';
import '../domain/grading_feedback_settings.dart';
import '../domain/new_exam_set_defaults.dart';
import '../domain/question.dart';
import '../domain/results.dart';
import '../domain/roster.dart';
import 'repositories/roster_repository.dart';
import '../domain/tag.dart';
import '../domain/variant.dart';
import 'backup.dart';
import 'database.dart';
import 'question_images.dart';
import 'repositories/answer_fix_repository.dart';
import 'repositories/dev_data_repository.dart';
import 'repositories/exam_set_repository.dart';
import 'repositories/question_bank_repository.dart';
import 'repositories/sample_exam_set_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/submission_repository.dart';
import 'repositories/tag_repository.dart';
import 'repositories/variant_repository.dart';

/// The one database connection of the app. Tests override it with an
/// in-memory database. Only lib/data/ may read it; screens use repositories.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Illustration files of questions and answers (US-12). Tests override it
/// to keep files in a temporary folder or in memory.
final questionImageStoreProvider = Provider<QuestionImageStore>(
  (ref) => QuestionImageStore(ref.watch(appDatabaseProvider)),
);

/// Camera and photo library for illustrations; tests override it.
final illustrationPickerProvider = Provider<IllustrationPicker>(
  (ref) => DeviceIllustrationPicker(),
);

/// Crop screen after a picture is taken or chosen; tests override it.
final illustrationCropperProvider = Provider<IllustrationCropper>(
  (ref) => DeviceIllustrationCropper(),
);

final examSetRepositoryProvider = Provider<ExamSetRepository>(
  (ref) => ExamSetRepository(
    ref.watch(appDatabaseProvider),
    images: ref.watch(questionImageStoreProvider),
  ),
);

final variantRepositoryProvider = Provider<VariantRepository>(
  (ref) => VariantRepository(ref.watch(appDatabaseProvider)),
);

typedef PendingSheetSummary = ({
  String id,
  String? studentCode,
  bool blankCode,
  String? imagePath,
  int questionCount,
});

final pendingSheetsProvider = StreamProvider.autoDispose
    .family<List<PendingSheetSummary>, String>(
      (ref, id) => ref
          .watch(submissionRepositoryProvider)
          .watchPending(id)
          .map(
            (rows) => [
              for (final row in rows)
                (
                  id: row.id,
                  studentCode: row.studentCode,
                  blankCode: row.blankCode,
                  imagePath: row.imagePath,
                  questionCount: row.rawMarks.length,
                ),
            ],
          ),
    );

final submissionRepositoryProvider = Provider<SubmissionRepository>(
  (ref) => SubmissionRepository(ref.watch(appDatabaseProvider)),
);

final answerFixRepositoryProvider = Provider<AnswerFixRepository>(
  (ref) => AnswerFixRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final questionBankRepositoryProvider = Provider<QuestionBankRepository>(
  (ref) => QuestionBankRepository(ref.watch(appDatabaseProvider)),
);

final tagRepositoryProvider = Provider<TagRepository>(
  (ref) => TagRepository(ref.watch(appDatabaseProvider)),
);

/// Every tag group with its tags, in the order set by dragging (US-46-AC3).
/// Pickers and filters read this so they share that order.
final tagGroupsProvider = StreamProvider<List<TagGroupWithTags>>(
  (ref) => ref.watch(tagRepositoryProvider).watchTagGroups(),
);

/// Every bank question with its tags, answer and use count, for the bank
/// list (K01, US-48); updates on every change.
final bankQuestionSummariesProvider = StreamProvider<List<BankQuestionSummary>>(
  (ref) =>
      ref.watch(questionBankRepositoryProvider).watchBankQuestionSummaries(),
);

/// Filter, sort and grouping of the bank list, kept between app starts
/// (US-48-AC3).
final examListPrefsProvider = StreamProvider<ExamListPrefs>(
  (ref) => ref.watch(settingsRepositoryProvider).watchExamListPrefs(),
);

final bankListPrefsProvider = StreamProvider<BankListPrefs>(
  (ref) => ref.watch(settingsRepositoryProvider).watchBankListPrefs(),
);

/// Bank questions per tag of one group, for the edit screen (K08).
final tagQuestionCountsProvider = StreamProvider.autoDispose
    .family<Map<String, int>, String>(
      (ref, groupId) =>
          ref.watch(tagRepositoryProvider).watchTagQuestionCounts(groupId),
    );

/// Creates the onboarding sample set (US-33).
final sampleExamSetRepositoryProvider = Provider<SampleExamSetRepository>(
  (ref) => SampleExamSetRepository(ref.watch(appDatabaseProvider)),
);

/// Whether the intro screens open by themselves at start (US-33-AC1). Set
/// from the database before the app starts (see `main.dart`); false
/// elsewhere, so tests start on the exam-set tab.
final showOnboardingAtStartProvider =
    NotifierProvider<ShowOnboardingAtStart, bool>(ShowOnboardingAtStart.new);

class ShowOnboardingAtStart extends Notifier<bool> {
  @override
  bool build() => false;

  /// Reads the stored flag; open the intro unless it was seen. When the
  /// flag cannot be read the app starts on the exam sets.
  Future<void> load() async {
    try {
      state = !await ref.read(settingsRepositoryProvider).isOnboardingDone();
    } catch (_) {
      state = false;
    }
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(appDatabaseProvider)),
);

/// School details printed on every exam (US-19); updates on save.
final printHeaderProvider = StreamProvider<PrintHeader>(
  (ref) => ref.watch(settingsRepositoryProvider).watchPrintHeader(),
);

/// Sound and vibration after a sheet is graded (US-25); updates on save.
/// "Gửi báo lỗi tự động" (US-35), on until turned off.
final crashReportsEnabledProvider = StreamProvider<bool>(
  (ref) => ref.watch(settingsRepositoryProvider).watchCrashReportsEnabled(),
);

final gradingFeedbackSettingsProvider = StreamProvider<GradingFeedbackSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watchGradingFeedback(),
);

/// "Mặc định cho bộ đề mới" (US-34); updates on save.
final newExamSetDefaultsProvider = StreamProvider<NewExamSetDefaults>(
  (ref) => ref.watch(settingsRepositoryProvider).watchNewExamSetDefaults(),
);

final devDataRepositoryProvider = Provider<DevDataRepository>(
  (ref) => DevDataRepository(ref.watch(appDatabaseProvider)),
);

/// All exam sets, newest first; updates on every change.
final examSetsProvider = StreamProvider<List<ExamSet>>(
  (ref) => ref.watch(examSetRepositoryProvider).watchExamSets(),
);

/// The exam-set list (S02): sets with their counts, last edited first;
/// updates whenever a set, question, variant or graded sheet changes.
final examSetSummariesProvider = StreamProvider<List<ExamSetSummary>>(
  (ref) => ref.watch(examSetRepositoryProvider).watchExamSetSummaries(),
);

/// Shuffled exam sets for the "Chấm bài" tab (C01), most recently graded
/// first.
final gradableExamSetsProvider = StreamProvider<List<ExamSetSummary>>(
  (ref) => ref.watch(examSetRepositoryProvider).watchGradableExamSets(),
);

/// One shuffled exam set with its counts; null when it is gone or a draft.
final gradableExamSetProvider = StreamProvider.autoDispose
    .family<ExamSetSummary?, String>(
      (ref, id) => ref
          .watch(examSetRepositoryProvider)
          .watchGradableExamSets()
          .map((sets) => sets.where((s) => s.examSet.id == id).firstOrNull),
    );

/// One exam set; null once it is gone.
final examSetProvider = StreamProvider.autoDispose.family<ExamSet?, String>(
  (ref, id) => ref.watch(examSetRepositoryProvider).watchExamSet(id),
);

/// Questions of one exam set in authoring order, with options A–D.
final examSetQuestionsProvider = StreamProvider.autoDispose
    .family<List<QuestionWithOptions>, String>(
      (ref, id) => ref.watch(examSetRepositoryProvider).watchQuestions(id),
    );

/// Stored variants ("mã đề") of one exam set, by code.
final examSetVariantsProvider = StreamProvider.autoDispose
    .family<List<Variant>, String>(
      (ref, id) => ref.watch(variantRepositoryProvider).watchVariants(id),
    );

final hasPendingSheetsProvider = StreamProvider.autoDispose
    .family<bool, String>(
      (ref, id) =>
          ref.watch(variantRepositoryProvider).watchHasPendingSheets(id),
    );

/// Graded sheets over every variant of one exam set.
final examSetSubmissionCountProvider = StreamProvider.autoDispose
    .family<int, String>(
      (ref, id) =>
          ref.watch(variantRepositoryProvider).watchSubmissionCount(id),
    );

/// Correct answers changed on one locked exam set, newest first (US-28).
final examSetAnswerChangesProvider = StreamProvider.autoDispose
    .family<List<AnswerChange>, String>(
      (ref, id) => ref.watch(answerFixRepositoryProvider).watchChanges(id),
    );

/// Graded sheets of one exam set with their variant code, newest first
/// (C04, US-26); updates on every new, fixed or deleted sheet.
final examSetResultsProvider = StreamProvider.autoDispose
    .family<List<GradedSubmission>, String>(
      (ref, id) => ref.watch(submissionRepositoryProvider).watchResults(id),
    );

/// Current time; tests override it to fix "sửa 2 giờ trước" style labels.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Backup to a zip and restore from one (US-32).
final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(appDatabaseProvider)),
);

/// Last backup and the reminder switch, kept on this phone (US-32).
final backupPreferencesStoreProvider = Provider<BackupPreferencesStore>(
  (ref) => BackupPreferencesStore(),
);

/// [BackupPreferencesStore.load]; invalidate after saving.
final backupPreferencesProvider = FutureProvider<BackupPreferences>(
  (ref) => ref.watch(backupPreferencesStoreProvider).load(),
);

final rosterRepositoryProvider = Provider(
  (ref) => RosterRepository(ref.watch(appDatabaseProvider)),
);
final schoolClassesProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(rosterRepositoryProvider).watchClasses(),
);
final rosterProvider = StreamProvider.autoDispose.family<Roster, String>(
  (ref, id) => ref.watch(rosterRepositoryProvider).watchRoster(id),
);
