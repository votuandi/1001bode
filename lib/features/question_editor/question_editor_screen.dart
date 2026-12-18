import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../data/repositories/exam_set_repository.dart';
import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../../domain/question_draft.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/empty_state.dart';
import '../../ui/labeled_text_field.dart';
import 'autosaver.dart';

/// "Câu n/N" (S04, US-11): one question at a time, saved as it is typed.
///
/// There is no save button: every change is written 500 ms after typing stops
/// and right away when the app goes to the background or the screen moves to
/// another question, so at most about a second of typing can be lost.
class QuestionEditorScreen extends ConsumerStatefulWidget {
  const QuestionEditorScreen({
    super.key,
    required this.examSetId,
    this.initialIndex = 0,
  });

  final String examSetId;

  /// 0-based question to open; past the end opens the next new question.
  final int initialIndex;

  @override
  ConsumerState<QuestionEditorScreen> createState() =>
      _QuestionEditorScreenState();
}

enum _SaveStatus { idle, pending, saved, failed }

class _QuestionEditorScreenState extends ConsumerState<QuestionEditorScreen> {
  final _content = TextEditingController();
  final _options = List.generate(optionCount, (_) => TextEditingController());
  final _contentFocus = FocusNode();
  final _optionFocus = List.generate(optionCount, (_) => FocusNode());
  final _scroll = ScrollController();
  late final ExamSetRepository _repo;
  late final Autosaver _saver;
  late final AppLifecycleListener _lifecycle;

  /// 0-based position of the open question.
  var _index = 0;

  /// The stored row of the open question; null until its first save.
  Question? _stored;
  var _draft = const QuestionDraft();

  /// The open question was saved incomplete earlier: outline what is missing.
  var _showMissing = false;
  var _status = _SaveStatus.idle;
  ExamSet? _set;
  var _loaded = false;
  var _loadFailed = false;
  var _moving = false;

