import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/bank_list.dart';
import '../../domain/question.dart';
import '../../domain/question_draft.dart';
import '../../domain/tag.dart';
import '../../l10n/app_localizations.dart';
import '../question_editor/short_answers_text.dart';
import '../question_editor/verdicts_text.dart';
import '../tags/tag_widgets.dart';

/// A tag with its group colour, to show on cards.
typedef ShownTag = ({Tag tag, TagColor color, int order});

/// One question in the bank list (K01, DS-08): two lines of content, its
/// tags, the correct answer and how many exam sets use it.
class BankQuestionCard extends StatelessWidget {
  const BankQuestionCard({
    super.key,
    required this.summary,
    required this.tags,
    required this.selected,
    required this.onTap,
    this.onLongPress,
    this.alreadyAdded = false,
    this.wrongType = false,
    this.picking = false,
  });

  final BankQuestionSummary summary;

  /// Tags of the question in group and tag order.
  final List<ShownTag> tags;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool alreadyAdded;

  /// The exam set does not take questions of this type (US-56-AC2).
  final bool wrongType;
  final bool picking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final verdicts = summary.verdicts;
    final answer = switch (summary.question.type) {
      QuestionType.mcq4 => switch (summary.correctIndex) {
        final i? => l10n.bankAnswer(optionLetter(i)),
        null => l10n.bankNoAnswer,
      },
      QuestionType.trueFalse =>
        verdicts.contains(null)
            ? l10n.statementsUndecided(
                [
                  for (final (i, v) in verdicts.indexed)
                    if (v == null) statementLetter(i),
                ].join(', '),
              )
            : verdictsText(l10n, verdicts.nonNulls.toList()),
      QuestionType.shortAnswer =>
        summary.question.unfinishedAnswers.isNotEmpty
            ? l10n.shortAnswerNotAccepted
            : summary.question.shortAnswers.isEmpty
            ? l10n.shortAnswerMissing
            : shortAnswersText(l10n, summary.question.shortAnswers),
    };
    final used = summary.examSetCount == 0
        ? l10n.bankUnused
        : l10n.bankUsedIn(summary.examSetCount);

    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? tokens.primaryTint : tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radiusCard),
          side: BorderSide(color: selected ? tokens.primary : tokens.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: EdgeInsets.all(spacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary.question.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge,
                      ),
                      if (tags.isNotEmpty) ...[
                        SizedBox(height: spacing.xs),
                        Wrap(
                          spacing: spacing.xxs,
                          runSpacing: spacing.xxs,
                          children: [
                            for (final t in tags)
                              TagChip(name: t.tag.name, color: t.color),
                          ],
                        ),
                      ],
                      SizedBox(height: spacing.xs),
                      Text(
                        wrongType
                            ? l10n.pickWrongType
                            : alreadyAdded
                            ? l10n.pickAlreadyAdded
                            : '$answer · $used',
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (picking && !selected && !alreadyAdded && !wrongType)
                  Icon(Icons.radio_button_unchecked, color: tokens.textMuted),
                if (selected) ...[
                  SizedBox(width: spacing.xs),
                  Icon(
                    Icons.check_circle,
                    color: tokens.primary,
                    semanticLabel: l10n.bankSelectedLabel,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Section title when the list is grouped (DS-08): the group colour, the
/// tag name (or "Chưa gắn tag") and the count; tap to fold the section.
class BankSectionHeader extends StatelessWidget {
  const BankSectionHeader({
    super.key,
    required this.title,
    required this.count,
    required this.color,
    required this.expanded,
    this.exam = false,
    required this.onTap,
  });

  final String title;
  final int count;

  /// Null for "Chưa gắn tag".
  final TagColor? color;
  final bool expanded;
  final bool exam;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final dotColor = color;
    return Semantics(
      button: true,
      expanded: expanded,
      label: (exam ? l10n.examSectionCount : l10n.bankSectionCount)(
        title,
        count,
      ),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(spacing.radiusChip),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: spacing.buttonHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: spacing.xxs),
            child: Row(
              children: [
                if (dotColor != null)
                  TagColorDot(color: dotColor)
                else
                  Container(
                    width: spacing.sm,
                    height: spacing.sm,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: tokens.textMuted),
                    ),
                  ),
                SizedBox(width: spacing.xs),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall!.copyWith(
                      color: tokens.text,
                    ),
                  ),
                ),
                Text(
                  '$count',
                  style: theme.textTheme.labelLarge!.copyWith(
                    color: tokens.textMuted,
                  ),
                ),
                SizedBox(width: spacing.xxs),
                Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  color: tokens.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
