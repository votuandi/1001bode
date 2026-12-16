import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// How long a snackbar with an undo action stays on screen (DS-04: 5 s).
const Duration undoSnackBarDuration = Duration(seconds: 5);

/// Shows a snackbar with a "Hoàn tác" action above the bottom navigation.
void showUndoSnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
}) {
  final l10n = AppLocalizations.of(context)!;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: undoSnackBarDuration,
        persist: false,
        action: SnackBarAction(label: l10n.actionUndo, onPressed: onUndo),
      ),
    );
}

/// Shows a short information snackbar without an action.
void showInfoSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
