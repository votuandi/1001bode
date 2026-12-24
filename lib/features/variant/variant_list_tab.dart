import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/exam_set.dart';
import '../../domain/question_draft.dart' show optionLetter;
import '../../domain/variant.dart';
import '../../domain/variant_plan.dart';
import '../../domain/variant_preview.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/empty_state.dart';
import '../pdf/export/export_sheet.dart';
import 'answer_cell_text.dart';
import 'answer_table_image.dart';
import 'answer_table_view.dart';

enum _View { list, table }

/// "Mã đề" tab of an exam set (S09, S11): the stored variants as cards that
/// open their preview, or the answer table of every code, with the most
/// alike pair underneath (US-18).
class VariantListTab extends ConsumerStatefulWidget {
  const VariantListTab({
    super.key,
    required this.examSetId,
    this.onAddVariants,
    this.onDuplicate,
  });

  final String examSetId;

  /// "Thêm mã đề"; hidden when null.
  final VoidCallback? onAddVariants;

  /// "Nhân bản để sửa" in the locked banner; hidden when null.
  final VoidCallback? onDuplicate;

  @override
  ConsumerState<VariantListTab> createState() => _VariantListTabState();
}

class _VariantListTabState extends ConsumerState<VariantListTab> {
  var _view = _View.list;
  var _sharing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = ref.watch(examSetVariantsProvider(widget.examSetId));
    final set = ref.watch(examSetProvider(widget.examSetId)).value;
    if (value.hasError) return _error(l10n);
    final variants = value.value;
    if (variants == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (variants.isEmpty) {
      return SafeArea(
        child: EmptyState(
          icon: Icons.qr_code_2,
          title: l10n.variantListEmptyTitle,
          message: l10n.variantListEmptyMessage,
        ),
      );
    }
    final AnswerTable table;
    try {
      table = AnswerTable.of(variants);
    } on VariantMismatch {
      return _error(l10n);
    }

    final spacing = BodeSpacing.of(context);
    final pair = mostSimilarPair(variants);
    final threeParts = set?.kind == ExamSetKind.threeParts;
    final list = ListView(
      key: const Key('variantListBody'),
      padding: EdgeInsets.all(spacing.screenPaddingX),
      children: [
        if (set?.status == ExamSetStatus.locked) ...[
          _LockedBanner(onDuplicate: widget.onDuplicate),
          SizedBox(height: spacing.sm),
        ],
        SegmentedButton<_View>(
          key: const Key('variantViewSwitch'),
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: _View.list, label: Text(l10n.variantTabList)),
            ButtonSegment(
              value: _View.table,
              label: Text(l10n.variantTabAnswerTable),
            ),
          ],
          selected: {_view},
          onSelectionChanged: (s) => setState(() => _view = s.single),
        ),
        SizedBox(height: spacing.md),
        if (_view == _View.list) ...[
          // S12 (US-21): "Xuất PDF" beside "Thêm mã đề". The PDFs of a
          // "3 phần" set come with US-60.
          if (threeParts) ...[
            Text(
              l10n.threePartsNotYetMessage,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (widget.onAddVariants case final onAdd?) ...[
              SizedBox(height: spacing.sm),
              AppButton(
                key: const Key('variantListAdd'),
                label: l10n.variantListAdd,
                icon: Icons.add,
                variant: AppButtonVariant.secondary,
                expand: true,
                onPressed: onAdd,
              ),
            ],
          ] else
            _ListActions(
              onBlank: () => unawaited(_export(variants, shared: true)),
              onExport: () => unawaited(_export(variants)),
              onAdd: widget.onAddVariants,
            ),
          SizedBox(height: spacing.md),
          _VariantGrid(
            variants: variants,
            onOpen: (code) => unawaited(
              context.push(AppRoutes.variantPreview(widget.examSetId, code)),
            ),
          ),
        ] else
          AnswerTableView(table: table),
        if (pair != null) ...[
          SizedBox(height: spacing.md),
          _SimilarSummary(pair: pair),
        ],
      ],
    );
    if (_view == _View.list) return list;
    return Column(
      children: [
        Expanded(child: list),
        _ShareBar(
          sharing: _sharing,
          onShare: (origin) => unawaited(_share(table, set, origin)),
        ),
      ],
    );
  }

  Future<void> _export(List<Variant> variants, {bool shared = false}) async {
    final options = await showExportSheet(
      context,
      shared: shared,
      codes: [for (final v in variants) v.code]..sort(),
    );
    if (options == null || !mounted) return;
    await context.push(AppRoutes.exportPdf(widget.examSetId), extra: options);
  }

  Widget _error(AppLocalizations l10n) => SafeArea(
    child: EmptyState(
      icon: Icons.error_outline,
      title: l10n.variantListLoadFailed,
      message: l10n.examSetLoadFailedMessage,
    ),
  );

  /// Renders the table as A4 PNG pages and opens the share sheet.
  Future<void> _share(AnswerTable table, ExamSet? set, Rect? origin) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final sharer = ref.read(imageSharerProvider);
    setState(() => _sharing = true);
    try {
      final pngs = await renderAnswerTablePngs(
        table,
        AnswerTableImageLabels(
          title: l10n.answerTableImageTitle(set?.title ?? ''),
          subtitle: [
            ?set?.subject,
            if (set?.grade case final grade?) l10n.examSetGrade(grade),
            l10n.variantListCount(table.codes.length),
          ].join(' · '),
          questionHeader: l10n.answerTableQuestionHeader,
          page: l10n.answerTableImagePage,
          part: (part) => l10n.examPartName(part.numeral),
          cell: (cell) => answerCellText(l10n, cell),
        ),
        colors: BodeColorTokens.light,
      );
      final base = l10n.answerTableFileName;
      final names = pngs.length == 1
          ? ['$base.png']
          : [for (var i = 1; i <= pngs.length; i++) '$base-$i.png'];
      await sharer(pngs, names, origin);
    } on Object {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.answerTableShareFailed)),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
}

