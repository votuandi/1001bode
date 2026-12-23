import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/database.dart' show PendingSheet;
import '../../data/providers.dart';
import '../../domain/exam_set.dart';
import '../../domain/results.dart';
import '../../domain/roster.dart';
import '../../domain/score_export.dart';
import '../../domain/scoring.dart';
import '../../domain/submission.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/empty_state.dart';
import '../../ui/undo_snack_bar.dart';
import '../grading/submission_recorder.dart';
import 'exam_statistics_view.dart';
import 'score_export_sheet.dart';

/// "Kết quả" tab of an exam set (C04, US-26): totals that follow every new
/// or fixed sheet, then the sheets, filtered by variant and status, sorted
/// and searched by student number. Swiping a sheet left deletes it with
/// undo; its picture goes once undo is no longer possible.
class ResultsTab extends ConsumerStatefulWidget {
  const ResultsTab({
    super.key,
    required this.examSetId,
    required this.maxScore,
    this.onStartGrading,
  });

  final String examSetId;

  /// Maximum score of the set; colours a score as high or low.
  final double maxScore;

  /// "Bắt đầu chấm" in the empty state; hidden when null (no variants).
  final VoidCallback? onStartGrading;

  @override
  ConsumerState<ResultsTab> createState() => _ResultsTabState();
}

class _ResultsTabState extends ConsumerState<ResultsTab> {
  bool _statistics = false;
  var _query = const ResultQuery();
  final _search = TextEditingController();

  /// Sheets swiped away whose removal the database has not emitted yet.
  final _hidden = <String>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setQuery(ResultQuery query) => setState(() => _query = query);

