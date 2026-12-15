import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

import '../../app/theme.dart';
import '../../core/vision/aruco_isolate_service.dart';
import '../../l10n/app_localizations.dart';
import 'marker_overlay_painter.dart';

/// Debug-only screen to verify OpenCV ArUco marker detection on gallery images.
class OpenCvCheckScreen extends ConsumerStatefulWidget {
  const OpenCvCheckScreen({super.key});

  @override
  ConsumerState<OpenCvCheckScreen> createState() => _OpenCvCheckScreenState();
}

class _OpenCvCheckScreenState extends ConsumerState<OpenCvCheckScreen> {
  Uint8List? _imageBytes;
  ArucoDetectionResult? _result;
  bool _isProcessing = false;
  bool _hasError = false;

  Future<void> _pickAndDetect() async {
    final picker = ref.read(imageBytesPickerProvider);
    final detector = ref.read(arucoDetectorProvider);

    final bytes = await picker();
    if (bytes == null || !mounted) return;

    setState(() {
      _imageBytes = bytes;
      _result = null;
      _isProcessing = true;
      _hasError = false;
    });

    try {
      final result = await detector(bytes);
      if (!mounted) return;
      setState(() {
        _result = result;
        _isProcessing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = theme.extension<BodeColorTokens>() ?? BodeColorTokens.light;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.opencvCheckTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                onPressed: _isProcessing ? null : _pickAndDetect,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.opencvPickImage),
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
            Text(
              l10n.opencvProcessing,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (_hasError) {
      return Center(
        child: Card(
          color: tokens.wrongTint,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, color: tokens.wrong),
                const SizedBox(height: 8),
                Text(
                  l10n.opencvProcessError,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tokens.wrong,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final bytes = _imageBytes;
    final result = _result;
    if (bytes == null || result == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.qr_code_scanner, size: 48, color: tokens.textMuted),
              const SizedBox(height: 12),
              Text(
                l10n.opencvEmptyHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: tokens.textMuted,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final markerIds = result.markers.map((m) => m.id).toList()..sort();
    final hasMarkers = markerIds.isNotEmpty;
    final aspectRatio = result.imageHeight > 0
        ? result.imageWidth / result.imageHeight
        : 1.0;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(bytes, fit: BoxFit.fill),
                  CustomPaint(
                    painter: MarkerOverlayPainter(
                      markers: result.markers,
                      imageWidth: result.imageWidth,
                      imageHeight: result.imageHeight,
                      borderColor: tokens.correct,
                      labelBackgroundColor: tokens.correct,
                      labelTextStyle:
                          theme.textTheme.labelSmall?.copyWith(
                            color: tokens.surface,
                          ) ??
                          TextStyle(color: tokens.surface),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: hasMarkers ? tokens.correctTint : tokens.reviewTint,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                hasMarkers
                    ? l10n.opencvMarkersDetected(
                        markerIds.length,
                        markerIds.join(', '),
                      )
                    : l10n.opencvNoMarkersFound,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: hasMarkers ? tokens.correct : tokens.review,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.opencvStatsSummary(
              result.elapsedMs,
              result.imageWidth,
              result.imageHeight,
            ),
            style: theme.textTheme.bodySmall?.copyWith(color: tokens.textMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
