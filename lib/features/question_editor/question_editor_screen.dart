import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../data/repositories/exam_set_repository.dart';
import '../../domain/exam_parts.dart';
import '../../domain/exam_set.dart';
import '../../domain/question.dart';
import '../../domain/question_draft.dart';
import '../../domain/question_list.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/empty_state.dart';
import '../../ui/undo_snack_bar.dart';
import '../exam_set/exam_set_part_fields.dart' show examPartTitle;
import 'autosaver.dart';
import 'question_form.dart';
import 'question_image_editing.dart';
import 'short_answer_fields.dart';

/// "Câu n/N" (S04, US-11): one question at a time, saved as it is typed.
///
/// There is no save button: every change is written 500 ms after typing stops
/// and right away when the app goes to the background or the screen moves to
/// another question, so at most about a second of typing can be lost.
///
/// In a "3 phần" set questions are counted within their part, and "Câu tiếp"
/// goes from the end of one part to the next (US-58).
class QuestionEditorScreen extends ConsumerStatefulWidget {
  const QuestionEditorScreen({
    super.key,
    required this.examSetId,
    this.initialIndex = 0,
    this.initialPart,
  });

  final String examSetId;

  /// 0-based question to open; past the end opens the next new question.
  final int initialIndex;

  /// The part [initialIndex] counts in; null counts in the whole set.
  final SheetPart? initialPart;

  @override
  ConsumerState<QuestionEditorScreen> createState() =>
      _QuestionEditorScreenState();
}

enum _SaveStatus { idle, pending, saved, failed }

