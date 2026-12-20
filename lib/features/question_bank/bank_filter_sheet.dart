import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/bank_list.dart';
import '../../domain/tag.dart';
import '../../l10n/app_localizations.dart';
import '../tags/tag_widgets.dart';

/// Label of each sort order, as on the chips of K02 and the sort menu.
String bankSortLabel(AppLocalizations l10n, BankSort sort) => switch (sort) {
  BankSort.recentlyEdited => l10n.bankSortRecent,
  BankSort.oldest => l10n.bankSortOldest,
  BankSort.alphabetical => l10n.bankSortAz,
  BankSort.mostUsed => l10n.bankSortMostUsed,
};

/// Opens "Lọc, sắp xếp, nhóm" (K02). [groups] are the tag groups used for
/// questions; [countFor] gives how many questions a choice would show.
/// Returns the new choice on "Xem n câu", null when closed another way.
Future<BankListPrefs?> showBankFilterSheet(
  BuildContext context, {
  required BankListPrefs prefs,
  required List<TagGroupWithTags> groups,
  required int Function(BankListPrefs prefs) countFor,
}) => showModalBottomSheet<BankListPrefs>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) =>
      BankFilterSheet(prefs: prefs, groups: groups, countFor: countFor),
);

/// Content of the filter sheet; see [showBankFilterSheet].
class BankFilterSheet extends StatefulWidget {
  const BankFilterSheet({
    super.key,
    required this.prefs,
    required this.groups,
    required this.countFor,
  });

  final BankListPrefs prefs;
  final List<TagGroupWithTags> groups;
  final int Function(BankListPrefs prefs) countFor;

  @override
  State<BankFilterSheet> createState() => _BankFilterSheetState();
}

class _BankFilterSheetState extends State<BankFilterSheet> {
  late var _draft = widget.prefs;

  void _toggleTag(String id) => setState(() {
    final tags = {..._draft.tagIds};
    if (!tags.remove(id)) tags.add(id);
    _draft = _draft.copyWith(tagIds: tags);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final px = spacing.screenPaddingX;

    Widget label(String text) => Padding(
      padding: EdgeInsets.only(bottom: spacing.xs),
      child: Text(
        text,
        style: theme.textTheme.labelLarge!.copyWith(color: tokens.textMuted),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: px),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.bankFilterTitle,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              TextButton(
                onPressed: _draft.tagIds.isEmpty
                    ? null
                    : () => setState(
                        () => _draft = _draft.copyWith(tagIds: const {}),
                      ),
                child: Text(l10n.bankFilterClear),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(px, spacing.xs, px, spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final group in widget.groups)
                  if (group.tags.isNotEmpty) ...[
                    Row(
                      children: [
                        TagColorDot(color: group.group.color),
                        SizedBox(width: spacing.xs),
                        Expanded(
                          child: Text(
                            group.group.name,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.xs),
                    Wrap(
                      spacing: spacing.xs,
                      runSpacing: spacing.xs,
                      children: [
                        for (final tag in group.tags)
                          FilterChip(
                            label: Text(tag.name),
                            selected: _draft.tagIds.contains(tag.id),
                            onSelected: (_) => _toggleTag(tag.id),
                          ),
                      ],
                    ),
                    SizedBox(height: spacing.md),
                  ],
                if (widget.groups.isNotEmpty) ...[
                  Container(
                    padding: EdgeInsets.all(spacing.sm),
                    decoration: BoxDecoration(
                      color: tokens.background,
                      borderRadius: BorderRadius.circular(
                        spacing.radiusControl,
                      ),
                    ),
                    child: Text(
                      l10n.bankFilterRule,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  ),
                  SizedBox(height: spacing.lg),
                ],
                label(l10n.bankSortLabel),
                Wrap(
                  spacing: spacing.xs,
                  runSpacing: spacing.xs,
                  children: [
                    for (final sort in BankSort.values)
                      ChoiceChip(
                        label: Text(bankSortLabel(l10n, sort)),
                        selected: _draft.sort == sort,
                        onSelected: (_) => setState(
                          () => _draft = _draft.copyWith(sort: sort),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: spacing.lg),
                label(l10n.bankGroupLabel),
                Wrap(
                  spacing: spacing.xs,
                  runSpacing: spacing.xs,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.bankGroupNone),
                      selected: _draft.groupById == null,
                      onSelected: (_) => setState(
                        () => _draft = _draft.copyWith(groupById: () => null),
                      ),
                    ),
                    for (final group in widget.groups)
                      ChoiceChip(
                        label: Text(group.group.name),
                        selected: _draft.groupById == group.group.id,
                        onSelected: (_) => setState(
                          () => _draft = _draft.copyWith(
                            groupById: () => group.group.id,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(px, 0, px, spacing.md),
          child: FilledButton(
            key: const Key('bankFilterApply'),
            onPressed: () => Navigator.of(context).pop(_draft),
            child: Text(l10n.bankFilterApply(widget.countFor(_draft))),
          ),
        ),
      ],
    );
  }
}
