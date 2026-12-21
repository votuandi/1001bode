import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/tag.dart';
import '../../l10n/app_localizations.dart';

/// "Tag" of K03: the question's tags in their group colours, each with a
/// remove button, then "Thêm tag".
class BankTags extends ConsumerWidget {
  const BankTags({
    super.key,
    required this.tagIds,
    required this.onAdd,
    required this.onRemove,
  });

  final Set<String> tagIds;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final colors = BodeTagColors.of(context);
    final label = Theme.of(context).textTheme.labelLarge!;
    final groups =
        ref.watch(tagGroupsProvider).value ?? const <TagGroupWithTags>[];
    // Group order, then tag order, as everywhere else.
    final shown = [
      for (final g in groups)
        for (final t in g.tags)
          if (tagIds.contains(t.id)) (t, colors[g.group.color]),
    ];
    return Wrap(
      spacing: spacing.xs,
      runSpacing: spacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (tag, pair) in shown)
          InputChip(
            key: ValueKey('bankEditorTag-${tag.id}'),
            label: Text(tag.name),
            labelStyle: label.copyWith(color: pair.fg),
            backgroundColor: pair.bg,
            side: BorderSide.none,
            deleteIcon: Icon(Icons.close, size: spacing.md, color: pair.fg),
            deleteButtonTooltipMessage: l10n.bankRemoveTag(tag.name),
            onDeleted: () => onRemove(tag.id),
          ),
        ActionChip(
          key: const Key('bankEditorAddTag'),
          avatar: Icon(Icons.add, color: tokens.primary),
          label: Text(l10n.bankEditorAddTag),
          labelStyle: label.copyWith(color: tokens.primary),
          side: BorderSide(color: tokens.primarySoft),
          onPressed: onAdd,
        ),
      ],
    );
  }
}
