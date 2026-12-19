import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

import '../../app/theme.dart';
import '../../core/vision/aruco_isolate_service.dart';
import '../../core/vision/sheet_scan_service.dart';
import '../../l10n/app_localizations.dart';
import 'bubble_overlay_painter.dart';

/// Màn hình dev (US-05): chọn một ảnh phiếu từ thư viện, chấm trong isolate,
/// hiện ảnh đã nắn với vòng quanh ô đã tô, mã đề, SBD và từng câu.
class StaticScanScreen extends ConsumerStatefulWidget {
  const StaticScanScreen({super.key});

  @override
  ConsumerState<StaticScanScreen> createState() => _StaticScanScreenState();
}

class _StaticScanScreenState extends ConsumerState<StaticScanScreen> {
  ScanResult? _result;
  bool _isProcessing = false;
  bool _crashed = false;

  Future<void> _pickAndScan() async {
    final picker = ref.read(imageBytesPickerProvider);
    final scanner = ref.read(sheetScannerProvider);

    final Uint8List? bytes;
    try {
      bytes = await picker();
    } catch (_) {
      if (mounted) setState(() => _crashed = true);
      return;
    }
    if (bytes == null || !mounted) return;

    setState(() {
      _result = null;
      _isProcessing = true;
      _crashed = false;
    });
    try {
      final result = await scanner(bytes);
      if (!mounted) return;
      setState(() {
        _result = result;
        _isProcessing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _crashed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = theme.extension<BodeColorTokens>() ?? BodeColorTokens.light;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.staticScanTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                key: const Key('staticScanPick'),
                onPressed: _isProcessing ? null : _pickAndScan,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.staticScanPickImage),
              ),
              const SizedBox(height: 16),
              Expanded(child: _buildBody(l10n, theme, tokens)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    AppLocalizations l10n,
    ThemeData theme,
    BodeColorTokens tokens,
  ) {
    if (_isProcessing) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n.staticScanProcessing, style: theme.textTheme.bodyMedium),
          ],
        ),
      );
    }
    if (_crashed) {
      return _MessageCard(
        icon: Icons.error_outline,
        color: tokens.wrong,
        background: tokens.wrongTint,
        message: l10n.staticScanCrashed,
      );
    }
    return switch (_result) {
      null => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.staticScanEmptyHint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: tokens.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
      final ScanFailure failure => _MessageCard(
        icon: Icons.error_outline,
        color: tokens.wrong,
        background: tokens.wrongTint,
        message: _failureMessage(l10n, failure),
        detail: l10n.staticScanErrorCode(failure.error.code),
      ),
      final ScanSuccess success => _SuccessView(result: success),
    };
  }
}

String _failureMessage(AppLocalizations l10n, ScanFailure failure) {
  switch (failure.error) {
    case ScanErrorCode.markerNotFound:
      final layout = layoutFor(questionCount: SheetV1.minQuestions);
      final corners = [
        for (final spec in layout.markers)
          if (failure.missingMarkerIds.contains(spec.id))
            switch (spec.corner) {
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
    // Màn dev chấm không theo bộ đề; các mã này chỉ có ở pipeline US-24.
    case ScanErrorCode.wrongExamSet:
      return l10n.scanRejectWrongExamSetUnknown;
    case ScanErrorCode.variantNotFound:
      return l10n.scanRejectVariantNotFound;
    case ScanErrorCode.questionCountMismatch:
      return l10n.scanRejectQuestionCountMismatch;
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.icon,
    required this.color,
    required this.background,
    required this.message,
    this.detail,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String message;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Card(
        color: background,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(color: color),
                textAlign: TextAlign.center,
              ),
              if (detail != null) ...[
                const SizedBox(height: 8),
                Text(detail!, style: theme.textTheme.labelSmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.result});

  final ScanSuccess result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = theme.extension<BodeColorTokens>() ?? BodeColorTokens.light;
    final image = result.warpedImage;
    final studentId = switch (result.studentId.status) {
      DigitFieldStatus.complete => l10n.staticScanStudentId(
        result.studentId.value!,
      ),
      DigitFieldStatus.empty => l10n.staticScanStudentIdEmpty,
      DigitFieldStatus.needsReview => l10n.staticScanStudentIdReview,
    };

    return ListView(
      key: const Key('staticScanResult'),
      children: [
        if (image != null)
          AspectRatio(
            aspectRatio: result.warpedWidth / result.warpedHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(image, fit: BoxFit.fill),
                CustomPaint(
                  painter: BubbleOverlayPainter(
                    bubbles: result.bubbles,
                    pxPerMm: result.pxPerMm,
                    imageWidth: result.warpedWidth,
                    imageHeight: result.warpedHeight,
                    filledColor: tokens.correct,
                    uncertainColor: tokens.review,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        if (result.needsReview)
          Card(
            color: tokens.reviewTint,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                l10n.staticScanNeedsReview,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: tokens.review,
                ),
              ),
            ),
          ),
        Text(
          result.variantCodeSource == VariantCodeSource.qr
              ? l10n.staticScanVariantFromQr(result.variantCode)
              : l10n.staticScanVariantFromGrid(result.variantCode),
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(studentId, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          l10n.staticScanElapsed(
            result.elapsedMs,
            result.threshold.threshold.toStringAsFixed(2),
          ),
          style: theme.textTheme.bodySmall?.copyWith(color: tokens.textMuted),
        ),
        const SizedBox(height: 8),
        for (final q in result.questions) _QuestionTile(reading: q),
      ],
    );
  }
}

class _QuestionTile extends StatelessWidget {
  const _QuestionTile({required this.reading});

  final QuestionReading reading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = theme.extension<BodeColorTokens>() ?? BodeColorTokens.light;
    final (label, color) = switch (reading.status) {
      MarkStatus.marked => (reading.choiceLetter!, tokens.correct),
      MarkStatus.blank => (l10n.staticScanBlank, tokens.textMuted),
      MarkStatus.multiple => (l10n.staticScanMultiple, tokens.wrong),
      MarkStatus.needsReview => (l10n.staticScanReview, tokens.review),
    };
    final fills = [
      for (final (i, f) in reading.fills.indexed)
        '${AnswerBubble.choiceLetters[i]} ${f.toStringAsFixed(2)}',
    ].join(' · ');
    return ListTile(
      key: Key('staticScanQuestion${reading.question}'),
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.staticScanQuestion(reading.question)),
      subtitle: Text(fills),
      trailing: Text(
        label,
        style: theme.textTheme.titleMedium?.copyWith(color: color),
      ),
    );
  }
}
