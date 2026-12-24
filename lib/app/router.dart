import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../data/providers.dart';

import '../domain/exam_parts.dart' show SheetPart;
import '../features/answer_fix/answer_fix_screen.dart';
import '../features/dev/component_gallery_screen.dart';
import '../features/dev/dev_tools.dart';
import '../features/exam_set/exam_set_form_screen.dart';
import '../features/exam_set/exam_sets_home_screen.dart';
import '../features/exam_set/three_parts_gate.dart';
import '../features/grading/gallery_grading_screen.dart';
import '../features/grading/grading_camera_screen.dart';
import '../features/grading/grading_home_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/sample_sheet_try_screen.dart';
import '../features/question_editor/question_editor_screen.dart';
import '../features/question_bank/bank_question_editor_screen.dart';
import '../features/question_bank/question_bank_screen.dart';
import '../features/question_list/question_list_screen.dart';
import '../features/pdf/exam_pdf_screen.dart';
import '../features/pdf/sample_sheet_screen.dart';
import '../features/results/sheet_review_screen.dart';
import '../features/scan/opencv_check_screen.dart';
import '../features/question_bank/bank_picker_screen.dart';
import '../features/paste_questions/paste_questions_screen.dart';
import '../features/pdf/export/export_options.dart';
import '../features/pdf/export/export_screen.dart';
import '../features/scan/static_scan_screen.dart';
import '../features/tags/tag_group_edit_screen.dart';
import '../features/tags/tag_groups_screen.dart';
import '../features/settings/backup_screen.dart';
import '../features/settings/print_header_screen.dart';
import '../features/settings/settings_home_screen.dart';
import '../features/variant/variant_preview_screen.dart';
import '../features/sheet_layout_preview/sheet_layout_preview_screen.dart';
import 'app_shell.dart';

/// Route paths. Each tab is a branch of a [StatefulShellRoute] so it keeps its
/// own navigation stack and widget state while the user switches tabs.
abstract final class AppRoutes {
  static const examSets = '/exam-sets';
  static const grading = '/grading';

  /// "Kho câu hỏi" (K01, US-48).
  static const questionBank = '/question-bank';

  static const bankSaved = '$questionBank/saved';

  /// New bank question (K03, US-49).
  static const bankQuestionNew = '$questionBank/new';

  /// Edit one bank question (K03, US-49).
  static String bankQuestionEdit(String id) => '$questionBank/$id';
  static const settings = '/settings';

  /// The three intro screens (O01, US-33), above the tabs.
  static const onboarding = '/onboarding';

  /// Filled sheet of the onboarding sample set (US-33).
  static String sampleSheet(String id) => '$examSets/$id/sample-sheet';

  /// "Thông tin in trên đề" (T02, US-19).
  static const printHeader = '$settings/print-header';

  /// "Sao lưu và khôi phục" (T03, US-32).
  static const backup = '$settings/backup';

  /// "Nhóm tag và tag" (K07, US-46).
  static const tagGroups = '$settings/tag-groups';

  /// New tag group (K08, US-46).
  static const tagGroupNew = '$tagGroups/new';

  /// Edit one tag group (K08, US-46).
  static String tagGroupEdit(String id) => '$tagGroups/$id';

  /// New exam set form (US-10).
  static const examSetNew = '$examSets/new';

  /// Questions of one exam set (US-13).
  static String examSetQuestions(String id) => '$examSets/$id';

  /// Results tab of one exam set (US-26), e.g. after grading from the
  /// library (US-30).
  static String examSetResults(String id) => '$examSets/$id?tab=results';

  /// Question editor of one exam set (S04, US-11), at 0-based [index]
  /// within [part] when given, else within the whole set.
  static String questionEditor(String id, {int index = 0, SheetPart? part}) =>
      '$examSets/$id/compose?q=$index'
      '${part == null ? '' : '&part=${part.name}'}';

  /// Review and fix one graded sheet of an exam set (C05, US-27).
  static String sheetReview(String id, String submissionId) =>
      '$examSets/$id/results/$submissionId';

