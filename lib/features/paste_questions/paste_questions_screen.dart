import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/paste_parser.dart';
import '../../domain/docx_parser.dart';
import '../../domain/exam_set.dart';
import '../../domain/question_draft.dart';
import '../../domain/question_list.dart';
import '../../data/question_images.dart';
import '../question_editor/illustration_widgets.dart';
import '../word_import/word_import_service.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/labeled_text_field.dart';
import '../../ui/undo_snack_bar.dart';

/// "Dán nhiều câu" (S06) and its preview (S07), US-15: the teacher pastes a
/// block of questions, checks what was read, fixes the questions with
/// problems in place and adds them at the end of the set.
///
/// Pops with the number of questions added.
class PasteQuestionsScreen extends ConsumerStatefulWidget {
  const PasteQuestionsScreen({
    super.key,
    required this.examSetId,
    this.wordImport = false,
  });

  final String examSetId;
  final bool wordImport;

  @override
  ConsumerState<PasteQuestionsScreen> createState() =>
      _PasteQuestionsScreenState();
}

class _PasteQuestionsScreenState extends ConsumerState<PasteQuestionsScreen> {
  final _text = TextEditingController();

  /// Questions found in the text, in the order of the text; null on S06.
  List<PastedQuestion>? _questions;

  /// Indexes of [_questions] in the order shown: those with problems first.
  var _shownOrder = <int>[];

  /// Fields of the questions that had problems when read: they stay editable
  /// after they are fixed.
  final _fields = <int, _QuestionFields>{};

  var _found = 0;
  var _adding = false;
  var _reading = false;
  String? _wordError;
  late final QuestionImageStore _imageStore;
  final _importedImages = <String>{};

  @override
  void initState() {
    super.initState();
    _text.addListener(_countFound);
    _imageStore = ref.read(questionImageStoreProvider);
    if (widget.wordImport) scheduleMicrotask(_chooseWord);
  }

  @override
  void dispose() {
    _text.dispose();
    _disposeFields();
    if (!_adding) unawaited(_cleanupImages());
    super.dispose();
  }

  Future<void> _cleanupImages() async {
    final paths = _importedImages.toList();
    _importedImages.clear();
    await _imageStore.deleteUnused(paths);
  }

