import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../data/repositories/tag_repository.dart';
import '../../domain/exam_parts.dart' show PartStructure;
import '../../domain/exam_set.dart';
import '../../domain/roster.dart';
import '../../domain/new_exam_set_defaults.dart';
import '../../domain/question_list.dart' show questionsOfPart;
import '../../domain/scoring.dart';
import '../../domain/tag.dart';
import '../../domain/tag_selection.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/confirm_score_reassignment.dart';
import '../../ui/empty_state.dart';
import '../../ui/labeled_text_field.dart';
import '../../ui/tag_picker.dart';
import '../../ui/undo_snack_bar.dart';
import '../question_bank/bank_tags.dart';
import 'exam_set_form_logic.dart';
import 'exam_set_part_fields.dart';

/// Form "Bộ đề mới" / "Sửa thông tin bộ đề" (S03, US-10).
///
/// Without [examSetId] it creates a set and opens its questions; with one it
/// edits that set. Leaving with unsaved changes asks first (DS-06).
class ExamSetFormScreen extends ConsumerStatefulWidget {
  const ExamSetFormScreen({super.key, this.examSetId});

  final String? examSetId;

  @override
  ConsumerState<ExamSetFormScreen> createState() => _ExamSetFormScreenState();
}

/// What the form holds, to tell whether anything changed.
typedef _Values = ({
  String title,
  String? subject,
  int? grade,
  String examPeriod,
  String duration,
  String questionCount,
  String maxScore,
  ScoreRounding rounding,
  ExamSetKind kind,
  String? parts,
});

class _ExamSetFormScreenState extends ConsumerState<ExamSetFormScreen> {
  final _title = TextEditingController();
  final _examPeriod = TextEditingController();
  final _duration = TextEditingController();
  final _questionCount = TextEditingController();
  final _maxScore = TextEditingController(text: '10');
  final _parts = PartInputs();
  var _kind = ExamSetKind.mcq4;

  /// Questions written per part of the "3 phần" set being edited.
  var _writtenParts = const SheetPartCounts();
  String? _subject;
  Set<String> _tags = const {};
  Set<String> _classes = const {};
  int? _grade;
  var _rounding = ScoreRounding.quarter;

  /// The set being edited with its counts; null for a new set.
  ExamSetSummary? _original;
  late _Values _initial;
  var _loading = false;
  var _loadFailed = false;

  /// Set after the first "Lưu": from then on missing fields show errors.
  var _submitted = false;
  var _saving = false;

  /// Saved or discarded: the route may close without asking.
  var _leaving = false;

  bool get _isNew => widget.examSetId == null;
  bool get _locked => _original?.examSet.status == ExamSetStatus.locked;
  bool get _threeParts => _kind == ExamSetKind.threeParts;

  /// The kind is part of every question: it changes only while there is none
  /// (US-58-AC4).
  bool get _canChangeKind =>
      _original == null || (!_locked && _original!.questionTotal == 0);

  @override
  void initState() {
    super.initState();
    _initial = _values;
    if (_isNew) {
      _loadDefaults();
    } else {
      _loading = true;
      _load();
    }
  }

  /// "Mặc định cho bộ đề mới" from Cài đặt (US-34); the built-in ones until
  /// they are read.
  var _defaults = const NewExamSetDefaults();

  Future<void> _loadDefaults() async {
    final NewExamSetDefaults defaults;
    try {
      defaults = await ref
          .read(settingsRepositoryProvider)
          .getNewExamSetDefaults();
    } catch (_) {
      // The built-in defaults still make a valid set.
      return;
    }
    if (!mounted) return;
    // Something typed meanwhile wins over the defaults.
    final untouched = _values == _initial;
    _defaults = defaults;
    if (!untouched) return;
    setState(() {
      _maxScore.text = formatScore(defaults.maxScore);
      _rounding = defaults.rounding;
      _initial = _values;
    });
  }

