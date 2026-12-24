import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/pdf/exam_package_pdf.dart';
import '../../../core/pdf/exam_paper_pdf.dart' show PassageTooLong;
import '../../../l10n/app_localizations.dart';
import '../../../ui/app_button.dart';
import '../../../ui/app_card.dart';
import '../../../ui/empty_state.dart';
import '../sample_sheet_providers.dart';
import '../exam_paper_data.dart';
import 'export_options.dart';
import 'pdf_exporter.dart';

/// "Xuất PDF" (S13, US-21): builds the package picked in S12 with its
/// progress ("Đang tạo 4/6 mã…"), then lists the files with "In ngay",
/// "Chia sẻ" and "Lưu vào máy". The files are removed from the cache when
/// the screen closes.
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({
    super.key,
    required this.examSetId,
    required this.options,
  });

  final String examSetId;

  /// What S12 picked; null when the route was opened without it (the
  /// screen then shows its error state).
  final ExportOptions? options;

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  (int, int) _progress = (0, 0);
  List<SavedPdf>? _files;
  var _passageTooLong = false;
  var _threeParts = false;
  var _failed = false;
  var _busy = false;
  late final ExportFileStore _store;

  @override
  void initState() {
    super.initState();
    // Kept for dispose, where ref may no longer be read.
    _store = ref.read(exportFileStoreProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_run()));
  }

  @override
  void dispose() {
    unawaited(_store.clear().catchError((Object _) {}));
    super.dispose();
  }

  Future<void> _run() async {
    final l10n = AppLocalizations.of(context)!;
    final options = widget.options;
    if (options == null) {
      setState(() => _failed = true);
      return;
    }
    setState(() {
      _failed = false;
      _files = null;
      _progress = (0, options.codes.length);
    });
    try {
      final files = await ref
          .read(pdfExporterProvider)
          .export(
            widget.examSetId,
            options,
            l10n,
            onProgress: (done, total) {
              if (mounted) setState(() => _progress = (done, total));
            },
          );
      if (mounted) setState(() => _files = files);
    } catch (error) {
      _passageTooLong = error is PassageTooLong;
      _threeParts = error is ThreePartPrintingUnsupported;
      // Nothing of the exam goes to a log (AGENTS.md rule 7).
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _act(Future<void> Function(PdfFileActions a) action) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      await action(ref.read(pdfFileActionsProvider));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportActionFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final files = _files;
    final Widget body;
    if (_failed) {
      body = SafeArea(
        child: EmptyState(
          key: const Key('exportError'),
          icon: Icons.error_outline,
          title: _threeParts
              ? l10n.threePartsNotPrintedTitle
              : l10n.exportFailed,
          message: _threeParts
              ? l10n.threePartsNotYetMessage
              : _passageTooLong
              ? l10n.passageTooLong
              : l10n.examPdfFailedMessage,
          action: widget.options == null || _threeParts
              ? null
              : AppButton(
                  key: const Key('exportRetry'),
                  label: l10n.exportRetry,
                  icon: Icons.refresh,
                  onPressed: () => unawaited(_run()),
                ),
        ),
      );
    } else if (files == null) {
      body = _Building(progress: _progress);
    } else {
      body = _Done(
        files: files,
        options: widget.options!,
        busy: _busy,
        onOpen: (f) => unawaited(_open(f)),
        onPrint: () => _act(
          (a) => a.print([
            for (final f in files)
              if (f.forStudents) f,
          ]),
        ),
        onShare: () => _act((a) => a.share(files)),
        onSave: () => _act((a) async {
          final messenger = ScaffoldMessenger.of(context);
          if (await a.save(files)) {
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.exportSaved(files.length))),
            );
          }
        }),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.exportScreenTitle)),
      body: body,
    );
  }

  Future<void> _open(SavedPdf file) async {
    final bytes = await file.read();
    if (!mounted) return;
    final preview = ref.read(pdfPreviewBuilderProvider);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(file.fileName)),
          body: KeyedSubtree(
            key: const Key('exportFilePreview'),
            child: preview(bytes),
          ),
        ),
      ),
    );
  }
}

class _Building extends StatelessWidget {
  const _Building({required this.progress});

