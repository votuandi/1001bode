import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../../domain/question_draft.dart' show optionLetter;
import '../../domain/variant.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/empty_state.dart';

/// "Sửa đáp án đúng" of a locked exam set (US-28): its questions in the
/// original order with their correct answer. Tapping one picks a new answer
/// or "Cho điểm câu này với mọi bài"; after the confirm dialog (DS-06) every
/// variant and graded sheet is updated in one go.
class AnswerFixScreen extends ConsumerStatefulWidget {
  const AnswerFixScreen({super.key, required this.examSetId});

  final String examSetId;

  @override
  ConsumerState<AnswerFixScreen> createState() => _AnswerFixScreenState();
}

class _AnswerFixScreenState extends ConsumerState<AnswerFixScreen> {
  /// A change is being saved; taps wait.
  var _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final setValue = ref.watch(examSetProvider(widget.examSetId));
    final questionsValue = ref.watch(
      examSetQuestionsProvider(widget.examSetId),
    );
    final set = setValue.value;
    final questions = questionsValue.value;

    final Widget body;
    if (setValue.hasError ||
        questionsValue.hasError ||
        (setValue.hasValue && set == null)) {
      body = EmptyState(
        icon: Icons.error_outline,
        title: l10n.answerFixLoadFailed,
        message: l10n.examSetLoadFailedMessage,
      );
    } else if (set == null || questions == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (set.status != ExamSetStatus.locked) {
      body = EmptyState(
        icon: Icons.edit_outlined,
        title: l10n.answerFixTitle,
        message: l10n.answerFixNotLocked,
      );
    } else {
      body = ListView.separated(
        padding: EdgeInsets.symmetric(vertical: spacing.sm),
        itemCount: questions.length + 1,
        separatorBuilder: (_, i) =>
            i == 0 ? const SizedBox.shrink() : const Divider(height: 1),
        itemBuilder: (context, i) => i == 0
            ? Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.screenPaddingX,
                  0,
                  spacing.screenPaddingX,
                  spacing.sm,
                ),
                child: Text(
                  l10n.answerFixIntro,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            : _QuestionRow(
                question: questions[i - 1],
                number: i,
                onTap: _busy
                    ? null
                    : () => unawaited(_pick(questions[i - 1], i)),
              ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.answerFixTitle)),
      body: SafeArea(child: body),
    );
  }

