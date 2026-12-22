import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/option_lock_hint.dart';
import '../../domain/question_draft.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_card.dart';
import '../../ui/labeled_text_field.dart';
import 'formula_tools.dart';
import 'illustration_widgets.dart';

/// Applies the US-14 hint rule to an edited draft: when an answer starts
/// naming other answers and the order is not locked, the hint shows once
/// per question. Returns the draft to keep (marked as hinted) and the answer
/// (0 = A) to show the hint for, or null.
(QuestionDraft, int?) withLockHint(QuestionDraft next) {
  if (next.lockOptionOrder || next.optionLockHintDone) return (next, null);
  final hint = optionNamingOthers(next.options);
  return hint == null ? (next, null) : (next.withOptionLockHintDone(), hint);
}

/// The fields of one question (S04 US-11, US-12, US-14; K03 US-49): content,
/// its picture, the four answers with the correct one, the lock hint and
/// the shuffle switches. Shared by the exam set editor and the bank editor;
/// the host owns the draft, the text controllers and saving.
class QuestionForm extends StatelessWidget {
  const QuestionForm({
    super.key,
    required this.draft,
    required this.content,
    required this.options,
    required this.contentFocus,
    required this.optionFocus,
    required this.onChanged,
    required this.onChangeImage,
    required this.onViewImage,
    this.readOnly = false,
    this.showMissing = false,
    this.imageBusy = false,
    this.lockHintOption,
    this.onAcceptLockHint,
    this.onDismissLockHint,
    this.showKeepPosition = true,
  });

  final QuestionDraft draft;
  final TextEditingController content;
  final List<TextEditingController> options;
  final FocusNode contentFocus;
  final List<FocusNode> optionFocus;

  /// Every edit of a field, switch or correct answer.
  final ValueChanged<QuestionDraft> onChanged;

  /// Add or change the picture of the question (null) or of an answer.
  final ValueChanged<int?> onChangeImage;

  /// Open the picture of the question (null) or of an answer.
  final ValueChanged<int?> onViewImage;

  /// Nothing can change (a locked exam set).
  final bool readOnly;

  /// Outline in orange what is missing (an incomplete question).
  final bool showMissing;

  /// A picture is being picked or compressed.
  final bool imageBusy;

  /// Answer (0 = A) the lock hint is shown for; null hides it.
  final int? lockHintOption;
  final VoidCallback? onAcceptLockHint;
  final VoidCallback? onDismissLockHint;

  /// "Giữ nguyên vị trí câu" only means something inside an exam set.
  final bool showKeepPosition;

