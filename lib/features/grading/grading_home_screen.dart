import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/exam_list.dart';
import '../../domain/exam_set.dart';
import '../../domain/tag_list.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_card.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/empty_state.dart';
import '../exam_set/exam_filter_bar.dart';
import 'gallery_grading_screen.dart';

/// Tab "Chấm bài" (C01, US-23): các bộ đề đã trộn, bộ đề chấm gần nhất ở
/// đầu trong thẻ "Tiếp tục chấm". Chạm một bộ đề để mở camera.
class GradingHomeScreen extends ConsumerStatefulWidget {
  const GradingHomeScreen({super.key});

  @override
  ConsumerState<GradingHomeScreen> createState() => _GradingHomeState();
}

class _GradingHomeState extends ConsumerState<GradingHomeScreen> {
  var _prefs = const ExamListPrefs();
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final shuffled = ref.watch(gradableExamSetsProvider);
    // "3 phần" sets are graded from US-62 on; a line says why they are not
    // in the list.
    final sets = shuffled.whenData(
      (all) => [
        for (final s in all)
          if (s.examSet.kind != ExamSetKind.threeParts) s,
      ],
    );
    final hidden = (shuffled.value?.length ?? 0) > (sets.value?.length ?? 0);

    void openCamera(ExamSetSummary s) =>
        context.push(AppRoutes.gradingCamera(s.examSet.id));

    Future<void> fromGallery(List<ExamSetSummary> list) async {
      final set = list.length == 1
          ? list.single
          : await showModalBottomSheet<ExamSetSummary>(
              context: context,
              showDragHandle: true,
              isScrollControlled: true,
              builder: (context) => _PickSetSheet(sets: list),
            );
      if (set == null || !context.mounted) return;
      await gradeFromGallery(context, ref, set.examSet.id);
    }

    final tags = ref.watch(tagGroupsProvider);
    final groups =
        tags.value?.where((g) => g.group.forExamSets).toList() ?? const [];
    final prefs = _prefs.pruned(groups);
    final matches = tagMatcher(groups, prefs.tagIds);
    final list =
        sets.value?.where((s) => matches(s.tagIds)).toList() ??
        const <ExamSetSummary>[];
    final Widget body = switch (sets) {
      AsyncData(value: final list) when list.isEmpty => EmptyState(
        icon: Icons.photo_camera_outlined,
        title: l10n.gradingEmptyTitle,
        message: hidden ? l10n.gradingThreePartsHint : l10n.gradingEmptyMessage,
        action: AppButton(
          label: l10n.gradingEmptyAction,
          onPressed: () => context.go(AppRoutes.examSets),
        ),
      ),
      AsyncData() when tags.hasError => EmptyState(
        icon: Icons.error_outline,
        title: l10n.gradingLoadError,
        message: l10n.gradingEmptyMessage,
        action: AppButton(
          label: l10n.tagGroupsRetry,
          onPressed: () => ref.invalidate(tagGroupsProvider),
        ),
      ),
      AsyncData() when !tags.hasValue => const Center(
        child: CircularProgressIndicator(),
      ),
      AsyncData(value: final all) => ListView(
        padding: EdgeInsets.all(spacing.screenPaddingX),
        children: [
          ExamFilterBar(
            groups: groups,
            prefs: prefs,
            sets: all,
            filterOnly: true,
            onChanged: (p) => setState(() => _prefs = p),
          ),
          SizedBox(height: spacing.sm),
          if (list.isEmpty)
            EmptyState(
              icon: Icons.search_off,
              title: l10n.examSetsNoMatchTitle,
              message: l10n.examSetsNoMatchMessage,
            )
          else ...[
            _ContinueCard(summary: list.first, onOpen: openCamera),
            if (list.length > 1) ...[
              SizedBox(height: spacing.lg),
              Text(
                l10n.gradingShuffledSets,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: spacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, s) in list.skip(1).indexed) ...[
                      if (i > 0) const Divider(height: 1),
                      _SetRow(summary: s, onOpen: openCamera),
                    ],
                  ],
                ),
              ),
            ],
            SizedBox(height: spacing.lg),
            AppButton(
              key: const Key('gradingFromGallery'),
              label: l10n.gradingFromGallery,
              icon: Icons.photo_library_outlined,
              variant: AppButtonVariant.secondary,
              expand: true,
              onPressed: () => fromGallery(list),
            ),
            SizedBox(height: spacing.md),
            _DraftsHint(l10n.gradingDraftsHint),
            if (hidden) ...[
              SizedBox(height: spacing.xs),
              _DraftsHint(l10n.gradingThreePartsHint),
            ],
          ],
        ],
      ),
      AsyncError() => EmptyState(
        icon: Icons.error_outline,
        title: l10n.gradingLoadError,
        message: l10n.gradingEmptyMessage,
      ),
      _ => const SizedBox.shrink(),
    };

    return Scaffold(
      appBar: buildRootAppBar(context, title: l10n.tabGrading),
      body: SafeArea(child: body),
    );
  }
}