  void _clearFilters() {
    _search.clear();
    _setQuery(ResultQuery(sort: _query.sort));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.listen(examSetResultsProvider(widget.examSetId), (_, next) {
      final rows = next.value;
      if (rows == null || _hidden.isEmpty) return;
      final ids = {for (final r in rows) r.id};
      if (_hidden.any((id) => !ids.contains(id))) {
        setState(() => _hidden.removeWhere((id) => !ids.contains(id)));
      }
    });
    final value = ref.watch(examSetResultsProvider(widget.examSetId));
    final roster = ref.watch(rosterProvider(widget.examSetId));
    final queue = ref.watch(pendingSheetsProvider(widget.examSetId));
    if (value.hasError || roster.hasError || queue.hasError) {
      return SafeArea(
        child: EmptyState(
          icon: Icons.error_outline,
          title: l10n.resultsLoadFailed,
          message: l10n.examSetLoadFailedMessage,
        ),
      );
    }
    final rows = value.value;
    final pending = queue.value;
    if (rows == null || roster.value == null || pending == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final sheets = _hidden.isEmpty
        ? rows
        : [
            for (final r in rows)
              if (!_hidden.contains(r.id)) r,
          ];
    final variants = pending.isEmpty
        ? null
        : ref.watch(examSetVariantsProvider(widget.examSetId));
    final names = roster.value!.names;
    final missing = names.keys.toSet().difference({
      for (final p in pending) ?p.studentCode,
      for (final sheet in sheets) ?sheet.submission.studentCode,
    });
    if (sheets.isEmpty && missing.isEmpty && pending.isEmpty) {
      final start = widget.onStartGrading;
      return SafeArea(
        child: EmptyState(
          icon: Icons.photo_camera_outlined,
          title: l10n.resultsEmptyTitle,
          message: l10n.resultsEmptyMessage,
          action: start == null
              ? null
              : AppButton(
                  key: const Key('resultsStartGrading'),
                  label: l10n.resultsStartGrading,
                  icon: Icons.photo_camera_outlined,
                  variant: AppButtonVariant.accent,
                  onPressed: start,
                ),
        ),
      );
    }

    final spacing = BodeSpacing.of(context);
    if (_statistics) {
      return ExamStatisticsView(
        examSetId: widget.examSetId,
        sheets: sheets,
        onBack: () => setState(() => _statistics = false),
      );
    }
    final summary = ResultSummary.of(sheets);
    final shown = _query.apply(sheets);
    final codes = {...variantCodesOf(sheets), ?_query.variantCode}.toList()
      ..sort();
    final now = ref.watch(clockProvider)();
    final gap = SizedBox(height: spacing.sm);

    return CustomScrollView(
      key: const Key('resultsList'),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            spacing.screenPaddingX,
            spacing.md,
            spacing.screenPaddingX,
            0,
          ),
          sliver: SliverList.list(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: const Icon(Icons.bar_chart_outlined),
                  label: Text(l10n.statsTitle),
                  onPressed: () => setState(() => _statistics = true),
                ),
              ),
              for (final sheet in pending)
                ListTile(
                  leading: Icon(
                    Icons.error_outline,
                    color: BodeColorTokens.of(context).review,
                  ),
                  title: Text(
                    [
                      l10n.resultsStatusReview,
                      if (sheet.studentCode case final code?)
                        l10n.scanResultStudent(code),
                    ].join(' · '),
                  ),
                  subtitle: Text(
                    sheet.blankCode ? l10n.blankMissing : l10n.blankInvalid,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: variants?.value == null
                      ? null
                      : () => unawaited(
                          _chooseVariant(sheet, [
                            for (final v in variants!.requireValue)
                              if (v.answerKey.length == sheet.rawMarks.length)
                                v.code,
                          ]),
                        ),
                ),
              _SummaryRow(summary: summary),
              if (missing.isNotEmpty)
                ExpansionTile(
                  title: Text(l10n.classMissing(missing.length)),
                  children: [
                    for (final code in missing)
                      ListTile(
                        title: Text(names[code]!),
                        subtitle: Text(l10n.resultsRowStudent(code)),
                      ),
                  ],
                ),
              if (sheets.isEmpty && widget.onStartGrading != null)
                FilledButton(
                  onPressed: widget.onStartGrading,
                  child: Text(l10n.resultsStartGrading),
                ),
              if (summary.reviewCount > 0) ...[
                gap,
                _ReviewBanner(
                  count: summary.reviewCount,
                  onShow: () => _setQuery(
                    _query.copyWith(status: () => SubmissionStatus.needsReview),
                  ),
                ),
              ],
              gap,
              _SearchAndSort(
                controller: _search,
                sort: _query.sort,
                onSearch: (text) => _setQuery(_query.copyWith(search: text)),
                onSort: (sort) => _setQuery(_query.copyWith(sort: sort)),
              ),
              gap,
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: _FilterChips(
            query: _query,
            total: sheets.length,
            reviewCount: summary.reviewCount,
            codes: codes,
            onChanged: _setQuery,
          ),
        ),
        SliverToBoxAdapter(child: gap),
        if (shown.isEmpty && pending.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.search_off,
              title: l10n.resultsNoMatchTitle,
              message: l10n.resultsNoMatchMessage,
              action: AppButton(
                key: const Key('resultsClearFilters'),
                label: l10n.resultsClearFilters,
                variant: AppButtonVariant.secondary,
                onPressed: _clearFilters,
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              spacing.screenPaddingX,
              0,
              spacing.screenPaddingX,
              spacing.md,
            ),
            // Built lazily: only the rows on screen exist (US-26-AC2).
            sliver: SliverList.builder(
              itemCount: shown.length,
              itemBuilder: (context, i) => Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : spacing.xs),
                child: _DismissibleRow(
                  key: ValueKey('result-${shown[i].id}'),
                  sheet: shown[i],
                  roster: roster.value!,
                  maxScore: widget.maxScore,
                  now: now,
                  onDelete: () => unawaited(_delete(shown[i])),
                  onOpen: () => unawaited(
                    context.push(
                      AppRoutes.sheetReview(widget.examSetId, shown[i].id),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _chooseVariant(PendingSheet sheet, List<int> codes) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final file = sheet.imagePath == null
          ? null
          : await ref
                .read(submissionImageStoreProvider)
                .resolve(sheet.imagePath!);
      if (!mounted) return;
      final code = await showDialog<int>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(l10n.blankChoose),
          children: [
            if (file != null)
              Image.file(
                file,
                errorBuilder: (_, _, _) => Text(l10n.resultsLoadFailed),
              ),
            for (final variantCode in codes)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, variantCode),
                child: Text(l10n.scanResultVariant('$variantCode')),
              ),
          ],
        ),
      );
      if (code == null || !mounted) return;
      final submission = await ref
          .read(submissionRepositoryProvider)
          .assignVariant(sheet.id, code);
      if (mounted) {
        await context.push(
          AppRoutes.sheetReview(sheet.examSetId, submission.id),
        );
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.resultsLoadFailed)));
      }
    }
  }

  /// Deletes the row now, so the totals follow; undo puts it back. The
  /// picture is deleted only once undo is no longer possible (US-26-AC3).
  Future<void> _delete(GradedSubmission sheet) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(submissionRepositoryProvider);
    final images = ref.read(submissionImageStoreProvider);
    setState(() => _hidden.add(sheet.id));
    final Submission? deleted;
    try {
      deleted = await repo.deleteSubmission(sheet.id);
    } on Object {
      if (mounted) setState(() => _hidden.remove(sheet.id));
      messenger.showSnackBar(SnackBar(content: Text(l10n.examSetActionFailed)));
      return;
    }
    if (deleted == null) return;
    final removed = deleted;
    Future<void> dropPicture() async {
      final path = removed.imagePath;
      if (path == null) return;
      // A failure leaves the file to the sweep at the next start.
      await images.delete(path).then((_) {}, onError: (Object _) {});
    }

    if (!mounted) {
      await dropPicture();
      return;
    }
    showUndoSnackBar(
      context,
      message: l10n.resultsDeleted,
      onUndo: () async {
        if (mounted) setState(() => _hidden.remove(removed.id));
        try {
          await repo.restoreSubmission(removed);
        } on Object {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.examSetActionFailed)),
          );
          await dropPicture();
        }
      },
      onExpired: () => unawaited(dropPicture()),
    );
  }
}