  void _edit(QuestionDraft next) {
    if (!readOnly && next != draft) onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final missingContent = showMissing && draft.missingContent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(label: l10n.questionEditorContentLabel),
        SizedBox(height: spacing.xs),
        Semantics(
          label: l10n.questionEditorContentLabel,
          child: TextField(
            key: const Key('questionContent'),
            controller: content,
            focusNode: contentFocus,
            readOnly: readOnly,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.next,
            minLines: 3,
            maxLines: null,
            style: theme.textTheme.bodyLarge,
            onChanged: (v) => _edit(draft.withContent(v)),
            onEditingComplete: () => optionFocus.first.requestFocus(),
            decoration: InputDecoration(
              hintText: l10n.questionEditorContentHint,
              enabledBorder: missingContent
                  ? _border(context, tokens.review, 2)
                  : null,
              error: missingContent
                  ? FieldWarning(l10n.questionEditorMissingField)
                  : null,
              errorBorder: missingContent
                  ? _border(context, tokens.review, 2)
                  : null,
              focusedErrorBorder: missingContent
                  ? _border(context, tokens.review, 2)
                  : null,
            ),
          ),
        ),
        FormulaTools(
          content,
          contentFocus,
          readOnly ? null : (v) => _edit(draft.withContent(v)),
        ),
        _questionImage(context, l10n),
        SizedBox(height: spacing.lg),
        Text.rich(
          TextSpan(
            text: l10n.questionEditorAnswersLabel,
            children: [
              TextSpan(
                text: ' · ${l10n.questionEditorAnswersHelp}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          style: theme.textTheme.titleSmall!.copyWith(color: tokens.text),
        ),
        SizedBox(height: spacing.xs),
        RadioGroup<int>(
          groupValue: draft.correctIndex,
          onChanged: (i) {
            if (i != null) _edit(draft.withCorrect(i));
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < optionCount; i++) ...[
                if (i > 0) SizedBox(height: spacing.xs),
                _optionRow(context, l10n, i),
              ],
            ],
          ),
        ),
        if (showMissing && draft.missingCorrect) ...[
          SizedBox(height: spacing.xs),
          FieldWarning(l10n.questionEditorMissingCorrect),
        ],
        if ((lockHintOption, onAcceptLockHint, onDismissLockHint)
            case (final hint?, final accept?, final dismiss?)
            when !draft.lockOptionOrder && !readOnly) ...[
          SizedBox(height: spacing.sm),
          _LockHintBanner(
            letter: optionLetter(hint),
            onAccept: accept,
            onDismiss: dismiss,
          ),
        ],
        SizedBox(height: spacing.md),
        _shuffleOptions(context, l10n),
      ],
    );
  }

  /// "Tuỳ chọn trộn" (S04, US-14): two switches, off by default.
  Widget _shuffleOptions(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    // The bank (K03) has only the answer-order switch, without a heading.
    return AppCard(
      padding: EdgeInsets.fromLTRB(
        spacing.md,
        showKeepPosition ? spacing.sm : spacing.xxs,
        spacing.md,
        spacing.xxs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showKeepPosition) ...[
            Semantics(
              header: true,
              child: Text(
                l10n.questionEditorShuffleOptions,
                style: theme.textTheme.titleSmall,
              ),
            ),
            SwitchListTile(
              key: const Key('questionKeepPosition'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.questionEditorKeepPosition),
              value: draft.keepPosition,
              onChanged: readOnly
                  ? null
                  : (v) => _edit(draft.withKeepPosition(v)),
            ),
          ],
          SwitchListTile(
            key: const Key('questionLockOptionOrder'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.questionEditorLockOptionOrder),
            value: draft.lockOptionOrder,
            onChanged: readOnly
                ? null
                : (v) => _edit(draft.withLockOptionOrder(v)),
          ),
        ],
      ),
    );
  }

  /// Picture of the question, or the "Thêm ảnh minh hoạ" button.
  Widget _questionImage(BuildContext context, AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    final path = draft.imagePath;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (path != null) ...[
          SizedBox(height: spacing.xs),
          IllustrationThumbnail(
            key: const Key('questionImage'),
            path: path,
            label: l10n.illustrationOfQuestion,
            width: spacing.xxl * 3,
            height: spacing.xxl * 2,
            onTap: () => onViewImage(null),
          ),
        ] else if (!readOnly) ...[
          SizedBox(height: spacing.xxs),
          TextButton.icon(
            key: const Key('questionAddImage'),
            icon: const Icon(Icons.image_outlined),
            label: Text(l10n.illustrationAdd),
            onPressed: imageBusy ? null : () => onChangeImage(null),
          ),
        ],
        if (imageBusy) ...[
          SizedBox(height: spacing.xs),
          Semantics(
            liveRegion: true,
            label: l10n.illustrationProcessing,
            child: const LinearProgressIndicator(),
          ),
        ],
      ],
    );
  }

  /// Picture of answer [i] (tap to view) or the button that adds one.
  Widget _optionImage(BuildContext context, AppLocalizations l10n, int i) {
    final spacing = BodeSpacing.of(context);
    final letter = optionLetter(i);
    final path = draft.optionImages[i];
    if (path != null) {
      return Padding(
        padding: EdgeInsets.only(left: spacing.xxs),
        child: IllustrationThumbnail(
          key: Key('questionOptionImage$i'),
          path: path,
          label: l10n.illustrationOfOption(letter),
          width: spacing.xl + spacing.xs,
          height: spacing.xl + spacing.xs,
          onTap: () => onViewImage(i),
        ),
      );
    }
    if (readOnly) return const SizedBox.shrink();
    return IconButton(
      key: Key('questionOptionAddImage$i'),
      tooltip: l10n.illustrationAddForOption(letter),
      icon: const Icon(Icons.add_photo_alternate_outlined),
      onPressed: imageBusy ? null : () => onChangeImage(i),
    );
  }

  OutlineInputBorder _border(BuildContext context, Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          BodeSpacing.of(context).radiusControl,
        ),
        borderSide: BorderSide(color: color, width: width),
      );

  Widget _optionRow(BuildContext context, AppLocalizations l10n, int i) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final letter = optionLetter(i);
    final correct = draft.correctIndex == i;
    final missing = showMissing && draft.missingOptions.contains(i);
    final duplicate = draft.duplicateOf(i);

    final borderColor = correct
        ? tokens.correct
        : missing
        ? tokens.review
        : tokens.inputBorder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          key: Key('questionOption$i'),
          decoration: BoxDecoration(
            color: correct ? tokens.correctTint : tokens.surface,
            borderRadius: BorderRadius.circular(spacing.radiusControl),
            border: Border.all(
              color: borderColor,
              width: correct || missing ? 2 : 1.5,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(right: spacing.sm),
            child: Row(
              children: [
                Semantics(
                  label: l10n.questionEditorChooseCorrect(letter),
                  child: Radio<int>(
                    key: Key('questionCorrect$i'),
                    value: i,
                    enabled: !readOnly,
                  ),
                ),
                _LetterBadge(letter: letter, correct: correct),
                SizedBox(width: spacing.xs),
                Expanded(
                  child: Semantics(
                    label: l10n.questionEditorOptionLabel(letter),
                    child: TextField(
                      key: Key('questionOptionText$i'),
                      controller: options[i],
                      focusNode: optionFocus[i],
                      readOnly: readOnly,
                      keyboardType: TextInputType.multiline,
                      textInputAction: i == optionCount - 1
                          ? TextInputAction.done
                          : TextInputAction.next,
                      minLines: 1,
                      maxLines: null,
                      style: theme.textTheme.bodyLarge,
                      onChanged: (v) => _edit(draft.withOption(i, v)),
                      onEditingComplete: () => i == optionCount - 1
                          ? optionFocus[i].unfocus()
                          : optionFocus[i + 1].requestFocus(),
                      decoration: InputDecoration(
                        hintText: l10n.questionEditorOptionHint(letter),
                        filled: false,
                        isDense: true,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: spacing.xxs,
                          vertical: spacing.sm,
                        ),
                      ),
                    ),
                  ),
                ),
                _optionImage(context, l10n, i),
                if (correct) ...[
                  SizedBox(width: spacing.xs),
                  // Shares the row with the answer, wrapping at large text.
                  Flexible(
                    child: StatusPill(
                      icon: Icons.check,
                      label: l10n.questionEditorCorrectChip,
                      foreground: tokens.correct,
                      background: tokens.surface,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        FormulaTools(
          options[i],
          optionFocus[i],
          readOnly ? null : (v) => _edit(draft.withOption(i, v)),
        ),
        if (duplicate != null) ...[
          SizedBox(height: spacing.xxs),
          FieldWarning(
            l10n.questionEditorDuplicate(letter, optionLetter(duplicate)),
          ),
        ] else if (missing) ...[
          SizedBox(height: spacing.xxs),
          FieldWarning(l10n.questionEditorMissingField),
        ],
      ],
    );
  }
}

class _LetterBadge extends StatelessWidget {
  const _LetterBadge({required this.letter, required this.correct});

  final String letter;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    return ExcludeSemantics(
      child: Container(
        constraints: BoxConstraints(
          minWidth: spacing.xl,
          minHeight: spacing.xl,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: correct ? tokens.correct : tokens.primaryTint,
          borderRadius: BorderRadius.circular(spacing.radiusChip),
        ),
        child: Text(
          letter,
          style: theme.textTheme.titleSmall!.copyWith(
            color: correct ? tokens.surface : tokens.primary,
          ),
        ),
      ),
    );
  }
}

/// Small rounded label with an icon ("Đã lưu", "Đáp án đúng").
class StatusPill extends StatelessWidget {
  const StatusPill({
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
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(spacing.radiusChip * 2),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.xs,
          vertical: spacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: spacing.md, color: foreground),
            SizedBox(width: spacing.xxs),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelMedium!.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Orange note under a field: shown with an icon, never by color alone.
class FieldWarning extends StatelessWidget {
  const FieldWarning(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.warning_amber_rounded,
          size: spacing.md,
          color: tokens.review,
        ),
        SizedBox(width: spacing.xxs),
        Expanded(
          child: Text(
            message,
            style: theme.textTheme.bodySmall!.copyWith(color: tokens.review),
          ),
        ),
      ],
    );
  }
}

/// Yellow hint (US-14): answer [letter] names other answers, so offer to
/// keep A–D in place.
class _LockHintBanner extends StatelessWidget {
  const _LockHintBanner({
    required this.letter,
    required this.onAccept,
    required this.onDismiss,
  });

  final String letter;
  final VoidCallback onAccept;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return Semantics(
      key: const Key('questionLockHint'),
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
            spacing.sm,
            spacing.xs,
            spacing.xxs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline, color: tokens.onAccentTint),
                  SizedBox(width: spacing.xs),
                  Expanded(
                    child: Text(
                      l10n.questionEditorLockHint(letter),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: spacing.xxs,
                children: [
                  TextButton(
                    key: const Key('questionLockHintDismiss'),
                    style: TextButton.styleFrom(
                      foregroundColor: tokens.onAccentTint,
                    ),
                    onPressed: onDismiss,
                    child: Text(l10n.questionEditorLockHintDismiss),
                  ),
                  TextButton(
                    key: const Key('questionLockHintAccept'),
                    style: TextButton.styleFrom(
                      foregroundColor: tokens.onAccentTint,
                    ),
                    onPressed: onAccept,
                    child: Text(l10n.questionEditorLockHintAccept),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