String? _subjectAndGrade(AppLocalizations l10n, ExamSet set) =>
    switch ((set.subject, set.grade)) {
      (final String subject, final int grade) => l10n.examSetSubjectAndGrade(
        subject,
        grade,
      ),
      (final String subject, null) => subject,
      (null, final int grade) => l10n.examSetGrade(grade),
      (null, null) => null,
    };

/// Thẻ xanh "Tiếp tục chấm" của bộ đề chấm gần nhất.
class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.summary, required this.onOpen});

  final ExamSetSummary summary;
  final void Function(ExamSetSummary) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spacing = BodeSpacing.of(context);
    final set = summary.examSet;
    final meta = _subjectAndGrade(l10n, set);
    final onPrimary = scheme.onPrimary;
    return Card(
      key: const Key('gradingContinueCard'),
      color: scheme.primary,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.gradingContinueLabel,
              style: theme.textTheme.labelMedium!.copyWith(
                color: onPrimary.withValues(alpha: 0.8),
              ),
            ),
            SizedBox(height: spacing.xxs),
            Text(
              set.title,
              style: theme.textTheme.titleLarge!.copyWith(color: onPrimary),
            ),
            SizedBox(height: spacing.xxs),
            Text(
              meta == null
                  ? l10n.gradingHeroMetaPlain(
                      summary.variantTotal,
                      summary.submissionTotal,
                    )
                  : l10n.gradingHeroMeta(
                      meta,
                      summary.variantTotal,
                      summary.submissionTotal,
                    ),
              style: theme.textTheme.bodyMedium!.copyWith(
                color: onPrimary.withValues(alpha: 0.9),
              ),
            ),
            SizedBox(height: spacing.md),
            AppButton(
              key: const Key('gradingOpenCamera'),
              label: l10n.gradingOpenCamera,
              icon: Icons.photo_camera_outlined,
              variant: AppButtonVariant.accent,
              large: true,
              expand: true,
              onPressed: () => onOpen(summary),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({required this.summary, required this.onOpen});

  final ExamSetSummary summary;
  final void Function(ExamSetSummary) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final set = summary.examSet;
    final meta = _subjectAndGrade(l10n, set);
    final spacing = BodeSpacing.of(context);
    return InkWell(
      onTap: () => onOpen(summary),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          spacing.md,
          spacing.sm,
          spacing.xs,
          spacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(set.title, style: theme.textTheme.titleMedium),
                  SizedBox(height: spacing.xxs / 2),
                  Text(
                    meta == null
                        ? l10n.gradingSetMetaPlain(summary.variantTotal)
                        : l10n.gradingSetMeta(meta, summary.variantTotal),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            SizedBox(width: spacing.sm),
            Text(
              l10n.gradingSetGraded(summary.submissionTotal),
              style: theme.textTheme.bodySmall,
            ),
            SizedBox(width: spacing.xs),
            IconButton.filledTonal(
              tooltip: l10n.gradingGradeSet(set.title),
              color: tokens.primary,
              onPressed: () => onOpen(summary),
              icon: const Icon(Icons.photo_camera_outlined),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chọn bộ đề trước khi chấm từ ảnh thư viện (US-30); trả về bộ đề chọn.
class _PickSetSheet extends StatelessWidget {
  const _PickSetSheet({required this.sets});

  final List<ExamSetSummary> sets;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.screenPaddingX),
              child: Text(
                l10n.gradingPickSetTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            SizedBox(height: spacing.sm),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final s in sets)
                    ListTile(
                      title: Text(s.examSet.title),
                      subtitle: Text(l10n.gradingSetGraded(s.submissionTotal)),
                      onTap: () => Navigator.of(context).pop(s),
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

class _DraftsHint extends StatelessWidget {
  const _DraftsHint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, size: 18, color: tokens.textMuted),
        SizedBox(width: spacing.xs),
        Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
      ],
    );
  }
}
