import 'package:material_ui/material_ui.dart';

import '../domain/roster.dart';
import '../l10n/app_localizations.dart';
import 'confirm_dialog.dart';

/// Ask outside Drift: the first transaction has already rolled back.
Future<bool> saveWithScoreConfirmation(
  BuildContext context,
  Future<void> Function(ScoreReassignment?) save,
) async {
  try {
    await save(null);
  } on ScoreReassignment catch (change) {
    if (!context.mounted) return false;
    final l = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: l.classReassignTitle,
      message: l.classReassignMessage(change.changes.length),
      confirmLabel: l.classReassignConfirm,
      icon: Icons.warning_amber_outlined,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return false;
    await save(change);
  }
  return true;
}
