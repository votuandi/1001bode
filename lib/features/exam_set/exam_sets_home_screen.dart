import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../data/repositories/exam_set_repository.dart';
import '../../data/repositories/tag_repository.dart';
import '../../domain/exam_list.dart';
import '../../domain/exam_set.dart';
import '../../domain/sample_exam_set.dart';
import '../../domain/tag_list.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/empty_state.dart';
import '../../ui/tag_picker.dart';
import '../../ui/undo_snack_bar.dart';
import '../dev/dev_menu_button.dart';
import '../question_bank/bank_question_card.dart';
import '../question_bank/save_to_bank_sheet.dart';
import 'exam_filter_bar.dart';
import 'exam_set_actions_sheet.dart';
import 'exam_set_card.dart';
import 'exam_set_list_filter.dart';

/// Root of the "Bộ đề" tab: the empty state (S01) or the list of exam sets
/// (S02) with search, status filter, duplicate and delete with undo.
class ExamSetsHomeScreen extends ConsumerStatefulWidget {
  const ExamSetsHomeScreen({super.key});

  @override
  ConsumerState<ExamSetsHomeScreen> createState() => _ExamSetsHomeScreenState();
}

class _ExamSetsHomeScreenState extends ConsumerState<ExamSetsHomeScreen> {
  final _search = TextEditingController();
  var _filter = ExamSetFilter.all;
  final _collapsed = <String>{};
  var _creatingSample = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    final sets = ref.watch(examSetSummariesProvider);
    final hasSets = sets.value?.isNotEmpty ?? false;
    return Scaffold(
      appBar: buildRootAppBar(
        context,
        title: l10n.tabExamSets,
        actions: const [DevMenuButton()],
      ),
      floatingActionButton: hasSets
          ? FloatingActionButton.extended(
              onPressed: _create,
              backgroundColor: tokens.accent,
              foregroundColor: tokens.onAccent,
              icon: const Icon(Icons.add),
              label: Text(l10n.examSetNew),
            )
          : null,
      body: SafeArea(
        child: switch (sets) {
          AsyncData(value: final list) when list.isNotEmpty => _list(list),
          AsyncError() => EmptyState(
            icon: Icons.error_outline,
            title: l10n.examSetsLoadError,
            message: l10n.examSetsLoadErrorMessage,
          ),
          AsyncData() => EmptyState(
            icon: Icons.description_outlined,
            title: l10n.examSetsEmptyTitle,
            message: l10n.examSetsEmptyMessage,
            action: AppButton(
              label: l10n.examSetCreateFirst,
              icon: Icons.add,
              variant: AppButtonVariant.accent,
              onPressed: _create,
            ),
            secondaryAction: AppButton(
              key: const Key('examSetTrySample'),
              label: l10n.examSetTrySample,
              variant: AppButtonVariant.text,
              loading: _creatingSample,
              onPressed: _creatingSample ? null : _trySample,
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _list(List<ExamSetSummary> all) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final tags = ref.watch(tagGroupsProvider);
    final saved = ref.watch(examListPrefsProvider);
    if (tags.hasError || saved.hasError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: l10n.examSetsLoadError,
        message: l10n.examSetsLoadErrorMessage,
        action: AppButton(
          label: l10n.tagGroupsRetry,
          onPressed: () {
            ref.invalidate(tagGroupsProvider);
            ref.invalidate(examListPrefsProvider);
          },
        ),
      );
    }
    if (!tags.hasValue || !saved.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }
    final groups = tags.requireValue.where((g) => g.group.forExamSets).toList();
    final prefs = saved.requireValue.pruned(groups);
    final matches = tagMatcher(groups, prefs.tagIds);
    final counts = countByFilter(all.where((s) => matches(s.tagIds)).toList());
    final candidates = filterExamSets(
      all,
      query: _search.text,
      filter: _filter,
    );
    final visible = sortExamSets(
      candidates.where((s) => matches(s.tagIds)).toList(),
      prefs.sort,
    );
    final group = groups
        .where((g) => g.group.id == prefs.groupById)
        .firstOrNull;
    final sections = tagSections(visible, group, (s) => s.tagIds);
    final rows = <(TagSection<ExamSetSummary>, ExamSetSummary?)>[
      for (final section in sections) ...[
        if (group != null) (section, null),
        if (group == null || !_collapsed.contains(section.tag?.id ?? ''))
          for (final item in section.items) (section, item),
      ],
    ];
    final shown = <String, ShownTag>{};
    for (final g in groups) {
      if (g.group.id == prefs.groupById) continue;
      for (final tag in g.tags) {
        shown[tag.id] = (tag: tag, color: g.group.color, order: shown.length);
      }
    }

    final now = ref.watch(clockProvider)();
    final px = spacing.screenPaddingX;
    final sample = all.where((s) => s.examSet.isSample).firstOrNull;

    return CustomScrollView(
      key: const Key('examSetList'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(px, spacing.md, px, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (sample != null) ...[
                  _SampleHint(
                    onTap: () =>
                        context.push(AppRoutes.sampleSheet(sample.examSet.id)),
                  ),
                  SizedBox(height: spacing.sm),
                ],
                TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.examSetSearchHint,
                    // Wraps at large system text sizes instead of being cut.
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
                ExamFilterBar(
                  groups: groups,
                  prefs: prefs,
                  sets: candidates,
                  onChanged: _savePrefs,
                ),
                Wrap(
                  spacing: spacing.xs,
                  runSpacing: spacing.xs,
                  children: [
                    for (final filter in ExamSetFilter.values)
                      ChoiceChip(
                        label: Text(switch (filter) {
                          ExamSetFilter.all => l10n.examSetFilterAll(
                            counts[filter]!,
                          ),
                          ExamSetFilter.draft => l10n.examSetFilterDraft(
                            counts[filter]!,
                          ),
                          ExamSetFilter.shuffled => l10n.examSetFilterShuffled(
                            counts[filter]!,
                          ),
                        }),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (visible.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.search_off,
              title: l10n.examSetsNoMatchTitle,
              message: l10n.examSetsNoMatchMessage,
            ),
          )
        else
          SliverPadding(
            // Room under the last card so the floating button never covers it.
            padding: EdgeInsets.fromLTRB(
              px,
              spacing.md,
              px,
              spacing.xxl + spacing.xl,
            ),
            // Builds only the cards on screen, so 200 sets scroll smoothly.
            sliver: SliverList.separated(
              itemCount: rows.length,
              separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
              itemBuilder: (context, index) {
                final (section, summary) = rows[index];
                final id = section.tag?.id ?? '';
                if (summary == null) {
                  return BankSectionHeader(
                    exam: true,
                    title:
                        section.tag?.name ??
                        l10n.examUntagged(group!.group.name.toLowerCase()),
                    count: section.items.length,
                    color: section.tag == null ? null : group?.group.color,
                    expanded: !_collapsed.contains(id),
                    onTap: () => setState(() {
                      if (!_collapsed.remove(id)) _collapsed.add(id);
                    }),
                  );
                }
                final cardTags = [
                  for (final tagId in summary.tagIds) ?shown[tagId],
                ]..sort((a, b) => a.order.compareTo(b.order));

                return ExamSetCard(
                  key: group == null
                      ? ValueKey(summary.examSet.id)
                      : ValueKey((id, summary.examSet.id)),
                  tags: cardTags,
                  summary: summary,
                  now: now,
                  onTap: () => context.push(
                    AppRoutes.examSetQuestions(summary.examSet.id),
                  ),
                  onMore: () => _showActions(summary),
                );
              },
            ),
          ),
      ],
    );
  }

  Future<void> _savePrefs(ExamListPrefs prefs) async {
    try {
      await ref.read(settingsRepositoryProvider).saveExamListPrefs(prefs);
    } catch (_) {
      if (mounted) {
        showInfoSnackBar(
          context,
          AppLocalizations.of(context)!.examSetActionFailed,
        );
      }
    }
  }

  Future<void> _tag(ExamSetSummary summary) async {
    final result = await showTagPicker(
      context,
      target: TagTarget.examSet,
      itemTagIds: [summary.tagIds],
    );
    if (!mounted ||
        result == null ||
        result.add.isEmpty && result.remove.isEmpty) {
      return;
    }
    try {
      await ref
          .read(tagRepositoryProvider)
          .setExamSetTags(summary.examSet.id, result.applyTo(summary.tagIds));
    } catch (_) {
      if (mounted) {
        showInfoSnackBar(
          context,
          AppLocalizations.of(context)!.examSetActionFailed,
        );
      }
    }
  }

  void _create() => context.push(AppRoutes.examSetNew);

  /// "Dùng thử bộ đề mẫu" (S01, US-33): the sample appears in the list with
  /// its hint.
  Future<void> _trySample() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _creatingSample = true);
    try {
      await ref
          .read(sampleExamSetRepositoryProvider)
          .ensureSampleExamSet(title: l10n.sampleExamSetTitle);
    } catch (_) {
      if (mounted) showInfoSnackBar(context, l10n.onboardingSampleFailed);
    } finally {
      if (mounted) setState(() => _creatingSample = false);
    }
  }

  Future<void> _showActions(ExamSetSummary summary) async {
    final action = await showExamSetActionsSheet(
      context,
      examSetId: summary.examSet.id,
      title: summary.examSet.title,
    );
    if (!mounted) return;
    switch (action) {
      case ExamSetAction.tag:
        await _tag(summary);
      case ExamSetAction.edit:
        await context.push(AppRoutes.examSetEdit(summary.examSet.id));
      case ExamSetAction.saveBank:
        await showSaveToBank(context, ref, summary.examSet);
      case ExamSetAction.duplicate:
        await _duplicate(summary.examSet);
      case ExamSetAction.delete:
        await _delete(summary);
      case ExamSetAction.grade:
      case ExamSetAction.paste:
      case ExamSetAction.word:
      case ExamSetAction.reshuffle:
      case ExamSetAction.fixAnswer:
      case null:
        break;
    }
  }

  Future<void> _duplicate(ExamSet set) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(examSetRepositoryProvider);
    try {
      await repo.duplicateExamSet(
        set.id,
        title: l10n.examSetCopyTitle(set.title),
      );
      if (mounted) showInfoSnackBar(context, l10n.examSetDuplicated);
    } catch (_) {
      if (mounted) showInfoSnackBar(context, l10n.examSetActionFailed);
    }
  }

  Future<void> _delete(ExamSetSummary summary) async {
    final l10n = AppLocalizations.of(context)!;
    final set = summary.examSet;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.examSetDeleteTitle,
      message: switch ((summary.variantTotal, summary.submissionTotal)) {
        (0, _) => l10n.examSetDeleteMessage(set.title),
        (final variants, 0) => l10n.examSetDeleteMessageVariants(
          set.title,
          variants,
        ),
        (final variants, final graded) => l10n.examSetDeleteMessageGraded(
          set.title,
          variants,
          graded,
        ),
      },
      confirmLabel: l10n.examSetDeleteConfirm,
      icon: Icons.delete_outline,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final repo = ref.read(examSetRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final DeletedExamSet? deleted;
    try {
      deleted = await repo.deleteExamSet(set.id);
    } catch (_) {
      if (mounted) showInfoSnackBar(context, l10n.examSetActionFailed);
      return;
    }
    if (deleted == null || !mounted) return;
    showUndoSnackBar(
      context,
      message: l10n.examSetDeleted,
      onUndo: () async {
        try {
          await repo.restoreExamSet(deleted!);
        } catch (_) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.examSetActionFailed)),
          );
        }
      },
      // Undo is no longer possible: its illustration files can go (US-12).
      // A failure leaves them to the sweep at the next start.
      onExpired: () => unawaited(
        repo.discardDeleted(deleted!).then((_) {}, onError: (Object _) {}),
      ),
    );
  }
}

/// "In phiếu mẫu rồi thử chấm" (US-33): opens the filled sample sheet.
class _SampleHint extends StatelessWidget {
  const _SampleHint({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return Material(
      key: const Key('sampleHint'),
      color: tokens.accentTint,
      borderRadius: BorderRadius.circular(spacing.radiusCard),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(spacing.md),
          child: Row(
            children: [
              Icon(Icons.print_outlined, color: tokens.onAccentTint),
              SizedBox(width: spacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.sampleHintTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: tokens.onAccentTint,
                      ),
                    ),
                    SizedBox(height: spacing.xxs),
                    Text(
                      l10n.sampleHintBody(
                        sampleCorrectCount,
                        sampleQuestions.length,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tokens.onAccentTint,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: tokens.onAccentTint),
            ],
          ),
        ),
      ),
    );
  }
}
