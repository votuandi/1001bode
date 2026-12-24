import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/bank_list.dart';
import '../../domain/exam_parts.dart' show QuestionTypePart;
import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../../domain/question_bank.dart';
import '../../domain/question_list.dart';
import '../../domain/tag.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/empty_state.dart';
import '../../ui/undo_snack_bar.dart';
import 'bank_filter_sheet.dart';
import 'bank_question_card.dart';

final _examTags = StreamProvider.autoDispose.family<Set<String>, String>(
  (ref, id) => ref.watch(tagRepositoryProvider).watchExamSetTagIds(id),
);

/// How many more questions the exam set takes: one number for a "4 đáp án"
/// set (null: no limit), one per part for a "3 phần" set (US-58).
class _Rooms {
  _Rooms(ExamSet exam, List<QuestionWithOptions> written)
    : _byPart = {
        for (final p in QuestionListStatus.ofSet(exam, written).parts)
          p.part: p.room,
      },
      _whole = switch (exam.questionCount) {
        null => null,
        final planned => (planned - written.length).clamp(0, planned),
      };

  final Map<SheetPart, int> _byPart;
  final int? _whole;

  Iterable<MapEntry<SheetPart, int>> get parts => _byPart.entries;

  int? get total => _byPart.isEmpty
      ? _whole
      : _byPart.values.fold<int>(0, (sum, room) => sum + room);

  /// Room left for [q] once [chosen] are added; null without a limit.
  int? left(BankQuestion q, Iterable<BankQuestion> chosen) {
    if (_byPart.isEmpty) {
      final whole = _whole;
      return whole == null ? null : whole - chosen.length;
    }
    final part = q.type.part;
    return _byPart[part]! - chosen.where((c) => c.type.part == part).length;
  }

  bool takes(BankQuestion q, Iterable<BankQuestion> chosen) =>
      (left(q, chosen) ?? 1) > 0;
}

/// K05. Filters and selection belong to this route only, independently of K01.
class BankPickerScreen extends ConsumerStatefulWidget {
  const BankPickerScreen({super.key, required this.examSetId});
  final String examSetId;
  @override
  ConsumerState<BankPickerScreen> createState() => _BankPickerState();
}

