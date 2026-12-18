import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/images/illustration_cropper.dart';
import '../../core/images/illustration_picker.dart';
import '../../data/providers.dart';
import '../../data/repositories/exam_set_repository.dart';
import '../../domain/exam_set.dart';
import '../../domain/option_lock_hint.dart';
import '../../domain/question.dart';
import '../../domain/question_draft.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_card.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/empty_state.dart';
import '../../ui/labeled_text_field.dart';
import '../../ui/undo_snack_bar.dart';
import 'autosaver.dart';
import 'illustration_widgets.dart';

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

  /// Pictures taken out of the draft (replaced or removed); their files go
  /// once the change is saved and no row uses them (US-12-AC3).
  final _dropped = <String>{};

  /// A picture is being picked or compressed.
  var _imageBusy = false;

  /// Answer (0 = A) whose text names other answers, while the hint to lock
  /// the answer order is on screen (US-14); null when it is not shown.
  int? _lockHintOption;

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
    final dropped = {..._dropped};
    if (stored == null) {
      _stored = await _repo.addQuestion(
        widget.examSetId,
        content: draft.content,
        imagePath: draft.imagePath,
        options: draft.toOptionDrafts(),
        keepPosition: draft.keepPosition,
        lockOptionOrder: draft.lockOptionOrder,
        optionLockHintDone: draft.optionLockHintDone,
      );
    } else {
      final next = stored.copyWith(
        content: draft.content,
        imagePath: () => draft.imagePath,
        keepPosition: draft.keepPosition,
        lockOptionOrder: draft.lockOptionOrder,
        optionLockHintDone: draft.optionLockHintDone,
      );
      await _repo.updateQuestion(next, draft.toOptionDrafts());
      _stored = next;
    }
    _dropped.removeAll(dropped);
    try {
      await ref
          .read(questionImageStoreProvider)
          .deleteUnused(dropped.difference(draft.imagePaths));
    } catch (_) {
      // The save itself worked; the start-up sweep removes the files.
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
        _lockHintOption = null;
        _loaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _edit(QuestionDraft next) {
    if (_locked || next == _draft) return;
    // The hint shows once per question (US-14-AC2): the moment it appears
    // is saved, so neither "Bỏ qua" nor leaving brings it back.
    int? hint;
    if (!next.lockOptionOrder && !next.optionLockHintDone) {
      hint = optionNamingOthers(next.options);
      if (hint != null) next = next.withOptionLockHintDone();
    }
    setState(() {
      _draft = next;
      if (hint != null) _lockHintOption = hint;
      _status = _SaveStatus.pending;
    });
    _saver.schedule();
  }

  void _acceptLockHint() {
    setState(() => _lockHintOption = null);
    _edit(_draft.withLockOptionOrder(true));
  }

  void _dismissLockHint() => setState(() => _lockHintOption = null);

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

  String? _imageOf(int? option) =>
      option == null ? _draft.imagePath : _draft.optionImages[option];

  void _setImage(int? option, String? path) {
    if (_locked) return;
    final old = _imageOf(option);
    if (old != null) _dropped.add(old);
    _edit(
      option == null
          ? _draft.withImage(path)
          : _draft.withOptionImage(option, path),
    );
  }

  /// "Ảnh minh hoạ" sheet for the question ([option] null) or an answer.
  Future<void> _changeImage(int? option, {bool allowRemove = true}) async {
    if (_locked || _imageBusy) return;
    final choice = await showIllustrationSheet(
      context,
      canRemove: allowRemove && _imageOf(option) != null,
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case IllustrationChoice.remove:
        _setImage(option, null);
      case IllustrationChoice.camera:
        await _pickImage(option, IllustrationSource.camera);
      case IllustrationChoice.gallery:
        await _pickImage(option, IllustrationSource.gallery);
    }
  }

  /// Opens the camera or library (the permission is asked only now, US-12-
  /// AC2), then the crop screen; "Xong" compresses the cropped picture into
  /// the app folder and shows it, cancelling keeps the old one.
  Future<void> _pickImage(int? option, IllustrationSource source) async {
    final l10n = AppLocalizations.of(context)!;
    final cropStyle = IllustrationCropStyle(
      title: l10n.illustrationCropTitle,
      doneLabel: l10n.illustrationCropDone,
      cancelLabel: l10n.actionCancel,
      colors: Theme.of(context).colorScheme,
    );
    final picker = ref.read(illustrationPickerProvider);
    final cropper = ref.read(illustrationCropperProvider);
    final store = ref.read(questionImageStoreProvider);
    setState(() => _imageBusy = true);
    try {
      final result = await picker.pick(source);
      if (!mounted) return;
      switch (result) {
        case IllustrationCancelled():
          return;
        case IllustrationAccessDenied():
          await _explainDenied(picker, source);
        case IllustrationPicked(:final bytes):
          // A set locked meanwhile never opens the crop screen.
          if (_locked) return;
          final cropped = await cropper.crop(bytes, cropStyle);
          if (cropped == null || !mounted) return;
          final path = await store.importImage(cropped);
          if (!mounted || _locked) {
            await store.deleteUnused([path]);
            return;
          }
          _setImage(option, path);
      }
    } catch (_) {
      if (mounted) showInfoSnackBar(context, l10n.illustrationFailed);
    } finally {
      if (mounted) setState(() => _imageBusy = false);
    }
  }

  /// Access was refused: only the system Settings can allow it again.
  Future<void> _explainDenied(
    IllustrationPicker picker,
    IllustrationSource source,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final camera = source == IllustrationSource.camera;
    final open = await showConfirmDialog(
      context,
      title: camera
          ? l10n.illustrationCameraDeniedTitle
          : l10n.illustrationLibraryDeniedTitle,
      message: camera
          ? l10n.illustrationCameraDeniedMessage
          : l10n.illustrationLibraryDeniedMessage,
      confirmLabel: l10n.illustrationOpenSettings,
      cancelLabel: l10n.illustrationLater,
      icon: camera
          ? Icons.no_photography_outlined
          : Icons.image_not_supported_outlined,
    );
    if (open) await picker.openSettings();
  }

  /// Full-screen picture with "Thay ảnh" and "Xoá ảnh".
  Future<void> _viewImage(int? option) async {
    final path = _imageOf(option);
    if (path == null) return;
    final l10n = AppLocalizations.of(context)!;
    final action = await IllustrationViewer.open(
      context,
      path: path,
      title: option == null
          ? l10n.illustrationOfQuestion
          : l10n.illustrationOfOption(optionLetter(option)),
      editable: !_locked,
    );
    if (!mounted) return;
    switch (action) {
      case null:
        return;
      case IllustrationViewerAction.remove:
        _setImage(option, null);
      case IllustrationViewerAction.replace:
        await _changeImage(option, allowRemove: false);
    }
  }

  Future<void> _finish() async {
    await _saver.flush();
    if (_saver.isDirty || !mounted) return;
    // The list is the parent route: this leaves exactly home → list, whether
    // the editor was opened from the list or from the new-set form.
    context.go(AppRoutes.examSetQuestions(widget.examSetId));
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
          _questionImage(l10n),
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
          if (_lockHintOption case final hint?
              when !_draft.lockOptionOrder && !_locked) ...[
            SizedBox(height: spacing.sm),
            _LockHintBanner(
              letter: optionLetter(hint),
              onAccept: _acceptLockHint,
              onDismiss: _dismissLockHint,
            ),
          ],
          SizedBox(height: spacing.md),
          _shuffleOptions(l10n),
        ],
      ),
    );
  }

  /// "Tuỳ chọn trộn" (S04, US-14): two switches, off by default.
  Widget _shuffleOptions(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    return AppCard(
      padding: EdgeInsets.fromLTRB(
        spacing.md,
        spacing.sm,
        spacing.md,
        spacing.xxs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
            value: _draft.keepPosition,
            onChanged: _locked
                ? null
                : (v) => _edit(_draft.withKeepPosition(v)),
          ),
          SwitchListTile(
            key: const Key('questionLockOptionOrder'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.questionEditorLockOptionOrder),
            value: _draft.lockOptionOrder,
            onChanged: _locked
                ? null
                : (v) => _edit(_draft.withLockOptionOrder(v)),
          ),
        ],
      ),
    );
  }

  /// Picture of the question, or the "Thêm ảnh minh hoạ" button.
  Widget _questionImage(AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    final path = _draft.imagePath;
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
            onTap: () => _viewImage(null),
          ),
        ] else if (!_locked) ...[
          SizedBox(height: spacing.xxs),
          TextButton.icon(
            key: const Key('questionAddImage'),
            icon: const Icon(Icons.image_outlined),
            label: Text(l10n.illustrationAdd),
            onPressed: _imageBusy ? null : () => _changeImage(null),
          ),
        ],
        if (_imageBusy) ...[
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
  Widget _optionImage(AppLocalizations l10n, int i) {
    final spacing = BodeSpacing.of(context);
    final letter = optionLetter(i);
    final path = _draft.optionImages[i];
    if (path != null) {
      return Padding(
        padding: EdgeInsets.only(left: spacing.xxs),
        child: IllustrationThumbnail(
          key: Key('questionOptionImage$i'),
          path: path,
          label: l10n.illustrationOfOption(letter),
          width: spacing.xl + spacing.xs,
          height: spacing.xl + spacing.xs,
          onTap: () => _viewImage(i),
        ),
      );
    }
    if (_locked) return const SizedBox.shrink();
    return IconButton(
      key: Key('questionOptionAddImage$i'),
      tooltip: l10n.illustrationAddForOption(letter),
      icon: const Icon(Icons.add_photo_alternate_outlined),
      onPressed: _imageBusy ? null : () => _changeImage(i),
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
                _optionImage(l10n, i),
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