  Future<void> _chooseWord() async {
    if (_reading || !mounted) return;
    setState(() {
      _reading = true;
      _wordError = null;
    });
    final l10n = AppLocalizations.of(context)!;
    try {
      final file = await ref.read(wordFilePickerProvider)();
      if (!mounted || file == null) return;
      final questions = await ref.read(wordImportServiceProvider).read(file);
      final paths = {for (final q in questions) ...q.draft.imagePaths};
      if (!mounted) {
        await _imageStore.deleteUnused(paths);
        return;
      }
      _importedImages.addAll(paths);
      if (questions.isEmpty) {
        setState(() => _wordError = l10n.wordNothingFound);
      } else {
        _openPreview(questions);
      }
    } on DocxException catch (error) {
      if (!mounted) return;
      setState(
        () => _wordError = switch (error.failure) {
          DocxFailure.wrongType => l10n.wordWrongType,
          DocxFailure.damaged => l10n.wordDamaged,
          DocxFailure.tooLarge => l10n.wordTooLarge,
        },
      );
    } catch (_) {
      if (mounted) setState(() => _wordError = l10n.wordReadFailed);
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  Widget _wordStep() {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight:
            spacing.appBar * MediaQuery.textScalerOf(context).scale(1),
        title: Text(l10n.wordImportTitle, maxLines: 3),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(spacing.screenPaddingX),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_reading) ...[
                const LinearProgressIndicator(),
                SizedBox(height: spacing.md),
                Text(l10n.wordReading),
              ] else ...[
                Icon(
                  _wordError == null
                      ? Icons.description_outlined
                      : Icons.error_outline,
                ),
                SizedBox(height: spacing.md),
                Text(
                  _wordError ?? l10n.wordChooseHint,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: spacing.md),
                FilledButton.icon(
                  key: const Key('wordChoose'),
                  onPressed: _chooseWord,
                  icon: const Icon(Icons.folder_open_outlined),
                  label: Text(l10n.wordChoose),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _disposeFields() {
    for (final fields in _fields.values) {
      fields.dispose();
    }
    _fields.clear();
  }

  void _countFound() {
    final found = parsePastedQuestions(_text.text).length;
    if (found != _found) setState(() => _found = found);
  }

  @override
  Widget build(BuildContext context) {
    final questions = _questions;
    return PopScope<Object?>(
      canPop: !_adding && questions == null && _text.text.trim().isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_back());
      },
      child: questions == null
          ? (widget.wordImport ? _wordStep() : _pasteStep())
          : _previewStep(questions),
    );
  }

  /// Back from S07 returns to the text; leaving S06 with text asks first.
  Future<void> _back() async {
    if (_adding) return;
    if (_questions != null) {
      _closePreview();
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final discard = await showConfirmDialog(
      context,
      title: l10n.pasteDiscardTitle,
      message: l10n.pasteDiscardMessage,
      confirmLabel: l10n.pasteDiscard,
      destructive: true,
    );
    if (discard && mounted) context.pop();
  }

  void _closePreview() => setState(() {
    _questions = null;
    _disposeFields();
    if (widget.wordImport) unawaited(_cleanupImages());
  });

  // S06 ----------------------------------------------------------------------

  Widget _pasteStep() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pasteTitle)),
      // The button sits above the keyboard: the body shrinks, not the bar.
      body: _WithBottomBar(
        buttons: [
          (
            1,
            AppButton(
              key: const Key('pasteAnalyze'),
              label: l10n.pasteAnalyze,
              icon: Icons.search,
              onPressed: _analyze,
            ),
          ),
        ],
        child: ListView(
          key: const PageStorageKey('pasteText'),
          padding: EdgeInsets.all(spacing.screenPaddingX),
          children: [
            const _SyntaxBox(),
            SizedBox(height: spacing.md),
            FieldLabel(
              label: _found == 0
                  ? l10n.pasteFieldLabel
                  : l10n.pasteFieldLabelCount(_found),
            ),
            SizedBox(height: spacing.xs),
            TextField(
              key: const Key('pasteText'),
              controller: _text,
              keyboardType: TextInputType.multiline,
              // Scrolls inside itself, so the count above stays in view.
              minLines: 10,
              maxLines: 14,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(hintText: l10n.pasteFieldHint),
            ),
          ],
        ),
      ),
    );
  }

  void _analyze() {
    final questions = parsePastedQuestions(_text.text);
    if (questions.isEmpty) {
      showInfoSnackBar(
        context,
        AppLocalizations.of(context)!.pasteNothingFound,
      );
      return;
    }
    FocusScope.of(context).unfocus();
    _openPreview(questions);
  }

  void _openPreview(List<PastedQuestion> questions) {
    _disposeFields();
    final withProblems = [
      for (final (i, q) in questions.indexed)
        if (!q.isValid) i,
    ];
    for (final i in withProblems) {
      _fields[i] = _QuestionFields(questions[i].draft);
    }
    setState(() {
      _questions = questions;
      _shownOrder = [
        ...withProblems,
        for (var i = 0; i < questions.length; i++)
          if (!_fields.containsKey(i)) i,
      ];
    });
  }

  // S07 ----------------------------------------------------------------------

  Widget _previewStep(List<PastedQuestion> questions) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final valid = questions.where((q) => q.isValid).length;
    final invalid = questions.length - valid;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.pastePreviewTitle),
            Text(
              l10n.pastePreviewFound(questions.length),
              style: theme.textTheme.bodySmall!.copyWith(
                color: tokens.textMuted,
              ),
            ),
          ],
        ),
      ),
      body: _WithBottomBar(
        buttons: [
          (
            1,
            AppButton(
              label: l10n.actionCancel,
              variant: AppButtonVariant.secondary,
              onPressed: _adding ? null : _closePreview,
            ),
          ),
          (
            2,
            AppButton(
              key: const Key('pasteAdd'),
              label: invalid == 0
                  ? l10n.pasteAddAll(valid)
                  : l10n.pasteAddValid(valid),
              loading: _adding,
              onPressed: valid == 0 ? null : () => unawaited(_add()),
            ),
          ),
        ],
        // Its own key: the preview starts at the top, not where S06 was.
        child: ListView.separated(
          key: const PageStorageKey('pastePreview'),
          padding: EdgeInsets.all(spacing.screenPaddingX),
          itemCount: _shownOrder.length + 1,
          separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
          itemBuilder: (context, item) {
            if (item == 0) {
              return Wrap(
                spacing: spacing.xs,
                runSpacing: spacing.xs,
                children: [
                  _Pill(
                    key: const Key('pasteValidCount'),
                    icon: Icons.check,
                    label: l10n.pasteValidCount(valid),
                    foreground: tokens.correct,
                    background: tokens.correctTint,
                  ),
                  if (invalid > 0)
                    _Pill(
                      key: const Key('pasteErrorCount'),
                      icon: Icons.warning_amber_outlined,
                      label: l10n.pasteErrorCount(invalid),
                      foreground: tokens.wrong,
                      background: tokens.wrongTint,
                    ),
                ],
              );
            }
            final index = _shownOrder[item - 1];
            return _QuestionCard(
              key: Key('pasteCard$index'),
              index: index,
              ordinal: index + 1,
              question: questions[index],
              fields: _fields[index],
              onEdit: (draft) => setState(() {
                final list = [...questions];
                list[index] = list[index].edited(draft);
                _questions = list;
              }),
            );
          },
        ),
      ),
    );
  }

  /// Adds the valid questions in the order of the text. Questions with
  /// problems are left out; the button says so ("… câu hợp lệ").
  Future<void> _add() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(examSetRepositoryProvider);
    var drafts = [
      for (final q in _questions!)
        if (q.isValid) q.draft,
    ];
    setState(() => _adding = true);
    try {
      final set = await repo.getExamSet(widget.examSetId);
      final rows = await repo.getQuestions(widget.examSetId);
      final written = rows.length;
      if (!mounted) return;
      if (set == null) throw StateError('Exam set gone');
      // Pasted questions have four answers: they go to Phần I, whose count
      // also sets the max score, so it is not raised from here.
      final part = QuestionListStatus.ofSet(
        set,
        rows,
      ).partStatus(SheetPart.multipleChoice);
      if (part != null && drafts.length > part.room) {
        final first = await _askPartRoom(part.room);
        if (!mounted) return;
        if (!first) {
          setState(() => _adding = false);
          return;
        }
        drafts = drafts.take(part.room).toList();
      }
      int? grow;
      final planned = set.questionCount;
      if (part == null &&
          planned != null &&
          written + drafts.length > planned) {
        final room = planned > written ? planned - written : 0;
        final total = written + drafts.length;
        final choice = await _askRoom(
          room: room,
          planned: planned,
          total: total,
        );
        if (!mounted) return;
        switch (choice) {
          case _RoomChoice.first:
            drafts = drafts.take(room).toList();
          case _RoomChoice.grow:
            grow = total;
          case null:
            setState(() => _adding = false);
            return;
        }
      }
      await repo.addQuestions(widget.examSetId, drafts, questionCount: grow);
      if (!mounted) return;
      context.pop(drafts.length);
    } catch (_) {
      if (!mounted) return;
      setState(() => _adding = false);
      showInfoSnackBar(context, l10n.examSetActionFailed);
    } finally {
      // Also cleans pictures of skipped questions; persisted rows keep theirs.
      // If saving failed while still on screen, retain pictures for retry.
      if (!mounted) await _cleanupImages();
    }
  }

  /// More valid questions than Phần I of a "3 phần" set has room for: true to
  /// add the first [room] only.
  Future<bool> _askPartRoom(int room) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return AlertDialog(
            icon: const Icon(Icons.info_outline),
            title: Text(l10n.pasteNoRoomTitle),
            content: Text(
              room == 0
                  ? l10n.pastePartFullMessage
                  : l10n.pastePartNoRoomMessage(room),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.actionCancel),
              ),
              if (room > 0)
                FilledButton(
                  key: const Key('pasteAddFirst'),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(l10n.pasteAddFirst(room)),
                ),
            ],
          );
        },
      ) ??
      false;

  /// Journey step 5: more valid questions than the set has room for.
  Future<_RoomChoice?> _askRoom({
    required int room,
    required int planned,
    required int total,
  }) => showDialog<_RoomChoice>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      return AlertDialog(
        icon: const Icon(Icons.info_outline),
        title: Text(l10n.pasteNoRoomTitle),
        content: Text(
          room == 0
              ? l10n.pasteFullMessage(planned, total)
              : l10n.pasteNoRoomMessage(room, total),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.actionCancel),
          ),
          if (room > 0)
            TextButton(
              key: const Key('pasteAddFirst'),
              onPressed: () => Navigator.of(context).pop(_RoomChoice.first),
              child: Text(l10n.pasteAddFirst(room)),
            ),
          FilledButton(
            key: const Key('pasteGrow'),
            onPressed: () => Navigator.of(context).pop(_RoomChoice.grow),
            child: Text(l10n.pasteGrow(total)),
          ),
        ],
      );
    },
  );
}

