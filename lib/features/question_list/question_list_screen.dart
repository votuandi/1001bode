import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../data/repositories/exam_set_repository.dart';
import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../../domain/question_list.dart';
import '../../domain/scoring.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/empty_state.dart';
import '../../ui/undo_snack_bar.dart';
import '../answer_fix/answer_change_log.dart';
import '../exam_set/exam_set_actions_sheet.dart';
import '../exam_set/exam_set_part_fields.dart' show examPartTitle;
import '../question_bank/save_to_bank_sheet.dart';
import '../results/results_tab.dart';
import '../variant/shuffle_flow.dart';
import '../variant/shuffle_sheet.dart';
import '../variant/variant_list_tab.dart';
import '../exam_set/exam_set_form_logic.dart' show maxQuestionCount;
import 'question_group_dialog.dart';
import 'question_list_tile.dart';

/// Questions of one exam set (S05, US-13): reorder by dragging, delete by
/// swiping left with undo, add the next question and see whether the set is
/// ready to shuffle. A locked set shows its questions read-only.
class QuestionListScreen extends ConsumerStatefulWidget {
  const QuestionListScreen({
    super.key,
    required this.examSetId,
    this.initialTab = 0,
  });

  final String examSetId;

  /// Tab shown first: 0 questions, 1 variants, 2 results.
  final int initialTab;

  /// Index of the results tab (US-26).
  static const resultsTab = 2;

  @override
  ConsumerState<QuestionListScreen> createState() => _QuestionListScreenState();
}

