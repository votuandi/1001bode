import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';

/// What the teacher picked in the exam-set action sheet (DS-07).
enum ExamSetAction { edit, duplicate, delete }

/// Bottom sheet opened from ⋮ on an exam-set card or the question list,
/// offering [actions] (all by default). Later stories add "Gắn tag", "Xuất
/// PDF" and "Chấm bài".
Future<ExamSetAction?> showExamSetActionsSheet(
  BuildContext context, {
  required String title,
  List<ExamSetAction> actions = ExamSetAction.values,
}) => showModalBottomSheet<ExamSetAction>(
  context: context,
  // Above the bottom navigation and any snackbar, like the dialogs.
  useRootNavigator: true,
  showDragHandle: true,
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
            if (actions.contains(ExamSetAction.edit))
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.examSetActionEdit),
                onTap: () => Navigator.of(context).pop(ExamSetAction.edit),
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
