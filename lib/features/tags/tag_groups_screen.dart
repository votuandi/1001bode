import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/tag.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_card.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/empty_state.dart';
import 'tag_dialogs.dart';
import 'tag_widgets.dart';

/// "Nhóm tag và tag" (K07, US-46): every group as a card with its tags.
/// Long-press and drag a card to reorder groups; the order is saved at once
/// and used by every picker and filter (US-46-AC3).
class TagGroupsScreen extends ConsumerStatefulWidget {
  const TagGroupsScreen({super.key});

  @override
  ConsumerState<TagGroupsScreen> createState() => _TagGroupsScreenState();
}

class _TagGroupsScreenState extends ConsumerState<TagGroupsScreen> {
  /// Order just dragged, shown until the database stream catches up.
  List<String>? _pendingOrder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groups = ref.watch(tagGroupsProvider);
    ref.listen(tagGroupsProvider, (_, _) {
      if (_pendingOrder != null) setState(() => _pendingOrder = null);
    });
    return Scaffold(
      appBar: buildAppBar(
        context,
        title: l10n.tagGroupsTitle,
        actions: [
          IconButton(
            key: const Key('tagGroupAddAction'),
            tooltip: l10n.tagGroupAdd,
            icon: const Icon(Icons.add),
            onPressed: () => _newGroup(groups.value),
          ),
        ],
      ),
      body: SafeArea(
        child: switch (groups) {
          AsyncData(:final value) =>
            value.isEmpty
                ? EmptyState(
                    icon: Icons.sell_outlined,
                    title: l10n.tagGroupsEmptyTitle,
                    message: l10n.tagGroupsEmptyMessage,
                    action: AppButton(
                      label: l10n.tagGroupNew,
                      icon: Icons.add,
                      onPressed: () => _newGroup(value),
                    ),
                  )
                : _list(context, _ordered(value)),
          AsyncError() => EmptyState(
            icon: Icons.error_outline,
            title: l10n.tagGroupsLoadFailed,
            message: l10n.tagGroupsLoadFailedMessage,
            action: AppButton(
              label: l10n.tagGroupsRetry,
              variant: AppButtonVariant.secondary,
              onPressed: () => ref.invalidate(tagGroupsProvider),
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
      bottomNavigationBar: switch (groups) {
        AsyncData(:final value) when value.isNotEmpty => TagsBottomBar(
          child: AppButton(
            key: const Key('tagGroupNewButton'),
            label: l10n.tagGroupNew,
            icon: Icons.add,
            variant: AppButtonVariant.secondary,
            expand: true,
            onPressed: () => _newGroup(value),
          ),
        ),
        _ => null,
      },
    );
  }

  List<TagGroupWithTags> _ordered(List<TagGroupWithTags> groups) {
    final order = _pendingOrder;
    if (order == null) return groups;
    final byId = {for (final g in groups) g.group.id: g};
    return [for (final id in order) ?byId[id]];
  }

  Widget _list(BuildContext context, List<TagGroupWithTags> groups) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    return ReorderableListView.builder(
      key: const Key('tagGroupList'),
      padding: EdgeInsets.all(spacing.screenPaddingX),
      header: Padding(
        padding: EdgeInsets.only(bottom: spacing.sm),
        child: Text(l10n.tagGroupsIntro, style: theme.textTheme.bodyMedium),
      ),
      itemCount: groups.length,
      onReorderItem: (from, to) => _reorder(groups, from, to),
      itemBuilder: (context, index) {
        final group = groups[index];
        return Padding(
          key: ValueKey(group.group.id),
          padding: EdgeInsets.only(bottom: spacing.sm),
          child: _GroupCard(
            group: group,
            onEdit: () => context.push(AppRoutes.tagGroupEdit(group.group.id)),
            onAddTag: () => _addTag(group),
          ),
        );
      },
    );
  }

  Future<void> _reorder(List<TagGroupWithTags> groups, int from, int to) async {
    final ids = [for (final g in groups) g.group.id];
    final moved = ids.removeAt(from);
    ids.insert(to, moved);
    setState(() => _pendingOrder = ids);
    try {
      await ref.read(tagRepositoryProvider).reorderGroups(ids);
    } on Object {
      if (mounted) setState(() => _pendingOrder = null);
      rethrow;
    }
  }

  void _newGroup(List<TagGroupWithTags>? groups) {
    final l10n = AppLocalizations.of(context)!;
    if (groups != null && groups.length >= maxTagGroups) {
      _snack(l10n.tagGroupLimitReached(maxTagGroups));
      return;
    }
    context.push(AppRoutes.tagGroupNew);
  }

  /// "+ Tag mới" on a card: name it in a dialog, appended to the group.
  Future<void> _addTag(TagGroupWithTags group) async {
    final l10n = AppLocalizations.of(context)!;
    if (group.tags.length >= maxTagsPerGroup) {
      _snack(l10n.tagLimitReached(maxTagsPerGroup));
      return;
    }
    final name = await showNewTagDialog(
      context,
      groupName: group.group.name,
      existingNames: [for (final t in group.tags) t.name],
    );
    if (name == null || !mounted) return;
    try {
      await ref.read(tagRepositoryProvider).createTag(group.group.id, name);
    } on TagLimitException {
      _snack(l10n.tagLimitReached(maxTagsPerGroup));
    } on TagNameTakenException {
      _snack(l10n.tagNameTaken);
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

/// One group: colour dot, name, rule and count, edit button, its tags and
/// the "+ Tag mới" chip.
class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.group,
    required this.onEdit,
    required this.onAddTag,
  });

  final TagGroupWithTags group;
  final VoidCallback onEdit;
  final VoidCallback onAddTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final g = group.group;
    final count = group.tags.length;
    return AppCard(
      padding: EdgeInsets.fromLTRB(
        spacing.md,
        spacing.sm,
        spacing.xxs,
        spacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TagColorDot(color: g.color),
              SizedBox(width: spacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g.name,
                      style: theme.textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      g.singleSelect
                          ? l10n.tagGroupSummarySingle(count)
                          : l10n.tagGroupSummaryMultiple(count),
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: Key('tagGroupEdit-${g.id}'),
                tooltip: l10n.tagGroupEditTooltip(g.name),
                icon: const Icon(Icons.edit_outlined),
                onPressed: onEdit,
              ),
            ],
          ),
          SizedBox(height: spacing.xs),
          Padding(
            padding: EdgeInsets.only(right: spacing.sm),
            child: Wrap(
              spacing: spacing.xs,
              runSpacing: spacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final tag in group.tags)
                  TagChip(name: tag.name, color: g.color),
                ActionChip(
                  key: Key('tagGroupAddTag-${g.id}'),
                  avatar: Icon(Icons.add, color: tokens.primary),
                  label: Text(l10n.tagNewChip),
                  labelStyle: theme.textTheme.labelLarge!.copyWith(
                    color: tokens.primary,
                  ),
                  side: BorderSide(color: tokens.inputBorder),
                  shape: const StadiumBorder(),
                  backgroundColor: tokens.surface,
                  onPressed: onAddTag,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
