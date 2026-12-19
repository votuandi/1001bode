import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/tag.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/empty_state.dart';
import '../../ui/labeled_text_field.dart';
import 'tag_dialogs.dart';
import 'tag_group_form_logic.dart';
import 'tag_widgets.dart';

/// "Sửa nhóm tag" / "Nhóm tag mới" (K08, US-46): name, colour, single or
/// multiple tags, what the group tags, and its tags (add, rename, drag to
/// reorder, delete).
///
/// Everything is saved together by "Lưu", except deleting a saved tag or the
/// group: the confirm dialog (US-46-AC4) applies it at once.
class TagGroupEditScreen extends ConsumerStatefulWidget {
  const TagGroupEditScreen({super.key, this.groupId});

  /// Null for a new group.
  final String? groupId;

  @override
  ConsumerState<TagGroupEditScreen> createState() => _TagGroupEditScreenState();
}

class _Row {
  _Row({this.id, String name = ''})
    : controller = TextEditingController(text: name);

  final String? id;
  final TextEditingController controller;
  final focus = FocusNode();
  final key = UniqueKey();

  TagRow get value => (id: id, name: controller.text);

  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}

class _TagGroupEditScreenState extends ConsumerState<TagGroupEditScreen> {
  final _name = TextEditingController();
  final _rows = <_Row>[];
  var _color = TagColor.blue;
  var _singleSelect = false;
  var _forQuestions = true;
  var _forExamSets = true;

  /// Teacher agreed to switch to "Chỉ 1 tag" while some items have several.
  var _keepSeveralTags = false;

  var _otherGroupNames = <String>[];
  TagGroupEdit? _original;
  var _loading = true;
  var _loadFailed = false;
  var _submitted = false;
  var _nameTakenOnSave = false;
  var _saving = false;
  var _leaving = false;

