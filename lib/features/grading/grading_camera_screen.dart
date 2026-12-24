import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

import '../../app/theme.dart';
import '../../core/camera/scan_camera.dart';
import '../../core/feedback/grading_feedback.dart';
import '../../core/vision/live_frame_analyzer.dart';
import '../../core/vision/sheet_scan_service.dart';
import '../../data/providers.dart';
import '../../domain/exam_set.dart';
import '../../domain/grading.dart';
import '../../domain/grading_feedback_settings.dart';
import '../../domain/scoring.dart';
import '../../domain/student_code_conflicts.dart';
import '../../domain/submission.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/confirm_dialog.dart';
import 'gallery_grading_screen.dart';
import 'live_scan_session.dart';
import 'scan_guide_overlay.dart';
import 'scan_target.dart';
import 'submission_recorder.dart';

/// Camera chấm bài (C02, US-23): xem trước toàn màn hình, khung hướng dẫn
/// tỉ lệ A4 có 4 góc đổi màu khi thấy marker, dòng trạng thái, đèn flash,
/// bộ đếm bài đã chấm. Tự chụp khi phiếu giữ yên; màn hình luôn sáng.
class GradingCameraScreen extends ConsumerStatefulWidget {
  const GradingCameraScreen({super.key, required this.examSetId});

  final String examSetId;

  @override
  ConsumerState<GradingCameraScreen> createState() =>
      _GradingCameraScreenState();
}

class _GradingCameraScreenState extends ConsumerState<GradingCameraScreen> {
  late final LiveScanSession _session;
  late final AppLifecycleListener _lifecycle;
  bool _hidden = false;

  /// Màn chấm ảnh thư viện đang mở phía trên: không mở lại camera.
  bool _galleryOpen = false;

  /// Câu hỏi trùng SBD đang hiện (US-53); mỗi câu hỏi chỉ hiện một lần.
  StudentCodeConflict? _asked;