class _LockedBanner extends StatelessWidget {
  const _LockedBanner({required this.onDuplicate});

  final VoidCallback? onDuplicate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final duplicate = onDuplicate == null
        ? null
        : TextButton(
            key: const Key('variantListDuplicate'),
            onPressed: onDuplicate,
            child: Text(l10n.questionListDuplicateToEdit),
          );
    // Large text leaves no room for the button beside the message.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.primaryTint,
        borderRadius: BorderRadius.circular(spacing.radiusControl),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: spacing.sm,
          top: spacing.xxs,
          bottom: spacing.xxs,
          end: spacing.xxs,
        ),
        child: Row(
          children: [
            Icon(Icons.lock_outline, color: tokens.primary),
            SizedBox(width: spacing.xs),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: spacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.variantLockedBanner,
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (stacked) ?duplicate,
                  ],
                ),
              ),
            ),
            if (!stacked) ?duplicate,
          ],
        ),
      ),
    );
  }
}

/// Two cards per row; each opens the preview of its code.
class _VariantGrid extends StatelessWidget {
  const _VariantGrid({required this.variants, required this.onOpen});

  final List<Variant> variants;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final spacing = BodeSpacing.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Two cards per row (S09) unless that leaves a card too narrow for
        // its code at the current text size.
        final minCard = scaler.scale(spacing.xxl * 3 + spacing.md);
        final perRow = constraints.maxWidth >= 2 * minCard + spacing.sm ? 2 : 1;
        return Column(
          children: [
            for (var i = 0; i < variants.length; i += perRow) ...[
              if (i > 0) SizedBox(height: spacing.sm),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var k = 0; k < perRow; k++) ...[
                      if (k > 0) SizedBox(width: spacing.sm),
                      Expanded(
                        child: i + k < variants.length
                            ? _VariantCard(
                                variant: variants[i + k],
                                onOpen: onOpen,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _VariantCard extends StatelessWidget {
  const _VariantCard({required this.variant, required this.onOpen});

  final Variant variant;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final counts = answerLetterCounts(variant.answerKey);
    final [a, b, c, d] = counts;
    final most = counts.reduce((x, y) => x > y ? x : y);
    final questions = variant.questionTotal;
    final parts = switch ((variant.trueFalse, variant.shortAnswer)) {
      (final part2?, final part3?) => [
        (SheetPart.multipleChoice, variant.answerKey.length),
        (SheetPart.trueFalse, part2.answerKey.length),
        (SheetPart.shortAnswer, part3.answerKey.length),
      ],
      _ => null,
    };
    return Semantics(
      button: true,
      label: parts == null
          ? l10n.variantCardSemantics(variant.code, questions, a, b, c, d)
          : l10n.variantCardPartsSemantics(
              variant.code,
              questions,
              [
                for (final (part, count) in parts)
                  l10n.examPartQuestions(part.numeral, count),
              ].join(', '),
            ),
      excludeSemantics: true,
      child: Card(
        key: ValueKey('variant-${variant.code}'),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onOpen(variant.code),
          child: Padding(
            padding: EdgeInsets.all(spacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Code and question count side by side; the count drops
                // below on a narrow card or a large text size.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: spacing.xs,
                  children: [
                    Text(
                      '${variant.code}',
                      style: theme.textTheme.headlineMedium,
                    ),
                    Text(
                      l10n.variantCardQuestions(questions),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ),
                if (parts != null)
                  Text(
                    [
                      for (final (part, count) in parts)
                        l10n.variantCardPartCount(part.numeral, count),
                    ].join(' · '),
                    key: ValueKey('variantParts-${variant.code}'),
                    style: theme.textTheme.bodySmall,
                  ),
                // How often each letter is the answer, in Phần I.
                if (variant.answerKey.isNotEmpty) ...[
                  SizedBox(height: spacing.xs),
                  Row(
                    children: [
                      for (final (k, count) in counts.indexed) ...[
                        if (k > 0) SizedBox(width: spacing.xxs),
                        Expanded(
                          child: _LetterBar(
                            letter: optionLetter(k),
                            count: count,
                            share: most == 0 ? 0 : count / most,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                const Spacer(),
                SizedBox(height: spacing.xs),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        l10n.variantCardPreview,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: tokens.primary,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: spacing.md,
                      color: tokens.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LetterBar extends StatelessWidget {
  const _LetterBar({
    required this.letter,
    required this.count,
    required this.share,
  });

  final String letter;
  final int count;

  /// Bar height relative to the most used letter (0–1).
  final double share;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final barArea = spacing.xl;
    return Column(
      children: [
        SizedBox(
          height: barArea,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: barArea * share,
              decoration: BoxDecoration(
                color: tokens.primarySoft,
                borderRadius: BorderRadius.circular(spacing.xxs),
              ),
            ),
          ),
        ),
        SizedBox(height: spacing.xxs),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: letter,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: tokens.text,
                ),
              ),
              TextSpan(text: ' $count'),
            ],
          ),
          style: theme.textTheme.bodySmall?.copyWith(color: tokens.textMuted),
        ),
      ],
    );
  }
}

class _SimilarSummary extends StatelessWidget {
  const _SimilarSummary({required this.pair});

  final SimilarPair pair;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final percent = (pair.share * 100).round();
    final good = pair.acceptable;
    return Row(
      key: const Key('variantSimilarSummary'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          good ? Icons.check : Icons.warning_amber_outlined,
          size: spacing.lg - spacing.xxs,
          color: good ? tokens.correct : tokens.review,
        ),
        SizedBox(width: spacing.xs),
        Expanded(
          child: Text(
            good
                ? l10n.variantSimilarGood(pair.first, pair.second, percent)
                : l10n.variantSimilarHigh(pair.first, pair.second, percent),
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _ShareBar extends StatelessWidget {
  const _ShareBar({required this.sharing, required this.onShare});

  final bool sharing;
  final ValueChanged<Rect?> onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(top: BorderSide(color: tokens.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.md,
            spacing.sm,
            spacing.md,
            spacing.md,
          ),
          child: Builder(
            builder: (context) => AppButton(
              key: const Key('answerTableShare'),
              label: l10n.answerTableShare,
              icon: Icons.ios_share,
              variant: AppButtonVariant.secondary,
              expand: true,
              loading: sharing,
              onPressed: () {
                final box = context.findRenderObject() as RenderBox?;
                onShare(
                  box == null
                      ? null
                      : box.localToGlobal(Offset.zero) & box.size,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// "Xuất PDF" and "Thêm mã đề" side by side (S09), one above the other
/// when half the width cannot hold a label at the current text size.
class _ListActions extends StatelessWidget {
  const _ListActions({
    required this.onExport,
    required this.onBlank,
    this.onAdd,
  });

  final VoidCallback onExport, onBlank;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final export = Row(
      children: [
        Expanded(
          child: AppButton(
            key: const Key('variantListExport'),
            label: l10n.variantListExport,
            icon: Icons.download,
            expand: true,
            onPressed: onExport,
          ),
        ),
        PopupMenuButton<int>(
          key: const Key('blankMenu'),
          onSelected: (_) => onBlank(),
          itemBuilder: (_) => [
            PopupMenuItem(value: 1, child: Text(l10n.blankMenu)),
          ],
        ),
      ],
    );
    final add = switch (onAdd) {
      final onAdd? => AppButton(
        key: const Key('variantListAdd'),
        label: l10n.variantListAdd,
        icon: Icons.add,
        variant: AppButtonVariant.secondary,
        expand: true,
        onPressed: onAdd,
      ),
      null => null,
    };
    if (add == null) return export;

    double labelWidth(String label) => (TextPainter(
      text: TextSpan(text: label, style: theme.textTheme.labelLarge),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout()).width;
    // Text, icon, the gap between them and the button's side padding.
    final needed =
        [
          labelWidth(l10n.variantListExport),
          labelWidth(l10n.variantListAdd),
        ].reduce((a, b) => a > b ? a : b) +
        scaler.scale(spacing.md + spacing.xxs) +
        spacing.xs +
        2 * spacing.lg;

    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth >=
              2 * (needed + kMinInteractiveDimension) + spacing.sm
          ? Row(
              children: [
                Expanded(child: export),
                SizedBox(width: spacing.sm),
                Expanded(child: add),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                export,
                SizedBox(height: spacing.sm),
                add,
              ],
            ),
    );
  }
}