  /// "Sửa đáp án đúng" of a locked exam set (US-28).
  static String answerFix(String id) => '$examSets/$id/answers';

  /// Edit form of one exam set (US-10).
  static String examSetEdit(String id) => '$examSets/$id/edit';

  static String pickQuestions(String id) => '$examSets/$id/pick';

  /// "Dán nhiều câu" of an exam set (S06, US-15).
  static String pasteQuestions(String id) => '$examSets/$id/paste';
  static String wordQuestions(String id) => '$examSets/$id/word';

  /// Preview of one variant ("mã đề") of an exam set (S10, US-18).
  static String variantPreview(String id, int code) =>
      '$examSets/$id/variants/$code';

  /// Building and handing out the PDF package of an exam set (S13, US-21);
  /// the [ExportOptions] picked in S12 travel as `extra`.
  static String exportPdf(String id) => '$examSets/$id/export';

  /// PDF of the exam paper of one variant (US-20).
  static String variantPdf(String id, int code) =>
      '$examSets/$id/variants/$code/pdf';

  /// Full-screen camera grading one exam set (C02, US-23), above the tabs.
  static String gradingCamera(String id) => '/scan/$id';

  /// Grading pictures from the library (US-30); the picked files go as
  /// `extra`.
  static String galleryGrading(String id) => '/scan-gallery/$id';

  /// Dev screens live under the first tab (debug builds only reach them).
  static const devGallery = '$examSets/dev/gallery';
  static const devOpenCvCheck = '$examSets/dev/opencv-check';
  static const devSheetLayout = '$examSets/dev/sheet-layout';
  static const devSampleSheet = '$examSets/dev/sample-sheet';
  static const devStaticScan = '$examSets/dev/static-scan';
}