  @override
  void initState() {
    super.initState();
    final scanner = ref.read(examSetScannerProvider);
    final loadTarget = ref.read(scanTargetLoaderProvider);
    // Nạp lại bộ đề mỗi lần chụp: mã đề thêm hoặc xoá giữa phiên vẫn đúng.
    Future<ScanResult> onCapture(Uint8List jpeg) async =>
        scanner(await loadTarget(widget.examSetId), jpeg);
    final record = ref.read(recordSheetProvider);
    final feedback = ref.read(gradingFeedbackProvider);
    // Lưu xong mới báo và hiện thẻ kết quả (US-25-AC2); phiếu đọc lại trong
    // 3 giây không lưu, không kêu (US-25-AC3).
    Future<CaptureOutcome> onRead(ScanSuccess read) async {
      final outcome = await record(widget.examSetId, read);
      if (outcome is CaptureGraded) {
        final settings =
            ref.read(gradingFeedbackSettingsProvider).value ??
            const GradingFeedbackSettings();
        unawaited(
          feedback
              .play(
                sound: settings.sound,
                vibration: settings.vibration,
                needsReview: outcome.needsReview,
              )
              .catchError((Object _) {}),
        );
      }
      return outcome;
    }

    // Trùng SBD dùng chung quy tắc và kho với chấm ảnh thư viện (US-30).
    final store = ref.read(galleryBatchStoreProvider);
    Future<StudentCodeConflict?> findConflict(Submission saved) async {
      if (saved.studentCode == null) return null;
      return findStudentCodeConflicts(
        all: await store.load(widget.examSetId),
        batchIds: [saved.id],
      ).firstOrNull;
    }

    _session = LiveScanSession(
      cameraFactory: ref.read(scanCameraFactoryProvider),
      analyzerFactory: ref.read(liveFrameAnalyzerFactoryProvider),
      permission: ref.read(cameraPermissionProvider),
      screenAwake: ref.read(screenAwakeProvider),
      onCapture: onCapture,
      onRead: onRead,
      findConflict: findConflict,
      deleteSubmissions: store.delete,
      clock: ref.read(liveScanClockProvider),
      autoAdvance: () =>
          ref.read(gradingFeedbackSettingsProvider).value?.autoAdvance ?? true,
    )..addListener(_onSessionChange);
    // Camera chỉ giữ khi màn hình đang hiện: ra nền thì trả camera và tắt
    // giữ sáng (hộp thoại xin quyền chỉ làm app "inactive", không ẩn).
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _hidden = true;
        unawaited(_session.stop());
      },
      onShow: () {
        if (!_hidden) return;
        _hidden = false;
        if (_galleryOpen) return;
        if (_session.view.phase == LiveScanPhase.denied) {
          unawaited(_session.retryAfterSettings());
        } else {
          unawaited(_session.start());
        }
      },
    );
    unawaited(_session.start());
  }

  void _onSessionChange() {
    final conflict = _session.view.conflict;
    if (conflict == null || identical(conflict, _asked)) return;
    _asked = conflict;
    unawaited(_askDuplicate(conflict));
  }

  /// DS-06 cho phiếu vừa chấm (US-53); đóng hộp thoại là "Lưu cả hai".
  Future<void> _askDuplicate(StudentCodeConflict conflict) async {
    final choice = await showDialog<DuplicateStudentChoice>(
      context: context,
      builder: (context) => DuplicateStudentsDialog.camera(conflict: conflict),
    );
    if (!mounted) return;
    await _session.resolveConflict(choice ?? DuplicateStudentChoice.keepBoth);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _session.dispose();
    super.dispose();
  }

  Future<void> _requestClose() async {
    if (_session.view.phase != LiveScanPhase.scanning) {
      if (mounted) context.pop();
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final saved =
        ref.read(examSetSubmissionCountProvider(widget.examSetId)).value ?? 0;
    final stop = await showConfirmDialog(
      context,
      title: l10n.scanStopTitle,
      message: l10n.scanStopMessage(saved),
      confirmLabel: l10n.scanStopConfirm,
      cancelLabel: l10n.scanStopCancel,
      icon: Icons.photo_camera_outlined,
    );
    if (stop && mounted) context.pop();
  }

  /// Nút thư viện ảnh (US-30): trả camera trong lúc chấm ảnh, mở lại khi
  /// quay về màn camera.
  Future<void> _gradeFromGallery() async {
    if (_hidden || _galleryOpen) return;
    _galleryOpen = true;
    var opened = false;
    try {
      await gradeFromGallery(
        context,
        ref,
        widget.examSetId,
        beforeOpen: () {
          opened = true;
          return _session.stop();
        },
      );
    } finally {
      _galleryOpen = false;
    }
    if (opened && mounted && !_hidden) await _session.start();
  }

  @override
  Widget build(BuildContext context) {
    // Nạp sẵn cài đặt âm báo và rung để báo ngay khi chấm xong.
    ref.watch(gradingFeedbackSettingsProvider);
    return Theme(
      data: buildBodeTheme(brightness: Brightness.dark),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_requestClose());
        },
        child: ListenableBuilder(
          listenable: _session,
          builder: (context, _) => _CameraLayout(
            examSetId: widget.examSetId,
            session: _session,
            onClose: _requestClose,
            onGallery: _gradeFromGallery,
          ),
        ),
      ),
    );
  }
}

/// Lý do bộ chấm từ chối ảnh, cho giáo viên. [foreignTitle] là tên bộ đề
/// của phiếu khi lỗi là [ScanErrorCode.wrongExamSet] và bộ đề đó có trên máy.
String scanFailureMessage(
  AppLocalizations l10n,
  ScanFailure failure, {
  String? foreignTitle,
}) {
  switch (failure.error) {
    case ScanErrorCode.markerNotFound:
      final base = layoutFor(questionCount: SheetV1.maxQuestions);
      final corners = [
        for (final m in base.markers)
          if (failure.missingMarkerIds.contains(m.id))
            switch (m.corner) {
              MarkerCorner.topLeft => l10n.staticScanCornerTopLeft,
              MarkerCorner.topRight => l10n.staticScanCornerTopRight,
              MarkerCorner.bottomRight => l10n.staticScanCornerBottomRight,
              MarkerCorner.bottomLeft => l10n.staticScanCornerBottomLeft,
            },
      ];
      return l10n.staticScanMarkerNotFound(corners.join(', '));
    case ScanErrorCode.qrInvalid:
      return l10n.staticScanQrInvalid;
    case ScanErrorCode.layoutUnknown:
      return l10n.staticScanLayoutUnknown;
    case ScanErrorCode.imageTooBlurry:
      return l10n.staticScanImageTooBlurry;
    case ScanErrorCode.imageUnreadable:
      return l10n.staticScanImageUnreadable;
    case ScanErrorCode.wrongExamSet:
      return foreignTitle == null
          ? l10n.scanRejectWrongExamSetUnknown
          : l10n.scanRejectWrongExamSet(foreignTitle);
    case ScanErrorCode.variantNotFound:
      return l10n.scanRejectVariantNotFound;
    case ScanErrorCode.questionCountMismatch:
      return l10n.scanRejectQuestionCountMismatch;
  }
}

