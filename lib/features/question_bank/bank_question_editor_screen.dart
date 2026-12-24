import 'dart:async';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../data/repositories/question_bank_repository.dart';
import '../../data/repositories/tag_repository.dart';
import '../../domain/bank_draft.dart';
import '../../domain/question.dart';
import '../../domain/question_bank.dart';
import '../../domain/question_draft.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/empty_state.dart';
import '../../ui/labeled_text_field.dart';
import '../../ui/tag_picker.dart';
import '../../ui/undo_snack_bar.dart';
import '../question_editor/autosaver.dart';
import '../question_editor/question_form.dart';
import '../question_editor/question_image_editing.dart';
import '../question_editor/short_answer_fields.dart';
import 'bank_tags.dart';

/// "Câu hỏi mới" / "Sửa câu hỏi" in the question bank (K03, US-49).
///
/// The fields are the exam set editor's ([QuestionForm]) with the tags on
/// top. A bank question is stored only when complete, on "Lưu vào kho" or
/// "Lưu, soạn tiếp"; until then what is typed is kept apart as a
/// [BankDraft], so closing the app loses nothing (US-56-AC3). A new question starts with the tags of the question saved last.
class BankQuestionEditorScreen extends ConsumerStatefulWidget {
  const BankQuestionEditorScreen({super.key, this.bankQuestionId});

  /// The bank question to edit; null writes a new one.
  final String? bankQuestionId;

  @override
  ConsumerState<BankQuestionEditorScreen> createState() =>
      _BankQuestionEditorScreenState();
}

enum _DuplicateChoice { view, saveAnyway }

