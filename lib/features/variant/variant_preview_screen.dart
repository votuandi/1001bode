import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/question.dart';
import '../../domain/question_draft.dart' show optionLetter;
import '../../domain/variant.dart';
import '../../domain/variant_preview.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/empty_state.dart';
import '../question_editor/illustration_widgets.dart';

/// "Xem trước mã đề" (S10, US-18): the questions of one variant in printed
/// order with its shuffled options and the correct one in green, read from
/// the stored variant. Swipe or the arrows move to the next or previous code.
class VariantPreviewScreen extends ConsumerStatefulWidget {
  const VariantPreviewScreen({
    super.key,
    required this.examSetId,
    required this.initialCode,
  });

  final String examSetId;
  final int initialCode;

  @override
  ConsumerState<VariantPreviewScreen> createState() =>
      _VariantPreviewScreenState();
}

class _VariantPreviewScreenState extends ConsumerState<VariantPreviewScreen> {
  PageController? _pages;
  late int _code = widget.initialCode;
  var _showOriginal = true;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final setValue = ref.watch(examSetProvider(widget.examSetId));
    final questionsValue = ref.watch(
      examSetQuestionsProvider(widget.examSetId),
    );
    final variantsValue = ref.watch(examSetVariantsProvider(widget.examSetId));

