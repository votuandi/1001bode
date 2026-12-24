import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/exam_parts.dart' show SheetPart;
import '../../domain/question.dart';
import '../../domain/question_draft.dart';
import '../../domain/question_list.dart';
import '../../l10n/app_localizations.dart';
import '../question_editor/short_answers_text.dart';
import '../question_editor/verdicts_text.dart';

/// One row of the question list (S05): drag handle, number, the first two
/// lines of the question and a chip with the correct answer or what is
/// missing.
class QuestionListTile extends StatelessWidget {
  const QuestionListTile({
    super.key,
    required this.question,
    required this.number,
    required this.onTap,
    this.part,
    this.dragIndex,
    this.onLongPress,
    this.selected,
  });

  final QuestionWithOptions question;

  /// 1-based number shown in the badge; within [part] in a "3 phần" set.
  final int number;
  final SheetPart? part;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool? selected;

  /// Place in a [ReorderableListView]; null hides the drag handle (locked).
  final int? dragIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final content = question.question.content.trim();
    final issue = QuestionIssue.of(question);
    final correct = correctIndexOf(question);
    final type = question.question.type;
    final drag = dragIndex;

    return Material(
      color: tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(spacing.radiusControl),
        side: BorderSide(color: tokens.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Semantics(
          button: true,
          label: switch (part) {
            null => l10n.questionListOpen(number),
            final part => l10n.examPartQuestion(part.numeral, number),
          },
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              drag == null ? spacing.sm : 0,
              spacing.sm,
              spacing.sm,
              spacing.sm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (selected != null)
                  Checkbox(value: selected, onChanged: (_) => onTap()),
                if (drag != null)
                  ReorderableDragStartListener(
                    key: Key('questionDragHandle${part?.numeral ?? ''}$number'),
                    index: drag,
                    child: Semantics(
                      label: switch (part) {
                        null => l10n.questionListDragHandle(number),
                        final part => l10n.examPartDragHandle(
                          part.numeral,
                          number,
                        ),
                      },
                      child: SizedBox(
                        width: spacing.xl + spacing.xs,
                        height: spacing.touchMin,
                        child: Icon(
                          Icons.drag_indicator,
                          color: tokens.textMuted,
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.only(top: spacing.xs),
                  child: _NumberBadge(number: number),
                ),
                SizedBox(width: spacing.sm),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: spacing.xs),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          content.isEmpty && question.question.imagePath != null
                              ? l10n.questionListPictureOnly
                              : content,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge,
                        ),
                        SizedBox(height: spacing.xs),
                        Wrap(
                          spacing: spacing.xs,
                          runSpacing: spacing.xxs,
                          children: [
                            if (issue != null)
                              _Chip(
                                icon: Icons.warning_amber_rounded,
                                label: _issueLabel(l10n, issue, type),
                                foreground: tokens.review,
                                background: tokens.reviewTint,
                              )
                            else if (correct != null)
                              _Chip(
                                icon: Icons.check,
                                label: l10n.questionListCorrect(
                                  optionLetter(correct),
                                ),
                                foreground: tokens.correct,
                                background: tokens.correctTint,
                              )
                            else if (type == QuestionType.trueFalse)
                              _Chip(
                                icon: Icons.fact_check_outlined,
                                label: verdictsText(l10n, [
                                  for (final o in question.options) o.isCorrect,
                                ]),
                                foreground: tokens.primary,
                                background: tokens.primaryTint,
                              )
                            else if (type == QuestionType.shortAnswer)
                              _Chip(
                                icon: Icons.check,
                                label: shortAnswersText(
                                  l10n,
                                  question.question.shortAnswers,
                                ),
                                foreground: tokens.correct,
                                background: tokens.correctTint,
                              ),
                            if (question.question.lockOptionOrder &&
                                type != QuestionType.shortAnswer)
                              _Chip(
                                icon: Icons.lock_outline,
                                label: type == QuestionType.trueFalse
                                    ? l10n.statementLockOrder
                                    : l10n.questionListLockOrder,
                                foreground: tokens.textMuted,
                                background: tokens.background,
                              ),
                          ],
                        ),
                      ],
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

  static String _issueLabel(
    AppLocalizations l10n,
    QuestionIssue issue,
    QuestionType type,
  ) => switch (issue) {
    InvalidFormula(:final option) =>
      option == null
          ? l10n.questionFormulaError
          : type == QuestionType.trueFalse
          ? l10n.statementFormulaError(statementLetter(option))
          : l10n.optionFormulaError(optionLetter(option)),
    MissingContent() => l10n.questionListMissingContent,
    MissingOptions(:final indexes) when type == QuestionType.trueFalse =>
      l10n.statementsMissing(indexes.map(statementLetter).join(', ')),
    MissingVerdicts(:final indexes) => l10n.statementsUndecided(
      indexes.map(statementLetter).join(', '),
    ),
    MissingOptions(:final indexes) => l10n.questionListMissingOptions(
      indexes.map(optionLetter).join(', '),
    ),
    MissingShortAnswer() => l10n.shortAnswerMissing,
    InvalidShortAnswer() => l10n.shortAnswerNotAccepted,
    MissingCorrect() => l10n.questionListMissingCorrect,
  };
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: spacing.xl - spacing.xxs,
          minHeight: spacing.xl - spacing.xxs,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.primaryTint,
            borderRadius: BorderRadius.circular(spacing.radiusChip),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.xxs),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                '$number',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: tokens.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Correct-answer or warning label: icon and text, never colour alone.
class _Chip extends StatelessWidget {
  const _Chip({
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
        borderRadius: BorderRadius.circular(spacing.radiusCard),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.xs + spacing.xxs / 2,
          vertical: spacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: spacing.md - spacing.xxs / 2, color: foreground),
            SizedBox(width: spacing.xxs),
            Flexible(child: Text(label, style: style)),
          ],
        ),
      ),
    );
  }
}