enum _RoomChoice { first, grow }

/// Text fields of a question card that had problems.
class _QuestionFields {
  _QuestionFields(QuestionDraft draft)
    : content = TextEditingController(text: draft.content),
      options = [
        for (final text in draft.options) TextEditingController(text: text),
      ];

  final TextEditingController content;
  final List<TextEditingController> options;

  void dispose() {
    content.dispose();
    for (final c in options) {
      c.dispose();
    }
  }
}

/// The syntax hint at the top of S06, with "Xem ví dụ đầy đủ".
class _SyntaxBox extends StatelessWidget {
  const _SyntaxBox();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final ink = tokens.onAccentTint;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.accentTint,
        borderRadius: BorderRadius.circular(spacing.radiusControl),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          spacing.md,
          spacing.sm,
          spacing.md,
          spacing.xxs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, size: spacing.md, color: ink),
                SizedBox(width: spacing.xs),
                Expanded(
                  child: Text(
                    l10n.pasteSyntaxTitle,
                    style: theme.textTheme.titleSmall!.copyWith(color: ink),
                  ),
                ),
              ],
            ),
            SizedBox(height: spacing.xs),
            Text(
              l10n.pasteSyntaxExample,
              style: theme.textTheme.bodyMedium!.copyWith(color: tokens.text),
            ),
            SizedBox(height: spacing.xxs),
            Text(
              l10n.pasteSyntaxAnswerLine,
              style: theme.textTheme.bodySmall!.copyWith(color: ink),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const Key('pasteFullExample'),
                onPressed: () => unawaited(_showFullExample(context)),
                child: Text(l10n.pasteShowFullExample),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFullExample(BuildContext context) => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      final theme = Theme.of(context);
      final spacing = BodeSpacing.of(context);
      final tokens = BodeColorTokens.of(context);
      return SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.pasteFullExampleTitle,
                style: theme.textTheme.titleMedium,
              ),
              SizedBox(height: spacing.sm),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: tokens.background,
                  borderRadius: BorderRadius.circular(spacing.radiusControl),
                ),
                child: Padding(
                  padding: EdgeInsets.all(spacing.md),
                  child: SelectableText(
                    l10n.pasteFullExample,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
              SizedBox(height: spacing.md),
              Text(
                l10n.pasteFullExampleNotes,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: tokens.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// One question of S07: read-only when it was read without problems,
/// editable in place otherwise.
class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    super.key,
    required this.index,
    required this.ordinal,
    required this.question,
    required this.fields,
    required this.onEdit,
  });

  final int index;

  /// Place of the question in the text, when it had no number.
  final int ordinal;
  final PastedQuestion question;
  final _QuestionFields? fields;
  final ValueChanged<QuestionDraft> onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final valid = question.isValid;
    final draft = question.draft;
    final fields = this.fields;
    final status = valid
        ? _Pill(
            icon: Icons.check,
            label: l10n.pasteValid,
            foreground: tokens.correct,
            background: tokens.correctTint,
          )
        : _Pill(
            icon: Icons.warning_amber_outlined,
            label: [for (final p in question.problems) _problemText(l10n, p)]
                .join(' · '),
            foreground: tokens.wrong,
            background: tokens.wrongTint,
          );

    final body = <Widget>[
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: spacing.xxs),
            child: Text(
              l10n.pasteQuestionNumber(question.number ?? ordinal),
              style: theme.textTheme.titleSmall,
            ),
          ),
          SizedBox(width: spacing.sm),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Semantics(liveRegion: fields != null, child: status),
            ),
          ),
        ],
      ),
      SizedBox(height: spacing.xs),
    ];

    Widget illustration(String path) => Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.xs),
      child: SizedBox(
        height: spacing.buttonHeightLarge * 2,
        child: StoredImage(path: path, fit: BoxFit.contain),
      ),
    );
    if (draft.imagePath case final String path) body.add(illustration(path));

    if (fields == null) {
      body.add(Text(draft.content, style: theme.textTheme.bodyLarge));
      body.add(SizedBox(height: spacing.xs));
      for (var i = 0; i < optionCount; i++) {
        body.add(
          _OptionRow(
            letter: optionLetter(i),
            correct: draft.correctIndex == i,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(draft.options[i]),
                if (draft.optionImages[i] case final String path)
                  illustration(path),
              ],
            ),
          ),
        );
      }
    } else {
      body.addAll([
        Text(
          l10n.pasteFixHint,
          style: theme.textTheme.bodySmall!.copyWith(color: tokens.textMuted),
        ),
        SizedBox(height: spacing.xs),
        TextField(
          key: Key('pasteContent$index'),
          controller: fields.content,
          keyboardType: TextInputType.multiline,
          minLines: 1,
          maxLines: null,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: l10n.pasteContentHint,
            isDense: true,
          ),
          onChanged: (v) => onEdit(draft.withContent(v)),
        ),
        SizedBox(height: spacing.xs),
        RadioGroup<int>(
          groupValue: draft.correctIndex,
          onChanged: (i) {
            if (i != null) onEdit(draft.withCorrect(i));
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < optionCount; i++)
                _OptionRow(
                  letter: optionLetter(i),
                  correct: draft.correctIndex == i,
                  radio: Semantics(
                    label: l10n.questionEditorChooseCorrect(optionLetter(i)),
                    child: Radio<int>(
                      key: Key('pasteCorrect${index}_$i'),
                      value: i,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        key: Key('pasteOption${index}_$i'),
                        controller: fields.options[i],
                        keyboardType: TextInputType.multiline,
                        minLines: 1,
                        maxLines: null,
                        style: theme.textTheme.bodyMedium,
                        decoration: InputDecoration(
                          hintText: l10n.questionEditorOptionHint(
                            optionLetter(i),
                          ),
                          isDense: true,
                        ),
                        onChanged: (v) => onEdit(draft.withOption(i, v)),
                      ),
                      if (draft.optionImages[i] case final String path)
                        illustration(path),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ]);
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: fields == null
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(spacing.radiusCard),
              side: BorderSide(
                color: valid ? tokens.correct : tokens.wrong,
                width: 2,
              ),
            ),
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: body,
        ),
      ),
    );
  }
}