    if (setValue.hasError ||
        questionsValue.hasError ||
        variantsValue.hasError) {
      return _message(
        icon: Icons.error_outline,
        title: l10n.variantListLoadFailed,
        message: l10n.examSetLoadFailedMessage,
      );
    }
    final questions = questionsValue.value;
    final variants = variantsValue.value;
    if (!setValue.hasValue || questions == null || variants == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final index = variants.indexWhere((v) => v.code == _code);
    if (index < 0) {
      return _message(
        icon: Icons.search_off,
        title: l10n.variantPreviewNotFound,
        message: l10n.examSetLoadFailedMessage,
      );
    }
    final pages = _pages ??= PageController(initialPage: index);
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final set = setValue.value;

    void go(int target) => unawaited(
      pages.animateToPage(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.variantListCode(_code),
              key: const Key('variantPreviewTitle'),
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
        actions: [
          IconButton(
            key: const Key('variantPreviewPdf'),
            tooltip: l10n.examPdfOpen,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => unawaited(
              context.push(AppRoutes.variantPdf(widget.examSetId, _code)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Material(
            color: tokens.surface,
            child: Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: tokens.border)),
              ),
              padding: EdgeInsetsDirectional.only(
                start: spacing.xs,
                end: spacing.sm,
                top: spacing.xxs,
                bottom: spacing.xxs,
              ),
              // Code navigation and the switch share a line; at a large
              // text size the switch moves to a second line.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: const Key('variantPreviewPrevious'),
                        tooltip: l10n.variantPreviewPrevious,
                        icon: const Icon(Icons.chevron_left),
                        onPressed: index > 0 ? () => go(index - 1) : null,
                      ),
                      Flexible(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '$_code ',
                                style: theme.textTheme.titleSmall,
                              ),
                              TextSpan(
                                text: l10n.variantPreviewOf(variants.length),
                              ),
                            ],
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: tokens.textMuted,
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('variantPreviewNext'),
                        tooltip: l10n.variantPreviewNext,
                        icon: const Icon(Icons.chevron_right),
                        onPressed: index < variants.length - 1
                            ? () => go(index + 1)
                            : null,
                      ),
                    ],
                  ),
                  MergeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            l10n.variantPreviewShowOriginal,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        SizedBox(width: spacing.xs),
                        Switch(
                          key: const Key('variantPreviewShowOriginal'),
                          value: _showOriginal,
                          onChanged: (v) => setState(() => _showOriginal = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              key: const Key('variantPreviewPages'),
              controller: pages,
              itemCount: variants.length,
              onPageChanged: (i) => setState(() => _code = variants[i].code),
              itemBuilder: (context, i) => _VariantPage(
                key: ValueKey('variantPreviewPage-${variants[i].code}'),
                variant: variants[i],
                questions: questions,
                showOriginal: _showOriginal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _message({
    required IconData icon,
    required String title,
    required String message,
  }) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(
      child: EmptyState(icon: icon, title: title, message: message),
    ),
  );
}

class _VariantPage extends StatelessWidget {
  const _VariantPage({
    super.key,
    required this.variant,
    required this.questions,
    required this.showOriginal,
  });

  final Variant variant;
  final List<QuestionWithOptions> questions;
  final bool showOriginal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final List<PreviewQuestion> preview;
    try {
      preview = previewVariant(variant, questions);
    } on VariantMismatch {
      return SafeArea(
        child: EmptyState(
          icon: Icons.error_outline,
          title: l10n.variantPreviewMismatch,
          message: l10n.variantPreviewMismatchMessage(variant.code),
        ),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.all(spacing.screenPaddingX),
      itemCount: preview.length,
      separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
      itemBuilder: (context, i) => _QuestionCard(
        number: i + 1,
        question: preview[i],
        showOriginal: showOriginal,
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.number,
    required this.question,
    required this.showOriginal,
  });

  final int number;
  final PreviewQuestion question;
  final bool showOriginal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return Card(
      key: ValueKey('variantPreviewQuestion-$number'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(spacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (question.passage case final passage?) ...[
              Text(
                l10n.groupInstruction(passage.first, passage.last),
                style: theme.textTheme.titleSmall,
              ),
              Text(passage.text, style: theme.textTheme.bodyLarge),
              SizedBox(height: spacing.sm),
            ],
            // The original number moves below on a narrow card.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: spacing.xs,
              runSpacing: spacing.xxs,
              children: [
                Text(
                  l10n.variantPreviewQuestion(number),
                  style: theme.textTheme.titleSmall,
                ),
                if (showOriginal)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.primaryTint,
                      borderRadius: BorderRadius.circular(spacing.radiusChip),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: spacing.xs,
                        vertical: spacing.xxs,
                      ),
                      child: Text(
                        l10n.variantPreviewOriginal(
                          question.originalPosition + 1,
                        ),
                        key: ValueKey('variantPreviewOriginal-$number'),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: spacing.xs),
            Text(question.content, style: theme.textTheme.bodyLarge),
            if (question.imagePath case final path?) ...[
              SizedBox(height: spacing.xs),
              ClipRRect(
                borderRadius: BorderRadius.circular(spacing.radiusChip),
                child: SizedBox(
                  height: spacing.xxl * 3,
                  child: StoredImage(path: path, fit: BoxFit.contain),
                ),
              ),
            ],
            SizedBox(height: spacing.xs),
            for (final (k, option) in question.options.indexed)
              _OptionRow(
                key: ValueKey('variantPreviewOption-$number-$k'),
                letter: optionLetter(k),
                option: option,
              ),
          ],
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({super.key, required this.letter, required this.option});

  final String letter;
  final PreviewOption option;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final correct = option.isCorrect;
    final style = theme.textTheme.bodyLarge?.copyWith(
      color: correct ? tokens.correct : tokens.text,
      fontWeight: correct ? FontWeight.w600 : null,
    );
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.xs,
        vertical: spacing.xs,
      ),
      decoration: BoxDecoration(
        color: correct ? tokens.correctTint : null,
        borderRadius: BorderRadius.circular(spacing.radiusChip),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: MediaQuery.textScalerOf(context).scale(spacing.lg),
            ),
            child: Text('$letter.', style: style),
          ),
          SizedBox(width: spacing.xxs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (option.content.isNotEmpty)
                  Text(option.content, style: style),
                if (option.imagePath case final path?)
                  Padding(
                    padding: EdgeInsets.only(top: spacing.xxs),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(spacing.radiusChip),
                      child: SizedBox(
                        height: spacing.xxl * 2,
                        child: StoredImage(path: path, fit: BoxFit.contain),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (correct)
            Icon(
              Icons.check,
              color: tokens.correct,
              semanticLabel: l10n.variantPreviewCorrect,
            ),
        ],
      ),
    );
  }
}