  bool get _isNew => widget.groupId == null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final groups = await ref.read(tagGroupsProvider.future);
      final id = widget.groupId;
      final current = id == null
          ? null
          : groups.where((g) => g.group.id == id).firstOrNull;
      if (!mounted) return;
      if (id != null && current == null) {
        setState(() {
          _loading = false;
          _loadFailed = true;
        });
        return;
      }
      setState(() {
        _otherGroupNames = [
          for (final g in groups)
            if (g.group.id != id) g.group.name,
        ];
        if (current != null) {
          final g = current.group;
          _name.text = g.name;
          _color = g.color;
          _singleSelect = g.singleSelect;
          _forQuestions = g.forQuestions;
          _forExamSets = g.forExamSets;
          _rows.addAll([
            for (final t in current.tags) _Row(id: t.id, name: t.name),
          ]);
        }
        _original = _edit();
        _loading = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  TagGroupEdit _edit() => TagGroupEdit(
    id: widget.groupId,
    name: _name.text,
    color: _color,
    singleSelect: _singleSelect,
    forQuestions: _forQuestions,
    forExamSets: _forExamSets,
    tags: tagEditsToSave([for (final r in _rows) r.value]),
  );

  bool get _dirty {
    final original = _original;
    if (original == null) return false;
    final now = _edit();
    return now.name.trim() != original.name.trim() ||
        now.color != original.color ||
        now.singleSelect != original.singleSelect ||
        now.forQuestions != original.forQuestions ||
        now.forExamSets != original.forExamSets ||
        now.tags.length != original.tags.length ||
        [
          for (final (i, t) in now.tags.indexed)
            t.id != original.tags[i].id ||
                t.name.trim() != original.tags[i].name.trim(),
        ].any((changed) => changed);
  }

  TagNameError? get _nameError => _nameTakenOnSave
      ? TagNameError.taken
      : groupNameError(_name.text, _otherGroupNames);

  List<TagNameError?> get _rowErrors =>
      tagRowErrors([for (final r in _rows) r.value]);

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
          title: _isNew ? l10n.tagGroupNew : l10n.tagGroupEditTitle,
          actions: [
            if (!_isNew && !_loading && !_loadFailed)
              IconButton(
                key: const Key('tagGroupDelete'),
                tooltip: l10n.tagGroupDelete,
                icon: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                onPressed: _deleteGroup,
              ),
          ],
        ),
        body: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _loadFailed
              ? EmptyState(
                  icon: Icons.error_outline,
                  title: l10n.tagGroupsLoadFailed,
                  message: l10n.tagGroupsLoadFailedMessage,
                )
              : _form(context, l10n),
        ),
        bottomNavigationBar: _loading || _loadFailed
            ? null
            : TagsBottomBar(
                child: AppButton(
                  key: const Key('tagGroupSave'),
                  label: l10n.actionSave,
                  expand: true,
                  loading: _saving,
                  onPressed: _save,
                ),
              ),
      ),
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelLarge!.copyWith(
      fontWeight: FontWeight.w600,
    );
    final counts = _isNew
        ? const <String, int>{}
        : ref.watch(tagQuestionCountsProvider(widget.groupId!)).value ??
              const <String, int>{};
    final rowErrors = _rowErrors;

    return ListView(
      key: const Key('tagGroupForm'),
      padding: EdgeInsets.all(spacing.screenPaddingX),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        LabeledTextField(
          key: const Key('tagGroupNameField'),
          label: l10n.tagGroupNameLabel,
          isRequired: true,
          controller: _name,
          textInputAction: TextInputAction.done,
          errorText: _submitted ? _groupNameErrorText(l10n) : null,
          onChanged: (_) => setState(() => _nameTakenOnSave = false),
        ),
        SizedBox(height: spacing.md),
        Text(l10n.tagGroupColorLabel, style: labelStyle),
        SizedBox(height: spacing.xs),
        _ColorPicker(
          selected: _color,
          onSelected: (c) => setState(() => _color = c),
        ),
        SizedBox(height: spacing.md),
        Text(l10n.tagGroupSelectLabel, style: labelStyle),
        SizedBox(height: spacing.xs),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<bool>(
            key: const Key('tagGroupSelectMode'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: true, label: Text(l10n.tagGroupSingle)),
              ButtonSegment(value: false, label: Text(l10n.tagGroupMultiple)),
            ],
            selected: {_singleSelect},
            onSelectionChanged: (s) => _setSingleSelect(s.single),
          ),
        ),
        SizedBox(height: spacing.md),
        Text(l10n.tagGroupUsedForLabel, style: labelStyle),
        Wrap(
          spacing: spacing.lg,
          children: [
            _CheckLabel(
              key: const Key('tagGroupForQuestions'),
              label: l10n.tagGroupForQuestions,
              value: _forQuestions,
              onChanged: (v) => _setScope(questions: v),
            ),
            _CheckLabel(
              key: const Key('tagGroupForExamSets'),
              label: l10n.tagGroupForExamSets,
              value: _forExamSets,
              onChanged: (v) => _setScope(examSets: v),
            ),
          ],
        ),
        SizedBox(height: spacing.md),
        Text(l10n.tagGroupTagsLabel(_rows.length), style: labelStyle),
        ReorderableListView(
          key: const Key('tagRows'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: _reorderRow,
          children: [
            for (final (i, row) in _rows.indexed)
              _TagRowTile(
                key: row.key,
                index: i,
                row: row,
                questionCount: row.id == null ? null : counts[row.id] ?? 0,
                errorText: _submitted || row.id != null
                    ? tagNameErrorText(l10n, rowErrors[i])
                    : null,
                onChanged: () => setState(() {}),
                onDelete: () => _deleteRow(row),
              ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('tagAddRow'),
            icon: const Icon(Icons.add),
            label: Text(l10n.tagAdd),
            onPressed: _addRow,
          ),
        ),
      ],
    );
  }

  String? _groupNameErrorText(AppLocalizations l10n) => switch (_nameError) {
    null => null,
    TagNameError.required => l10n.tagGroupNameRequired,
    TagNameError.taken => l10n.tagGroupNameTaken,
  };

  // Actions -----------------------------------------------------------------

  void _addRow() {
    final l10n = AppLocalizations.of(context)!;
    if (!canAddTagRow([for (final r in _rows) r.value])) {
      _snack(l10n.tagLimitReached(maxTagsPerGroup));
      return;
    }
    final row = _Row();
    setState(() => _rows.add(row));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) row.focus.requestFocus();
    });
  }

  void _reorderRow(int from, int to) {
    setState(() {
      final row = _rows.removeAt(from);
      _rows.insert(to, row);
    });
  }

  /// A saved tag is deleted at once after the dialog with its usage
  /// (US-46-AC4); a row not saved yet just goes away.
  Future<void> _deleteRow(_Row row) async {
    final id = row.id;
    if (id != null) {
      final repo = ref.read(tagRepositoryProvider);
      final confirmed = await confirmDeleteTag(
        context,
        repo,
        name: row.controller.text.trim(),
        tagId: id,
      );
      if (!confirmed || !mounted) return;
      await repo.deleteTag(id);
      if (!mounted) return;
      final original = _original!;
      _original = original.copyWith(
        tags: [
          for (final t in original.tags)
            if (t.id != id) t,
        ],
      );
    }
    setState(() => _rows.remove(row));
    row.dispose();
  }

  Future<void> _setSingleSelect(bool single) async {
    final id = widget.groupId;
    if (single && !_singleSelect && id != null && !_keepSeveralTags) {
      final l10n = AppLocalizations.of(context)!;
      final several = await ref
          .read(tagRepositoryProvider)
          .itemsWithSeveralTags(id);
      if (!mounted) return;
      if (!several.isEmpty) {
        final keep = await showConfirmDialog(
          context,
          title: l10n.tagGroupSingleWarningTitle,
          message: l10n.tagGroupSingleWarningMessage(
            several.questions,
            several.examSets,
          ),
          confirmLabel: l10n.tagGroupSingleWarningConfirm,
          icon: Icons.warning_amber_rounded,
        );
        if (!keep || !mounted) return;
        _keepSeveralTags = true;
      }
    }
    setState(() => _singleSelect = single);
  }

  /// Turning off "Câu hỏi" or "Bộ đề" is refused while some carry the
  /// group's tags.
  Future<void> _setScope({bool? questions, bool? examSets}) async {
    final id = widget.groupId;
    if (id != null && (questions == false || examSets == false)) {
      final l10n = AppLocalizations.of(context)!;
      final usage = await ref.read(tagRepositoryProvider).groupUsage(id);
      if (!mounted) return;
      if (questions == false && usage.questions > 0) {
        _snack(l10n.tagGroupScopeInUseQuestions(usage.questions));
        return;
      }
      if (examSets == false && usage.examSets > 0) {
        _snack(l10n.tagGroupScopeInUseExamSets(usage.examSets));
        return;
      }
    }
    setState(() {
      _forQuestions = questions ?? _forQuestions;
      _forExamSets = examSets ?? _forExamSets;
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _submitted = true);
    if (_nameError != null || _rowErrors.any((e) => e != null)) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(tagRepositoryProvider)
          .saveGroup(_edit(), keepSeveralTags: _keepSeveralTags);
      if (!mounted) return;
      setState(() => _leaving = true);
      context.pop();
    } on TagNameTakenException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _nameTakenOnSave = tagNameKey(e.name) == tagNameKey(_name.text);
      });
      if (!_nameTakenOnSave) _snack(l10n.tagNameTaken);
    } on TagLimitException {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(
        _isNew
            ? l10n.tagGroupLimitReached(maxTagGroups)
            : l10n.tagLimitReached(maxTagsPerGroup),
      );
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(l10n.tagGroupSaveFailed);
    }
  }

  Future<void> _deleteGroup() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(tagRepositoryProvider);
    final name = _original?.name ?? _name.text;
    final confirmed = await confirmDeleteGroup(
      context,
      repo,
      groupId: widget.groupId!,
      name: name,
      tagCount: _rows.where((r) => r.id != null).length,
    );
    if (!confirmed || !mounted) return;
    await repo.deleteGroup(widget.groupId!);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _leaving = true);
    context.pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.tagGroupDeleted(name))));
  }

  Future<void> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context)!;
    final discard = await showConfirmDialog(
      context,
      title: l10n.discardChangesTitle,
      message: l10n.tagGroupDiscardMessage,
      confirmLabel: l10n.discardChangesConfirm,
      cancelLabel: l10n.discardChangesStay,
      icon: Icons.warning_amber_rounded,
      destructive: true,
    );
    if (!discard || !mounted) return;
    setState(() => _leaving = true);
    context.pop();
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