  Future<void> _pick(QuestionWithOptions question, int number) async {
    final l10n = AppLocalizations.of(context)!;
    final current = currentAnswer(question);
    final chosen = await showModalBottomSheet<int>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) =>
          _AnswerSheet(question: question, number: number, current: current),
    );
    if (chosen == null || chosen == current || !mounted) return;

    final variants =
        ref.read(examSetVariantsProvider(widget.examSetId)).value?.length ?? 0;
    final graded =
        ref.read(examSetSubmissionCountProvider(widget.examSetId)).value ?? 0;
    final title = chosen == scoreAllAnswer
        ? l10n.answerFixConfirmScoreAllTitle(number)
        : current == scoreAllAnswer
        ? l10n.answerFixConfirmFromAllTitle(number, optionLetter(chosen))
        : l10n.answerFixConfirmTitle(
            number,
            optionLetter(current),
            optionLetter(chosen),
          );
    final ok = await showConfirmDialog(
      context,
      icon: Icons.published_with_changes,
      title: title,
      message: graded == 0
          ? l10n.answerFixConfirmMessageNoSheets(variants)
          : l10n.answerFixConfirmMessage(variants, graded),
      confirmLabel: graded == 0
          ? l10n.answerFixConfirmChange
          : l10n.answerFixConfirmRegrade,
    );
    if (!ok || !mounted) return;
    await _save(question, number, chosen);
  }

  Future<void> _save(
    QuestionWithOptions question,
    int number,
    int answer,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    unawaited(
      showDialog<void>(
        context: context,
        useRootNavigator: true,
        barrierDismissible: false,
        builder: (context) => const _ProgressDialog(),
      ),
    );
    String message;
    try {
      final summary = await ref
          .read(answerFixRepositoryProvider)
          .changeAnswer(widget.examSetId, question.question.id, answer);
      message = summary == null || summary.regraded == 0
          ? l10n.answerFixDoneNoSheets(number)
          : l10n.answerFixDone(summary.regraded, summary.changedScores);
    } on Object {
      message = l10n.answerFixFailed;
    }
    navigator.pop();
    if (mounted) setState(() => _busy = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// The answer [question] has now: original option 0–3, or [scoreAllAnswer].
int currentAnswer(QuestionWithOptions question) {
  if (question.question.scoreAll) return scoreAllAnswer;
  for (final o in question.options) {
    if (o.isCorrect) return o.originalIndex;
  }
  return scoreAllAnswer;
}

/// "B", or "Cho điểm mọi bài" for [scoreAllAnswer].
String answerLabel(AppLocalizations l10n, int answer) =>
    answer == scoreAllAnswer
    ? l10n.answerFixScoreAllShort
    : optionLetter(answer);

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    required this.question,
    required this.number,
    required this.onTap,
  });

  final QuestionWithOptions question;
  final int number;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final answer = currentAnswer(question);
    return ListTile(
      key: ValueKey('answerFixQuestion-$number'),
      contentPadding: EdgeInsets.symmetric(horizontal: spacing.screenPaddingX),
      onTap: onTap,
      title: Text(
        l10n.answerFixQuestion(number),
        style: theme.textTheme.titleSmall,
      ),
      subtitle: Text(
        question.question.content,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        answer == scoreAllAnswer
            ? l10n.answerFixScoreAllShort
            : l10n.answerFixCurrent(optionLetter(answer)),
        style: theme.textTheme.labelLarge?.copyWith(color: tokens.correct),
      ),
    );
  }
}

/// Bottom sheet with the four options as authored and "Cho điểm câu này
/// với mọi bài"; pops the chosen answer.
class _AnswerSheet extends StatelessWidget {
  const _AnswerSheet({
    required this.question,
    required this.number,
    required this.current,
  });

  final QuestionWithOptions question;
  final int number;
  final int current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final options = [...question.options]
      ..sort((a, b) => a.originalIndex.compareTo(b.originalIndex));

    Widget choice({
      required Key key,
      required int value,
      required Widget leading,
      required String title,
      String? subtitle,
    }) {
      final selected = value == current;
      return ListTile(
        key: key,
        selected: selected,
        leading: leading,
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle),
        trailing: selected
            ? Text(
                l10n.answerFixCurrentMark,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: tokens.correct,
                ),
              )
            : null,
        onTap: () => Navigator.of(context).pop(value),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.lg,
                0,
                spacing.lg,
                spacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.answerFixSheetTitle(number),
                    style: theme.textTheme.titleMedium,
                  ),
                  SizedBox(height: spacing.xxs),
                  Text(
                    question.question.content,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            for (final o in options)
              choice(
                key: ValueKey('answerFixOption-${o.originalIndex}'),
                value: o.originalIndex,
                leading: CircleAvatar(
                  backgroundColor: o.originalIndex == current
                      ? tokens.correctTint
                      : tokens.background,
                  foregroundColor: o.originalIndex == current
                      ? tokens.correct
                      : tokens.text,
                  child: Text(optionLetter(o.originalIndex)),
                ),
                title: o.content,
              ),
            const Divider(height: 1),
            choice(
              key: const Key('answerFixScoreAll'),
              value: scoreAllAnswer,
              leading: const Icon(Icons.done_all),
              title: l10n.answerFixScoreAll,
              subtitle: l10n.answerFixScoreAllHint,
            ),
            SizedBox(height: spacing.xs),
          ],
        ),
      ),
    );
  }
}

class _ProgressDialog extends StatelessWidget {
  const _ProgressDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    return PopScope(
      canPop: false,
      child: AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.answerFixProgress),
            SizedBox(height: spacing.sm),
            const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
