import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'action_dialog.dart';

// Feedback helpers implementing the toast rules of `Docs/03_features.md`:
// brief confirmation on save, Undo for a few seconds on delete, explicit and
// long-lasting messages on error.

/// How long the brief "saved" confirmation stays on screen.
const Duration savedSnackBarDuration = Duration(seconds: 2);

/// How long the "Undo" action stays available after a delete.
const Duration undoSnackBarDuration = Duration(seconds: 6);

/// How long an error message stays on screen unless closed earlier.
const Duration errorSnackBarDuration = Duration(seconds: 10);

/// Shows the brief confirmation [message] after a save.
void showSavedSnackBar(ScaffoldMessengerState messenger, String message) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: savedSnackBarDuration),
    );
}

/// Shows [message] after a delete, with an "Undo" action that calls [onUndo].
///
/// [messenger] must be the app-wide messenger captured before the page that
/// deleted the item is popped, so the snackbar survives the navigation.
void showUndoSnackBar(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  String message, {
  required VoidCallback onUndo,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: undoSnackBarDuration,
        // A snackbar with an action persists by default; this one must
        // disappear once the undo window is over.
        persist: false,
        action: SnackBarAction(label: l10n.actionUndo, onPressed: onUndo),
      ),
    );
}

/// Shows an error [message] long enough to be read, with a close button.
void showErrorSnackBar(ScaffoldMessengerState messenger, String message) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: errorSnackBarDuration,
        showCloseIcon: true,
      ),
    );
}

/// Asks the user to confirm a delete: an `ActionDialog` titled [title],
/// the verb and its object ("Delete entry"), with an optional muted
/// [contextLine] saying which one and [message] under it. The button is
/// the verb alone, "Delete".
///
/// Resolves to `true` only when the user taps the delete button, which is
/// drawn in the error colour like every destructive action (U19).
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  String? contextLine,
  required String message,
}) {
  return confirmAction(
    context,
    title: title,
    confirmLabel: AppLocalizations.of(context).actionDelete,
    contextLine: contextLine,
    message: message,
    destructive: true,
  );
}

/// Shows an explicit, blocking explanation that stays until dismissed.
Future<void> showInfoDialog(
  BuildContext context, {
  required String title,
  required String message,
}) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionOk),
        ),
      ],
    ),
  );
}

/// How long an offer, such as "Update the odometer?", stays on screen.
const Duration offerSnackBarDuration = Duration(seconds: 8);

/// Shows [message] with one action, [actionLabel], that calls [onAction].
///
/// For an optional next step offered after a save (`Docs/03_features.md`,
/// E3): it disappears on its own and nothing happens if it is ignored.
void showOfferSnackBar(
  ScaffoldMessengerState messenger,
  String message, {
  required String actionLabel,
  required VoidCallback onAction,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: offerSnackBarDuration,
        // A snackbar with an action persists by default; an offer must not.
        persist: false,
        action: SnackBarAction(label: actionLabel, onPressed: onAction),
      ),
    );
}

/// Asks the user to confirm an action, such as a permanent delete or a
/// very large odometer jump that looks wrong but is allowed: an
/// `ActionDialog` (`Docs/07_design_and_theming.md`, "Arquetipos") titled
/// [title], the action that opened it ("Move to Trash") or, for a
/// [warning], what is wrong ("Unusual refuel"), never a question. The
/// primary button is [confirmLabel], the title itself unless a shorter
/// verb fits better beside Cancel ("Restore"). An optional muted
/// [contextLine] says what the action is about, when the [message] does
/// not already name it.
///
/// Resolves to `true` only when the user taps the primary button; cancel
/// is the safe default. When [destructive] is true, that button is drawn
/// in the error colour (U19); in a [warning] it is a plain text button,
/// which does not invite to go on.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  String? confirmLabel,
  String? contextLine,
  required String message,
  bool destructive = false,
  bool warning = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => ActionDialog(
      title: title,
      contextLine: contextLine,
      fields: [
        if (contextLine != null) const SizedBox(height: 12),
        Text(message),
      ],
      confirmLabel: confirmLabel ?? title,
      destructive: destructive,
      filled: !warning,
      onConfirm: () => Navigator.of(context).pop(true),
    ),
  );
  return confirmed ?? false;
}
