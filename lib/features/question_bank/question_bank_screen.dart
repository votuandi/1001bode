import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../data/repositories/tag_repository.dart';
import '../../domain/bank_list.dart';
import '../../domain/tag.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/empty_state.dart';
import '../../ui/tag_picker.dart';
import '../../ui/undo_snack_bar.dart';
import 'bank_filter_sheet.dart';
import 'bank_question_card.dart';

/// Root of the "Kho câu hỏi" tab (K01, US-48): search, tag filter, sort and
/// grouping (kept between app starts), folding sections, and a selection
/// mode to tag or delete several questions.
class QuestionBankScreen extends ConsumerStatefulWidget {
  const QuestionBankScreen({super.key, this.savedIds});
  final Set<String>? savedIds;

  @override
  ConsumerState<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

/// A row of the flat list: a section title or a question card.
sealed class _Row {
  const _Row();
}

class _HeaderRow extends _Row {
  const _HeaderRow(this.section, this.key, {required this.expanded});

  final BankSection section;
  final String key;
  final bool expanded;
}

class _ItemRow extends _Row {
  const _ItemRow(this.summary, this.sectionKey);

  final BankQuestionSummary summary;
  final String sectionKey;
}

class _QuestionBankScreenState extends ConsumerState<QuestionBankScreen> {
  var _localPrefs = const BankListPrefs();
  final _search = TextEditingController();

  /// Folded sections, by tag id ('' for "Chưa gắn tag"); not kept.
  final _collapsed = <String>{};

  /// Selected question ids; selection mode while not empty.
  final _selected = <String>{};

  bool get _selecting => _selected.isNotEmpty;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    final rows = ref.watch(bankQuestionSummariesProvider);
    final prefs = ref.watch(bankListPrefsProvider);
    final groups = ref.watch(tagGroupsProvider);