/// Four totals side by side (C04), two by two when they do not fit.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.summary});

  final ResultSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    String score(double? v) => v == null ? l10n.resultsNoScore : formatScore(v);
    final average = summary.average;
    final averageText = average == null
        ? l10n.resultsNoScore
        : formatAverage(average);
    final tiles = [
      _SummaryTile(
        key: const Key('resultsSummaryCount'),
        value: '${summary.count}',
        label: l10n.resultsSummaryCount,
        color: tokens.text,
      ),
      _SummaryTile(
        key: const Key('resultsSummaryAverage'),
        value: averageText,
        label: l10n.resultsSummaryAverage,
        color: tokens.text,
      ),
      _SummaryTile(
        key: const Key('resultsSummaryHighest'),
        value: score(summary.highest),
        label: l10n.resultsSummaryHighest,
        color: tokens.correct,
      ),
      _SummaryTile(
        key: const Key('resultsSummaryLowest'),
        value: score(summary.lowest),
        label: l10n.resultsSummaryLowest,
        color: tokens.wrong,
      ),
    ];
    return Semantics(
      container: true,
      label: l10n.resultsSummarySemantics(
        summary.count,
        averageText,
        score(summary.highest),
        score(summary.lowest),
        summary.reviewCount,
      ),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scaler = MediaQuery.textScalerOf(context);
          final perRow =
              constraints.maxWidth >= 4 * scaler.scale(spacing.xxl * 1.5)
              ? 4
              : 2;
          Widget row(List<Widget> items) => IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, t) in items.indexed) ...[
                  if (i > 0) SizedBox(width: spacing.xs),
                  Expanded(child: t),
                ],
              ],
            ),
          );
          if (perRow == 4) return row(tiles);
          return Column(
            children: [
              row(tiles.sublist(0, 2)),
              SizedBox(height: spacing.xs),
              row(tiles.sublist(2)),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    super.key,
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(spacing.sm),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(color: color),
              textAlign: TextAlign.center,
            ),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: tokens.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewBanner extends StatelessWidget {
  const _ReviewBanner({required this.count, required this.onShow});

  final int count;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.reviewTint,
          borderRadius: BorderRadius.circular(spacing.radiusControl),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: spacing.sm,
            end: spacing.xxs,
          ),
          child: Row(
            children: [
              Icon(Icons.warning_amber_outlined, color: tokens.review),
              SizedBox(width: spacing.xs),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: spacing.sm),
                  child: Text(
                    l10n.resultsReviewBanner(count),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
              TextButton(
                key: const Key('resultsReviewShow'),
                style: TextButton.styleFrom(foregroundColor: tokens.review),
                onPressed: onShow,
                child: Text(l10n.resultsReviewBannerAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchAndSort extends StatelessWidget {
  const _SearchAndSort({
    required this.controller,
    required this.sort,
    required this.onSearch,
    required this.onSort,
  });

  final TextEditingController controller;
  final ResultSort sort;
  final ValueChanged<String> onSearch;
  final ValueChanged<ResultSort> onSort;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final short = switch (sort) {
      ResultSort.newest => l10n.resultsSortShortNewest,
      ResultSort.studentCode => l10n.resultsSortShortStudent,
      ResultSort.scoreHigh => l10n.resultsSortShortScoreHigh,
      ResultSort.scoreLow => l10n.resultsSortShortScoreLow,
    };
    String full(ResultSort s) => switch (s) {
      ResultSort.newest => l10n.resultsSortNewest,
      ResultSort.studentCode => l10n.resultsSortStudent,
      ResultSort.scoreHigh => l10n.resultsSortScoreHigh,
      ResultSort.scoreLow => l10n.resultsSortScoreLow,
    };
    final search = Semantics(
      label: l10n.resultsSearchLabel,
      child: TextField(
        key: const Key('resultsSearch'),
        controller: controller,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.search,
        onChanged: onSearch,
        decoration: InputDecoration(
          hintText: l10n.resultsSearchHint,
          prefixIcon: const Icon(Icons.search),
        ),
      ),
    );
    final sortButton = MenuAnchor(
      menuChildren: [
        for (final s in ResultSort.values)
          MenuItemButton(
            key: Key('resultsSort-${s.name}'),
            leadingIcon: Icon(
              Icons.check,
              color: s == sort ? null : Colors.transparent,
            ),
            onPressed: () => onSort(s),
            child: Semantics(selected: s == sort, child: Text(full(s))),
          ),
      ],
      builder: (context, menu, _) => Tooltip(
        message: l10n.resultsSortTooltip,
        child: OutlinedButton.icon(
          key: const Key('resultsSort'),
          style: OutlinedButton.styleFrom(
            minimumSize: Size(0, spacing.buttonHeight),
            padding: EdgeInsets.symmetric(horizontal: spacing.sm),
          ),
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          icon: const Icon(Icons.filter_list),
          label: Text(short),
        ),
      ),
    );
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      // Side by side (C04) unless the search field would get too narrow
      // for its hint at the current text size.
      builder: (context, constraints) =>
          constraints.maxWidth >= scaler.scale(spacing.xxl * 5)
          ? Row(
              children: [
                Expanded(child: search),
                SizedBox(width: spacing.xs),
                sortButton,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                search,
                SizedBox(height: spacing.xs),
                sortButton,
              ],
            ),
    );
  }
}

/// "Tất cả", "Cần xem lại" and one chip per variant code, scrolling
/// sideways. A status and a code can be picked together.
class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.query,
    required this.total,
    required this.reviewCount,
    required this.codes,
    required this.onChanged,
  });

  final ResultQuery query;
  final int total;
  final int reviewCount;
  final List<int> codes;
  final ValueChanged<ResultQuery> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final review = query.status == SubmissionStatus.needsReview;
    final chips = [
      FilterChip(
        key: const Key('resultsFilterAll'),
        showCheckmark: false,
        label: Text(l10n.resultsFilterAll(total)),
        selected: query.status == null && query.variantCode == null,
        onSelected: (_) => onChanged(
          query.copyWith(status: () => null, variantCode: () => null),
        ),
      ),
      FilterChip(
        key: const Key('resultsFilterReview'),
        showCheckmark: false,
        label: Text(l10n.resultsFilterReview(reviewCount)),
        selected: review,
        onSelected: (_) => onChanged(
          query.copyWith(
            status: () => review ? null : SubmissionStatus.needsReview,
          ),
        ),
      ),
      for (final code in codes)
        FilterChip(
          key: Key('resultsFilterCode-$code'),
          showCheckmark: false,
          label: Text(l10n.resultsFilterVariant(code)),
          selected: query.variantCode == code,
          onSelected: (_) => onChanged(
            query.copyWith(
              variantCode: () => query.variantCode == code ? null : code,
            ),
          ),
        ),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: spacing.screenPaddingX),
      child: Row(
        children: [
          for (final (i, chip) in chips.indexed) ...[
            if (i > 0) SizedBox(width: spacing.xs),
            chip,
          ],
        ],
      ),
    );
  }
}

