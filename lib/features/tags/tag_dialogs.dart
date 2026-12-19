import 'package:material_ui/material_ui.dart';

import '../../data/repositories/tag_repository.dart';
import '../../domain/tag.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/confirm_dialog.dart';
import 'tag_group_form_logic.dart';

/// Name of a tag colour for screen readers and the colour picker (K08).
String tagColorName(AppLocalizations l10n, TagColor color) => switch (color) {
  TagColor.blue => l10n.tagColorBlue,
  TagColor.teal => l10n.tagColorTeal,
  TagColor.purple => l10n.tagColorPurple,
  TagColor.amber => l10n.tagColorAmber,
  TagColor.rose => l10n.tagColorRose,
  TagColor.slate => l10n.tagColorSlate,
};

String? tagNameErrorText(AppLocalizations l10n, TagNameError? error) =>
    switch (error) {
      null => null,
      TagNameError.required => l10n.tagNameRequired,
      TagNameError.taken => l10n.tagNameTaken,
    };

/// Asks before deleting a tag, with the number of questions and exam sets
/// that lose it (US-46-AC4). True when the teacher confirms.
Future<bool> confirmDeleteTag(
  BuildContext context,
  TagRepository repo, {
  required String name,
  String? tagId,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final usage = tagId == null ? TagUsage.none : await repo.tagUsage(tagId);
  if (!context.mounted) return false;
  return showConfirmDialog(
    context,
    title: l10n.tagDeleteTitle(name),
    message: usage.isEmpty
        ? l10n.tagDeleteMessageUnused
        : l10n.tagDeleteMessageUsed(usage.questions, usage.examSets),
    confirmLabel: l10n.actionDelete,
    icon: Icons.delete_outline,
    destructive: true,
  );
}

/// Asks before deleting a group and its tags, with the number of questions
/// and exam sets that lose them (US-46-AC4). True when the teacher confirms.
Future<bool> confirmDeleteGroup(
  BuildContext context,
  TagRepository repo, {
  required String groupId,
  required String name,
  required int tagCount,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final usage = await repo.groupUsage(groupId);
  if (!context.mounted) return false;
  return showConfirmDialog(
    context,
    title: l10n.tagGroupDeleteTitle(name),
    message: usage.isEmpty
        ? l10n.tagGroupDeleteMessageUnused(tagCount)
        : l10n.tagGroupDeleteMessageUsed(
            tagCount,
            usage.questions,
            usage.examSets,
          ),
    confirmLabel: l10n.actionDelete,
    icon: Icons.delete_outline,
    destructive: true,
  );
}

/// Asks for the name of a new tag in [groupName]; null when cancelled.
/// Names already in the group (case ignored) are refused in the dialog.
Future<String?> showNewTagDialog(
  BuildContext context, {
  required String groupName,
  required List<String> existingNames,
}) => showDialog<String>(
  context: context,
  builder: (context) =>
      _NewTagDialog(groupName: groupName, existingNames: existingNames),
);

class _NewTagDialog extends StatefulWidget {
  const _NewTagDialog({required this.groupName, required this.existingNames});

  final String groupName;
  final List<String> existingNames;

  @override
  State<_NewTagDialog> createState() => _NewTagDialogState();
}

class _NewTagDialogState extends State<_NewTagDialog> {
  final _name = TextEditingController();
  var _submitted = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  TagNameError? get _error => tagRowErrors([
    for (final name in widget.existingNames) (id: '', name: name),
    (id: '', name: _name.text),
  ]).last;

  void _submit() {
    setState(() => _submitted = true);
    if (_error != null) return;
    Navigator.of(context).pop(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.tagNewDialogTitle(widget.groupName)),
      content: TextField(
        key: const Key('newTagName'),
        controller: _name,
        autofocus: true,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: l10n.tagNameLabel,
          errorText: _submitted ? tagNameErrorText(l10n, _error) : null,
        ),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('newTagSave'),
          onPressed: _submit,
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