/// [onboarding] opens the intro screens first (fresh install, US-33-AC1).
/// [devTools] adds the developer screens; off in release (US-36-AC2).
GoRouter createAppRouter({bool onboarding = false, bool devTools = false}) {
  return GoRouter(
    initialLocation: onboarding ? AppRoutes.onboarding : AppRoutes.examSets,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/scan/:examSetId',
        builder: (context, state) => ThreePartsGate(
          examSetId: state.pathParameters['examSetId']!,
          child: GradingCameraScreen(
            examSetId: state.pathParameters['examSetId']!,
          ),
        ),
      ),
      GoRoute(
        path: '/scan-gallery/:examSetId',
        builder: (context, state) => ThreePartsGate(
          examSetId: state.pathParameters['examSetId']!,
          child: GalleryGradingScreen(
            examSetId: state.pathParameters['examSetId']!,
            files: switch (state.extra) {
              final List<XFile> files => files,
              _ => const [],
            },
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.examSets,
                builder: (context, state) => const ExamSetsHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const ExamSetFormScreen(),
                  ),
                  if (devTools) ...[
                    GoRoute(
                      path: 'dev/gallery',
                      builder: (context, state) =>
                          const ComponentGalleryScreen(),
                    ),
                    GoRoute(
                      path: 'dev/opencv-check',
                      builder: (context, state) => const OpenCvCheckScreen(),
                    ),
                    GoRoute(
                      path: 'dev/sheet-layout',
                      builder: (context, state) =>
                          const SheetLayoutPreviewScreen(),
                    ),
                    GoRoute(
                      path: 'dev/sample-sheet',
                      builder: (context, state) => const SampleSheetScreen(),
                    ),
                    GoRoute(
                      path: 'dev/static-scan',
                      builder: (context, state) => const StaticScanScreen(),
                    ),
                  ],
                  GoRoute(
                    path: ':examSetId',
                    builder: (context, state) => QuestionListScreen(
                      examSetId: state.pathParameters['examSetId']!,
                      initialTab: state.uri.queryParameters['tab'] == 'results'
                          ? QuestionListScreen.resultsTab
                          : 0,
                    ),
                    routes: [
                      GoRoute(
                        path: 'compose',
                        builder: (context, state) => QuestionEditorScreen(
                          examSetId: state.pathParameters['examSetId']!,
                          initialIndex:
                              int.tryParse(
                                state.uri.queryParameters['q'] ?? '',
                              ) ??
                              0,
                          initialPart: SheetPart.values
                              .asNameMap()[state.uri.queryParameters['part']],
                        ),
                      ),
                      GoRoute(
                        path: 'pick',
                        builder: (context, state) => BankPickerScreen(
                          examSetId: state.pathParameters['examSetId']!,
                        ),
                      ),
                      GoRoute(
                        path: 'paste',
                        builder: (context, state) => PasteQuestionsScreen(
                          examSetId: state.pathParameters['examSetId']!,
                        ),
                      ),
                      GoRoute(
                        path: 'word',
                        builder: (context, state) => PasteQuestionsScreen(
                          examSetId: state.pathParameters['examSetId']!,
                          wordImport: true,
                        ),
                      ),
                      GoRoute(
                        path: 'export',
                        builder: (context, state) => ExportScreen(
                          examSetId: state.pathParameters['examSetId']!,
                          options: switch (state.extra) {
                            final ExportOptions o => o,
                            _ => null,
                          },
                        ),
                      ),
                      GoRoute(
                        path: 'variants/:code',
                        builder: (context, state) => VariantPreviewScreen(
                          examSetId: state.pathParameters['examSetId']!,
                          initialCode:
                              int.tryParse(state.pathParameters['code']!) ?? 0,
                        ),
                        routes: [
                          GoRoute(
                            path: 'pdf',
                            builder: (context, state) => ExamPdfScreen(
                              examSetId: state.pathParameters['examSetId']!,
                              code:
                                  int.tryParse(state.pathParameters['code']!) ??
                                  0,
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'results/:submissionId',
                        builder: (context, state) => ThreePartsGate(
                          examSetId: state.pathParameters['examSetId']!,
                          child: SheetReviewScreen(
                            examSetId: state.pathParameters['examSetId']!,
                            submissionId: state.pathParameters['submissionId']!,
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'sample-sheet',
                        builder: (context, state) => SampleSheetTryScreen(
                          examSetId: state.pathParameters['examSetId']!,
                        ),
                      ),
                      GoRoute(
                        path: 'answers',
                        builder: (context, state) => ThreePartsGate(
                          examSetId: state.pathParameters['examSetId']!,
                          answerFix: true,
                          child: AnswerFixScreen(
                            examSetId: state.pathParameters['examSetId']!,
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => ExamSetFormScreen(
                          examSetId: state.pathParameters['examSetId'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.questionBank,
                builder: (context, state) => const QuestionBankScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) =>
                        const BankQuestionEditorScreen(),
                  ),
                  GoRoute(
                    path: 'saved',
                    builder: (_, state) => QuestionBankScreen(
                      savedIds: state.extra as Set<String>?,
                    ),
                  ),
                  GoRoute(
                    path: ':bankQuestionId',
                    builder: (context, state) => BankQuestionEditorScreen(
                      bankQuestionId: state.pathParameters['bankQuestionId'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.grading,
                builder: (context, state) => const GradingHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'print-header',
                    builder: (context, state) => const PrintHeaderScreen(),
                  ),
                  GoRoute(
                    path: 'backup',
                    builder: (context, state) => const BackupScreen(),
                  ),
                  GoRoute(
                    path: 'tag-groups',
                    builder: (context, state) => const TagGroupsScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) => const TagGroupEditScreen(),
                      ),
                      GoRoute(
                        path: ':groupId',
                        builder: (context, state) => TagGroupEditScreen(
                          groupId: state.pathParameters['groupId'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// One router per [ProviderScope]; created once, never inside `build`.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter(
    onboarding: ref.read(showOnboardingAtStartProvider),
    devTools: ref.read(devToolsEnabledProvider),
  );
  ref.onDispose(router.dispose);
  return router;
});