String _problemText(AppLocalizations l10n, PasteProblem problem) {
  final letter = optionLetter(problem.option ?? 0);
  return switch (problem.kind) {
    PasteProblemKind.invalidFormula =>
      problem.option == null
          ? l10n.questionFormulaError
          : l10n.optionFormulaError(letter),
    PasteProblemKind.missingContent => l10n.pasteProblemMissingContent,
    PasteProblemKind.missingOption => l10n.pasteProblemMissingOption(letter),
    PasteProblemKind.missingCorrect => l10n.pasteProblemMissingCorrect,
    PasteProblemKind.multipleCorrect => l10n.pasteProblemMultipleCorrect,
    PasteProblemKind.conflictingAnswer => l10n.pasteProblemConflictingAnswer,
    PasteProblemKind.duplicateOption => l10n.pasteProblemDuplicateOption(
      letter,
    ),
    PasteProblemKind.extraOption => l10n.pasteProblemExtraOption(letter),
    PasteProblemKind.unsupportedEquation => l10n.wordUnsupportedEquation,
    PasteProblemKind.unsupportedImage => l10n.wordUnsupportedImage,
  };
}

/// "A." and the answer; the correct one is tinted green with a check.
class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.letter,
    required this.correct,
    required this.child,
    this.radio,
  });

  final String letter;
  final bool correct;
  final Widget child;
  final Widget? radio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final ink = correct ? tokens.correct : tokens.text;
    final radio = this.radio;
    return Padding(
      padding: EdgeInsets.only(bottom: spacing.xxs),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: correct ? tokens.correctTint : null,
          borderRadius: BorderRadius.circular(spacing.radiusChip),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: radio == null ? spacing.xs : 0,
            vertical: radio == null ? spacing.xxs : 0,
          ),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.bodyMedium!.copyWith(
              color: ink,
              fontWeight: correct ? FontWeight.w600 : null,
            ),
            child: Row(
              children: [
                ?radio,
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: spacing.lg),
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(end: spacing.xxs),
                    child: Text('$letter.'),
                  ),
                ),
                Expanded(child: child),
                if (correct)
                  Semantics(
                    label: l10n.questionEditorCorrectChip,
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(start: spacing.xs),
                      child: Icon(Icons.check, size: spacing.md, color: ink),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small rounded label with an icon ("Hợp lệ", "Thiếu đáp án D").
class _Pill extends StatelessWidget {
  const _Pill({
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

/// [child] above a white bar holding the screen's [buttons] side by side,
/// each with its flex; stacked when the system text is large.
class _WithBottomBar extends StatelessWidget {
  const _WithBottomBar({required this.buttons, required this.child});

  final List<(int, Widget)> buttons;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final barBox = DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(top: BorderSide(color: tokens.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.md,
            spacing.sm,
            spacing.md,
            spacing.md,
          ),
          child: MediaQuery.textScalerOf(context).scale(1) > 1.3
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, (_, button))
                        in buttons.reversed.indexed) ...[
                      if (i > 0) SizedBox(height: spacing.xs),
                      button,
                    ],
                  ],
                )
              : Row(
                  children: [
                    for (final (i, (flex, button)) in buttons.indexed) ...[
                      if (i > 0) SizedBox(width: spacing.sm),
                      Expanded(flex: flex, child: button),
                    ],
                  ],
                ),
        ),
      ),
    );
    return Column(
      children: [
        Expanded(child: SafeArea(top: false, bottom: false, child: child)),
        barBox,
      ],
    );
  }
}
