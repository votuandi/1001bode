import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/exam_set.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_card.dart';
import '../question_bank/bank_question_card.dart';
import '../tags/tag_widgets.dart';
import 'edited_ago.dart';
import 'exam_set_list_filter.dart';

/// One exam set in the list (S02): title, subject and grade, status, writing
/// progress and when it was last edited.
class ExamSetCard extends StatelessWidget {
  const ExamSetCard({
    super.key,
    required this.summary,
    this.tags = const [],
    required this.now,
    required this.onTap,
    required this.onMore,
  });

  final ExamSetSummary summary;
  final List<ShownTag> tags;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final set = summary.examSet;
    final shuffled = isShuffled(summary);
    final meta = switch ((set.subject, set.grade)) {
      (final String subject, final int grade) => l10n.examSetSubjectAndGrade(
        subject,
        grade,
      ),
      (final String subject, null) => subject,
      (null, final int grade) => l10n.examSetGrade(grade),
      (null, null) => null,
    };
    final planned = set.questionCount;
    final written = summary.questionTotal;
    final progress = planned != null && planned > 0
        ? l10n.examSetProgress(written, planned)
        : l10n.examSetQuestionTotal(written);
    final when = formatEditedAgo(l10n, set.updatedAt, now);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(set.title, style: theme.textTheme.titleMedium),
                    if (meta != null) ...[
                      SizedBox(height: spacing.xxs / 2),
                      Text(meta, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.examSetMoreActions,
                onPressed: onMore,
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
          SizedBox(height: spacing.xs),
          Wrap(
            spacing: spacing.xs,
            runSpacing: spacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (set.isSample)
                _StatusBadge(
                  key: const Key('examSetSampleBadge'),
                  icon: Icons.star_outline,
                  label: l10n.examSetSampleLabel,
                  foreground: tokens.onAccentTint,
                  background: tokens.accentTint,
                ),
              _StatusBadge(
                icon: shuffled ? Icons.lock_outline : Icons.edit_outlined,
                label: shuffled
                    ? l10n.examSetStatusShuffled(summary.variantTotal)
                    : l10n.examSetStatusDraft,
                foreground: shuffled ? tokens.primary : tokens.onAccentTint,
                background: shuffled ? tokens.primaryTint : tokens.accentTint,
              ),
              Text(
                set.kind == ExamSetKind.threeParts
                    ? l10n.examSetProgressThreeParts(progress)
                    : progress,
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
          if (tags.isNotEmpty) ...[
            SizedBox(height: spacing.xs),
            Wrap(
              spacing: spacing.xs,
              runSpacing: spacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final t in tags.take(3))
                  TagChip(name: t.tag.name, color: t.color),
                if (tags.length > 3)
                  Text(
                    l10n.examMoreTags(tags.length - 3),
                    style: theme.textTheme.labelSmall,
                  ),
              ],
            ),
          ],
          if (planned != null && planned > 0) ...[
            SizedBox(height: spacing.sm),
            LinearProgressIndicator(
              value: (written / planned).clamp(0, 1).toDouble(),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              color: written >= planned ? tokens.correct : tokens.primary,
              backgroundColor: tokens.border,
            ),
          ],
          SizedBox(height: spacing.sm),
          Text(
            shuffled
                ? l10n.examSetGradedEdited(summary.submissionTotal, when)
                : l10n.examSetEdited(when),
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

/// "Nháp" / "Đã trộn 4 mã" label: icon and text, never colour alone.
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.foreground,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final spacing = BodeSpacing.of(context);
    final style = Theme.of(context).textTheme.labelMedium!
        .copyWith(color: foreground);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(spacing.radiusChip),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.xs,
          vertical: spacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: foreground),
            SizedBox(width: spacing.xxs),
            Flexible(child: Text(label, style: style)),
          ],
        ),
      ),
    );
  }
}
