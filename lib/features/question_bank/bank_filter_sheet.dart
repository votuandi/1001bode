import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/bank_list.dart';
import '../../domain/tag.dart';
import '../../domain/tag_list.dart';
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
}) => showTagFilterSheet<BankSort, BankListPrefs>(
  context,
  prefs: prefs,
  groups: groups,
  countFor: countFor,
  sorts: BankSort.values,
  sortLabel: bankSortLabel,
);

Future<P?> showTagFilterSheet<S extends Enum, P extends TagListPrefs<S, P>>(
  BuildContext context, {
  required P prefs,
  required List<TagGroupWithTags> groups,
  required int Function(P) countFor,
  required List<S> sorts,
  required String Function(AppLocalizations, S) sortLabel,
  bool exam = false,
  bool filterOnly = false,
}) => showModalBottomSheet<P>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) => _TagFilterSheet<S, P>(
    prefs: prefs,
    groups: groups,
    countFor: countFor,
    sorts: sorts,
    sortLabel: sortLabel,
    exam: exam,
    filterOnly: filterOnly,
  ),
);

class _TagFilterSheet<S extends Enum, P extends TagListPrefs<S, P>>
    extends StatefulWidget {
  const _TagFilterSheet({
    required this.prefs,
    required this.groups,
    required this.countFor,
    required this.sorts,
    required this.sortLabel,
    required this.exam,
    required this.filterOnly,
  });
  final P prefs;
  final List<TagGroupWithTags> groups;
  final int Function(P) countFor;
  final List<S> sorts;
  final String Function(AppLocalizations, S) sortLabel;
  final bool exam;
  final bool filterOnly;

  @override
  State<_TagFilterSheet<S, P>> createState() => _TagFilterSheetState<S, P>();
}

class _TagFilterSheetState<S extends Enum, P extends TagListPrefs<S, P>>
    extends State<_TagFilterSheet<S, P>> {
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
                  widget.filterOnly ? l10n.bankFilter : l10n.bankFilterTitle,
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
                      widget.exam ? l10n.examFilterRule : l10n.bankFilterRule,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  ),
                  SizedBox(height: spacing.lg),
                ],
                if (!widget.filterOnly) ...[
                  label(l10n.bankSortLabel),
                  Wrap(
                    spacing: spacing.xs,
                    runSpacing: spacing.xs,
                    children: [
                      for (final sort in widget.sorts)
                        ChoiceChip(
                          label: Text(widget.sortLabel(l10n, sort)),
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
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(px, 0, px, spacing.md),
          child: FilledButton(
            key: const Key('bankFilterApply'),
            onPressed: () => Navigator.of(context).pop(_draft),
            child: Text(
              (widget.exam ? l10n.examFilterApply : l10n.bankFilterApply)(
                widget.countFor(_draft),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class TagFilterBar extends StatelessWidget {
  const TagFilterBar({
    super.key,
    required this.groups,
    required this.tagIds,
    required this.onOpen,
    required this.onRemove,
    this.onGroup,
    this.groupById,
  });
  final List<TagGroupWithTags> groups;
  final Set<String> tagIds;
  final VoidCallback onOpen;
  final ValueChanged<String> onRemove;
  final ValueChanged<String?>? onGroup;
  final String? groupById;
  @override
  Widget build(BuildContext context) {
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: spacing.xs,
      runSpacing: spacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ActionChip(
          key: const Key('bankFilterChip'),
          avatar: const Icon(Icons.tune),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.bankFilter),
              if (tagIds.isNotEmpty) ...[
                SizedBox(width: spacing.xxs),
                Badge(
                  label: Text(
                    '${tagIds.length}',
                    semanticsLabel: l10n.bankFilterActive(tagIds.length),
                  ),
                  backgroundColor: tokens.primary,
                ),
              ],
            ],
          ),
          onPressed: onOpen,
        ),
        if (onGroup != null)
          _GroupChip(
            groups: groups,
            groupById: groupById,
            onSelected: onGroup!,
          ),
        for (final group in groups)
          for (final tag in group.tags)
            if (tagIds.contains(tag.id))
              InputChip(
                label: Text(tag.name),
                onDeleted: () => onRemove(tag.id),
                deleteButtonTooltipMessage: l10n.bankRemoveTag(tag.name),
              ),
      ],
    );
  }
}

/// "Nhóm: Chương ▾": picks the tag group splitting the list, or none.
class _GroupChip extends StatelessWidget {
  const _GroupChip({
    required this.groups,
    required this.groupById,
    required this.onSelected,
  });

  final List<TagGroupWithTags> groups;
  final String? groupById;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = groups.where((g) => g.group.id == groupById).firstOrNull;
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          leadingIcon: _groupCheck(current == null),
          onPressed: () => onSelected(null),
          child: Text(l10n.bankGroupNone),
        ),
        for (final g in groups)
          MenuItemButton(
            leadingIcon: _groupCheck(g.group.id == groupById),
            onPressed: () => onSelected(g.group.id),
            child: Text(g.group.name),
          ),
      ],
      builder: (context, controller, _) => ActionChip(
        key: const Key('bankGroupChip'),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                current == null
                    ? l10n.bankGroupChipNone
                    : l10n.bankGroupChip(current.group.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

Widget _groupCheck(bool on) =>
    on ? const Icon(Icons.check) : const SizedBox.square(dimension: 24);