class _BankPickerState extends ConsumerState<BankPickerScreen> {
  final _selected = <String>{};
  final _search = TextEditingController();
  BankListPrefs? _filters;
  bool _saving = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.examSetId;
    final set = ref.watch(examSetProvider(id));
    final rows = ref.watch(examSetQuestionsProvider(id));
    final tags = ref.watch(_examTags(id));
    final groups = ref.watch(tagGroupsProvider);
    final bank = ref.watch(bankQuestionSummariesProvider);
    final l = AppLocalizations.of(context)!;
    Widget body;
    Widget? bottom;
    if ([set, rows, tags, groups, bank].any((v) => v.hasError)) {
      body = EmptyState(
        icon: Icons.error_outline,
        title: l.bankLoadError,
        message: l.bankLoadErrorMessage,
        action: AppButton(
          label: l.pickRetry,
          onPressed: () {
            ref.invalidate(examSetProvider(id));
            ref.invalidate(examSetQuestionsProvider(id));
            ref.invalidate(_examTags(id));
            ref.invalidate(tagGroupsProvider);
            ref.invalidate(bankQuestionSummariesProvider);
          },
        ),
      );
    } else if ([set, rows, tags, groups, bank].any((v) => !v.hasValue)) {
      body = const Center(child: CircularProgressIndicator());
    } else if (set.value == null || set.value!.status == ExamSetStatus.locked) {
      body = Center(
        child: Text(
          set.value == null
              ? l.examSetsNoMatchTitle
              : l.questionListLockedMessage,
        ),
      );
    } else if (bank.requireValue.isEmpty) {
      body = EmptyState(
        icon: Icons.inventory_2_outlined,
        title: l.bankEmptyTitle,
        message: l.bankEmptyMessage,
        action: AppButton(
          label: l.bankCreateQuestion,
          onPressed: () => context.push(AppRoutes.bankQuestionNew),
        ),
      );
    } else {
      final exam = set.value!;
      final written = rows.requireValue;
      final all = bank.requireValue;
      final rooms = _Rooms(exam, written);
      final index = ExamBankIndex(written);
      final available = {
        for (final row in all)
          if (exam.accepts(row.question.type) && !index.contains(row.question))
            row.question.id: row.question,
      };
      final selectedHashes = <String>{};
      final kept = <BankQuestion>[];
      _selected.retainWhere((id) {
        final q = available[id];
        if (q == null ||
            !rooms.takes(q, kept) ||
            !selectedHashes.add(q.contentHash)) {
          return false;
        }
        kept.add(q);
        return true;
      });
      final prefs = (_filters ?? BankListPrefs(tagIds: tags.requireValue))
          .pruned(groups.requireValue);
      body = _list(
        exam,
        rooms,
        prefs,
        all,
        groups.requireValue.where((g) => g.group.forQuestions).toList(),
        available,
        selectedHashes,
      );
      bottom = _footer(rooms, kept);
    }
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: buildAppBar(context, title: l.pickTitle),
        body: SafeArea(
          child: AbsorbPointer(absorbing: _saving, child: body),
        ),
        bottomNavigationBar: bottom,
      ),
    );
  }

  Widget _list(
    ExamSet exam,
    _Rooms rooms,
    BankListPrefs prefs,
    List<BankQuestionSummary> all,
    List<TagGroupWithTags> groups,
    Map<String, BankQuestion> available,
    Set<String> selectedHashes,
  ) {
    final l = AppLocalizations.of(context)!;
    final s = BodeSpacing.of(context);
    final theme = Theme.of(context);
    BankListView filter(BankListPrefs p) =>
        buildBankList(all, prefs: p, groups: groups, query: _search.text);
    final view = filter(prefs);
    final tags = <ShownTag>[];
    for (final g in groups) {
      for (final t in g.tags) {
        tags.add((tag: t, color: g.group.color, order: tags.length));
      }
    }
    final candidates = {
      for (final section in view.sections)
        for (final item in section.items)
          if (available.containsKey(item.question.id) &&
              !selectedHashes.contains(item.question.contentHash))
            item.question.id: item.question,
    };
    final capacity = rooms.total;
    final chosen = [for (final id in _selected) available[id]!];
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: s.screenPaddingX,
            vertical: s.sm,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  [
                    exam.title,
                    if (capacity != null) l.pickCapacity(capacity),
                  ].join(' · '),
                  style: theme.textTheme.bodyMedium,
                ),
                SizedBox(height: s.sm),
                TextField(
                  key: const Key('bankPickSearch'),
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l.bankSearchHint(all.length),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            tooltip: MaterialLocalizations.of(context)
                                .deleteButtonTooltip,
                            onPressed: () => setState(_search.clear),
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                SizedBox(height: s.xs),
                Wrap(
                  spacing: s.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.tune),
                      label: Text(
                        [
                          l.bankFilter,
                          if (prefs.tagIds.isNotEmpty) prefs.tagIds.length,
                        ].join(' '),
                      ),
                      onPressed: () async {
                        final chosen = await showBankFilterSheet(
                          context,
                          prefs: prefs,
                          groups: groups,
                          countFor: (p) => filter(p).matched,
                        );
                        if (mounted && chosen != null) {
                          setState(() => _filters = chosen);
                        }
                      },
                    ),
                    for (final t in tags)
                      if (prefs.tagIds.contains(t.tag.id))
                        InputChip(
                          label: Text(t.tag.name),
                          onDeleted: () => setState(
                            () => _filters = prefs.copyWith(
                              tagIds: {...prefs.tagIds}..remove(t.tag.id),
                            ),
                          ),
                        ),
                  ],
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l.pickMatched(view.matched),
                      style: theme.textTheme.titleSmall,
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.shuffle),
                      label: Text(l.pickRandom),
                      onPressed:
                          !candidates.values.any((q) => rooms.takes(q, chosen))
                          ? null
                          : () => setState(() {
                              final shuffled = candidates.values.toList()
                                ..shuffle();
                              final hashes = <String>{};
                              final picked = [...chosen];
                              for (final q in shuffled) {
                                if (!rooms.takes(q, picked) ||
                                    !hashes.add(q.contentHash)) {
                                  continue;
                                }
                                picked.add(q);
                                _selected.add(q.id);
                                // Without a limit, one at a time.
                                if (capacity == null) break;
                              }
                            }),
                    ),
                  ],
                ),
                if (view.matched == 0) ...[
                  Text(l.bankNoMatchTitle),
                  TextButton(
                    onPressed: () => setState(() {
                      _search.clear();
                      _filters = const BankListPrefs();
                    }),
                    child: Text(l.bankClearFilters),
                  ),
                ],
              ],
            ),
          ),
        ),
        for (final section in view.sections) ...[
          if (view.groupBy != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(s.md),
                child: Text(
                  section.tag?.name ?? l.bankUntagged,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: s.screenPaddingX),
            sliver: SliverList.builder(
              itemCount: section.items.length,
              itemBuilder: (context, i) {
                final item = section.items[i];
                final q = item.question;
                final selected = _selected.contains(q.id);
                final added = !available.containsKey(q.id);
                final disabled =
                    added ||
                    (!selected && selectedHashes.contains(q.contentHash));
                return Padding(
                  padding: EdgeInsets.only(bottom: s.xs),
                  child: Opacity(
                    opacity: disabled ? 0.55 : 1,
                    child: BankQuestionCard(
                      summary: item,
                      tags: [
                        for (final t in tags)
                          if (item.tagIds.contains(t.tag.id)) t,
                      ],
                      selected: selected,
                      alreadyAdded: added,
                      wrongType: !exam.accepts(q.type),
                      picking: true,
                      onTap: disabled ? null : () => _toggle(q, rooms, chosen),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  void _toggle(BankQuestion q, _Rooms rooms, List<BankQuestion> chosen) {
    final id = q.id;
    if (!_selected.contains(id) && !rooms.takes(q, chosen)) {
      HapticFeedback.lightImpact();
      final l = AppLocalizations.of(context)!;
      final part = q.type.part;
      showInfoSnackBar(context, switch (rooms.parts
          .where((p) => p.key == part)
          .firstOrNull
          ?.value) {
        null => l.pickFull(rooms.total ?? 0),
        final room => l.pickPartFull(part.numeral, room),
      });
      return;
    }
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  Widget _footer(_Rooms rooms, List<BankQuestion> chosen) {
    final capacity = rooms.total;
    final l = AppLocalizations.of(context)!;
    final s = BodeSpacing.of(context);
    final count = _selected.length;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: s.screenPaddingX,
          vertical: s.sm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  l.pickSelected(count),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (rooms.parts.isNotEmpty)
                  Text(
                    key: const Key('pickPartRooms'),
                    [
                      for (final MapEntry(key: part, value: room)
                          in rooms.parts)
                        l.examPartRoom(
                          part.numeral,
                          room -
                              chosen.where((q) => q.type.part == part).length,
                        ),
                    ].join(' · '),
                  )
                else if (capacity != null)
                  Text(l.pickRemaining(capacity - count)),
              ],
            ),
            SizedBox(height: s.xs),
            AppButton(
              label: l.pickAdd(count),
              loading: _saving,
              onPressed:
                  count == 0 ||
                      _saving ||
                      (capacity != null && count > capacity)
                  ? null
                  : _save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ids = _selected.toList();
    try {
      await ref
          .read(questionBankRepositoryProvider)
          .appendFromBank(widget.examSetId, ids);
      if (mounted) context.pop(ids.length);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showInfoSnackBar(context, AppLocalizations.of(context)!.bankActionFailed);
    }
  }
}