  final (int, int) progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final (done, total) = progress;
    final building = total > 0 && done < total;
    return Center(
      key: const Key('exportBuilding'),
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: building ? done / total : null),
            SizedBox(height: spacing.sm),
            Text(
              building
                  ? l10n.exportBuilding(done + 1, total)
                  : l10n.exportSaving,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({
    required this.files,
    required this.options,
    required this.busy,
    required this.onOpen,
    required this.onPrint,
    required this.onShare,
    required this.onSave,
  });

  final List<SavedPdf> files;
  final ExportOptions options;
  final bool busy;
  final void Function(SavedPdf) onOpen;
  final VoidCallback onPrint;
  final VoidCallback onShare;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final codes = options.codes.length;
    return SafeArea(
      key: const Key('exportDone'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(spacing.screenPaddingX),
              children: [
                SizedBox(height: spacing.md),
                Center(
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: tokens.correctTint,
                    foregroundColor: tokens.correct,
                    child: const Icon(Icons.check, size: 36),
                  ),
                ),
                SizedBox(height: spacing.sm),
                Text(
                  l10n.exportDoneTitle(files.length),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                SizedBox(height: spacing.xxs),
                Text(
                  switch (options.kind) {
                    ExamPackageKind.perVariant => l10n.exportSummaryPerVariant(
                      codes,
                    ),
                    ExamPackageKind.combined when options.interleave =>
                      l10n.exportSummaryCombinedInterleaved(
                        codes,
                        options.copies,
                      ),
                    ExamPackageKind.combined => l10n.exportSummaryCombined(
                      codes,
                      options.copies,
                    ),
                    ExamPackageKind.shared =>
                      '${l10n.blankMenu} · ${l10n.blankCopies} ${options.copies}',
                    ExamPackageKind.sheetsOnly => l10n.exportSummarySheets(
                      codes,
                    ),
                  },
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tokens.textMuted,
                  ),
                ),
                SizedBox(height: spacing.md),
                for (final f in files) ...[
                  _FileCard(file: f, onOpen: () => onOpen(f)),
                  SizedBox(height: spacing.sm),
                ],
                DecoratedBox(
                  key: const Key('exportPrintNote'),
                  decoration: BoxDecoration(
                    color: tokens.accentTint,
                    borderRadius: BorderRadius.circular(spacing.radiusCard),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(spacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.print_outlined, color: tokens.onAccentTint),
                        SizedBox(width: spacing.xs),
                        Expanded(
                          child: Text(
                            l10n.exportPrintNote,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.screenPaddingX,
              0,
              spacing.screenPaddingX,
              spacing.screenPaddingX,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  key: const Key('exportPrint'),
                  label: l10n.exportPrint,
                  icon: Icons.print_outlined,
                  expand: true,
                  onPressed: busy ? null : onPrint,
                ),
                SizedBox(height: spacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        key: const Key('exportShare'),
                        label: l10n.exportShare,
                        icon: Icons.share_outlined,
                        variant: AppButtonVariant.secondary,
                        expand: true,
                        onPressed: busy ? null : onShare,
                      ),
                    ),
                    SizedBox(width: spacing.sm),
                    Expanded(
                      child: AppButton(
                        key: const Key('exportSave'),
                        label: l10n.exportSave,
                        icon: Icons.download,
                        variant: AppButtonVariant.secondary,
                        expand: true,
                        onPressed: busy ? null : onSave,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FileCard extends StatelessWidget {
  const _FileCard({required this.file, required this.onOpen});

  final SavedPdf file;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final size = fileSizeLabel(l10n, file.sizeBytes);
    final details = switch (file.kind) {
      ExportedPdfKind.answerKey => l10n.exportFileAnswerKey(
        file.pageCount,
        file.codes.length,
      ),
      ExportedPdfKind.combined => l10n.exportFileCombined(
        file.copies * file.codes.length,
        file.pageCount,
        size,
      ),
      _ => l10n.exportFilePages(file.pageCount, size),
    };
    return AppCard(
      key: ValueKey('exportFile-${file.fileName}'),
      padding: EdgeInsets.symmetric(
        horizontal: spacing.sm,
        vertical: spacing.sm,
      ),
      child: Row(
        children: [
          Container(
            width: spacing.touchMin,
            height: spacing.touchMin,
            decoration: BoxDecoration(
              color: tokens.wrongTint,
              borderRadius: BorderRadius.circular(spacing.radiusControl),
            ),
            child: Icon(Icons.picture_as_pdf_outlined, color: tokens.wrong),
          ),
          SizedBox(width: spacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  details,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: tokens.textMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.exportOpenFile(file.fileName),
            icon: const Icon(Icons.visibility_outlined),
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}

/// "820 KB", "3,2 MB".
String fileSizeLabel(AppLocalizations l10n, int bytes) {
  final locale = l10n.localeName;
  if (bytes < 1024 * 1024) {
    return l10n.exportSizeKb(
      NumberFormat.decimalPattern(locale).format((bytes / 1024).ceil()),
    );
  }
  return l10n.exportSizeMb(
    NumberFormat('0.0', locale).format(bytes / (1024 * 1024)),
  );
}
