import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/answer_fix.dart';
import '../../l10n/app_localizations.dart';
import 'answer_fix_screen.dart' show answerLabel;

/// "Nhật ký đổi đáp án" in the exam-set screen (US-28-AC3): which question,
/// from what to what, and when, newest first. Nothing while no answer was
/// changed.
class AnswerChangeLog extends ConsumerWidget {
  const AnswerChangeLog({super.key, required this.examSetId});

  final String examSetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final changes =
        ref.watch(examSetAnswerChangesProvider(examSetId)).value ?? const [];
    if (changes.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return Card(
      key: const Key('answerChangeLog'),
      margin: EdgeInsets.only(top: spacing.sm),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: spacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.sm,
                vertical: spacing.xxs,
              ),
              child: Row(
                children: [
                  Icon(Icons.history, size: spacing.lg, color: tokens.primary),
                  SizedBox(width: spacing.xs),
                  Expanded(
                    child: Text(
                      l10n.answerChangeLogTitle,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
            for (final (i, c) in changes.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _Entry(change: c),
            ],
          ],
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.change});

  final AnswerChange change;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final time = changeTime(change.changedAt);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.sm,
        vertical: spacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.answerChangeLogEntry(
              change.position + 1,
              answerLabel(l10n, change.fromAnswer),
              answerLabel(l10n, change.toAnswer),
            ),
            style: theme.textTheme.bodyLarge,
          ),
          Text(
            change.regradedCount == 0
                ? l10n.answerChangeLogDetailNoSheets(time)
                : l10n.answerChangeLogDetail(
                    time,
                    change.regradedCount,
                    change.changedScoreCount,
                  ),
            style: theme.textTheme.bodySmall?.copyWith(color: tokens.textMuted),
          ),
        ],
      ),
    );
  }
}

/// "14:20 19/12/2026" in local time.
String changeTime(DateTime at) {
  final local = at.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(local.hour)}:${two(local.minute)} '
      '${two(local.day)}/${two(local.month)}/${local.year}';
}
