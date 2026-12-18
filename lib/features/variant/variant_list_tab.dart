import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/variant.dart';
import '../../domain/variant_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/empty_state.dart';

/// "Mã đề" tab of an exam set (US-17): every stored variant with how many
/// answers are A, B, C and D. US-18 adds the preview and the answer table.
class VariantListTab extends ConsumerWidget {
  const VariantListTab({super.key, required this.examSetId});

  final String examSetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final value = ref.watch(examSetVariantsProvider(examSetId));
    if (value.hasError) {
      return SafeArea(
        child: EmptyState(
          icon: Icons.error_outline,
          title: l10n.variantListLoadFailed,
          message: l10n.examSetLoadFailedMessage,
        ),
      );
    }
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

    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    return ListView(
      padding: EdgeInsets.all(spacing.screenPaddingX),
      children: [
        Text(
          l10n.variantListCount(variants.length),
          style: theme.textTheme.titleMedium,
        ),
        SizedBox(height: spacing.sm),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, variant) in variants.indexed) ...[
                if (i > 0) const Divider(height: 1),
                _VariantTile(variant: variant),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _VariantTile extends StatelessWidget {
  const _VariantTile({required this.variant});

  final Variant variant;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final [a, b, c, d] = answerLetterCounts(variant.answerKey);
    return ListTile(
      key: ValueKey('variant-${variant.code}'),
      leading: DecoratedBox(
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
            '${variant.code}',
            style: theme.textTheme.titleMedium?.copyWith(color: tokens.primary),
          ),
        ),
      ),
      title: Text(l10n.variantListCode(variant.code)),
      subtitle: Text(l10n.variantListDistribution(a, b, c, d)),
    );
  }
}