/// Dòng kết quả của phiếu đọc được: mã đề, kèm ghi chú khi mã đề đọc từ lưới
/// tô vì QR không đọc được.
String scanReadMessage(AppLocalizations l10n, ScanSuccess result) => [
  l10n.scanResultRead(result.variantCode),
  if (result.payload == null &&
      result.variantCodeSource == VariantCodeSource.grid)
    l10n.scanNoteVariantFromGrid,
].join(' · ');

class _CameraLayout extends ConsumerWidget {
  const _CameraLayout({
    required this.examSetId,
    required this.session,
    required this.onClose,
    required this.onGallery,
  });

  final String examSetId;
  final LiveScanSession session;
  final VoidCallback onClose;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    final view = session.view;
    final summary = ref.watch(gradableExamSetProvider(examSetId)).value;
    final graded = ref.watch(examSetSubmissionCountProvider(examSetId)).value;

    final body = switch (view.phase) {
      LiveScanPhase.denied => _Explanation(
        icon: Icons.no_photography_outlined,
        title: l10n.scanPermissionTitle,
        message: l10n.scanPermissionMessage,
        primaryLabel: l10n.scanOpenSettings,
        onPrimary: session.openSettings,
        secondaryLabel: l10n.scanPermissionLater,
        onSecondary: () => context.pop(),
      ),
      LiveScanPhase.unavailable => _Explanation(
        icon: Icons.videocam_off_outlined,
        title: l10n.scanUnavailableTitle,
        message: l10n.scanUnavailableMessage,
        primaryLabel: l10n.scanRetry,
        onPrimary: session.start,
      ),
      LiveScanPhase.starting || LiveScanPhase.scanning => _Viewfinder(
        session: session,
        graded: graded ?? 0,
      ),
    };

    return Scaffold(
      backgroundColor: tokens.cameraBackground,
      body: Column(
        children: [
          _TopBar(
            summary: summary,
            torchOn: view.torchOn,
            showTorch: view.phase == LiveScanPhase.scanning,
            onClose: onClose,
            onTorch: session.toggleTorch,
            onGallery: onGallery,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.summary,
    required this.torchOn,
    required this.showTorch,
    required this.onClose,
    required this.onTorch,
    required this.onGallery,
  });

  final ExamSetSummary? summary;
  final bool torchOn;
  final bool showTorch;
  final VoidCallback onClose;
  final VoidCallback onTorch;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final set = summary;
    return ColoredBox(
      color: tokens.cameraBackground,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: spacing.appBar,
          child: Row(
            children: [
              SizedBox(width: spacing.xxs),
              IconButton(
                tooltip: l10n.scanClose,
                onPressed: onClose,
                icon: const Icon(Icons.close),
              ),
              SizedBox(width: spacing.xxs),
              Expanded(
                child: set == null
                    ? const SizedBox.shrink()
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            set.examSet.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            l10n.scanSubtitle(
                              set.variantTotal,
                              set.questionTotal,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
              ),
              IconButton(
                key: const Key('scanFromGallery'),
                tooltip: l10n.scanFromGallery,
                onPressed: onGallery,
                icon: const Icon(Icons.photo_library_outlined),
              ),
              if (showTorch)
                IconButton(
                  key: const Key('scanTorchTop'),
                  tooltip: torchOn ? l10n.scanTorchOff : l10n.scanTorchOn,
                  onPressed: onTorch,
                  isSelected: torchOn,
                  icon: const Icon(Icons.flash_off_outlined),
                  selectedIcon: const Icon(Icons.flash_on),
                ),
              SizedBox(width: spacing.xxs),
            ],
          ),
        ),
      ),
    );
  }
}

class _Viewfinder extends StatelessWidget {
  const _Viewfinder({required this.session, required this.graded});

  final LiveScanSession session;
  final int graded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final view = session.view;
    final camera = session.camera;
    final scanning = view.phase == LiveScanPhase.scanning;
    final shown = switch (view.lastCapture) {
      final CaptureGraded g when view.showResult && scanning => g,
      _ => null,
    };