  Future<void> _load() async {
    try {
      final summary = await ref
          .read(examSetRepositoryProvider)
          .getExamSetSummary(widget.examSetId!);
      if (!mounted) return;
      if (summary == null) {
        setState(() {
          _loading = false;
          _loadFailed = true;
        });
        return;
      }
      final set = summary.examSet;
      if (set.kind == ExamSetKind.threeParts) await _loadParts(set);
      if (!mounted) return;
      _kind = set.kind;
      _title.text = set.title;
      _subject = set.subject;
      _grade = set.grade;
      _examPeriod.text = set.examPeriod ?? '';
      _duration.text = set.durationMin?.toString() ?? '';
      _questionCount.text = set.questionCount?.toString() ?? '';
      _maxScore.text = formatScore(set.maxScore);
      _rounding = ScoreRounding.fromStep(set.roundingStep);
      setState(() {
        _original = summary;
        _tags = summary.tagIds;
        _classes = summary.classIds;
        _initial = _values;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  Future<void> _loadParts(ExamSet set) async {
    final rows = await ref.read(examSetRepositoryProvider).getQuestions(set.id);
    if (!mounted) return;
    int written(SheetPart part) => questionsOfPart(rows, part).length;
    _writtenParts = SheetPartCounts(
      multipleChoice: written(SheetPart.multipleChoice),
      trueFalse: written(SheetPart.trueFalse),
      shortAnswer: written(SheetPart.shortAnswer),
    );
    _parts.load((
      // A set stored before the parts had a count starts from what it holds.
      counts: set.partCounts ?? _writtenParts,
      points: set.partPoints!,
    ));
  }

  void _setKind(ExamSetKind kind) => setState(() {
    _kind = kind;
    _suggestParts();
  });

  /// "Toán" has its own usual structure; numbers typed by hand stay.
  void _suggestParts() {
    if (!_threeParts) return;
    final l10n = AppLocalizations.of(context)!;
    _parts.suggest(math: _subject == l10n.subjectMath);
  }

  @override
  void dispose() {
    _parts.dispose();
    _title.dispose();
    _examPeriod.dispose();
    _duration.dispose();
    _questionCount.dispose();
    _maxScore.dispose();
    super.dispose();
  }

  _Values get _values => (
    title: _title.text.trim(),
    subject: _subject,
    grade: _grade,
    examPeriod: _examPeriod.text.trim(),
    duration: _duration.text.trim(),
    questionCount: _questionCount.text.trim(),
    maxScore: _maxScore.text.trim(),
    rounding: _rounding,
    kind: _kind,
    parts: _threeParts ? _parts.text : null,
  );

  bool get _dirty =>
      !_loading &&
      !_loadFailed &&
      (_values != _initial || _tagsChanged || _classesChanged);
  bool get _classesChanged =>
      !setEquals(_classes, _original?.classIds ?? const <String>{});
  bool get _tagsChanged =>
      !setEquals(_tags, _original?.tagIds ?? const <String>{});

  // Errors ------------------------------------------------------------------

  String? _titleError(AppLocalizations l10n) =>
      _submitted && _title.text.trim().isEmpty
      ? l10n.examSetTitleRequired
      : null;

  String? _subjectError(AppLocalizations l10n) =>
      _submitted && _subject == null ? l10n.examSetSubjectRequired : null;

  String? _questionCountError(AppLocalizations l10n) =>
      switch (validateQuestionCount(_questionCount.text)) {
        null => null,
        // Out of range shows while typing; empty only after "Lưu".
        QuestionCountError.missing =>
          _submitted || _questionCount.text.trim().isNotEmpty
              ? l10n.examSetQuestionCountRequired
              : null,
        QuestionCountError.tooFew => l10n.examSetQuestionCountTooFew,
        QuestionCountError.tooMany => l10n.examSetQuestionCountTooMany,
      };

  String? _maxScoreError(AppLocalizations l10n) =>
      switch (validateMaxScore(_maxScore.text)) {
        null => null,
        MaxScoreError.missing =>
          _submitted || _maxScore.text.trim().isNotEmpty
              ? l10n.examSetMaxScoreRequired
              : null,
        MaxScoreError.outOfRange => l10n.examSetMaxScoreRange,
      };

  String? _durationError(AppLocalizations l10n) =>
      validateDuration(_duration.text) == null
      ? null
      : l10n.examSetDurationRange;

  bool get _valid =>
      _title.text.trim().isNotEmpty &&
      _subject != null &&
      (_threeParts
          ? _parts.valid != null
          // A locked set cannot change its count (the field is disabled and
          // shows no error), so its value must not block saving.
          : (_locked || validateQuestionCount(_questionCount.text) == null) &&
                validateMaxScore(_maxScore.text) == null) &&
      validateDuration(_duration.text) == null;

  // Build -------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: _leaving || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: buildAppBar(
          context,
          title: _isNew ? l10n.examSetNew : l10n.examSetEditTitle,
        ),
        body: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _loadFailed
              ? EmptyState(
                  icon: Icons.error_outline,
                  title: l10n.examSetLoadFailed,
                  message: l10n.examSetLoadFailedMessage,
                )
              : _form(context, l10n),
        ),
        bottomNavigationBar: _loading || _loadFailed ? null : _saveBar(l10n),
      ),
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    final theme = Theme.of(context);
    final digitsOnly = [FilteringTextInputFormatter.digitsOnly];
    final decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
    final stepperStyle = theme.textTheme.titleLarge;

    return ListView(
      key: const Key('examSetForm'),
      padding: EdgeInsets.all(spacing.screenPaddingX),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        LabeledTextField(
          key: const Key('examSetTitleField'),
          label: l10n.examSetFieldTitle,
          isRequired: true,
          controller: _title,
          autofocus: _isNew,
          hintText: l10n.examSetFieldTitleHint,
          maxLines: null,
          textInputAction: TextInputAction.next,
          errorText: _titleError(l10n),
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(height: spacing.md),
        _Pair(first: _subjectField(l10n), second: _gradeField(l10n)),
        SizedBox(height: spacing.md),
        _Pair(
          first: LabeledTextField(
            key: const Key('examSetExamPeriodField'),
            label: l10n.examSetFieldExamPeriod,
            controller: _examPeriod,
            hintText: l10n.examSetFieldExamPeriodHint,
            maxLines: null,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
          second: LabeledTextField(
            key: const Key('examSetDurationField'),
            label: l10n.examSetFieldDuration,
            controller: _duration,
            keyboardType: TextInputType.number,
            inputFormatters: digitsOnly,
            errorText: _durationError(l10n),
            onChanged: (_) => setState(() {}),
          ),
        ),
        SizedBox(height: spacing.md),
        ..._kindField(l10n),
        if (_threeParts)
          ExamSetPartFields(
            inputs: _parts,
            countsLocked: _locked,
            onChanged: () => setState(() {}),
          )
        else
          _Pair(
            first: LabeledTextField(
              key: const Key('examSetQuestionCountField'),
              label: l10n.examSetFieldQuestionCount,
              isRequired: true,
              controller: _questionCount,
              enabled: !_locked,
              keyboardType: TextInputType.number,
              inputFormatters: digitsOnly,
              textAlign: TextAlign.center,
              style: stepperStyle,
              prefixIcon: _stepButton(l10n, _questionCount, -1, whole: true),
              suffixIcon: _stepButton(l10n, _questionCount, 1, whole: true),
              helperText: _locked
                  ? l10n.examSetQuestionCountLocked
                  : l10n.examSetQuestionCountHint,
              errorText: _locked ? null : _questionCountError(l10n),
              onChanged: (_) => setState(() {}),
            ),
            second: LabeledTextField(
              key: const Key('examSetMaxScoreField'),
              label: l10n.examSetFieldMaxScore,
              isRequired: true,
              controller: _maxScore,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: decimal,
              textAlign: TextAlign.center,
              style: stepperStyle,
              prefixIcon: _stepButton(l10n, _maxScore, -1),
              suffixIcon: _stepButton(l10n, _maxScore, 1),
              helperText: _pointsPerQuestion(l10n),
              errorText: _maxScoreError(l10n),
              onChanged: (_) => setState(() {}),
            ),
          ),
        SizedBox(height: spacing.md),
        FieldLabel(label: l10n.examSetFieldRounding),
        SizedBox(height: spacing.xs),
        Semantics(
          label: l10n.examSetFieldRounding,
          child: SegmentedButton<ScoreRounding>(
            key: const Key('examSetRounding'),
            showSelectedIcon: false,
            // Stacked when three segments cannot fit their labels on one row.
            direction: _narrow(context) ? Axis.vertical : Axis.horizontal,
            segments: [
              ButtonSegment(
                value: ScoreRounding.quarter,
                label: Text(l10n.examSetRoundingQuarter),
              ),
              ButtonSegment(
                value: ScoreRounding.tenth,
                label: Text(l10n.examSetRoundingTenth),
              ),
              ButtonSegment(
                value: ScoreRounding.none,
                label: Text(l10n.examSetRoundingNone),
              ),
            ],
            selected: {_rounding},
            onSelectionChanged: (selection) =>
                setState(() => _rounding = selection.single),
          ),
        ),
        SizedBox(height: spacing.lg),
        _tagField(l10n),
        if (ref.watch(schoolClassesProvider).value case final groups?
            when groups.isNotEmpty) ...[
          SizedBox(height: spacing.md),
          FieldLabel(label: l10n.classesTitle),
          Wrap(
            spacing: spacing.xs,
            children: [
              for (final group in groups)
                FilterChip(
                  label: Text(group.name),
                  selected: _classes.contains(group.id),
                  onSelected: (selected) => setState(
                    () => _classes = selected
                        ? {..._classes, group.id}
                        : ({..._classes}..remove(group.id)),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  List<Widget> _kindField(AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    return [
      FieldLabel(label: l10n.examSetFieldKind),
      SizedBox(height: spacing.xs),
      Semantics(
        label: l10n.examSetFieldKind,
        child: SegmentedButton<ExamSetKind>(
          key: const Key('examSetKind'),
          showSelectedIcon: false,
          direction: _narrow(context) ? Axis.vertical : Axis.horizontal,
          segments: [
            ButtonSegment(
              value: ExamSetKind.mcq4,
              label: Text(l10n.sheetKindFourOptions),
            ),
            ButtonSegment(
              value: ExamSetKind.threeParts,
              label: Text(l10n.sheetKindThreeParts),
            ),
          ],
          selected: {_kind},
          onSelectionChanged: _canChangeKind
              ? (selection) => _setKind(selection.single)
              : null,
        ),
      ),
      if (!_canChangeKind) ...[
        SizedBox(height: spacing.xxs),
        Text(l10n.examSetKindLocked, style: small),
      ],
      if (_threeParts) ...[
        SizedBox(height: spacing.xxs),
        Text(l10n.threePartsNotYetMessage, style: small),
      ],
      SizedBox(height: spacing.md),
    ];
  }

  Future<void> _pickTags() async {
    final result = await showTagPicker(
      context,
      target: TagTarget.examSet,
      itemTagIds: [_tags],
    );
    if (mounted && result != null) {
      setState(() => _tags = result.applyTo(_tags));
    }
  }

  Widget _tagField(AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    final groups = ref.watch(tagGroupsProvider).value;
    final subjects = groups
        ?.where(
          (g) =>
              g.group.forExamSets &&
              tagNameKey(g.group.name) == tagNameKey(l10n.examSubjectGroup),
        )
        .firstOrNull;
    final suggestion = subjects?.tags
        .where(
          (t) =>
              tagNameKey(t.name) == tagNameKey(_subject ?? '') &&
              !_tags.contains(t.id),
        )
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: l10n.bankEditorTags),
        SizedBox(height: spacing.xs),
        BankTags(
          tagIds: _tags,
          onAdd: _pickTags,
          onRemove: (id) => setState(() => _tags = {..._tags}..remove(id)),
        ),
        if (suggestion != null)
          TextButton(
            onPressed: () => setState(() {
              final change = TagSelection.fromItems([_tags])
                  .toggle(subjects!, suggestion.id)
                  .result;
              _tags = change.applyTo(_tags);
            }),
            child: Text(l10n.examSuggestTag(suggestion.name)),
          ),
        Text(l10n.examTagHint, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  /// Narrow screen or large system text: side-by-side fields stack.
  static bool _narrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width /
          MediaQuery.textScalerOf(context).scale(1) <
      340;

  /// "0,5 điểm mỗi câu" once both numbers are valid.
  String? _pointsPerQuestion(AppLocalizations l10n) {
    if (validateQuestionCount(_questionCount.text) != null ||
        validateMaxScore(_maxScore.text) != null) {
      return null;
    }
    final points = pointsPerQuestion(
      maxScore: parseDecimal(_maxScore.text)!,
      questionCount: parseWhole(_questionCount.text)!,
    );
    return l10n.examSetPointsPerQuestion(formatScore(points));
  }

  Widget? _stepButton(
    AppLocalizations l10n,
    TextEditingController controller,
    int delta, {
    bool whole = false,
  }) {
    final enabled = !(whole && _locked);
    return IconButton(
      tooltip: delta < 0 ? l10n.actionDecrease : l10n.actionIncrease,
      color: Theme.of(context).colorScheme.primary,
      icon: Icon(delta < 0 ? Icons.remove : Icons.add),
      onPressed: !enabled
          ? null
          : () => setState(() {
              final current = parseDecimal(controller.text) ?? 0;
              final next = whole
                  ? (current.round() + delta).clamp(
                      minQuestionCount,
                      maxQuestionCount,
                    )
                  : (current.floor() + delta).clamp(1, maxMaxScore.toInt());
              controller.text = whole ? '$next' : formatScore(next.toDouble());
            }),
    );
  }

  List<String> _subjects(AppLocalizations l10n) {
    final subjects = [
      l10n.subjectMath,
      l10n.subjectLiterature,
      l10n.subjectEnglish,
      l10n.subjectPhysics,
      l10n.subjectChemistry,
      l10n.subjectBiology,
      l10n.subjectScience,
      l10n.subjectHistory,
      l10n.subjectGeography,
      l10n.subjectHistoryGeography,
      l10n.subjectCivics,
      l10n.subjectEconomicsLaw,
      l10n.subjectInformatics,
      l10n.subjectTechnology,
    ];
    // A set saved with another subject (sample data, older versions) keeps it.
    final current = _subject;
    if (current != null && !subjects.contains(current)) {
      subjects.insert(0, current);
    }
    return subjects;
  }

  Widget _subjectField(AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    final error = _subjectError(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(label: l10n.examSetFieldSubject, isRequired: true),
        SizedBox(height: spacing.xs),
        Semantics(
          label: l10n.fieldRequiredSemantics(l10n.examSetFieldSubject),
          child: DropdownButtonFormField<String>(
            key: const Key('examSetSubjectField'),
            initialValue: _subject,
            isExpanded: true,
            // Items grow with large system text instead of being cut.
            itemHeight: null,
            hint: Text(l10n.examSetFieldSubjectHint),
            // The button lays out every item to size itself; only the chosen
            // one is drawn there, so long names never force a fixed height.
            selectedItemBuilder: (context) => [
              for (final subject in _subjects(l10n))
                subject == _subject ? Text(subject) : const SizedBox.shrink(),
            ],
            decoration: InputDecoration(
              error: error == null ? null : FieldError(error),
            ),
            items: [
              for (final subject in _subjects(l10n))
                DropdownMenuItem(value: subject, child: Text(subject)),
            ],
            onChanged: (value) => setState(() {
              _subject = value;
              _suggestParts();
            }),
          ),
        ),
      ],
    );
  }

  Widget _gradeField(AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(label: l10n.examSetFieldGrade),
        SizedBox(height: spacing.xs),
        Semantics(
          label: l10n.examSetFieldGrade,
          child: DropdownButtonFormField<int?>(
            key: const Key('examSetGradeField'),
            initialValue: _grade,
            isExpanded: true,
            // Items grow with large system text instead of being cut.
            itemHeight: null,
            items: [
              DropdownMenuItem(value: null, child: Text(l10n.examSetGradeNone)),
              for (final grade in gradeOptions)
                DropdownMenuItem(
                  value: grade,
                  child: Text(l10n.examSetGrade(grade)),
                ),
            ],
            onChanged: (value) => setState(() => _grade = value),
          ),
        ),
      ],
    );
  }

  Widget _saveBar(AppLocalizations l10n) {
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
          child: AppButton(
            key: const Key('examSetSave'),
            label: _isNew ? l10n.examSetSaveAndWrite : l10n.actionSave,
            icon: _isNew ? Icons.chevron_right : null,
            expand: true,
            loading: _saving,
            onPressed: _save,
          ),
        ),
      ),
    );
  }

  // Actions -----------------------------------------------------------------

  Future<void> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context)!;
    final discard = await showConfirmDialog(
      context,
      title: l10n.discardChangesTitle,
      message: l10n.discardChangesMessage,
      confirmLabel: l10n.discardChangesConfirm,
      cancelLabel: l10n.discardChangesStay,
      icon: Icons.warning_amber_rounded,
      destructive: true,
    );
    if (!discard || !mounted) return;
    setState(() => _leaving = true);
    context.pop();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _submitted = true);
    if (!_valid) return;

    final parts = _threeParts ? _parts.valid! : null;
    final questionCount = _locked
        ? null
        : parts?.counts.total ?? parseWhole(_questionCount.text)!;
    final maxScore =
        parts?.points.maxScore(parts.counts) ?? parseDecimal(_maxScore.text)!;
    final duration = parseWhole(_duration.text);
    final title = _title.text.trim();
    final examPeriod = _examPeriod.text.trim();
    final repo = ref.read(examSetRepositoryProvider);
    final original = _original;

    var trim = false;
    var rescore = false;
    if (original != null) {
      final before = original.examSet;
      final written = original.questionTotal;
      if (parts != null && !_locked) {
        final lines = _trimLines(l10n, parts);
        if (lines.isNotEmpty) {
          trim = await showConfirmDialog(
            context,
            title: l10n.examPartsTrimTitle(
              lines.fold(0, (sum, line) => sum + line.$1),
            ),
            message: [for (final line in lines) line.$2].join('\n'),
            confirmLabel: l10n.examSetTrimConfirm,
            icon: Icons.delete_outline,
            destructive: true,
          );
          if (!trim || !mounted) return;
        }
      } else if (questionCount != null && questionCount < written) {
        trim = await showConfirmDialog(
          context,
          title: l10n.examSetTrimTitle(written - questionCount),
          message: l10n.examSetTrimMessage(
            written,
            questionCount,
            questionCount + 1,
          ),
          confirmLabel: l10n.examSetTrimConfirm,
          icon: Icons.delete_outline,
          destructive: true,
        );
        if (!trim || !mounted) return;
      }
      final maxChanged =
          (before.maxScore - maxScore).abs() > 1e-9 ||
          (parts != null && parts.points != before.partPoints);
      final beforeRounding = ScoreRounding.fromStep(before.roundingStep);
      final roundingChanged = beforeRounding != _rounding;
      if (original.submissionTotal > 0 && (maxChanged || roundingChanged)) {
        final from = formatScore(before.maxScore);
        final to = formatScore(maxScore);
        final roundFrom = _roundingLabel(l10n, beforeRounding);
        final roundTo = _roundingLabel(l10n, _rounding);
        rescore = await showConfirmDialog(
          context,
          title: l10n.examSetRescoreTitle(original.submissionTotal),
          message: switch ((maxChanged, roundingChanged)) {
            (true, true) => l10n.examSetRescoreBoth(
              from,
              to,
              roundFrom,
              roundTo,
            ),
            (true, false) => l10n.examSetRescoreMaxScore(from, to),
            _ => l10n.examSetRescoreRounding(roundFrom, roundTo),
          },
          confirmLabel: l10n.actionAgree,
          icon: Icons.calculate_outlined,
        );
        if (!rescore || !mounted) return;
      }
    }

    setState(() => _saving = true);
    try {
      if (original == null) {
        final created = await repo.createExamSet(
          classIds: _classes,
          tagIds: _tags,
          title: title,
          subject: _subject,
          grade: _grade,
          durationMin: duration,
          maxScore: maxScore,
          roundingStep: _rounding.step,
          questionCount: questionCount,
          examPeriod: examPeriod.isEmpty ? null : examPeriod,
          variantCount: _defaults.variantCount,
          pdfFontSize: _defaults.pdfFontSize,
          kind: _kind,
          partPoints: parts?.points,
          partCounts: parts?.counts,
        );
        if (!mounted) return;
        setState(() => _leaving = true);
        context.pushReplacement(AppRoutes.questionEditor(created.id));
      } else {
        final before = original.examSet;
        final saved = await saveWithScoreConfirmation(
          context,
          (approved) => repo.saveExamSetInfo(
            // Built in full, not with copyWith, so cleared fields become null.
            ExamSet(
              id: before.id,
              shortId: before.shortId,
              title: title,
              subject: _subject,
              grade: _grade,
              durationMin: duration,
              maxScore: maxScore,
              roundingStep: _rounding.step,
              status: before.status,
              createdAt: before.createdAt,
              questionCount: _locked ? before.questionCount : questionCount,
              updatedAt: before.updatedAt,
              examPeriod: examPeriod.isEmpty ? null : examPeriod,
              kind: _kind,
              partPoints: parts?.points,
              partCounts: _locked ? before.partCounts : parts?.counts,
            ),
            classIds: _classesChanged ? _classes : null,
            approved: approved,
            tagIds: _tagsChanged ? _tags : null,
            trimQuestions: trim,
            rescore: rescore,
          ),
        );
        if (!mounted) return;
        if (!saved) {
          setState(() => _saving = false);
          return;
        }
        showInfoSnackBar(context, l10n.examSetSaved);
        setState(() => _leaving = true);
        context.pop();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showInfoSnackBar(
        context,
        e is OverlappingClasses ? l10n.classConflict : l10n.examSetSaveFailed,
      );
    }
  }

  /// What saving fewer questions than written deletes, part by part.
  List<(int, String)> _trimLines(AppLocalizations l10n, PartStructure parts) =>
      [
        for (final part in SheetPart.values)
          if ((_writtenParts.of(part), parts.counts.of(part))
              case (final written, final keep) when keep < written)
            (
              written - keep,
              l10n.examPartsTrimLine(
                part.numeral,
                written,
                keep,
                written - keep == 1
                    ? l10n.examPartsTrimOne(written)
                    : l10n.examPartsTrimRange(keep + 1, written),
              ),
            ),
      ];

  String _roundingLabel(AppLocalizations l10n, ScoreRounding rounding) =>
      switch (rounding) {
        ScoreRounding.quarter => l10n.examSetRoundingQuarter,
        ScoreRounding.tenth => l10n.examSetRoundingTenth,
        ScoreRounding.none => l10n.examSetRoundingNoneLong,
      };
}

/// Two fields side by side on a phone; stacked when the screen is narrow or
/// the system text is large, so labels and values are never cut.
class _Pair extends StatelessWidget {
  const _Pair({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    final spacing = BodeSpacing.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth / scale < 340) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              if (second is! SizedBox) ...[
                SizedBox(height: spacing.md),
                second,
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            SizedBox(width: spacing.sm),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}
