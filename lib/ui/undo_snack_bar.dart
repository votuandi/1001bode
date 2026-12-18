import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// How long a snackbar with an undo action stays on screen (DS-04: 5 s).
const Duration undoSnackBarDuration = Duration(seconds: 5);

/// Shows a snackbar with a "Hoàn tác" action above the bottom navigation.
void showUndoSnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
  VoidCallback? onExpired,
}) {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  final controller = messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: undoSnackBarDuration,
      persist: false,
      action: SnackBarAction(label: l10n.actionUndo, onPressed: onUndo),
    ),
  );
  if (onExpired != null) {
    unawaited(
      controller.closed.then((reason) {
        if (reason != SnackBarClosedReason.action) onExpired();
      }),
    );
  }
}

/// Shows a short information snackbar without an action.
void showInfoSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