    final layout = Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (camera != null) ClipRect(child: camera.buildPreview()),
              if (scanning) ScanGuideOverlay(found: view.tracking.foundCorners),
              if (scanning)
                Positioned(
                  left: spacing.md,
                  right: spacing.md,
                  bottom: spacing.md,
                  child: Center(
                    child: _StatusPill(
                      view: view,
                      onTorch: session.toggleTorch,
                    ),
                  ),
                ),
              if (view.captureCount > 0)
                IgnorePointer(
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(view.captureCount),
                    tween: Tween(begin: 0.85, end: 0),
                    duration: const Duration(milliseconds: 300),
                    builder: (context, opacity, _) => ColoredBox(
                      color: tokens.surface.withValues(alpha: opacity),
                    ),
                  ),
                ),
            ],
          ),
        ),
        ColoredBox(
          color: tokens.cameraBackground,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.lg,
                spacing.md,
                spacing.lg,
                spacing.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Chip(
                    key: const Key('scanGradedCount'),
                    avatar: const Icon(Icons.check_circle_outline),
                    label: Text(l10n.scanGradedCount(graded)),
                  ),
                  SizedBox(height: spacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Chỗ của "Danh sách bài đã chấm" (US-26).
                      SizedBox.square(dimension: spacing.buttonHeightLarge),
                      _ShutterButton(
                        enabled: scanning && !view.capturing,
                        onPressed: session.captureNow,
                      ),
                      IconButton.filledTonal(
                        key: const Key('scanTorchBottom'),
                        tooltip: view.torchOn
                            ? l10n.scanTorchOff
                            : l10n.scanTorchOn,
                        onPressed: scanning ? session.toggleTorch : null,
                        isSelected: view.torchOn,
                        iconSize: 26,
                        constraints: BoxConstraints.tight(
                          Size.square(spacing.buttonHeightLarge),
                        ),
                        icon: const Icon(Icons.flash_off_outlined),
                        selectedIcon: const Icon(Icons.flash_on),
                      ),
                    ],
                  ),
                  SizedBox(height: spacing.sm),
                  Text(
                    l10n.scanHint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
    if (shown == null) return layout;
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          Positioned.fill(child: layout),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight * 0.85,
              ),
              child: ResultCard(
                result: shown,
                onContinue: session.dismissResult,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Thẻ kết quả tức thì (C03, US-25): điểm lớn, số câu đúng, mã đề, SBD,
/// ô từng câu đúng/sai, dòng "Đã lưu". Viền cam và dòng cảnh báo khi bài
/// cần xem lại. Chỉ hiện sau khi bài đã lưu.
class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.result, required this.onContinue});

  final CaptureGraded result;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = buildBodeTheme(brightness: Brightness.light);
    return Theme(
      data: theme,
      child: Builder(builder: _buildCard),
    );
  }

  Widget _buildCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final grade = result.grade;
    final read = result.read;
    final review = result.needsReview;
    final studentCode = result.submission.studentCode;
    final score = formatScore(grade.score);
    final max = formatScore(grade.maxScore);
    final radius = Radius.circular(spacing.radiusSheet);
    return Material(
      key: const Key('scanResultCard'),
      color: tokens.surface,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: radius),
        side: review
            ? BorderSide(color: tokens.review, width: 3)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            spacing.lg,
            spacing.md,
            spacing.lg,
            spacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final badge = ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * 0.5,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Semantics(
                        label: l10n.scanResultScoreLabel(score, max),
                        excludeSemantics: true,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: tokens.accent,
                            borderRadius: BorderRadius.circular(
                              spacing.radiusCard,
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: spacing.md,
                              vertical: spacing.xs,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  score,
                                  key: const Key('scanResultScore'),
                                  style: theme.textTheme.displaySmall!.copyWith(
                                    color: tokens.onAccent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(width: spacing.xxs),
                                Text(
                                  l10n.scanResultMaxScore(max),
                                  style: theme.textTheme.titleMedium!.copyWith(
                                    color: tokens.onAccentTint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                  final info = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (result.studentName case final name?)
                        Text(name, style: theme.textTheme.titleMedium),
                      Text(
                        l10n.scanResultCorrect(
                          grade.correctCount,
                          grade.questionCount,
                        ),
                        style: theme.textTheme.titleMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: spacing.xxs),
                      Wrap(
                        spacing: spacing.xxs,
                        runSpacing: spacing.xxs,
                        children: [
                          _InfoChip(
                            text: l10n.scanResultVariant(read.variantCode),
                            color: tokens.primary,
                            background: tokens.primaryTint,
                          ),
                          _InfoChip(
                            text: studentCode == null
                                ? l10n.scanResultStudentUnread
                                : l10n.scanResultStudent(studentCode),
                            color: studentCode == null
                                ? tokens.review
                                : tokens.text,
                            background: studentCode == null
                                ? tokens.reviewTint
                                : tokens.background,
                          ),
                        ],
                      ),
                    ],
                  );
                  // Chữ lớn trên máy hẹp: điểm nằm trên, thông tin bên dưới.
                  final stacked =
                      MediaQuery.textScalerOf(context).scale(300) >
                      constraints.maxWidth;
                  return stacked
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            badge,
                            SizedBox(height: spacing.sm),
                            info,
                          ],
                        )
                      : Row(
                          children: [
                            badge,
                            SizedBox(width: spacing.md),
                            Expanded(child: info),
                          ],
                        );
                },
              ),
              SizedBox(height: spacing.md),
              _QuestionGrid(outcomes: grade.outcomes),
              SizedBox(height: spacing.sm),
              if (result.outsideRoster) Text(l10n.classOutside),
              if (review)
                _StatusLine(
                  key: const Key('scanResultReview'),
                  icon: Icons.error_outline,
                  color: tokens.review,
                  text: grade.reviewCount > 0
                      ? l10n.scanResultReviewCount(grade.reviewCount)
                      : l10n.scanResultReviewSheet,
                ),
              _StatusLine(
                icon: Icons.check_circle_outline,
                color: tokens.correct,
                text: l10n.scanResultSaved,
              ),
              SizedBox(height: spacing.md),
              FilledButton(
                key: const Key('scanResultContinue'),
                onPressed: onContinue,
                child: Text(l10n.scanResultContinue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.text,
    required this.color,
    required this.background,
  });

  final String text;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(spacing.radiusChip * 2),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.xs,
          vertical: spacing.xxs,
        ),
        child: Text(
          text,
          style: theme.textTheme.labelMedium!.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    super.key,
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.xxs / 2),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          SizedBox(width: spacing.xs),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium!.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ô từng câu, 10 ô một hàng: đúng/sai/bỏ trống/cần xem lại phân biệt bằng
/// biểu tượng và màu.
class _QuestionGrid extends StatelessWidget {
  const _QuestionGrid({required this.outcomes});

