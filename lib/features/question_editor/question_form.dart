import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/option_lock_hint.dart';
import '../../domain/question.dart';
import '../../domain/question_draft.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_card.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/labeled_text_field.dart';
import 'formula_tools.dart';
import 'illustration_widgets.dart';
import 'short_answer_fields.dart';

/// Applies the US-14 hint rule to an edited draft: when an answer starts
/// naming other answers and the order is not locked, the hint shows once
/// per question. Returns the draft to keep (marked as hinted) and the answer
/// (0 = A) to show the hint for, or null.
(QuestionDraft, int?) withLockHint(QuestionDraft next) {
  // The hint words name answers A–D, which only this type has.
  if (next.type != QuestionType.mcq4 ||
      next.lockOptionOrder ||
      next.optionLockHintDone) {
    return (next, null);
  }
  final hint = optionNamingOthers(next.options);
  return hint == null ? (next, null) : (next.withOptionLockHintDone(), hint);
}

/// The fields of one question (S04 US-11, US-12, US-14; K03 US-49): content,
/// its picture, the four answers with the correct one or the four Đúng/Sai
/// statements (US-56) or the short answers (US-57), the lock hint and the shuffle switches. Shared by the exam set editor and the bank editor;
/// the host owns the draft, the text controllers and saving.
class QuestionForm extends StatelessWidget {
  const QuestionForm({
    super.key,
    required this.draft,
    required this.content,
    required this.options,
    required this.shortAnswers,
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
    this.showType = false,
    this.canChooseType,
  });

  final QuestionDraft draft;
  final TextEditingController content;
  final List<TextEditingController> options;
  final ShortAnswerInputs shortAnswers;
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

  /// Offer the three types: in the bank and in a "3 phần" set, not in a
  /// "4 đáp án" set (US-56-AC2).
  final bool showType;

  /// Asked before a type is chosen; false keeps the present one (the caller
  /// says why).
  final bool Function(QuestionType type)? canChooseType;

  void _edit(QuestionDraft next) {
    if (!readOnly && next != draft) onChanged(next);
  }

  /// Changes the type, asking first when answers typed for the present one
  /// do not fit the new one.
  Future<void> _changeType(BuildContext context, QuestionType type) async {
    if (!(canChooseType?.call(type) ?? true)) return;
    if (draft.losesAnswersAs(type)) {
      final l10n = AppLocalizations.of(context)!;
      final change = await showConfirmDialog(
        context,
        title: l10n.questionTypeChangeTitle,
        message: draft.type == QuestionType.shortAnswer
            ? l10n.questionTypeChangeLosesShort
            : l10n.questionTypeChangeLosesOptions,
        confirmLabel: l10n.questionTypeChangeConfirm,
        destructive: true,
      );
      if (!change || !context.mounted) return;
    }
    _edit(draft.withType(type));
  }