class _QuestionListScreenState extends ConsumerState<QuestionListScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: 3,
    vsync: this,
    initialIndex: widget.initialTab.clamp(0, 2),
  )..addListener(_onTab);

  /// The tab shown; the action bar belongs to the questions tab only.
  late var _tab = _tabs.index;

  /// Order shown right after a drag, until the database emits it.
  List<String>? _order;

  /// Questions swiped away whose removal the database has not emitted yet.
  final _hidden = <String>{};

  final _selected = <String>{};
  void _toggle(String id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
  });
  Future<void> _saveSelected(ExamSet set) async {
    final saved = await showSaveToBank(
      _snack,
      ref,
      set,
      selection: {..._selected},
    );
    if (saved && mounted) setState(_selected.clear);
  }

  var _duplicating = false;

  /// A shuffle flow is open; a second tap does nothing.
  var _shuffling = false;

  final _scaffoldKey = GlobalKey<ScaffoldState>();

  /// Context under this screen's [ScaffoldMessenger], for its snackbars.
  BuildContext get _snack => _scaffoldKey.currentContext ?? context;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _onTab() {
    if (_tabs.index != _tab) setState(() => _tab = _tabs.index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.listen(examSetQuestionsProvider(widget.examSetId), (_, next) {
      final rows = next.value;
      if (rows == null) return;
      final ids = [for (final q in rows) q.question.id];
      final order = _order;
      if (_hidden.isEmpty && (order == null || !_sameOrder(order, ids))) {
        if (order != null) setState(() => _order = null);
        return;
      }
      setState(() {
        _hidden.removeWhere((id) => !ids.contains(id));
        if (order != null && _sameOrder(order, ids)) _order = null;
      });
    });
    final setValue = ref.watch(examSetProvider(widget.examSetId));
    final questionsValue = ref.watch(
      examSetQuestionsProvider(widget.examSetId),
    );

    final set = setValue.value;
    if (setValue.hasError ||
        questionsValue.hasError ||
        (setValue.hasValue && set == null)) {
      return Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: EmptyState(
            icon: Icons.error_outline,
            title: set == null && !setValue.hasError
                ? l10n.examSetLoadFailed
                : l10n.questionListLoadFailed,
            message: l10n.examSetLoadFailedMessage,
          ),
        ),
      );
    }
    final questions = questionsValue.value;
    if (set == null || questions == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final variants =
        ref.watch(examSetVariantsProvider(widget.examSetId)).value ?? const [];
    final graded =
        ref.watch(examSetSubmissionCountProvider(widget.examSetId)).value ?? 0;
    final codes = [for (final v in variants) v.code];

    final shown = _shown(questions);
    final ids = {for (final row in shown) row.question.id};
    _selected.retainAll(ids);
    final selecting = _selected.isNotEmpty;
    final spacing = BodeSpacing.of(context);
    final status = QuestionListStatus.ofSet(set, shown);
    final threeParts = set.kind == ExamSetKind.threeParts;
    final places = _places(set, shown);
    final planned = set.questionCount;
    final locked = set.status == ExamSetStatus.locked;
    // Its own messenger: snackbars of this screen sit above its action bar,
    // not above the tab bar of the app shell (which would cover the buttons).
    return PopScope(
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(_selected.clear);
      },
      child: ScaffoldMessenger(
        child: Scaffold(
          key: _scaffoldKey,
          appBar: selecting
              ? AppBar(
                  leading: CloseButton(
                    onPressed: () => setState(_selected.clear),
                  ),
                  titleSpacing: 0,
                  title: Text(l10n.bankSelectedCount(_selected.length)),
                  actions: [
                    TextButton(
                      onPressed: () => setState(() => _selected.addAll(ids)),
                      child: Text(l10n.bankSelectAll),
                    ),
                  ],
                )
              : AppBar(
                  titleSpacing: 0,
                  title: _Title(set: set),
                  actions: [
                    IconButton(
                      tooltip: l10n.examSetMoreActions,
                      icon: const Icon(Icons.more_vert),
                      onPressed: () => unawaited(
                        _showActions(set, codes: codes, status: status),
                      ),
                    ),
                  ],
                  bottom: TabBar(
                    controller: _tabs,
                    tabs: [
                      Tab(
                        text: planned == null
                            ? l10n.questionListTabQuestionsCount(status.written)
                            : l10n.questionListTabQuestions(
                                status.written,
                                planned,
                              ),
                      ),
                      Tab(text: l10n.questionListTabVariants),
                      Tab(
                        text: graded == 0
                            ? l10n.questionListTabResults
                            : l10n.questionListTabResultsCount(graded),
                      ),
                    ],
                  ),
                ),
          // A Scaffold slot, so snackbars appear above the buttons.
          bottomNavigationBar: selecting
              ? SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(spacing.sm),
                    child: AppButton(
                      label: l10n.bankEditorSaveToBank,
                      onPressed: () => _saveSelected(set),
                    ),
                  ),
                )
              : switch (_tab) {
                  0 => _BottomBar(
                    threeParts: threeParts,
                    locked: locked,
                    status: status,
                    duplicating: _duplicating,
                    onAdd: () => _chooseSource(set, status),
                    onDuplicate: () => unawaited(_duplicateToEdit(set)),
                    onShuffle: () => unawaited(
                      _shuffle(set, status, ShuffleSheetMode.first, codes),
                    ),
                    onExplain: _explain,
                  ),
                  2
                      when !threeParts &&
                          (graded > 0 ||
                              (variants.isNotEmpty &&
                                  ref
                                          .watch(rosterProvider(set.id))
                                          .value
                                          ?.names
                                          .isNotEmpty ==
                                      true)) =>
                    ResultsBottomBar(
                      set: set,
                      onGrade: () => unawaited(
                        context.push(AppRoutes.gradingCamera(set.id)),
                      ),
                    ),
                  _ => null,
                },
          body: selecting
              ? ListView.separated(
                  padding: EdgeInsets.all(spacing.screenPaddingX),
                  itemCount: shown.length,
                  separatorBuilder: (_, _) => SizedBox(height: spacing.xs),
                  itemBuilder: (_, i) {
                    final row = shown[i];
                    final (:part, :index) = places[row.question.id]!;
                    final tile = QuestionListTile(
                      question: row,
                      number: index + 1,
                      part: part,
                      selected: _selected.contains(row.question.id),
                      onTap: () => _toggle(row.question.id),
                    );
                    if (part == null || index > 0) return tile;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _PartHeader(
                          status: status.partStatus(part)!,
                          points: set.partPoints?.of(part),
                        ),
                        tile,
                      ],
                    );
                  },
                )
              : TabBarView(
                  controller: _tabs,
                  children: [
                    if (threeParts)
                      _partsTab(l10n, set, shown, status, places)
                    else
                      _questionsTab(l10n, set, shown, status, places),
                    if (threeParts)
                      const _NotYetTab()
                    else
                      VariantListTab(
                        examSetId: widget.examSetId,
                        onAddVariants: () => unawaited(
                          _shuffle(
                            set,
                            status,
                            ShuffleSheetMode.addMore,
                            codes,
                          ),
                        ),
                        onDuplicate: _duplicating
                            ? null
                            : () => unawaited(_duplicateToEdit(set)),
                      ),
                    if (threeParts)
                      const _NotYetTab()
                    else
                      ResultsTab(
                        examSetId: widget.examSetId,
                        maxScore: set.maxScore,
                        onStartGrading: codes.isEmpty
                            ? null
                            : () => unawaited(
                                context.push(AppRoutes.gradingCamera(set.id)),
                              ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  List<QuestionWithOptions> _shown(List<QuestionWithOptions> questions) {
    final visible = [
      for (final q in questions)
        if (!_hidden.contains(q.question.id)) q,
    ];
    final order = _order;
    if (order == null) return visible;
    final byId = {for (final q in visible) q.question.id: q};
    final ordered = [for (final id in order) ?byId[id]];
    return ordered.length == visible.length ? ordered : visible;
  }

  /// Where each question is shown and numbered: within its part in a
  /// "3 phần" set, within the whole set otherwise.
  static Map<String, QuestionPlace> _places(
    ExamSet set,
    List<QuestionWithOptions> questions,
  ) => {
    for (final part
        in set.kind == ExamSetKind.threeParts ? SheetPart.values : const [null])
      for (final (i, q) in questionsOfPart(questions, part).indexed)
        q.question.id: (part: part, index: i),
  };

  /// One question, or a passage with its questions; [dragIndex] is its place
  /// in the list it can be dragged in, null when it cannot.
  Widget _block(
    AppLocalizations l10n,
    ExamSet set,
    QuestionListStatus status,
    Map<String, QuestionPlace> places,
    List<QuestionWithOptions> block,
    int? dragIndex,
  ) {
    final locked = set.status == ExamSetStatus.locked;
    final first = block.first.question;
    Widget rowAt(int offset) {
      final q = block[offset];
      final place = places[q.question.id]!;
      final tile = QuestionListTile(
        question: q,
        number: place.index + 1,
        part: place.part,
        dragIndex: offset == 0 ? dragIndex : null,
        onLongPress: () => _toggle(q.question.id),
        onTap: () => _openQuestion(place),
      );
      return locked ? tile : _dismissible(l10n, q, place, tile);
    }

    if (first.groupId == null) return rowAt(0);
    final theme = Theme.of(context);
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text(first.passage ?? '', style: theme.textTheme.bodyLarge),
            trailing: locked
                ? null
                : IconButton(
                    tooltip: l10n.questionPassage,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _group(set, status, first),
                  ),
          ),
          for (var j = 0; j < block.length; j++) rowAt(j),
        ],
      ),
    );
  }

  /// The questions of a "3 phần" set (US-58): one list per part, so a
  /// question can only be dragged within its own.
  Widget _partsTab(
    AppLocalizations l10n,
    ExamSet set,
    List<QuestionWithOptions> questions,
    QuestionListStatus status,
    Map<String, QuestionPlace> places,
  ) {
    final spacing = BodeSpacing.of(context);
    final locked = set.status == ExamSetStatus.locked;
    final side = EdgeInsets.symmetric(horizontal: spacing.screenPaddingX);
    final all = questionBlocks(questions);
    final blocks = {
      for (final part in SheetPart.values)
        part: questionBlocks(questionsOfPart(questions, part)),
    };
    // Place of a block of a part among all blocks, to store the move.
    int inAll(SheetPart part, int i) {
      final id = blocks[part]![i].first.question.id;
      return all.indexWhere((b) => b.first.question.id == id);
    }

    Widget item(SheetPart part, int i, {required bool drag}) => Padding(
      key: ValueKey(blocks[part]![i].first.question.id),
      padding: EdgeInsets.only(bottom: spacing.xs),
      child: _block(
        l10n,
        set,
        status,
        places,
        blocks[part]![i],
        drag ? i : null,
      ),
    );

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.all(spacing.screenPaddingX),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (locked)
                  const _LockedBanner()
                else if (!status.readyToShuffle && status.written > 0)
                  _NotReadyBanner(status: status, onGoTo: _openQuestion),
                if (locked || !status.readyToShuffle && status.written > 0)
                  SizedBox(height: spacing.sm),
                Text(
                  l10n.threePartsNotYetMessage,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        for (final part in status.parts) ...[
          SliverPadding(
            padding: side,
            sliver: SliverToBoxAdapter(
              child: _PartHeader(
                status: part,
                points: set.partPoints?.of(part.part),
                onAdd: locked || part.room == 0
                    ? null
                    : () => unawaited(_chooseSource(set, status, part.part)),
              ),
            ),
          ),
          SliverPadding(
            padding: side.copyWith(bottom: spacing.md),
            sliver: locked
                ? SliverList.builder(
                    itemCount: blocks[part.part]!.length,
                    itemBuilder: (_, i) => item(part.part, i, drag: false),
                  )
                : SliverReorderableList(
                    itemCount: blocks[part.part]!.length,
                    itemBuilder: (_, i) => item(part.part, i, drag: true),
                    proxyDecorator: (child, _, _) =>
                        Material(elevation: 6, child: child),
                    onReorderItem: (from, to) => unawaited(
                      _move(all, inAll(part.part, from), inAll(part.part, to)),
                    ),
                  ),
          ),
        ],
      ],
    );
  }

  Widget _questionsTab(
    AppLocalizations l10n,
    ExamSet set,
    List<QuestionWithOptions> questions,
    QuestionListStatus status,
    Map<String, QuestionPlace> places,
  ) {
    final spacing = BodeSpacing.of(context);
    final locked = set.status == ExamSetStatus.locked;
    final header = Padding(
      padding: EdgeInsets.only(bottom: spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (locked) ...[
            const _LockedBanner(),
            AnswerChangeLog(examSetId: set.id),
          ] else if (!status.readyToShuffle && status.written > 0)
            _NotReadyBanner(status: status, onGoTo: _openQuestion),
          if (locked || status.written > 0) SizedBox(height: spacing.sm),
          Text(
            l10n.questionListWritten(status.written),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );

    final Widget list;
    if (questions.isEmpty) {
      list = EmptyState(
        icon: Icons.quiz_outlined,
        title: l10n.questionListEmptyTitle,
        message: l10n.questionListEmptyMessage,
        action: locked || !status.canAdd
            ? null
            : AppButton(
                label: l10n.questionListAdd,
                icon: Icons.add,
                onPressed: () => _chooseSource(set, status),
              ),
      );
    } else {
      final padding = EdgeInsets.all(spacing.screenPaddingX);
      final blocks = questionBlocks(questions);
      Widget blockAt(int i) =>
          _block(l10n, set, status, places, blocks[i], locked ? null : i);

      list = locked
          ? ListView.separated(
              padding: padding,
              itemCount: blocks.length + 1,
              separatorBuilder: (_, i) =>
                  SizedBox(height: i == 0 ? 0 : spacing.xs),
              itemBuilder: (_, i) => i == 0 ? header : blockAt(i - 1),
            )
          : ReorderableListView.builder(
              padding: padding,
              header: header,
              buildDefaultDragHandles: false,
              itemCount: blocks.length,
              onReorderItem: (from, to) => unawaited(_move(blocks, from, to)),
              itemBuilder: (_, i) => Padding(
                key: ValueKey(blocks[i].first.question.id),
                padding: EdgeInsets.only(bottom: spacing.xs),
                child: blockAt(i),
              ),
            );
    }

    return list;
  }

  Widget _dismissible(
    AppLocalizations l10n,
    QuestionWithOptions question,
    QuestionPlace place,
    Widget child,
  ) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final number = place.index + 1;
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(
          label: switch (place.part) {
            null => l10n.questionListDeleteAction(number),
            final part => l10n.examPartDeleteAction(part.numeral, number),
          },
        ): () =>
            unawaited(_delete(question, place)),
      },
      child: Dismissible(
        key: ValueKey('dismiss-${question.question.id}'),
        direction: DismissDirection.endToStart,
        background: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.error,
            borderRadius: BorderRadius.circular(spacing.radiusControl),
          ),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: spacing.lg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.delete_outline, color: theme.colorScheme.onError),
                  SizedBox(width: spacing.xs),
                  Text(
                    l10n.questionListDelete,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onError,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        onDismissed: (_) => unawaited(_delete(question, place)),
        child: child,
      ),
    );
  }

  /// Four-answer questions that still fit: all of a "4 đáp án" set, Phần I
  /// of a "3 phần" one.
  static int _mcqRoom(QuestionListStatus status) =>
      status.partStatus(SheetPart.multipleChoice)?.room ??
      (status.planned ?? maxQuestionCount) - status.written;

  Future<void> _group(
    ExamSet set,
    QuestionListStatus status, [
    Question? group,
  ]) async {
    final result = await showDialog<GroupInput>(
      context: context,
      builder: (_) =>
          QuestionGroupDialog(limit: _mcqRoom(status), group: group),
    );
    if (result == null || !mounted) return;
    final repo = ref.read(examSetRepositoryProvider);
    try {
      if (group == null) {
        await repo.addQuestionGroup(
          set.id,
          passage: result.passage,
          count: result.count,
          shuffleWithinGroup: result.shuffle,
        );
      } else {
        await repo.updateQuestionGroup(
          set.id,
          group.groupId!,
          passage: result.passage,
          shuffleWithinGroup: result.shuffle,
        );
      }
    } catch (_) {
      if (mounted) {
        showInfoSnackBar(
          _snack,
          AppLocalizations.of(context)!.examSetActionFailed,
        );
      }
    }
  }

  /// Asks how to add questions, to [part] or, when null, to the first part
  /// with room. Passages and pasted questions have four answers, so they are
  /// offered for Phần I only.
  Future<void> _chooseSource(
    ExamSet set,
    QuestionListStatus status, [
    SheetPart? part,
  ]) async {
    final target = part ?? status.firstPartWithRoom?.part;
    final mcq = target == null || target == SheetPart.multipleChoice;
    final l10n = AppLocalizations.of(context)!;
    final source = await showModalBottomSheet<_Source>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.bankAddTooltip,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              for (final (source, icon, title) in [
                (_Source.write, Icons.edit_outlined, l10n.pickWrite),
                if (mcq && _mcqRoom(status) >= 2)
                  (
                    _Source.group,
                    Icons.library_books_outlined,
                    l10n.addQuestionGroup,
                  ),
                (_Source.bank, Icons.inventory_2_outlined, l10n.pickTitle),
                if (mcq) (_Source.paste, Icons.content_paste, l10n.pickPaste),
              ])
                ListTile(
                  leading: Icon(icon),
                  title: Text(title),
                  onTap: () => Navigator.pop(context, source),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    switch (source) {
      case _Source.group:
        await _group(set, status);
      case _Source.write:
        _openQuestion((
          part: target,
          index: target == null
              ? status.written
              : status.partStatus(target)!.written,
        ));
      case _Source.bank:
        final added = await context.push<int>(AppRoutes.pickQuestions(set.id));
        if (added != null && mounted) {
          showInfoSnackBar(_snack, l10n.pickAdded(added));
        }
      case _Source.paste:
        await _paste(set);
      case null:
        return;
    }
  }

  Future<void> _paste(ExamSet set) async {
    final added = await context.push<int>(AppRoutes.pasteQuestions(set.id));
    if (added != null && mounted) {
      showInfoSnackBar(_snack, AppLocalizations.of(context)!.pasteAdded(added));
    }
  }

  void _openQuestion(QuestionPlace place) => unawaited(
    context.push(
      AppRoutes.questionEditor(
        widget.examSetId,
        index: place.index,
        part: place.part,
      ),
    ),
  );

  Future<void> _move(
    List<List<QuestionWithOptions>> blocks,
    int from,
    int to,
  ) async {
    if (from == to) return;
    final moved = blocks.toList();
    moved.insert(to, moved.removeAt(from));
    final ids = [
      for (final block in moved)
        for (final row in block) row.question.id,
    ];
    setState(() => _order = ids);
    try {
      await ref
          .read(examSetRepositoryProvider)
          .moveQuestion(widget.examSetId, from: from, to: to);
    } catch (_) {
      if (!mounted) return;
      setState(() => _order = null);
      showInfoSnackBar(
        _snack,
        AppLocalizations.of(context)!.examSetActionFailed,
      );
    }
  }

  Future<void> _delete(
    QuestionWithOptions question,
    QuestionPlace place,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(examSetRepositoryProvider);
    final messenger = ScaffoldMessenger.of(_snack);
    final id = question.question.id;
    setState(() {
      _hidden.add(id);
      _order = null;
    });
    final DeletedQuestion? deleted;
    try {
      deleted = await repo.removeQuestion(id);
    } catch (_) {
      if (!mounted) return;
      setState(() => _hidden.remove(id));
      showInfoSnackBar(_snack, l10n.examSetActionFailed);
      return;
    }
    if (deleted == null || !mounted) return;
    showUndoSnackBar(
      _snack,
      message: switch (place.part) {
        null => l10n.questionListDeleted(place.index + 1),
        final part => l10n.examPartDeleted(part.numeral, place.index + 1),
      },
      onUndo: () async {
        try {
          await repo.restoreQuestion(deleted!);
        } catch (_) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.examSetActionFailed)),
          );
        }
      },
      // Undo is no longer possible: its illustration files can go (US-12).
      // A failure leaves them to the sweep at the next start.
      onExpired: () => unawaited(
        repo.discardDeletedQuestion(deleted!).then((_) {}, onError: (_) {}),
      ),
    );
  }

  /// Runs "Trộn đề", "Thêm mã đề" or "Trộn lại toàn bộ" and shows the
  /// variants once they are stored.
  Future<void> _shuffle(
    ExamSet set,
    QuestionListStatus status,
    ShuffleSheetMode mode,
    List<int> codes,
  ) async {
    if (_shuffling) return;
    final l10n = AppLocalizations.of(context)!;
    _shuffling = true;
    try {
      final created = await runShuffleFlow(
        context,
        ref,
        examSet: set,
        questionCount: status.written,
        mode: mode,
        codes: codes,
      );
      if (created == null || !mounted) return;
      _tabs.animateTo(1);
      showInfoSnackBar(_snack, l10n.shuffleCreated(created));
    } catch (_) {
      if (mounted) showInfoSnackBar(_snack, l10n.shuffleFailed);
    } finally {
      _shuffling = false;
    }
  }

  /// "Trộn đề" or "Thêm câu" tapped while off: say why.
  void _explain(String message, QuestionPlace? goTo) {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(_snack)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: goTo == null
              ? null
              : SnackBarAction(
                  label: switch (goTo.part) {
                    null => l10n.questionListGoToQuestion(goTo.index + 1),
                    final part => l10n.examPartGoToQuestion(
                      part.numeral,
                      goTo.index + 1,
                    ),
                  },
                  onPressed: () => _openQuestion(goTo),
                ),
        ),
      );
  }

  Future<void> _showActions(
    ExamSet set, {
    required List<int> codes,
    required QuestionListStatus status,
  }) async {
    final action = await showExamSetActionsSheet(
      context,
      title: set.title,
      actions: [
        if (codes.isNotEmpty) ExamSetAction.grade,
        ExamSetAction.edit,
        if (set.status != ExamSetStatus.locked) ExamSetAction.paste,
        if (set.status != ExamSetStatus.locked) ExamSetAction.word,
        if (codes.isNotEmpty) ExamSetAction.reshuffle,
        if (set.status == ExamSetStatus.locked && codes.isNotEmpty)
          ExamSetAction.fixAnswer,
        if (status.written > 0) ExamSetAction.saveBank,
        ExamSetAction.duplicate,
      ],
      examSetId: set.id,
    );
    if (!mounted) return;
    switch (action) {
      case ExamSetAction.grade:
        await context.push(AppRoutes.gradingCamera(set.id));
      case ExamSetAction.edit:
        await context.push(AppRoutes.examSetEdit(set.id));
      case ExamSetAction.fixAnswer:
        await context.push(AppRoutes.answerFix(set.id));
      case ExamSetAction.paste:
        await _paste(set);
      case ExamSetAction.word:
        final added = await context.push<int>(AppRoutes.wordQuestions(set.id));
        if (mounted && added != null && added > 0) {
          showInfoSnackBar(
            _snack,
            AppLocalizations.of(context)!.pasteAdded(added),
          );
        }
      case ExamSetAction.reshuffle:
        await _shuffle(set, status, ShuffleSheetMode.reshuffle, codes);
      case ExamSetAction.saveBank:
        await showSaveToBank(_snack, ref, set);
      case ExamSetAction.duplicate:
        await _duplicateToEdit(set);
      case ExamSetAction.tag:
      case ExamSetAction.delete:
      case null:
        break;
    }
  }

  /// Copies the set as a new draft and opens the copy's questions.
  Future<void> _duplicateToEdit(ExamSet set) async {
    if (_duplicating) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _duplicating = true);
    try {
      final copy = await ref
          .read(examSetRepositoryProvider)
          .duplicateExamSet(set.id, title: l10n.examSetCopyTitle(set.title));
      if (!mounted) return;
      // The copy's list, titled "… (bản sao)", is the confirmation.
      context.pushReplacement(AppRoutes.examSetQuestions(copy.id));
    } catch (_) {
      if (!mounted) return;
      setState(() => _duplicating = false);
      showInfoSnackBar(_snack, l10n.examSetActionFailed);
    }
  }
}