  bool get _locked => _set?.status == ExamSetStatus.locked;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(examSetRepositoryProvider);
    _saver = Autosaver(
      save: _persist,
      onSaved: () {
        if (mounted && !_saver.isDirty) {
          setState(() => _status = _SaveStatus.saved);
        }
      },
      onError: (_) {
        if (mounted) setState(() => _status = _SaveStatus.failed);
      },
    );
    _lifecycle = AppLifecycleListener(
      onInactive: _flush,
      onHide: _flush,
      onPause: _flush,
      onDetach: _flush,
    );
    unawaited(_open(widget.initialIndex));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    // Keeps the last keystrokes when the user leaves with Back.
    unawaited(_saver.flush());
    _saver.dispose();
    _content.dispose();
    _contentFocus.dispose();
    for (final c in _options) {
      c.dispose();
    }
    for (final f in _optionFocus) {
      f.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _flush() => unawaited(_saver.flush());

  /// Writes the open question: an insert the first time, then updates.
  Future<void> _persist() async {
    final draft = _draft;
    final stored = _stored;
    if (stored == null) {
      _stored = await _repo.addQuestion(
        widget.examSetId,
        content: draft.content,
        options: draft.toOptionDrafts(),
      );
    } else {
      await _repo.updateQuestion(
        stored.copyWith(content: draft.content),
        draft.toOptionDrafts(),
      );
    }
  }

  /// Loads question [index] (or a new one when it is past the end).
  Future<void> _open(int index) async {
    try {
      final set = await _repo.getExamSet(widget.examSetId);
      final questions = await _repo.getQuestions(widget.examSetId);
      if (!mounted) return;
      if (set == null) {
        setState(() => _loadFailed = true);
        return;
      }
      final i = index.clamp(0, questions.length);
      final stored = i < questions.length ? questions[i] : null;
      final draft = stored == null
          ? const QuestionDraft()
          : QuestionDraft.fromQuestion(stored);
      _content.text = draft.content;
      for (final (o, controller) in _options.indexed) {
        controller.text = draft.options[o];
      }
      setState(() {
        _set = set;
        _index = i;
        _stored = stored?.question;
        _draft = draft;
        _showMissing = stored != null && !isQuestionComplete(stored);
        _status = stored == null ? _SaveStatus.idle : _SaveStatus.saved;
        _loaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _edit(QuestionDraft next) {
    if (_locked || next == _draft) return;
    setState(() {
      _draft = next;
      _status = _SaveStatus.pending;
    });
    _saver.schedule();
  }

  /// Saves the open question, then opens [index]. With [keepBlank] a new
  /// question nothing was typed into is still stored, so it keeps its place
  /// ("Câu tiếp" on an empty question leaves an incomplete one behind).
  Future<void> _moveTo(int index, {bool keepBlank = false}) async {
    if (_moving) return;
    _moving = true;
    try {
      if (keepBlank && _stored == null && !_locked) _saver.schedule();
      await _saver.flush();
      if (_saver.isDirty || !mounted) return;
      await _open(index);
      if (!mounted) return;
      if (_scroll.hasClients) _scroll.jumpTo(0);
      if (_draft.isBlank && !_locked) _contentFocus.requestFocus();
    } finally {
      _moving = false;
    }
  }

  Future<void> _finish() async {
    await _saver.flush();
    if (_saver.isDirty || !mounted) return;
    context.pushReplacement(AppRoutes.examSetQuestions(widget.examSetId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loadFailed) {
      return Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: EmptyState(
            icon: Icons.error_outline,
            title: l10n.examSetLoadFailed,
            message: l10n.examSetLoadFailedMessage,
          ),
        ),
      );
    }
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final set = ref.watch(examSetProvider(widget.examSetId)).value ?? _set!;
    final questions =
        ref.watch(examSetQuestionsProvider(widget.examSetId)).value ??
        const <QuestionWithOptions>[];
    final planned = set.questionCount ?? 0;
    final total = [
      planned,
      questions.length,
      _index + 1,
    ].reduce((a, b) => a > b ? a : b);
    final isLast = planned > 0 && _index >= planned - 1;

    return Scaffold(
      appBar: _appBar(l10n, set, total),
      body: Column(
        children: [
          _ProgressBar(
            total: total,
            current: _index,
            stored: questions,
            onTap: (i) => _moveTo(i),
          ),
          Expanded(child: _form(l10n)),
        ],
      ),
      bottomNavigationBar: _navBar(l10n, isLast),
    );
  }

  PreferredSizeWidget _appBar(AppLocalizations l10n, ExamSet set, int total) {
    final theme = Theme.of(context);
    return AppBar(
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.questionEditorTitle(_index + 1, total),
            style: theme.textTheme.titleLarge,
          ),
          Text(
            set.title,
            style: theme.textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      actions: [
        _SaveChip(status: _status, onRetry: () => unawaited(_saver.flush())),
        IconButton(
          tooltip: l10n.questionEditorQuestionList,
          icon: const Icon(Icons.format_list_bulleted),
          onPressed: _finish,
        ),
      ],
    );
  }

  Widget _form(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final missingContent = _showMissing && _draft.missingContent;

    // Not a lazy list: "Tiếp" must be able to focus a field off screen.
    return SingleChildScrollView(
      controller: _scroll,
      padding: EdgeInsets.all(spacing.screenPaddingX),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_locked) ...[
            Text(l10n.questionEditorLocked, style: theme.textTheme.bodyMedium),
            SizedBox(height: spacing.md),
          ],
          FieldLabel(label: l10n.questionEditorContentLabel),
          SizedBox(height: spacing.xs),
          Semantics(
            label: l10n.questionEditorContentLabel,
            child: TextField(
              key: const Key('questionContent'),
              controller: _content,
              focusNode: _contentFocus,
              readOnly: _locked,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.next,
              minLines: 3,
              maxLines: null,
              style: theme.textTheme.bodyLarge,
              onChanged: (v) => _edit(_draft.withContent(v)),
              onEditingComplete: () => _optionFocus.first.requestFocus(),
              decoration: InputDecoration(
                hintText: l10n.questionEditorContentHint,
                enabledBorder: missingContent
                    ? _border(tokens.review, 2)
                    : null,
                error: missingContent
                    ? _Warning(l10n.questionEditorMissingField)
                    : null,
                errorBorder: missingContent ? _border(tokens.review, 2) : null,
                focusedErrorBorder: missingContent
                    ? _border(tokens.review, 2)
                    : null,
              ),
            ),
          ),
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
            groupValue: _draft.correctIndex,
            onChanged: (i) {
              if (i != null) _edit(_draft.withCorrect(i));
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < optionCount; i++) ...[
                  if (i > 0) SizedBox(height: spacing.xs),
                  _optionRow(l10n, i),
                ],
              ],
            ),
          ),
          if (_showMissing && _draft.missingCorrect) ...[
            SizedBox(height: spacing.xs),
            _Warning(l10n.questionEditorMissingCorrect),
          ],
        ],
      ),
    );
  }

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(BodeSpacing.of(context).radiusControl),
    borderSide: BorderSide(color: color, width: width),
  );

  Widget _optionRow(AppLocalizations l10n, int i) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final letter = optionLetter(i);
    final correct = _draft.correctIndex == i;
    final missing = _showMissing && _draft.missingOptions.contains(i);
    final duplicate = _draft.duplicateOf(i);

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
                    enabled: !_locked,
                  ),
                ),
                _LetterBadge(letter: letter, correct: correct),
                SizedBox(width: spacing.xs),
                Expanded(
                  child: Semantics(
                    label: l10n.questionEditorOptionLabel(letter),
                    child: TextField(
                      key: Key('questionOptionText$i'),
                      controller: _options[i],
                      focusNode: _optionFocus[i],
                      readOnly: _locked,
                      keyboardType: TextInputType.multiline,
                      textInputAction: i == optionCount - 1
                          ? TextInputAction.done
                          : TextInputAction.next,
                      minLines: 1,
                      maxLines: null,
                      style: theme.textTheme.bodyLarge,
                      onChanged: (v) => _edit(_draft.withOption(i, v)),
                      onEditingComplete: () => i == optionCount - 1
                          ? _optionFocus[i].unfocus()
                          : _optionFocus[i + 1].requestFocus(),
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
                if (correct) ...[
                  SizedBox(width: spacing.xs),
                  // Shares the row with the answer, wrapping at large text.
                  Flexible(
                    child: _Pill(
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
        if (duplicate != null) ...[
          SizedBox(height: spacing.xxs),
          _Warning(
            l10n.questionEditorDuplicate(letter, optionLetter(duplicate)),
          ),
        ] else if (missing) ...[
          SizedBox(height: spacing.xxs),
          _Warning(l10n.questionEditorMissingField),
        ],
      ],
    );
  }

  Widget _navBar(AppLocalizations l10n, bool isLast) {
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    return Material(
      color: tokens.surface,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: tokens.border)),
          ),
          padding: EdgeInsets.fromLTRB(
            spacing.screenPaddingX,
            spacing.sm,
            spacing.screenPaddingX,
            spacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  key: const Key('questionPrevious'),
                  label: l10n.questionEditorPrevious,
                  icon: Icons.chevron_left,
                  variant: AppButtonVariant.secondary,
                  expand: true,
                  onPressed: _index == 0 ? null : () => _moveTo(_index - 1),
                ),
              ),
              SizedBox(width: spacing.sm),
              Expanded(
                child: isLast
                    ? AppButton(
                        key: const Key('questionFinish'),
                        label: l10n.questionEditorFinish,
                        icon: Icons.check,
                        expand: true,
                        onPressed: _finish,
                      )
                    : AppButton(
                        key: const Key('questionNext'),
                        label: l10n.questionEditorNext,
                        icon: Icons.chevron_right,
                        expand: true,
                        onPressed: () => _moveTo(_index + 1, keepBlank: true),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One segment per question (S04): green when complete, orange when saved
/// but incomplete, outlined for the open one, grey when not written yet.
/// Written questions and the open one can be tapped.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.total,
    required this.current,
    required this.stored,
    required this.onTap,
  });

  final int total;
  final int current;
  final List<QuestionWithOptions> stored;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    return Material(
      color: tokens.surface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: tokens.border)),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: spacing.screenPaddingX,
          vertical: spacing.xxs,
        ),
        child: Semantics(
          label: l10n.questionEditorProgress,
          container: true,
          child: Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) SizedBox(width: spacing.xxs),
                Expanded(child: _segment(context, l10n, i)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _segment(BuildContext context, AppLocalizations l10n, int i) {
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final written = i < stored.length;
    final complete = written && isQuestionComplete(stored[i]);
    final isCurrent = i == current;

    final Color fill;
    final String label;
    if (isCurrent) {
      fill = tokens.surface;
      label = l10n.questionEditorProgressCurrent(i + 1);
    } else if (complete) {
      fill = tokens.correct;
      label = l10n.questionEditorProgressDone(i + 1);
    } else if (written) {
      fill = tokens.review;
      label = l10n.questionEditorProgressIncomplete(i + 1);
    } else {
      fill = tokens.border;
      label = l10n.questionEditorProgressEmpty(i + 1);
    }
    final canTap = written && !isCurrent;

    return Semantics(
      key: Key('questionProgress$i'),
      label: label,
      button: canTap,
      selected: isCurrent,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: canTap ? () => onTap(i) : null,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: spacing.sm),
          child: Container(
            height: spacing.xs,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(spacing.xxs),
              border: isCurrent
                  ? Border.all(color: tokens.primary, width: 2)
                  : null,
            ),
          ),
        ),
      ),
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
class _Pill extends StatelessWidget {
  const _Pill({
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

class _SaveChip extends StatelessWidget {
  const _SaveChip({required this.status, required this.onRetry});

  final _SaveStatus status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final Widget pill;
    switch (status) {
      case _SaveStatus.idle:
        return const SizedBox.shrink();
      case _SaveStatus.pending:
        pill = _Pill(
          icon: Icons.sync,
          label: l10n.questionEditorSaving,
          foreground: tokens.textMuted,
          background: tokens.primaryTint,
        );
      case _SaveStatus.saved:
        pill = _Pill(
          icon: Icons.check,
          label: l10n.questionEditorSaved,
          foreground: tokens.correct,
          background: tokens.correctTint,
        );
      case _SaveStatus.failed:
        pill = InkWell(
          onTap: onRetry,
          child: _Pill(
            icon: Icons.error_outline,
            label: l10n.questionEditorSaveFailed,
            foreground: tokens.wrong,
            background: tokens.wrongTint,
          ),
        );
    }
    // At large text sizes the chip wraps instead of pushing the title out.
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width / 3,
      ),
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: spacing.xxs),
      child: Semantics(
        key: const Key('questionSaveStatus'),
        liveRegion: true,
        child: pill,
      ),
    );
  }
}

/// Orange note under a field: shown with an icon, never by color alone.
class _Warning extends StatelessWidget {
  const _Warning(this.message);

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