    final Widget body;
    BankListView? view;
    var questionGroups = const <TagGroupWithTags>[];
    var current = const BankListPrefs();
    switch ((rows, prefs, groups)) {
      case (AsyncError(), _, _) || (_, AsyncError(), _) || (_, _, AsyncError()):
        body = EmptyState(
          icon: Icons.error_outline,
          title: l10n.bankLoadError,
          message: l10n.bankLoadErrorMessage,
        );
      case (
        AsyncData(value: final all),
        AsyncData(value: final saved),
        AsyncData(value: final allGroups),
      ):
        questionGroups = [
          for (final g in allGroups)
            if (g.group.forQuestions) g,
        ];
        final ids = widget.savedIds;
        current = (ids == null ? saved : _localPrefs).pruned(allGroups);
        final items = ids == null
            ? all
            : all.where((r) => ids.contains(r.question.id)).toList();
        if (all.isEmpty) {
          body = _emptyBank(l10n);
        } else {
          view = buildBankList(
            items,
            prefs: current,
            groups: questionGroups,
            query: _search.text,
          );
          body = _list(view, current, questionGroups, allGroups, items);
        }
      default:
        body = const Center(child: CircularProgressIndicator());
    }
    final visibleIds = [
      for (final s in view?.sections ?? const <BankSection>[])
        for (final q in s.items) q.question.id,
    ];
    // A question deleted elsewhere leaves the selection.
    if (rows case AsyncData(value: final all)) {
      final present = {for (final q in all) q.question.id};
      _selected.retainAll(present);
    }

    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(_selected.clear);
      },
      child: Scaffold(
        appBar: _selecting
            ? _selectionBar(l10n, visibleIds)
            : widget.savedIds != null
            ? buildAppBar(context, title: l10n.saveBankRecent)
            : buildRootAppBar(
                context,
                title: l10n.tabQuestionBank,
                actions: [
                  IconButton(
                    tooltip: l10n.tagPickerManage,
                    icon: const Icon(Icons.sell_outlined),
                    onPressed: () => context.push(AppRoutes.tagGroups),
                  ),
                  IconButton(
                    tooltip: l10n.bankAddTooltip,
                    icon: const Icon(Icons.add),
                    onPressed: _create,
                  ),
                ],
              ),
        floatingActionButton:
            widget.savedIds == null && view != null && !_selecting
            ? FloatingActionButton.extended(
                key: const ValueKey('bankAddFab'),
                onPressed: _create,
                backgroundColor: tokens.accent,
                foregroundColor: tokens.onAccent,
                icon: const Icon(Icons.add),
                label: Text(l10n.bankAddQuestion),
              )
            : null,
        bottomNavigationBar: _selecting ? _selectionActions(l10n) : null,
        body: SafeArea(child: body),
      ),
    );
  }

  Widget _emptyBank(AppLocalizations l10n) => EmptyState(
    icon: Icons.inventory_2_outlined,
    title: l10n.bankEmptyTitle,
    message: l10n.bankEmptyMessage,
    action: AppButton(
      label: l10n.bankCreateQuestion,
      icon: Icons.add,
      variant: AppButtonVariant.accent,
      onPressed: _create,
    ),
    secondaryAction: AppButton(
      label: l10n.bankSaveFromExamSets,
      variant: AppButtonVariant.text,
      onPressed: () => context.go(AppRoutes.examSets),
    ),
  );

  Widget _list(
    BankListView view,
    BankListPrefs prefs,
    List<TagGroupWithTags> questionGroups,
    List<TagGroupWithTags> allGroups,
    List<BankQuestionSummary> all,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final px = spacing.screenPaddingX;

    final shown = <String, ShownTag>{};
    var order = 0;
    for (final g in allGroups) {
      for (final t in g.tags) {
        shown[t.id] = (tag: t, color: g.group.color, order: order++);
      }
    }
    List<ShownTag> tagsOf(BankQuestionSummary q) =>
        [for (final id in q.tagIds) ?shown[id]]
          ..sort((a, b) => a.order.compareTo(b.order));
    final filterTags = [for (final id in prefs.tagIds) ?shown[id]]
      ..sort((a, b) => a.order.compareTo(b.order));

    final rows = <_Row>[];
    for (final section in view.sections) {
      final key = section.tag?.id ?? '';
      final expanded = !_collapsed.contains(key);
      if (view.groupBy != null) {
        rows.add(_HeaderRow(section, key, expanded: expanded));
      }
      if (expanded) {
        for (final q in section.items) {
          rows.add(_ItemRow(q, key));
        }
      }
    }
    final filtering = prefs.tagIds.isNotEmpty || _search.text.trim().isNotEmpty;

    return CustomScrollView(
      key: const Key('bankList'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(px, spacing.md, px, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('bankSearch'),
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.bankSearchHint(view.total),
                    hintMaxLines: 3,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: MaterialLocalizations.of(context)
                                .deleteButtonTooltip,
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(_search.clear),
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                SizedBox(height: spacing.sm),
                Wrap(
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
                          if (prefs.tagIds.isNotEmpty) ...[
                            SizedBox(width: spacing.xxs),
                            Badge(
                              label: Text(
                                '${prefs.tagIds.length}',
                                semanticsLabel: l10n.bankFilterActive(
                                  prefs.tagIds.length,
                                ),
                              ),
                              backgroundColor: tokens.primary,
                            ),
                          ],
                        ],
                      ),
                      onPressed: () => _openFilter(prefs, questionGroups, all),
                    ),
                    _GroupChip(
                      groups: questionGroups,
                      groupById: prefs.groupById,
                      onSelected: (id) =>
                          _save(prefs.copyWith(groupById: () => id)),
                    ),
                    for (final t in filterTags)
                      InputChip(
                        label: Text(t.tag.name),
                        onDeleted: () => _save(
                          prefs.copyWith(
                            tagIds: {...prefs.tagIds}..remove(t.tag.id),
                          ),
                        ),
                        deleteButtonTooltipMessage: l10n.bankRemoveTag(
                          t.tag.name,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: spacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        filtering
                            ? TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${view.matched}',
                                    style: theme.textTheme.bodyMedium!.copyWith(
                                      color: tokens.text,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' ${l10n.bankCountOfTotal(view.total)}',
                                  ),
                                ],
                              )
                            : TextSpan(text: l10n.bankCount(view.total)),
                        key: const Key('bankCount'),
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                    ),
                    _SortButton(
                      sort: prefs.sort,
                      onSelected: (sort) => _save(prefs.copyWith(sort: sort)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (view.sections.isEmpty)
          SliverToBoxAdapter(child: _noMatch(prefs, filterTags))
        else
          SliverPadding(
            // Room under the last card so the floating button never covers it.
            padding: EdgeInsets.fromLTRB(
              px,
              spacing.xs,
              px,
              spacing.xxl + spacing.xl,
            ),
            // Builds only the rows on screen, so 2,000 questions scroll
            // smoothly (US-48-AC2).
            sliver: SliverList.builder(
              itemCount: rows.length,
              itemBuilder: (context, index) => switch (rows[index]) {
                _HeaderRow(:final section, :final key, :final expanded) =>
                  Padding(
                    padding: EdgeInsets.only(
                      top: index == 0 ? 0 : spacing.sm,
                      bottom: spacing.xxs,
                    ),
                    child: BankSectionHeader(
                      key: ValueKey('section-$key'),
                      title: section.tag?.name ?? l10n.bankUntagged,
                      count: section.items.length,
                      color: view.groupBy?.group.color,
                      expanded: expanded,
                      onTap: () => setState(() {
                        if (!_collapsed.remove(key)) _collapsed.add(key);
                      }),
                    ),
                  ),
                _ItemRow(:final summary, :final sectionKey) => Padding(
                  padding: EdgeInsets.only(bottom: spacing.xs),
                  child: BankQuestionCard(
                    key: ValueKey('$sectionKey/${summary.question.id}'),
                    summary: summary,
                    tags: tagsOf(summary),
                    selected: _selected.contains(summary.question.id),
                    onTap: () => _selecting
                        ? _toggleSelected(summary.question.id)
                        : context.push(
                            AppRoutes.bankQuestionEdit(summary.question.id),
                          ),
                    onLongPress: () => _toggleSelected(summary.question.id),
                  ),
                ),
              },
            ),
          ),
      ],
    );
  }

  Widget _noMatch(BankListPrefs prefs, List<ShownTag> filterTags) {
    final l10n = AppLocalizations.of(context)!;
    final query = _search.text.trim();
    return EmptyState(
      icon: Icons.filter_alt_off_outlined,
      title: l10n.bankNoMatchTitle,
      message: filterTags.isNotEmpty
          ? l10n.bankNoMatchFilters(
              filterTags.map((t) => t.tag.name).join(' · '),
            )
          : l10n.bankNoMatchSearch(query),
      action: AppButton(
        key: const Key('bankClearFilters'),
        label: l10n.bankClearFilters,
        variant: AppButtonVariant.secondary,
        onPressed: () {
          setState(_search.clear);
          if (prefs.tagIds.isNotEmpty) {
            _save(prefs.copyWith(tagIds: const {}));
          }
        },
      ),
    );
  }

  PreferredSizeWidget _selectionBar(
    AppLocalizations l10n,
    List<String> visibleIds,
  ) => AppBar(
    leading: IconButton(
      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
      icon: const Icon(Icons.close),
      onPressed: () => setState(_selected.clear),
    ),
    title: Text(l10n.bankSelectedCount(_selected.length)),
    actions: [
      TextButton(
        onPressed: () => setState(() => _selected.addAll(visibleIds)),
        child: Text(l10n.bankSelectAll),
      ),
    ],
  );

  Widget _selectionActions(AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    return Material(
      color: tokens.surface,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: tokens.border)),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.screenPaddingX,
            vertical: spacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('bankTagSelected'),
                  onPressed: _tagSelected,
                  icon: const Icon(Icons.sell_outlined),
                  label: Text(l10n.bankTagSelected),
                ),
              ),
              SizedBox(width: spacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('bankDeleteSelected'),
                  onPressed: _deleteSelected,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.bankDeleteSelected),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleSelected(String id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
  });

  void _create() => context.push(AppRoutes.bankQuestionNew);

  Future<void> _save(BankListPrefs prefs) async {
    if (widget.savedIds != null) {
      setState(() => _localPrefs = prefs);
      return;
    }
    try {
      await ref.read(settingsRepositoryProvider).saveBankListPrefs(prefs);
    } catch (_) {
      if (mounted) {
        showInfoSnackBar(
          context,
          AppLocalizations.of(context)!.bankActionFailed,
        );
      }
    }
  }

  Future<void> _openFilter(
    BankListPrefs prefs,
    List<TagGroupWithTags> groups,
    List<BankQuestionSummary> all,
  ) async {
    final query = _search.text;
    final chosen = await showBankFilterSheet(
      context,
      prefs: prefs,
      groups: groups,
      countFor: (p) =>
          buildBankList(all, prefs: p, groups: groups, query: query).matched,
    );
    if (chosen != null && mounted) await _save(chosen);
  }

  Future<void> _tagSelected() async {
    final l10n = AppLocalizations.of(context)!;
    final all = ref.read(bankQuestionSummariesProvider).value ?? const [];
    final items = [
      for (final q in all)
        if (_selected.contains(q.question.id)) q,
    ];
    if (items.isEmpty) return;
    final result = await showTagPicker(
      context,
      target: TagTarget.bankQuestion,
      itemTagIds: [for (final q in items) q.tagIds],
    );
    if (result == null || !mounted) return;
    try {
      await ref.read(tagRepositoryProvider).setTagsOfBankQuestions({
        for (final q in items) q.question.id: result.applyTo(q.tagIds),
      });
      if (mounted) setState(_selected.clear);
    } catch (_) {
      if (mounted) showInfoSnackBar(context, l10n.bankActionFailed);
    }
  }

  Future<void> _deleteSelected() async {
    final l10n = AppLocalizations.of(context)!;
    final ids = {..._selected};
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.bankDeleteTitle(ids.length),
      message: l10n.bankDeleteMessage,
      confirmLabel: l10n.bankDeleteConfirm,
      icon: Icons.delete_outline,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(questionBankRepositoryProvider).deleteBankQuestions(ids);
      if (!mounted) return;
      setState(_selected.clear);
      showInfoSnackBar(context, l10n.bankDeleted(ids.length));
    } catch (_) {
      if (mounted) showInfoSnackBar(context, l10n.bankActionFailed);
    }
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
          leadingIcon: _check(current == null),
          onPressed: () => onSelected(null),
          child: Text(l10n.bankGroupNone),
        ),
        for (final g in groups)
          MenuItemButton(
            leadingIcon: _check(g.group.id == groupById),
            onPressed: () => onSelected(g.group.id),
            child: Text(g.group.name),
          ),
      ],
      builder: (context, controller, _) => ActionChip(
        key: const Key('bankGroupChip'),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              current == null
                  ? l10n.bankGroupChipNone
                  : l10n.bankGroupChip(current.group.name),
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

/// "Mới sửa ▾": the sort order menu.
class _SortButton extends StatelessWidget {
  const _SortButton({required this.sort, required this.onSelected});

  final BankSort sort;
  final ValueChanged<BankSort> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MenuAnchor(
      menuChildren: [
        for (final s in BankSort.values)
          MenuItemButton(
            leadingIcon: _check(s == sort),
            onPressed: () => onSelected(s),
            child: Text(bankSortLabel(l10n, s)),
          ),
      ],
      builder: (context, controller, _) => TextButton.icon(
        key: const Key('bankSortButton'),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.arrow_drop_down),
        label: Text(
          bankSortLabel(l10n, sort),
          semanticsLabel:
              '${l10n.bankSortTooltip}: ${bankSortLabel(l10n, sort)}',
        ),
      ),
    );
  }
}

Widget _check(bool on) =>
    on ? const Icon(Icons.check) : const SizedBox.square(dimension: 24);
