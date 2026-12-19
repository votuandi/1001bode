import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

import '../../app/theme.dart';
import '../../core/camera/scan_camera.dart';
import '../../core/vision/live_frame_analyzer.dart';
import '../../core/vision/sheet_scan_service.dart';
import '../../data/providers.dart';
import '../../domain/exam_set.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/confirm_dialog.dart';
import 'live_scan_session.dart';
import 'scan_guide_overlay.dart';
import 'scan_target.dart';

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

  @override
  void initState() {
    super.initState();
    final scanner = ref.read(examSetScannerProvider);
    final loadTarget = ref.read(scanTargetLoaderProvider);
    // Nạp lại bộ đề mỗi lần chụp: mã đề thêm hoặc xoá giữa phiên vẫn đúng.
    Future<ScanResult> onCapture(Uint8List jpeg) async =>
        scanner(await loadTarget(widget.examSetId), jpeg);
    _session = LiveScanSession(
      cameraFactory: ref.read(scanCameraFactoryProvider),
      analyzerFactory: ref.read(liveFrameAnalyzerFactoryProvider),
      permission: ref.read(cameraPermissionProvider),
      screenAwake: ref.read(screenAwakeProvider),
      onCapture: onCapture,
      clock: ref.read(liveScanClockProvider),
    );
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
        if (_session.view.phase == LiveScanPhase.denied) {
          unawaited(_session.retryAfterSettings());
        } else {
          unawaited(_session.start());
        }
      },
    );
    unawaited(_session.start());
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

  @override
  Widget build(BuildContext context) {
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
  if (result.variantCodeSource == VariantCodeSource.grid)
    l10n.scanNoteVariantFromGrid,
].join(' · ');

class _CameraLayout extends ConsumerWidget {
  const _CameraLayout({
    required this.examSetId,
    required this.session,
    required this.onClose,
  });

  final String examSetId;
  final LiveScanSession session;
  final VoidCallback onClose;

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
  });

  final ExamSetSummary? summary;
  final bool torchOn;
  final bool showTorch;
  final VoidCallback onClose;
  final VoidCallback onTorch;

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

    return Column(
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
