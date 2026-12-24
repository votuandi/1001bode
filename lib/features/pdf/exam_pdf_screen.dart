import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/pdf/exam_paper_pdf.dart';
import '../../data/providers.dart';
import '../../domain/variant_preview.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/empty_state.dart';
import 'exam_paper_data.dart';
import 'exam_paper_providers.dart';
import 'sample_sheet_providers.dart';

/// PDF of one variant's exam paper (US-20): pages scroll one after another,
/// and the font size (11/12/13 pt) can be changed before printing.
class ExamPdfScreen extends ConsumerStatefulWidget {
  const ExamPdfScreen({super.key, required this.examSetId, required this.code});

  final String examSetId;
  final int code;

  @override
  ConsumerState<ExamPdfScreen> createState() => _ExamPdfScreenState();
}

class _ExamPdfScreenState extends ConsumerState<ExamPdfScreen> {
  /// Picked on this screen; null shows the set's own size (US-34).
  double? _fontSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final set = ref.watch(examSetProvider(widget.examSetId)).value;
    final pdf = ref.watch(
      examPaperPdfProvider((
        examSetId: widget.examSetId,
        code: widget.code,
        fontSize: _fontSize,
        l10n: l10n,
      )),
    );

    final Widget body;
    if (pdf.error is ThreePartPrintingUnsupported) {
      body = SafeArea(
        child: EmptyState(
          key: const Key('examPdfError'),
          icon: Icons.hourglass_empty,
          title: l10n.threePartsNotPrintedTitle,
          message: l10n.threePartsNotYetMessage,
        ),
      );
    } else if (pdf.hasError) {
      final mismatch = pdf.error is VariantMismatch;
      body = SafeArea(
        child: EmptyState(
          key: const Key('examPdfError'),
          icon: Icons.error_outline,
          title: mismatch ? l10n.variantPreviewMismatch : l10n.examPdfFailed,
          message: mismatch
              ? l10n.variantPreviewMismatchMessage(widget.code)
              : pdf.error is PassageTooLong
              ? l10n.passageTooLong
              : l10n.examPdfFailedMessage,
        ),
      );
    } else if (pdf.isLoading || !pdf.hasValue) {
      body = Center(
        key: const Key('examPdfLoading'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: spacing.sm),
            Text(l10n.examPdfBuilding, style: theme.textTheme.bodyMedium),
          ],
        ),
      );
    } else {
      body = KeyedSubtree(
        key: const Key('examPdfPreview'),
        child: ref.watch(pdfPreviewBuilderProvider)(pdf.requireValue),
      );
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.variantListCode(widget.code),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (set != null)
              Text(
                set.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tokens.textMuted,
                ),
              ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: tokens.surface,
            child: Container(
              key: const Key('examPdfOptions'),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: tokens.border)),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: spacing.screenPaddingX,
                vertical: spacing.xs,
              ),
              // The label moves above the sizes at a large text size.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: spacing.sm,
                runSpacing: spacing.xs,
                children: [
                  Text(l10n.examPdfFontSize, style: theme.textTheme.bodyMedium),
                  SegmentedButton<double>(
                    key: const Key('examPdfFontSize'),
                    showSelectedIcon: false,
                    segments: [
                      for (final size in examPaperFontSizes)
                        ButtonSegment(
                          value: size,
                          label: Text(
                            l10n.examPdfFontSizeValue(size.round()),
                            key: ValueKey('examPdfFontSize-${size.round()}'),
                          ),
                        ),
                    ],
                    selected: {
                      _fontSize ??
                          set?.paperFontSize ??
                          examPaperDefaultFontSize,
                    },
                    onSelectionChanged: (s) =>
                        setState(() => _fontSize = s.single),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
