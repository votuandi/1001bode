import 'dart:isolate';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/roster.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/confirm_score_reassignment.dart';

final rosterPickerProvider = Provider<Future<List<Student>?> Function()>(
  (ref) => () async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'Excel',
          extensions: ['xlsx'],
          mimeTypes: [
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ],
          uniformTypeIdentifiers: ['org.openxmlformats.spreadsheetml.sheet'],
        ),
      ],
    );
    if (file == null) return null;
    if (await file.length() > maxRosterBytes) throw const FormatException();
    final bytes = await file.readAsBytes();
    return Isolate.run(() => parseRoster(bytes));
  },
);

class ClassesScreen extends ConsumerWidget {
  const ClassesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    void edit(ClassList? group) {
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => _Editor(group)));
    }

    return Scaffold(
      appBar: buildAppBar(context, title: l.classesTitle),
      body: SafeArea(
        child: ref
            .watch(schoolClassesProvider)
            .when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: TextButton.icon(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => ref.invalidate(schoolClassesProvider),
                  label: Text(l.exportRetry),
                ),
              ),
              data: (groups) => ListView(
                padding: EdgeInsets.all(spacing.screenPaddingX),
                children: [
                  if (groups.isEmpty) ListTile(title: Text(l.classEmpty)),
                  for (final group in groups)
                    ListTile(
                      title: Text(group.name),
                      subtitle: Text(l.classSize(group.students.length)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => edit(group),
                    ),
                  FilledButton.icon(
                    onPressed: () => edit(null),
                    icon: const Icon(Icons.add),
                    label: Text(l.classNew),
                  ),
                ],
              ),
            ),
      ),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor(this.group);
  final ClassList? group;
  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late String name = widget.group?.name ?? '';
  late final rows = <Student>[...?widget.group?.students];
  bool busy = false;
  String? error;

  Future<void> _import() async {
    final l = AppLocalizations.of(context)!;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final added = await ref.read(rosterPickerProvider)();
      if (mounted && added != null) rows.addAll(added);
    } on Object {
      error = l.classImportFailed;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context)!;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final saved = await saveWithScoreConfirmation(
        context,
        (approved) => ref
            .read(rosterRepositoryProvider)
            .save(widget.group?.id, name, rows, approved: approved),
      );
      if (mounted && saved) Navigator.pop(context);
    } on OverlappingClasses {
      error = l.classConflict;
    } on Object {
      error = l.examSetSaveFailed;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _edit([int? index]) async {
    final l = AppLocalizations.of(context)!;
    final original = index == null ? null : rows[index];
    var code = original?.$1 ?? '';
    var pupil = original?.$2 ?? '';
    final result = await showDialog<Student>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final draft = (normalizeCode(code), pupil.trim());
          return AlertDialog(
            scrollable: true,
            title: Text(index == null ? l.classAdd : l.scoreExportColumnName),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('pupilCode'),
                  initialValue: code,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  onChanged: (v) => update(() => code = v),
                  decoration: InputDecoration(
                    labelText: l.scoreExportColumnStudent,
                    errorText: code.isNotEmpty && !validCode(draft.$1)
                        ? l.reviewStudentCodeFormat
                        : null,
                  ),
                ),
                TextFormField(
                  key: const Key('pupilName'),
                  initialValue: pupil,
                  onChanged: (v) => update(() => pupil = v),
                  decoration: InputDecoration(
                    labelText: l.scoreExportColumnName,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l.actionCancel),
              ),
              FilledButton(
                onPressed: validStudent(draft)
                    ? () => Navigator.pop(context, draft)
                    : null,
                child: Text(l.classDone),
              ),
            ],
          );
        },
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      error = null;
      if (index == null) {
        rows.add(result);
      } else {
        rows[index] = result;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final duplicates = duplicateCodes(rows);
    final valid =
        name.trim().isNotEmpty &&
        duplicates.isEmpty &&
        rows.every(validStudent);
    final problem =
        error ??
        (duplicates.isNotEmpty
            ? l.classDuplicate
            : !rows.every(validStudent)
            ? l.classInvalid
            : null);
    return Scaffold(
      appBar: buildAppBar(context, title: widget.group?.name ?? l.classNew),
      body: SafeArea(
        child: ListView.builder(
          padding: EdgeInsets.all(spacing.screenPaddingX),
          itemCount: rows.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const Key('className'),
                    initialValue: name,
                    enabled: !busy,
                    decoration: InputDecoration(labelText: l.className),
                    onChanged: (v) => setState(() => name = v),
                  ),
                  SizedBox(height: spacing.md),
                  OutlinedButton.icon(
                    onPressed: busy ? null : _import,
                    icon: const Icon(Icons.upload_file_outlined),
                    label: Text(l.classImport),
                  ),
                  TextButton.icon(
                    onPressed: busy ? null : () => _edit(),
                    icon: const Icon(Icons.person_add_outlined),
                    label: Text(l.classAdd),
                  ),
                  if (busy) const LinearProgressIndicator(),
                  Text(
                    l.classSize(rows.length),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (problem != null)
                    Text(
                      problem,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              );
            }
            final row = rows[i - 1];
            final issue = duplicates.contains(row.$1)
                ? l.classDuplicate
                : !validStudent(row)
                ? l.classInvalid
                : null;
            return ListTile(
              enabled: !busy,
              title: Text(row.$2),
              subtitle: Text([row.$1, ?issue].join(' · ')),
              leading: issue == null ? null : const Icon(Icons.error_outline),
              onTap: () => _edit(i - 1),
              trailing: IconButton(
                tooltip: l.actionDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: busy
                    ? null
                    : () => setState(() => rows.removeAt(i - 1)),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(spacing.md),
          child: FilledButton(
            onPressed: valid && !busy ? _save : null,
            child: Text(l.actionSave),
          ),
        ),
      ),
    );
  }
}