class _DismissibleRow extends StatelessWidget {
  const _DismissibleRow({
    super.key,
    required this.sheet,
    required this.roster,
    required this.maxScore,
    required this.now,
    required this.onDelete,
    required this.onOpen,
  });

  final GradedSubmission sheet;
  final Roster roster;
  final double maxScore;
  final DateTime now;
  final VoidCallback onDelete;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    return Dismissible(
      key: ValueKey('dismiss-${sheet.id}'),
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
                  l10n.resultsDelete,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onError,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: _ResultRow(
        sheet: sheet,
        roster: roster,
        maxScore: maxScore,
        now: now,
        onOpen: onOpen,
      ),
    );
  }
}

/// One sheet (C04): student number, variant code and time, status label
/// with icon and text, and the score.
class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.sheet,
    required this.roster,
    required this.maxScore,
    required this.now,
    required this.onOpen,
  });

  final GradedSubmission sheet;
  final Roster roster;
  final double maxScore;
  final DateTime now;

  /// Opens the sheet for review (C05, US-27).
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final s = sheet.submission;
    final student = switch (s.studentCode) {
      final code? => [
        ?roster.names[code],
        l10n.resultsRowStudent(code),
        if (roster.linked &&
            !roster.names.containsKey(code) &&
            s.status == SubmissionStatus.needsReview)
          l10n.classOutside,
      ].join(' · '),
      null => l10n.resultsRowNoStudent,
    };
    final (
      statusText,
      statusIcon,
      statusColor,
      statusTint,
    ) = switch (s.status) {
      SubmissionStatus.auto => (
        l10n.resultsStatusAuto,
        Icons.check,
        tokens.correct,
        tokens.correctTint,
      ),
      SubmissionStatus.needsReview => (
        l10n.resultsStatusReview,
        Icons.warning_amber_outlined,
        tokens.review,
        tokens.reviewTint,
      ),
      SubmissionStatus.edited => (
        l10n.resultsStatusEdited,
        Icons.edit_outlined,
        tokens.primary,
        tokens.primaryTint,
      ),
    };
    final score = s.score;
    final scoreText = score == null ? l10n.resultsNoScore : formatScore(score);
    final (scoreColor, scoreTint) = switch (score) {
      null => (tokens.textMuted, tokens.background),
      final v when v >= maxScore * 0.8 => (tokens.correct, tokens.correctTint),
      final v when v < maxScore * 0.5 => (tokens.wrong, tokens.wrongTint),
      _ => (tokens.primary, tokens.primaryTint),
    };

    return Semantics(
      container: true,
      label: l10n.resultsRowSemantics(
        student,
        sheet.variantCode,
        scoreText,
        statusText,
      ),
      excludeSemantics: true,
      button: true,
      onTap: onOpen,
      child: Material(
        color: tokens.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radiusControl),
          side: BorderSide(color: tokens.border),
        ),
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.sm,
              vertical: spacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(student, style: theme.textTheme.titleMedium),
                      SizedBox(height: spacing.xxs),
                      Wrap(
                        spacing: spacing.xs,
                        runSpacing: spacing.xxs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            l10n.resultsRowMeta(
                              sheet.variantCode,
                              _time(s.scannedAt),
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: tokens.textMuted,
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: statusTint,
                              borderRadius: BorderRadius.circular(
                                spacing.radiusChip,
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: spacing.xs,
                                vertical: spacing.xxs / 2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    statusIcon,
                                    size: spacing.md - 2,
                                    color: statusColor,
                                  ),
                                  SizedBox(width: spacing.xxs),
                                  Flexible(
                                    child: Text(
                                      statusText,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(color: statusColor),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: spacing.sm),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: spacing.xxl + spacing.xs,
                    minHeight: spacing.xl + spacing.xxs,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scoreTint,
                      borderRadius: BorderRadius.circular(spacing.radiusChip),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: spacing.xs,
                        vertical: spacing.xxs,
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Text(
                          scoreText,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scoreColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// "14:35" today, "18/12 14:35" on an earlier day.
  String _time(DateTime at) {
    final local = at.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    final clock = '${two(local.hour)}:${two(local.minute)}';
    final today =
        local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    return today ? clock : '${two(local.day)}/${two(local.month)} $clock';
  }
}

/// "Xuất Excel" and "Chấm tiếp" under the results (C04), in the screen's
/// bottom slot so snackbars sit above them.
class ResultsBottomBar extends ConsumerStatefulWidget {
  const ResultsBottomBar({super.key, required this.set, required this.onGrade});

  final ExamSet set;
  final VoidCallback onGrade;

  @override
  ConsumerState<ResultsBottomBar> createState() => _ResultsBottomBarState();
}

class _ResultsBottomBarState extends ConsumerState<ResultsBottomBar> {
  final _exportKey = GlobalKey();
  var _exporting = false;

  /// Format and options, a warning when sheets still need review
  /// (US-29-AC3), then the share sheet with the file.
  Future<void> _export() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final results = ref.read(examSetResultsProvider(widget.set.id));
    if (results.isLoading || results.hasError || !results.hasValue) return;
    final sheets = results.requireValue;
    if (sheets.isEmpty &&
        ref.read(rosterProvider(widget.set.id)).value?.names.isNotEmpty !=
            true) {
      return;
    }
    final questions = sheets.fold<int>(
      0,
      (most, s) => math.max(most, s.submission.answers.length),
    );
    final choice = await showScoreExportSheet(
      context,
      questionCount: questions,
    );
    if (choice == null || !mounted) return;
    final review = reviewCountOf(sheets);
    if (review > 0 && !await confirmExportWithReview(context, review)) return;
    if (!mounted) return;
    final box = _exportKey.currentContext?.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final sharer = ref.read(scoreFileSharerProvider);
    setState(() => _exporting = true);
    try {
      final roster = await ref
          .read(rosterRepositoryProvider)
          .roster(widget.set.id);
      if (!mounted) return;
      final file = buildScoreFile(
        widget.set,
        sheets,
        choice,
        l10n,
        names: roster.names,
      );
      await sharer(file.bytes, file.fileName, choice.format.mimeType, origin);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.scoreExportFailed)));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final results = ref.watch(examSetResultsProvider(widget.set.id));
    final canExport =
        results.hasValue && !results.hasError && !results.isLoading;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(top: BorderSide(color: tokens.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.md,
            spacing.sm,
            spacing.md,
            spacing.md,
          ),
          // Side by side (C04) unless the labels would not fit at the
          // current text size; then stacked.
          child: LayoutBuilder(
            builder: (context, constraints) {
              final export = AppButton(
                key: _exportKey,
                label: l10n.resultsExport,
                icon: Icons.table_chart_outlined,
                variant: AppButtonVariant.secondary,
                expand: true,
                onPressed: _exporting || !canExport
                    ? null
                    : () => unawaited(_export()),
              );
              final grade = AppButton(
                key: const Key('resultsGradeMore'),
                label: l10n.resultsGradeMore,
                icon: Icons.photo_camera_outlined,
                variant: AppButtonVariant.accent,
                expand: true,
                onPressed: widget.onGrade,
              );
              final scaler = MediaQuery.textScalerOf(context);
              if (constraints.maxWidth >= scaler.scale(spacing.xxl * 6)) {
                return Row(
                  children: [
                    Expanded(child: export),
                    SizedBox(width: spacing.sm),
                    Expanded(child: grade),
                  ],
                );
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  export,
                  SizedBox(height: spacing.xs),
                  grade,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