  final List<AnswerOutcome> outcomes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    const perRow = 10;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = spacing.xxs;
        final width = (constraints.maxWidth - gap * (perRow - 1)) / perRow;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < outcomes.length; i++)
              Semantics(
                label: switch (outcomes[i]) {
                  AnswerOutcome.correct => l10n.scanResultQuestionCorrect(
                    i + 1,
                  ),
                  AnswerOutcome.wrong => l10n.scanResultQuestionWrong(i + 1),
                  AnswerOutcome.blank => l10n.scanResultQuestionBlank(i + 1),
                  AnswerOutcome.needsReview => l10n.scanResultQuestionReview(
                    i + 1,
                  ),
                },
                excludeSemantics: true,
                child: Builder(
                  builder: (context) {
                    final (color, background, icon) = switch (outcomes[i]) {
                      AnswerOutcome.correct => (
                        tokens.correct,
                        tokens.correctTint,
                        Icons.check,
                      ),
                      AnswerOutcome.wrong => (
                        tokens.wrong,
                        tokens.wrongTint,
                        Icons.close,
                      ),
                      AnswerOutcome.blank => (
                        tokens.textMuted,
                        tokens.background,
                        Icons.remove,
                      ),
                      AnswerOutcome.needsReview => (
                        tokens.review,
                        tokens.reviewTint,
                        Icons.priority_high,
                      ),
                    };
                    return Container(
                      width: width,
                      height: 40,
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(spacing.radiusChip),
                      ),
                      padding: EdgeInsets.all(spacing.xxs / 2),
                      child: FittedBox(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${i + 1}',
                              style: theme.textTheme.labelSmall!.copyWith(
                                color: color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Icon(icon, size: 14, color: color),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Nút chụp tròn lớn: chụp ngay khi tự chụp chưa bắt được phiếu.
class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    return Semantics(
      button: true,
      enabled: enabled,
      label: l10n.scanManualCapture,
      child: SizedBox.square(
        dimension: 76,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: tokens.text, width: 3),
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Material(
              shape: const CircleBorder(),
              color: enabled ? tokens.text : tokens.textMuted,
              child: InkWell(
                key: const Key('scanShutter'),
                customBorder: const CircleBorder(),
                onTap: enabled ? onPressed : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends ConsumerWidget {
  const _StatusPill({required this.view, required this.onTorch});

  final LiveScanView view;
  final VoidCallback onTorch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final status = view.tracking.status;
    final (icon, text) = view.capturing
        ? (Icons.hourglass_top, l10n.scanStatusCapturing)
        : switch (status) {
            LiveScanStatus.noSheet => (Icons.crop_free, l10n.scanStatusNoSheet),
            LiveScanStatus.partialSheet => (
              Icons.crop_free,
              l10n.scanStatusPartial,
            ),
            LiveScanStatus.tooFar => (Icons.zoom_in, l10n.scanStatusTooFar),
            LiveScanStatus.tooDark => (
              Icons.light_mode_outlined,
              l10n.scanStatusTooDark,
            ),
            LiveScanStatus.blurry => (Icons.blur_on, l10n.scanStatusBlurry),
            LiveScanStatus.shaking || LiveScanStatus.steadying => (
              Icons.back_hand_outlined,
              l10n.scanStatusHoldStill,
            ),
            LiveScanStatus.awaitingNextSheet => (
              Icons.check_circle_outline,
              l10n.scanStatusNextSheet,
            ),
          };
    final outcome = view.lastCapture;
    final foreignTitle = switch (outcome) {
      CaptureRejected(failure: ScanFailure(:final foreignShortId?)) =>
        ref.watch(examSetTitleByShortIdProvider(foreignShortId)).value,
      _ => null,
    };
    final result =
        !view.capturing &&
            status == LiveScanStatus.awaitingNextSheet &&
            outcome != null
        ? switch (outcome) {
            CaptureRead(:final result) => (
              Icons.check_circle_outline,
              tokens.correct,
              scanReadMessage(l10n, result),
            ),
            CaptureGraded(:final read, :final needsReview) => (
              needsReview ? Icons.error_outline : Icons.check_circle_outline,
              needsReview ? tokens.review : tokens.correct,
              scanReadMessage(l10n, read),
            ),
            CapturePending(:final blank) => (
              Icons.error_outline,
              tokens.review,
              [
                l10n.resultsStatusReview,
                blank ? l10n.blankMissing : l10n.blankInvalid,
              ].join(' · '),
            ),
            CaptureRepeated() => (
              Icons.check_circle_outline,
              tokens.correct,
              l10n.scanResultRepeated,
            ),
            CaptureRejected(:final failure) => (
              Icons.error_outline,
              tokens.review,
              scanFailureMessage(l10n, failure, foreignTitle: foreignTitle),
            ),
            CaptureFailed() => (
              Icons.error_outline,
              tokens.review,
              l10n.scanCaptureFailed,
            ),
            CaptureUnsupported() => (
              Icons.error_outline,
              tokens.review,
              l10n.threePartsNotGraded,
            ),
          }
        : null;
    final offerTorch =
        !view.capturing && status == LiveScanStatus.tooDark && !view.torchOn;
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        key: const Key('scanStatus'),
        decoration: BoxDecoration(
          color: tokens.cameraBackground.withValues(alpha: 0.82),
          borderRadius: BorderRadius.circular(spacing.radiusSheet),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.md,
            vertical: offerTorch ? spacing.xxs : spacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                result?.$1 ?? icon,
                size: 20,
                color: result?.$2 ?? tokens.text,
              ),
              SizedBox(width: spacing.xs),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (result != null)
                      Text(
                        result.$3,
                        key: const Key('scanCaptureResult'),
                        style: theme.textTheme.bodyMedium,
                      ),
                    Text(text, style: theme.textTheme.titleSmall),
                  ],
                ),
              ),
              if (offerTorch) ...[
                SizedBox(width: spacing.xs),
                TextButton(
                  key: const Key('scanStatusTorch'),
                  onPressed: onTorch,
                  child: Text(l10n.scanTorchShort),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation({
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final secondary = secondaryLabel;
    return SafeArea(
      top: false,
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: tokens.review),
              SizedBox(height: spacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              SizedBox(height: spacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              SizedBox(height: spacing.lg),
              FilledButton(onPressed: onPrimary, child: Text(primaryLabel)),
              if (secondary != null) ...[
                SizedBox(height: spacing.xs),
                TextButton(onPressed: onSecondary, child: Text(secondary)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