/// The six colours of `tagColor` as round radio buttons (K08).
class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.selected, required this.onSelected});

  final TagColor selected;
  final ValueChanged<TagColor> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final tagColors = BodeTagColors.of(context);
    return Wrap(
      spacing: spacing.xxs,
      children: [
        for (final color in TagColor.values)
          Semantics(
            key: Key('tagColor-${color.name}'),
            inMutuallyExclusiveGroup: true,
            checked: color == selected,
            button: true,
            label: tagColorName(l10n, color),
            excludeSemantics: true,
            child: InkResponse(
              onTap: () => onSelected(color),
              radius: spacing.lg,
              child: SizedBox.square(
                dimension: spacing.buttonHeight,
                child: Center(
                  child: Container(
                    width: spacing.xl + spacing.xxs,
                    height: spacing.xl + spacing.xxs,
                    decoration: BoxDecoration(
                      color: tagColors[color].fg,
                      shape: BoxShape.circle,
                      border: Border.all(color: tokens.surface, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: color == selected
                              ? tokens.text
                              : Colors.transparent,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: color == selected
                        ? Icon(Icons.check, color: tokens.surface, size: 18)
                        : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Checkbox with its label, the whole row tappable (K08 "Dùng cho").
class _CheckLabel extends StatelessWidget {
  const _CheckLabel({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final spacing = BodeSpacing.of(context);
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(spacing.radiusControl),
        child: Padding(
          padding: EdgeInsetsDirectional.only(end: spacing.xs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
              Text(label, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}

/// One tag: drag handle, name field, number of questions, delete.
class _TagRowTile extends StatelessWidget {
  const _TagRowTile({
    super.key,
    required this.index,
    required this.row,
    required this.questionCount,
    required this.errorText,
    required this.onChanged,
    required this.onDelete,
  });

  final int index;
  final _Row row;
  final int? questionCount;
  final String? errorText;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final name = row.controller.text.trim();
    final count = questionCount;
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: tokens.border)),
        ),
        padding: EdgeInsets.symmetric(vertical: spacing.xxs),
        child: Row(
          children: [
            ReorderableDragStartListener(
              index: index,
              child: Tooltip(
                message: l10n.tagDragHandle(name),
                child: SizedBox.square(
                  dimension: spacing.buttonHeight,
                  child: Icon(Icons.drag_indicator, color: tokens.textMuted),
                ),
              ),
            ),
            Expanded(
              child: TextField(
                key: Key('tagRowName-$index'),
                controller: row.controller,
                focusNode: row.focus,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.tagNameLabel,
                  errorText: errorText,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: tokens.primary, width: 2),
                  ),
                  errorBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: tokens.wrong),
                  ),
                  focusedErrorBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: tokens.wrong, width: 2),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: spacing.xxs,
                    vertical: spacing.sm,
                  ),
                ),
                onChanged: (_) => onChanged(),
              ),
            ),
            if (count != null)
              Text(
                l10n.tagQuestionCount(count),
                style: theme.textTheme.bodySmall!.copyWith(
                  color: tokens.textMuted,
                ),
              ),
            IconButton(
              key: Key('tagRowDelete-$index'),
              tooltip: l10n.tagDelete(name),
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