bool _sameOrder(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Title and "Toán · Lớp 10 · 20 câu · 10 điểm" of the app bar.
class _Title extends StatelessWidget {
  const _Title({required this.set});

  final ExamSet set;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final meta = switch ((set.subject, set.grade)) {
      (final String subject, final int grade) => l10n.examSetSubjectAndGrade(
        subject,
        grade,
      ),
      (final String subject, null) => subject,
      (null, final int grade) => l10n.examSetGrade(grade),
      (null, null) => null,
    };
    final count = set.questionCount;
    final score = formatScore(set.maxScore);
    final subtitle = switch ((meta, count)) {
      (final String meta, final int count) => l10n.questionListMeta(
        meta,
        count,
        score,
      ),
      (null, final int count) => l10n.questionListMetaNoSubject(count, score),
      (final String meta, null) => meta,
      (null, null) => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          set.title,
          style: theme.textTheme.titleLarge,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null)
          Text(
            subtitle,
            style: theme.textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}

/// Why the set cannot be shuffled yet, with a link to the question to fix.
String notReadyMessage(AppLocalizations l10n, QuestionListStatus status) {
  final incomplete = status.incomplete.length;
  final unwritten = status.unwritten;
  final over = status.parts.where((p) => p.overPlanned).firstOrNull;
  if (over != null) {
    return l10n.examPartOverPlanned(
      over.part.numeral,
      over.written,
      over.planned ?? over.part.maxQuestions,
    );
  }
  if (status.overPlanned) {
    return l10n.questionListOverPlanned(status.written, status.planned!);
  }
  if (unwritten > 0 && incomplete > 0) {
    return l10n.questionListNotReadyBoth(unwritten, incomplete);
  }
  if (unwritten > 0) return l10n.questionListNotReadyUnwritten(unwritten);
  if (incomplete > 0) return l10n.questionListNotReadyIncomplete(incomplete);
  return l10n.questionListNotReadyEmpty;
}

class _NotReadyBanner extends StatelessWidget {
  const _NotReadyBanner({required this.status, required this.onGoTo});

  final QuestionListStatus status;
  final ValueChanged<QuestionPlace> onGoTo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final target = status.nextPlaceToFix;
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.accentTint,
          borderRadius: BorderRadius.circular(spacing.radiusControl),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            spacing.sm,
            spacing.xxs,
            spacing.xxs,
            spacing.xxs,
          ),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: tokens.onAccentTint),
              SizedBox(width: spacing.xs),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: spacing.xs),
                  child: Text(
                    notReadyMessage(l10n, status),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
              if (target != null)
                TextButton(
                  key: const Key('questionListGoTo'),
                  style: TextButton.styleFrom(
                    foregroundColor: tokens.onAccentTint,
                  ),
                  onPressed: () => onGoTo(target),
                  child: Text(switch (target.part) {
                    null => l10n.questionListGoTo(target.index + 1),
                    final part => l10n.examPartQuestion(
                      part.numeral,
                      target.index + 1,
                    ),
                  }),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Phần II · Đúng/Sai", how much of it is written and what it is worth.
class _PartHeader extends StatelessWidget {
  const _PartHeader({required this.status, required this.points, this.onAdd});

  final PartStatus status;
  final double? points;

  /// Null while nothing can be added.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final part = status.part;
    final worth = formatScore(points ?? 0);
    return Padding(
      padding: EdgeInsets.only(bottom: spacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    examPartTitle(l10n, part),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  key: Key('partProgress.${part.name}'),
                  switch (status.planned) {
                    null => l10n.examPartWritten(status.written),
                    0 when status.written == 0 => l10n.examPartUnused,
                    final planned when part == SheetPart.trueFalse =>
                      l10n.examPartProgressMax(status.written, planned, worth),
                    final planned => l10n.examPartProgress(
                      status.written,
                      planned,
                      worth,
                    ),
                  },
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (onAdd != null)
            IconButton(
              key: Key('partAdd.${part.name}'),
              tooltip: l10n.examPartAdd(part.numeral),
              icon: const Icon(Icons.add),
              onPressed: onAdd,
            ),
        ],
      ),
    );
  }
}

