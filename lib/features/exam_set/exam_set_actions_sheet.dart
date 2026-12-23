import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

/// What the teacher picked in the exam-set action sheet (DS-07).
enum ExamSetAction {
  grade,
  edit,
  tag,
  paste,
  word,
  reshuffle,
  fixAnswer,
  saveBank,
  duplicate,
  delete,
}

/// Bottom sheet opened from ⋮ on an exam-set card or the question list,
/// offering [actions] (edit, duplicate and delete by default; "Dán nhiều câu"
/// only from the question list). "Trộn lại toàn bộ" (US-17) is greyed out
/// when a graded or pending sheet exists. "Chấm bài" opens the
/// camera of a shuffled set (US-23). "Sửa đáp án đúng" opens the answer fix
/// of a locked set (US-28). Later stories add
/// "Xuất PDF".
Future<ExamSetAction?> showExamSetActionsSheet(
  BuildContext context, {
  required String title,
  List<ExamSetAction> actions = const [
    ExamSetAction.edit,
    ExamSetAction.tag,
    ExamSetAction.saveBank,
    ExamSetAction.duplicate,
    ExamSetAction.delete,
  ],
  required String examSetId,
}) => showModalBottomSheet<ExamSetAction>(
  context: context,
  // Above the bottom navigation and any snackbar, like the dialogs.
  useRootNavigator: true,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final danger = theme.colorScheme.error;
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.lg,
                0,
                spacing.lg,
                spacing.xs,
              ),
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
            if (actions.contains(ExamSetAction.grade))
              ListTile(
                key: const Key('examSetActionGrade'),
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(l10n.examSetActionGrade),
                onTap: () => Navigator.of(context).pop(ExamSetAction.grade),
              ),
            if (actions.contains(ExamSetAction.edit))
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.examSetActionEdit),
                onTap: () => Navigator.of(context).pop(ExamSetAction.edit),
              ),
            if (actions.contains(ExamSetAction.tag))
              ListTile(
                leading: const Icon(Icons.label_outline),
                title: Text(l10n.bankTagSelected),
                onTap: () => Navigator.pop(context, ExamSetAction.tag),
              ),
            if (actions.contains(ExamSetAction.paste))
              ListTile(
                leading: const Icon(Icons.content_paste_outlined),
                title: Text(l10n.examSetActionPaste),
                onTap: () => Navigator.of(context).pop(ExamSetAction.paste),
              ),
            if (actions.contains(ExamSetAction.word))
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(l10n.wordImportTitle),
                onTap: () => Navigator.of(context).pop(ExamSetAction.word),
              ),
            if (actions.contains(ExamSetAction.reshuffle))
              Consumer(
                builder: (context, ref, _) {
                  final graded = ref.watch(
                    examSetSubmissionCountProvider(examSetId),
                  );
                  final pending = ref.watch(
                    hasPendingSheetsProvider(examSetId),
                  );
                  final reason = switch ((graded.value, pending.value)) {
                    _ when graded.hasError || pending.hasError =>
                      l10n.examSetLoadFailed,
                    (_, true) => l10n.examSetActionReshufflePending,
                    (final int count, _) when count > 0 =>
                      l10n.examSetActionReshuffleGraded(count),
                    _ => null,
                  };
                  return ListTile(
                    key: const Key('examSetActionReshuffle'),
                    enabled:
                        reason == null &&
                        graded.value == 0 &&
                        pending.value == false,
                    leading: const Icon(Icons.shuffle),
                    title: Text(l10n.examSetActionReshuffle),
                    subtitle: reason == null ? null : Text(reason),
                    onTap: () =>
                        Navigator.of(context).pop(ExamSetAction.reshuffle),
                  );
                },
              ),
            if (actions.contains(ExamSetAction.fixAnswer))
              ListTile(
                key: const Key('examSetActionFixAnswer'),
                leading: const Icon(Icons.published_with_changes),
                title: Text(l10n.examSetActionFixAnswer),
                onTap: () => Navigator.of(context).pop(ExamSetAction.fixAnswer),
              ),
            if (actions.contains(ExamSetAction.saveBank))
              ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: Text(l10n.saveAllToBank),
                onTap: () => Navigator.pop(context, ExamSetAction.saveBank),
              ),
            if (actions.contains(ExamSetAction.duplicate))
              ListTile(
                leading: const Icon(Icons.content_copy_outlined),
                title: Text(l10n.examSetActionDuplicate),
                onTap: () => Navigator.of(context).pop(ExamSetAction.duplicate),
              ),
            if (actions.contains(ExamSetAction.delete))
              ListTile(
                iconColor: danger,
                textColor: danger,
                leading: const Icon(Icons.delete_outline),
                title: Text(l10n.examSetActionDelete),
                onTap: () => Navigator.of(context).pop(ExamSetAction.delete),
              ),
            SizedBox(height: spacing.xs),
          ],
        ),
      ),
    );
  },
);