class _BankQuestionEditorScreenState
    extends ConsumerState<BankQuestionEditorScreen>
    with QuestionImageEditing {
  final _content = TextEditingController();
  final _options = List.generate(optionCount, (_) => TextEditingController());
  final _shortAnswers = ShortAnswerInputs();
  final _contentFocus = FocusNode();
  final _optionFocus = List.generate(optionCount, (_) => FocusNode());
  final _scroll = ScrollController();
  late final QuestionBankRepository _repo;
  late final Autosaver _saver;
  late final AppLifecycleListener _lifecycle;

  /// The stored question being edited; null for a new one.
  BankQuestion? _stored;
  var _draft = const QuestionDraft();
  var _tags = <String>{};

  /// What is stored (or blank for a new question), to tell unsaved changes.
  var _savedDraft = const QuestionDraft();
  var _savedTags = <String>{};

  /// Exam sets holding a copy of [_stored].
  var _usedIn = 0;
  var _showMissing = false;
  var _loaded = false;
  var _loadFailed = false;
  var _busy = false;

  /// Saved or discarded: Back no longer asks.
  var _leaving = false;
  int? _lockHintOption;

  /// The kept edit of the open question cannot be read: nothing is typed
  /// over it until the teacher drops it.
  var _draftUnreadable = false;

  /// Choosing the type of a new question is not yet something to lose.
  bool get _dirty =>
      _draft !=
          (_stored == null ? _savedDraft.withType(_draft.type) : _savedDraft) ||
      !setEquals(_tags, _savedTags);

  @override
  QuestionDraft get imageDraft => _draft;

  @override
  void applyImageEdit(QuestionDraft next) => _edit(next);

  @override
  void initState() {
    super.initState();
    _repo = ref.read(questionBankRepositoryProvider);
    _saver = Autosaver(save: _persistDraft);
    void flush() => unawaited(_saver.flush());
    _lifecycle = AppLifecycleListener(
      onInactive: flush,
      onHide: flush,
      onPause: flush,
      onDetach: flush,
    );
    unawaited(_load());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_saver.flush());
    _saver.dispose();
    _content.dispose();
    _shortAnswers.dispose();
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

  /// Keeps the unsaved edit, or drops the kept one when nothing is unsaved.
  Future<void> _persistDraft() => _dirty
      ? _repo.saveDraft(
          _stored?.id,
          BankDraft(
            question: _draft,
            tagIds: {..._tags},
            baseTagIds: {..._savedTags},
          ),
        )
      : _repo.deleteDraft(_stored?.id);

  /// The edit kept for question [id] (null: a new one), with its tags; null
  /// when there is none or, with [_draftUnreadable] set, it cannot be read.
  Future<(QuestionDraft, Set<String>)?> _keptEdit(
    String? id, {
    Set<String>? storedTags,
  }) async {
    final tags = ref.read(tagRepositoryProvider);
    final BankDraft? kept;
    try {
      kept = await _repo.getDraft(id);
    } on BankDraftUnreadableException {
      _draftUnreadable = true;
      return null;
    }
    if (kept == null) return null;
    final groups = await tags.getTagGroups();
    return (kept.question, kept.tagsNow(stored: storedTags, groups: groups));
  }

  /// "Bỏ phần soạn dở": drops the unreadable edit and goes on with the
  /// stored question or an empty one.
  Future<void> _discardUnreadable() async {
    try {
      await _repo.deleteDraft(_stored?.id);
      if (mounted) setState(() => _draftUnreadable = false);
    } catch (_) {
      if (mounted) {
        showInfoSnackBar(
          context,
          AppLocalizations.of(context)!.bankActionFailed,
        );
      }
    }
  }

  /// Shows an edit the app was closed on.
  void _restore((QuestionDraft, Set<String>)? kept) {
    if (kept == null) return;
    final (question, tags) = kept;
    _fill(question);
    setState(() {
      _draft = question;
      _tags = tags;
    });
    // Nothing of it is left to save (a tag change that no longer applies).
    if (!_dirty) {
      _saver.schedule();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        showInfoSnackBar(
          context,
          AppLocalizations.of(context)!.bankDraftRestored,
        );
      }
    });
  }

  Future<void> _load() async {
    try {
      final id = widget.bankQuestionId;
      if (id == null) {
        final tags = await _repo.lastSavedTagIds();
        final kept = await _keptEdit(null);
        if (!mounted) return;
        setState(() {
          _tags = {...tags};
          _savedTags = {...tags};
          _loaded = true;
        });
        _restore(kept);
        return;
      }
      final stored = await _repo.getBankQuestion(id);
      final kept = stored == null
          ? null
          : await _keptEdit(id, storedTags: stored.tagIds);
      final usedIn = stored == null ? 0 : await _repo.countExamSetsUsing(id);
      if (!mounted) return;
      if (stored == null) {
        setState(() => _loadFailed = true);
        return;
      }
      final draft = QuestionDraft.fromBank(stored);
      _fill(draft);
      setState(() {
        _stored = stored.question;
        _draft = draft;
        _savedDraft = draft;
        _tags = {...stored.tagIds};
        _savedTags = {...stored.tagIds};
        _usedIn = usedIn;
        _loaded = true;
      });
      _restore(kept);
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _fill(QuestionDraft draft) {
    _content.text = draft.content;
    for (final (i, controller) in _options.indexed) {
      controller.text = draft.options[i];
    }
    _shortAnswers.fill(draft.shortAnswers);
  }

  void _edit(QuestionDraft next) {
    if (next == _draft) return;
    // The answers of the old type may be gone.
    if (next.type != _draft.type) _fill(next);
    final (draft, hint) = withLockHint(next);
    setState(() {
      _draft = draft;
      if (hint != null) _lockHintOption = hint;
    });
    _saver.schedule();
  }

  void _acceptLockHint() {
    setState(() => _lockHintOption = null);
    _edit(_draft.withLockOptionOrder(true));
  }

  void _dismissLockHint() => setState(() => _lockHintOption = null);

  /// "Thêm tag": the shared tag picker (K04) for this one question.
  Future<void> _pickTags() async {
    final result = await showTagPicker(
      context,
      target: TagTarget.bankQuestion,
      itemTagIds: [_tags],
    );
    if (result == null || !mounted) return;
    setState(() => _tags = result.applyTo(_tags));
    _saver.schedule();
  }

  void _removeTag(String id) {
    setState(() => _tags = {..._tags}..remove(id));
    _saver.schedule();
  }

  /// Saves when the question is complete and, if the bank already holds the
  /// same question (US-49-AC2), the teacher chooses "Vẫn lưu". With [next]
  /// the form then empties for the next question and keeps the tags;
  /// otherwise the screen closes.
  Future<void> _save({required bool next}) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final draft = _draft;
    if (!draft.isComplete) {
      setState(() => _showMissing = true);
      if (draft.missingContent) {
        _contentFocus.requestFocus();
      } else if (draft.firstMissingPart case final part?) {
        _optionFocus[part].requestFocus();
      } else if (draft.type == QuestionType.shortAnswer) {
        _shortAnswers.focusFirstProblem();
      }
      showInfoSnackBar(context, l10n.bankEditorIncomplete);
      return;
    }
    setState(() => _busy = true);
    try {
      final options = draft.toOptionDrafts();
      final stored = _stored;
      final duplicates = await _repo.findDuplicates(
        draft.content,
        options,
        excludeId: stored?.id,
        type: draft.type,
        shortAnswers: draft.acceptedAnswers,
      );
      if (!mounted) return;
      if (duplicates.isNotEmpty) {
        final choice = await _askDuplicate();
        if (!mounted) return;
        switch (choice) {
          case null:
            return;
          case _DuplicateChoice.view:
            unawaited(
              context.push(AppRoutes.bankQuestionEdit(duplicates.first.id)),
            );
            return;
          case _DuplicateChoice.saveAnyway:
            break;
        }
      }
      final tags = {..._tags};
      final dropped = {...droppedImages};
      if (stored == null) {
        await _repo.addBankQuestion(
          type: draft.type,
          content: draft.content,
          imagePath: draft.imagePath,
          lockOptionOrder: draft.lockOptionOrder,
          options: options,
          tagIds: tags,
          shortAnswers: draft.acceptedAnswers,
        );
      } else {
        await _repo.updateBankQuestion(
          BankQuestion(
            id: stored.id,
            type: draft.type,
            content: draft.content,
            imagePath: draft.imagePath,
            lockOptionOrder: draft.lockOptionOrder,
            contentHash: stored.contentHash,
            createdAt: stored.createdAt,
            updatedAt: stored.updatedAt,
            shortAnswers: draft.acceptedAnswers,
          ),
          options,
          tagIds: tags,
        );
      }
      // Stored: the kept edit goes, before its pictures are looked at.
      _savedDraft = draft;
      _savedTags = tags;
      await _dropKeptDraft();
      await deleteDroppedImages(dropped, keep: draft.imagePaths);
      final kept = next ? await _keptEdit(null) : null;
      if (!mounted) return;
      showInfoSnackBar(context, l10n.bankEditorSaved);
      if (next) {
        _startNext(tags, draft.type);
        _restore(kept);
      } else {
        _leave();
      }
    } catch (_) {
      if (mounted) showInfoSnackBar(context, l10n.bankActionFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Writes "nothing unsaved" now: removes the kept edit.
  Future<void> _dropKeptDraft() {
    _saver.schedule();
    return _saver.flush();
  }

  /// Empties the form for a new question, keeping [tags] and the [type].
  void _startNext(Set<String> tags, QuestionType type) {
    _fill(const QuestionDraft());
    setState(() {
      _stored = null;
      _draft = QuestionDraft(type: type);
      _savedDraft = const QuestionDraft();
      _savedTags = {...tags};
      _tags = {...tags};
      _usedIn = 0;
      _showMissing = false;
      _lockHintOption = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _contentFocus.requestFocus();
  }

  /// Closes the screen once Back is allowed (the next frame).
  void _leave() {
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.questionBank);
      }
    });
  }

  Future<_DuplicateChoice?> _askDuplicate() {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<_DuplicateChoice>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.content_copy_outlined),
        title: Text(l10n.bankEditorDuplicateTitle),
        content: Text(l10n.bankEditorDuplicateMessage),
        actions: [
          TextButton(
            key: const Key('bankDuplicateView'),
            onPressed: () => Navigator.of(context).pop(_DuplicateChoice.view),
            child: Text(l10n.bankEditorDuplicateView),
          ),
          TextButton(
            key: const Key('bankDuplicateSaveAnyway'),
            onPressed: () =>
                Navigator.of(context).pop(_DuplicateChoice.saveAnyway),
            child: Text(l10n.bankEditorDuplicateSaveAnyway),
          ),
        ],
      ),
    );
  }

  /// "Nhân bản" (US-49-AC3): stores a copy with the same tags and opens it.
  Future<void> _duplicate() async {
    final l10n = AppLocalizations.of(context)!;
    final stored = _stored;
    if (stored == null || _busy) return;
    if (_dirty) {
      showInfoSnackBar(context, l10n.bankEditorSaveBeforeDuplicate);
      return;
    }
    setState(() => _busy = true);
    try {
      final copy = await _repo.duplicateBankQuestion(stored.id);
      if (!mounted) return;
      showInfoSnackBar(context, l10n.bankEditorDuplicated);
      context.pushReplacement(AppRoutes.bankQuestionEdit(copy.id));
    } catch (_) {
      if (mounted) showInfoSnackBar(context, l10n.bankActionFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Back with unsaved changes asks first; leaving drops new pictures that
  /// no stored row uses.
  Future<void> _confirmLeave() async {
    final l10n = AppLocalizations.of(context)!;
    final leave = await showConfirmDialog(
      context,
      title: l10n.bankEditorDiscardTitle,
      message: l10n.bankEditorDiscardMessage,
      confirmLabel: l10n.bankEditorDiscardConfirm,
      cancelLabel: l10n.bankEditorKeepEditing,
      destructive: true,
    );
    if (!leave || !mounted) return;
    final pictures = {...droppedImages, ..._draft.imagePaths};
    _draft = _savedDraft;
    _tags = {..._savedTags};
    await _dropKeptDraft();
    if (!mounted) return;
    unawaited(deleteDroppedImages(pictures, keep: _savedDraft.imagePaths));
    _leave();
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
            title: l10n.bankEditorLoadFailed,
            message: l10n.bankEditorLoadFailedMessage,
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
    if (_draftUnreadable) {
      return Scaffold(
        appBar: _titleBar(l10n),
        body: SafeArea(
          child: EmptyState(
            icon: Icons.error_outline,
            title: l10n.bankDraftUnreadableTitle,
            message: l10n.bankDraftUnreadableMessage,
            action: AppButton(
              key: const Key('bankDraftDiscard'),
              label: l10n.bankDraftDiscard,
              onPressed: _discardUnreadable,
            ),
          ),
        ),
      );
    }
    return PopScope(
      canPop: _leaving || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmLeave());
      },
      child: Scaffold(
        appBar: _appBar(l10n),
        body: _body(l10n),
        bottomNavigationBar: _bottomBar(l10n),
      ),
    );
  }

  PreferredSizeWidget _titleBar(AppLocalizations l10n) => AppBar(
    title: Text(
      _stored == null ? l10n.bankEditorNewTitle : l10n.bankEditorEditTitle,
    ),
  );

  PreferredSizeWidget _appBar(AppLocalizations l10n) {
    final theme = Theme.of(context);
    return AppBar(
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _stored == null
                ? l10n.bankEditorNewTitle
                : l10n.bankEditorEditTitle,
            style: theme.textTheme.titleLarge,
          ),
          Text(
            l10n.tabQuestionBank,
            style: theme.textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('bankEditorSaveTop'),
          onPressed: _busy ? null : () => _save(next: false),
          child: Text(l10n.bankEditorSave),
        ),
        if (_stored != null)
          PopupMenuButton<void>(
            key: const Key('bankEditorMenu'),
            tooltip: l10n.bankEditorMore,
            itemBuilder: (context) => [
              PopupMenuItem<void>(
                key: const Key('bankEditorDuplicate'),
                onTap: _duplicate,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.copy_all_outlined),
                  title: Text(l10n.bankEditorDuplicate),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _body(AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    return SingleChildScrollView(
      controller: _scroll,
      padding: EdgeInsets.all(spacing.screenPaddingX),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_stored != null && _usedIn > 0) ...[
            _UsedInBanner(count: _usedIn),
            SizedBox(height: spacing.md),
          ],
          FieldLabel(label: l10n.bankEditorTags),
          SizedBox(height: spacing.xs),
          BankTags(tagIds: _tags, onAdd: _pickTags, onRemove: _removeTag),
          SizedBox(height: spacing.lg),
          QuestionForm(
            draft: _draft,
            content: _content,
            options: _options,
            shortAnswers: _shortAnswers,
            contentFocus: _contentFocus,
            optionFocus: _optionFocus,
            showMissing: _showMissing,
            imageBusy: imageBusy,
            onChanged: _edit,
            onChangeImage: changeImage,
            onViewImage: viewImage,
            lockHintOption: _lockHintOption,
            onAcceptLockHint: _acceptLockHint,
            onDismissLockHint: _dismissLockHint,
            showKeepPosition: false,
            showType: true,
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(AppLocalizations l10n) {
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
                  key: const Key('bankEditorSaveNext'),
                  label: l10n.bankEditorSaveAndNext,
                  variant: AppButtonVariant.secondary,
                  expand: true,
                  onPressed: _busy ? null : () => _save(next: true),
                ),
              ),
              SizedBox(width: spacing.sm),
              Expanded(
                child: AppButton(
                  key: const Key('bankEditorSave'),
                  label: l10n.bankEditorSaveToBank,
                  icon: Icons.check,
                  expand: true,
                  onPressed: _busy ? null : () => _save(next: false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Blue note when the question was copied into exam sets: editing it here
/// leaves those copies as they are.
class _UsedInBanner extends StatelessWidget {
  const _UsedInBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    return Semantics(
      key: const Key('bankEditorUsedIn'),
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.primaryTint,
          borderRadius: BorderRadius.circular(spacing.radiusControl),
        ),
        child: Padding(
          padding: EdgeInsets.all(spacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: tokens.primary),
              SizedBox(width: spacing.xs),
              Expanded(
                child: Text(
                  l10n.bankEditorUsedIn(count),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