/// Variants and results of a "3 phần" set, which later stories bring.
class _NotYetTab extends StatelessWidget {
  const _NotYetTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      icon: Icons.hourglass_empty,
      title: l10n.threePartsNotYetTitle,
      message: l10n.threePartsNotYetMessage,
    );
  }
}

class _LockedBanner extends StatelessWidget {
  const _LockedBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.primaryTint,
        borderRadius: BorderRadius.circular(spacing.radiusControl),
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lock_outline, color: tokens.primary),
            SizedBox(width: spacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.questionListLocked,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: tokens.primary,
                    ),
                  ),
                  SizedBox(height: spacing.xxs),
                  Text(
                    l10n.questionListLockedMessage,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Thêm câu" and "Trộn đề", or "Nhân bản để sửa" for a locked set.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.threeParts,
    required this.locked,
    required this.status,
    required this.duplicating,
    required this.onAdd,
    required this.onDuplicate,
    required this.onShuffle,
    required this.onExplain,
  });

  /// Shuffling a "3 phần" set comes with US-59.
  final bool threeParts;
  final bool locked;
  final QuestionListStatus status;
  final bool duplicating;
  final VoidCallback onAdd;
  final VoidCallback onDuplicate;
  final VoidCallback onShuffle;
  final void Function(String message, QuestionPlace? goTo) onExplain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);

    final Widget content;
    if (locked) {
      content = AppButton(
        key: const Key('questionListDuplicate'),
        label: l10n.questionListDuplicateToEdit,
        icon: Icons.content_copy_outlined,
        loading: duplicating,
        expand: true,
        onPressed: onDuplicate,
      );
    } else {
      final ready = status.readyToShuffle && !threeParts;
      content = Row(
        children: [
          Expanded(
            child: _Explained(
              enabled: status.canAdd,
              onDisabledTap: () =>
                  onExplain(l10n.questionListFull(status.planned ?? 0), null),
              child: AppButton(
                key: const Key('questionListAdd'),
                label: l10n.questionListAdd,
                icon: Icons.add,
                variant: AppButtonVariant.secondary,
                expand: true,
                onPressed: status.canAdd ? onAdd : null,
              ),
            ),
          ),
          SizedBox(width: spacing.sm),
          Expanded(
            child: _Explained(
              enabled: ready,
              onDisabledTap: () => threeParts
                  ? onExplain(l10n.threePartsNotYetMessage, null)
                  : onExplain(
                      notReadyMessage(l10n, status),
                      status.nextPlaceToFix,
                    ),
              child: AppButton(
                key: const Key('questionListShuffle'),
                label: l10n.questionListShuffle,
                icon: Icons.shuffle,
                variant: AppButtonVariant.accent,
                expand: true,
                onPressed: ready ? onShuffle : null,
              ),
            ),
          ),
        ],
      );
    }
    return _ActionBar(child: content);
  }
}

/// White bar at the foot of a tab holding its buttons.
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.screenPaddingX,
            spacing.sm,
            spacing.screenPaddingX,
            spacing.md,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A button that, while disabled, still answers a tap with why it is off.
class _Explained extends StatelessWidget {
  const _Explained({
    required this.enabled,
    required this.onDisabledTap,
    required this.child,
  });

  final bool enabled;
  final VoidCallback onDisabledTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (enabled) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onDisabledTap,
      child: child,
    );
  }
}

enum _Source { group, write, bank, paste }