class _QuestionEditorScreenState extends ConsumerState<QuestionEditorScreen>
    with QuestionImageEditing {
  final _content = TextEditingController();
  final _options = List.generate(optionCount, (_) => TextEditingController());
  final _shortAnswers = ShortAnswerInputs();
  final _contentFocus = FocusNode();
  final _optionFocus = List.generate(optionCount, (_) => FocusNode());
  final _scroll = ScrollController();
  late final ExamSetRepository _repo;
  late final Autosaver _saver;
  late final AppLifecycleListener _lifecycle;

  /// 0-based position of the open question, within [_part] when there is one.
  var _index = 0;

  /// The open part of a "3 phần" set; null in a "4 đáp án" set.
  SheetPart? _part;

  /// The type was changed: saving moves the question to another part.
  var _relocated = false;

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

  /// Something besides the type was edited since the question was opened.
  var _touched = false;

  /// Answer (0 = A) whose text names other answers, while the hint to lock
  /// the answer order is on screen (US-14); null when it is not shown.
  int? _lockHintOption;

  bool get _locked => _set?.status == ExamSetStatus.locked;

  @override
  QuestionDraft get imageDraft => _draft;

  @override
  bool get imagesLocked => _locked;

  @override
  void applyImageEdit(QuestionDraft next) => _edit(next);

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
    unawaited(_open((part: widget.initialPart, index: widget.initialIndex)));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    // Keeps the last keystrokes when the user leaves with Back.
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

  void _flush() => unawaited(_saver.flush());

  /// Writes the open question: an insert the first time, then updates.
  Future<void> _persist() async {
    final draft = _draft;
    final stored = _stored;
    // Pictures taken out of the draft go once the change is saved and no row
    // uses them (US-12-AC3).
    final dropped = {...droppedImages};
    if (stored == null) {
      _stored = await _repo.addQuestion(
        widget.examSetId,
        type: draft.type,
        content: draft.content,
        imagePath: draft.imagePath,
        options: draft.toOptionDrafts(),
        keepPosition: draft.keepPosition,
        lockOptionOrder: draft.lockOptionOrder,
        optionLockHintDone: draft.optionLockHintDone,
        shortAnswers: draft.acceptedAnswers,
        unfinishedAnswers: draft.unfinishedAnswers,
      );
    } else {
      final next = stored.copyWith(
        type: draft.type,
        content: draft.content,
        imagePath: () => draft.imagePath,
        keepPosition: draft.keepPosition,
        lockOptionOrder: draft.lockOptionOrder,
        optionLockHintDone: draft.optionLockHintDone,
        shortAnswers: draft.acceptedAnswers,
        unfinishedAnswers: draft.unfinishedAnswers,
      );
      await _repo.updateQuestion(next, draft.toOptionDrafts());
      _stored = next;
    }
    await deleteDroppedImages(dropped, keep: draft.imagePaths);
    if (_relocated) await _findPlace();
  }

  /// Where the open question is stored after its type changed.
  Future<void> _findPlace() async {
    _relocated = false;
    final rows = await _repo.getQuestions(widget.examSetId);
    final id = _stored?.id;
    final row = rows.where((q) => q.question.id == id).firstOrNull;
    if (!mounted || row == null || _relocated) return;
    final part = row.question.type.part;
    setState(() {
      _part = part;
      _index = questionsOfPart(
        rows,
        part,
      ).indexWhere((q) => q.question.id == id);
    });
  }

  /// The place [wanted] stands for in a "3 phần" [set]: a question that is
  /// there, or the next one to write in a part with room for it.
  static QuestionPlace _placeInParts(
    ExamSet set,
    List<QuestionWithOptions> questions,
    QuestionPlace wanted,
  ) {
    final status = QuestionListStatus.ofSet(set, questions);
    var (:part, :index) = wanted;
    if (part == null) {
      if (index < questions.length) {
        final row = questions[index];
        part = row.question.type.part;
        return (
          part: part,
          index: questionsOfPart(questions, part).indexOf(row),
        );
      }
      part = status.firstPartWithRoom?.part;
    } else {
      final open = status.partStatus(part)!;
      if (index < open.written) return wanted;
      // Nothing can be written there: go where something can.
      if (open.room == 0) part = status.firstPartWithRoom?.part;
    }
    if (part != null) {
      return (part: part, index: status.partStatus(part)!.written);
    }
    // Every part is full: the last question.
    final last = questions.last.question.type.part;
    return (part: last, index: status.partStatus(last)!.written - 1);
  }

  /// Loads the question at [place] (or a new one when it is past the end).
  Future<void> _open(QuestionPlace place) async {
    try {
      final set = await _repo.getExamSet(widget.examSetId);
      final questions = await _repo.getQuestions(widget.examSetId);
      if (!mounted) return;
      if (set == null) {
        setState(() => _loadFailed = true);
        return;
      }
      final (:part, :index) = set.kind == ExamSetKind.threeParts
          ? _placeInParts(set, questions, place)
          : (part: null, index: place.index);
      final rows = questionsOfPart(questions, part);
      final i = index.clamp(0, rows.length);
      final stored = i < rows.length ? rows[i] : null;
      final draft = stored == null
          ? QuestionDraft(type: part?.type ?? QuestionType.mcq4)
          : QuestionDraft.fromQuestion(stored);
      _fill(draft);
      setState(() {
        _set = set;
        _part = part;
        _relocated = false;
        _index = i;
        _stored = stored?.question;
        _draft = draft;
        _showMissing = stored != null && !isQuestionComplete(stored);
        _status = stored == null ? _SaveStatus.idle : _SaveStatus.saved;
        _lockHintOption = null;
        _touched = false;
        _loaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _fill(QuestionDraft draft) {
    _content.text = draft.content;
    for (final (o, controller) in _options.indexed) {
      controller.text = draft.options[o];
    }
    _shortAnswers.fill(draft.shortAnswers);
  }

  List<QuestionWithOptions> get _questions =>
      ref.read(examSetQuestionsProvider(widget.examSetId)).value ?? const [];

  /// A type can be chosen while its part has room for this question; says so
  /// otherwise.
  bool _canChooseType(QuestionType type) {
    if (_part == null || type.part == _part) return true;
    // The open question does not count: until the change is saved it is still
    // stored in the part it came from, and it can go back there.
    final part = QuestionListStatus.ofSet(
      ref.read(examSetProvider(widget.examSetId)).value ?? _set!,
      [
        for (final q in _questions)
          if (q.question.id != _stored?.id) q,
      ],
    ).partStatus(type.part)!;
    if (part.room > 0) return true;
    final l10n = AppLocalizations.of(context)!;
    showInfoSnackBar(
      context,
      part.planned == 0
          ? l10n.examPartNotUsed(part.part.numeral)
          : l10n.examPartFull(part.part.numeral, part.written),
    );
    return false;
  }

  void _edit(QuestionDraft next) {
    if (_locked || next == _draft) return;
    // The answers of the old type may be gone.
    if (next.type != _draft.type) {
      _fill(next);
      if (_part != null) {
        // It goes to the end of the part of its new type.
        _part = next.type.part;
        _index = questionsOfPart(
          _questions,
          _part,
        ).where((q) => q.question.id != _stored?.id).length;
        _relocated = _stored != null;
      }
    }
    _touched = _touched || next != _draft.withType(next.type);
    if (_stored == null && !_touched) {
      // Choosing the type of a new question alone does not add a blank one.
      setState(() => _draft = next);
      return;
    }
    // The hint shows once per question (US-14-AC2): the moment it appears
    // is saved, so neither "Bỏ qua" nor leaving brings it back.
    final (draft, hint) = withLockHint(next);
    setState(() {
      _draft = draft;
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

  /// The question after the open one, or before it with [step] -1: within the
  /// part, then in the next part in use. Null at either end.
  QuestionPlace? _neighbour(
    ExamSet set,
    List<QuestionWithOptions> questions,
    int step,
  ) {
    final part = _part;
    if (part == null) {
      final planned = set.questionCount ?? 0;
      final end = step < 0 ? _index == 0 : planned > 0 && _index >= planned - 1;
      return end ? null : (part: null, index: _index + step);
    }
    final status = QuestionListStatus.ofSet(set, questions);
    final open = status.partStatus(part)!;
    final next = _index + step;
    if (next >= 0 && step < 0) return (part: part, index: next);
    // The open question may not be stored yet; "Câu tiếp" stores it.
    final most = open.planned ?? part.maxQuestions;
    if (step > 0 && (next < most || next < open.written)) {
      return (part: part, index: next);
    }
    final others = step > 0
        ? status.parts.where((p) => p.part.index > part.index)
        : status.parts.reversed.where((p) => p.part.index < part.index);
    for (final other in others) {
      if (step < 0 && other.written > 0) {
        return (part: other.part, index: other.written - 1);
      }
      if (step > 0 && (other.written > 0 || other.room > 0)) {
        return (part: other.part, index: 0);
      }
    }
    return null;
  }

  /// Saves the open question, then opens [place]. With [keepBlank] a new
  /// question nothing was typed into is still stored, so it keeps its place
  /// ("Câu tiếp" on an empty question leaves an incomplete one behind).
  Future<void> _moveTo(QuestionPlace place, {bool keepBlank = false}) async {
    if (_moving) return;
    _moving = true;
    try {
      if (keepBlank && _stored == null && !_locked) _saver.schedule();
      await _saver.flush();
      if (_saver.isDirty || !mounted) return;
      await _open(place);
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
    final part = _part;
    final rows = questionsOfPart(questions, part);
    final planned = part == null
        ? set.questionCount ?? 0
        : set.partCounts?.of(part) ?? 0;
    final total = [
      planned,
      rows.length,
      _index + 1,
    ].reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: _appBar(l10n, set, total),
      body: Column(
        children: [
          _ProgressBar(
            total: total,
            current: _index,
            stored: rows,
            onTap: (i) => _moveTo((part: part, index: i)),
          ),
          Expanded(child: _form(l10n)),
        ],
      ),
      bottomNavigationBar: _navBar(
        l10n,
        previous: _neighbour(set, questions, -1),
        next: _neighbour(set, questions, 1),
      ),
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
            switch (_part) {
              null => set.title,
              final part => '${examPartTitle(l10n, part)} · ${set.title}',
            },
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
          QuestionForm(
            draft: _draft,
            content: _content,
            options: _options,
            shortAnswers: _shortAnswers,
            contentFocus: _contentFocus,
            optionFocus: _optionFocus,
            readOnly: _locked,
            // The questions of a passage stay together in Phần I.
            showType: _part != null && _stored?.groupId == null,
            canChooseType: _canChooseType,
            showMissing: _showMissing,
            imageBusy: imageBusy,
            onChanged: _edit,
            onChangeImage: changeImage,
            onViewImage: viewImage,
            lockHintOption: _lockHintOption,
            onAcceptLockHint: _acceptLockHint,
            onDismissLockHint: _dismissLockHint,
          ),
        ],
      ),
    );
  }

  Widget _navBar(
    AppLocalizations l10n, {
    required QuestionPlace? previous,
    required QuestionPlace? next,
  }) {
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
                  onPressed: previous == null ? null : () => _moveTo(previous),
                ),
              ),
              SizedBox(width: spacing.sm),
              Expanded(
                child: next == null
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
                        onPressed: () => _moveTo(next, keepBlank: true),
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
        pill = StatusPill(
          icon: Icons.sync,
          label: l10n.questionEditorSaving,
          foreground: tokens.textMuted,
          background: tokens.primaryTint,
        );
      case _SaveStatus.saved:
        pill = StatusPill(
          icon: Icons.check,
          label: l10n.questionEditorSaved,
          foreground: tokens.correct,
          background: tokens.correctTint,
        );
      case _SaveStatus.failed:
        pill = InkWell(
          onTap: onRetry,
          child: StatusPill(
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