  /// "4 đáp án", "Đúng/Sai", "Trả lời ngắn": side by side when they fit
  /// (without the check mark on most phones), else one above the other.
  Widget _typeButton(BuildContext context, AppLocalizations l10n) {
    final width =
        MediaQuery.sizeOf(context).width /
        MediaQuery.textScalerOf(context).scale(1);
    final stacked = width < 380;
    return SegmentedButton<QuestionType>(
      key: const Key('questionType'),
      // Expanding is for side by side only; stacked ones already fill.
      expandedInsets: stacked ? null : EdgeInsets.zero,
      direction: stacked ? Axis.vertical : Axis.horizontal,
      showSelectedIcon: stacked || width >= 440,
      style: SegmentedButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: BodeSpacing.of(context).xs),
      ),
      segments: [
        for (final (type, label) in [
          (QuestionType.mcq4, l10n.questionTypeMcq4),
          (QuestionType.trueFalse, l10n.questionTypeTrueFalse),
          (QuestionType.shortAnswer, l10n.questionTypeShortAnswer),
        ])
          ButtonSegment(value: type, label: Text(label)),
      ],
      selected: {draft.type},
      // A picture being added would go to the answers of the old type.
      onSelectionChanged: readOnly || imageBusy
          ? null
          : (s) => _changeType(context, s.single),
    );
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
        if (showType) ...[
          FieldLabel(label: l10n.questionTypeLabel),
          SizedBox(height: spacing.xs),
          Semantics(
            container: true,
            label: l10n.questionTypeLabel,
            child: _typeButton(context, l10n),
          ),
          SizedBox(height: spacing.lg),
        ],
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
            onEditingComplete: draft.type == QuestionType.shortAnswer
                ? shortAnswers.focusFirstProblem
                : optionFocus.first.requestFocus,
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
        ...switch (draft.type) {
          QuestionType.mcq4 => _answers(context, l10n),
          QuestionType.trueFalse => [
            SizedBox(height: spacing.lg),
            _partsHeading(context, l10n.statementsLabel, l10n.statementsHelp),
            for (var i = 0; i < optionCount; i++) ...[
              SizedBox(height: spacing.xs),
              _statementRow(context, l10n, i),
            ],
          ],
          QuestionType.shortAnswer => [
            SizedBox(height: spacing.lg),
            ShortAnswerFields(
              inputs: shortAnswers,
              readOnly: readOnly,
              showMissing: showMissing,
              onChanged: (typed) => _edit(draft.withShortAnswers(typed)),
            ),
          ],
        },
        // The bank has no shuffle option for a short answer.
        if (showKeepPosition || draft.type != QuestionType.shortAnswer) ...[
          SizedBox(height: spacing.md),
          _shuffleOptions(context, l10n),
        ],
      ],
    );
  }

  Widget _partsHeading(BuildContext context, String label, String help) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        text: label,
        children: [
          TextSpan(text: ' · $help', style: theme.textTheme.bodySmall),
        ],
      ),
      style: theme.textTheme.titleSmall!.copyWith(
        color: BodeColorTokens.of(context).text,
      ),
    );
  }

  /// Answers A–D with the correct one.
  List<Widget> _answers(BuildContext context, AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    return [
      SizedBox(height: spacing.lg),
      _partsHeading(
        context,
        l10n.questionEditorAnswersLabel,
        l10n.questionEditorAnswersHelp,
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
    ];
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
          if (draft.type != QuestionType.shortAnswer)
            SwitchListTile(
              key: const Key('questionLockOptionOrder'),
              contentPadding: EdgeInsets.zero,
              title: Text(
                draft.type == QuestionType.trueFalse
                    ? l10n.statementLockOrder
                    : l10n.questionEditorLockOptionOrder,
              ),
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
    final statement = draft.type == QuestionType.trueFalse;
    final letter = partLetter(draft.type, i);
    final path = draft.optionImages[i];
    if (path != null) {
      return Padding(
        padding: EdgeInsets.only(left: spacing.xxs),
        child: IllustrationThumbnail(
          key: Key('questionOptionImage$i'),
          path: path,
          label: statement
              ? l10n.statementImage(letter)
              : l10n.illustrationOfOption(letter),
          width: spacing.xl + spacing.xs,
          height: spacing.xl + spacing.xs,
          onTap: () => onViewImage(i),
        ),
      );
    }
    if (readOnly) return const SizedBox.shrink();
    return IconButton(
      key: Key('questionOptionAddImage$i'),
      tooltip: statement
          ? l10n.statementAddImage(letter)
          : l10n.illustrationAddForOption(letter),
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

  /// The borderless text field of answer or statement [i].
  Widget _partField(
    BuildContext context,
    int i, {
    required String label,
    required String hint,
  }) {
    final spacing = BodeSpacing.of(context);
    return Semantics(
      label: label,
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
        style: Theme.of(context).textTheme.bodyLarge,
        onChanged: (v) => _edit(draft.withOption(i, v)),
        onEditingComplete: () => i == optionCount - 1
            ? optionFocus[i].unfocus()
            : optionFocus[i + 1].requestFocus(),
        decoration: InputDecoration(
          hintText: hint,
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
    );
  }

  /// Statement [i] (US-56): its text and picture, then "Đúng" or "Sai".
  /// Neither is chosen at first, and what is missing shows right below.
  Widget _statementRow(BuildContext context, AppLocalizations l10n, int i) {
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final letter = statementLetter(i);
    final verdict = draft.verdicts[i];
    final missingText = showMissing && draft.missingOptions.contains(i);
    final missingVerdict = showMissing && draft.missingVerdicts.contains(i);
    final missing = missingText || missingVerdict;
    final duplicate = draft.duplicateOf(i);

    // The chosen side also has a filled icon, so it never shows by colour
    // alone (US-56-AC4).
    ButtonSegment<bool> segment(bool value, String label, IconData chosen) =>
        ButtonSegment(
          value: value,
          icon: Icon(verdict == value ? chosen : Icons.radio_button_unchecked),
          label: Text(
            label,
            key: Key('statement${value ? 'True' : 'False'}$i'),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          key: Key('questionStatement$i'),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(spacing.radiusControl),
            border: Border.all(
              color: missing ? tokens.review : tokens.inputBorder,
              width: missing ? 2 : 1.5,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.sm,
              spacing.xxs,
              spacing.sm,
              spacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _LetterBadge(letter: letter, correct: false),
                    SizedBox(width: spacing.xs),
                    Expanded(
                      child: _partField(
                        context,
                        i,
                        label: l10n.statementLabel(letter),
                        hint: l10n.statementHint(letter),
                      ),
                    ),
                    _optionImage(context, l10n, i),
                  ],
                ),
                Semantics(
                  container: true,
                  label: l10n.statementVerdictLabel(letter),
                  child: SegmentedButton<bool>(
                    key: Key('statementVerdict$i'),
                    expandedInsets: EdgeInsets.zero,
                    showSelectedIcon: false,
                    emptySelectionAllowed: verdict == null,
                    segments: [
                      segment(true, l10n.statementTrue, Icons.check_circle),
                      segment(false, l10n.statementFalse, Icons.cancel),
                    ],
                    selected: {?verdict},
                    onSelectionChanged: readOnly
                        ? null
                        : (s) => _edit(draft.withVerdict(i, s.single)),
                  ),
                ),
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
            l10n.statementDuplicate(letter, statementLetter(duplicate)),
          ),
        ],
        if (missingText) ...[
          SizedBox(height: spacing.xxs),
          FieldWarning(l10n.questionEditorMissingField),
        ],
        if (missingVerdict) ...[
          SizedBox(height: spacing.xxs),
          FieldWarning(l10n.statementMissingVerdict),
        ],
      ],
    );
  }

  Widget _optionRow(BuildContext context, AppLocalizations l10n, int i) {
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
                  child: _partField(
                    context,
                    i,
                    label: l10n.questionEditorOptionLabel(letter),
                    hint: l10n.questionEditorOptionHint(letter),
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
