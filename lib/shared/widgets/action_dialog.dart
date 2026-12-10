import 'package:flutter/material.dart';

import '../../app/theme/status_colors.dart';
import '../../l10n/app_localizations.dart';
import 'state_line.dart';

/// The dialog of one action (`Docs/07_design_and_theming.md`,
/// "Arquetipos"; `Docs/08_recordatorios.md`, "Diálogos"): the [title] is
/// the verb, an optional muted [contextLine] comes first, then the
/// [fields], the [reason] field last, an optional muted [note] under it,
/// an optional [warning] about a side effect of the action and the [error]
/// of a refusal; the primary button repeats the verb
/// ([confirmLabel]) and the secondary one is Cancel.
///
/// The fields are wrapped in a [Form] keyed by [formKey], so the caller
/// validates them with it; [onFormChanged] follows every keystroke. The
/// spacing above the first field and between fields is the caller's (it
/// differs by dialog); the dialog adds 8 dp above [reason], 16 dp above
/// [note], 16 dp above [warning] and 16 dp above [error]. While [busy],
/// both buttons are
/// disabled. A [destructive] action (delete, empty the Trash, replace
/// the data) has its primary button in the error colour; a warning that
/// must not invite to go on (`filled: false`) has a plain text button.
/// The fields are outlined, like the fields of the forms.
class ActionDialog extends StatelessWidget {
  /// Creates the dialog.
  const ActionDialog({
    super.key,
    required this.title,
    this.contextLine,
    this.formKey,
    this.onFormChanged,
    required this.fields,
    this.reason,
    this.note,
    this.warning,
    this.error,
    required this.confirmLabel,
    required this.onConfirm,
    this.busy = false,
    this.destructive = false,
    this.filled = true,
  });

  /// The verb of the action, as the title.
  final String title;

  /// The muted sentence of context at the top; none when `null`.
  final String? contextLine;

  /// The key of the [Form] around the fields.
  final GlobalKey<FormState>? formKey;

  /// Called by the [Form] on every change of a field.
  final VoidCallback? onFormChanged;

  /// The fields, with their spacing.
  final List<Widget> fields;

  /// The reason field, always last; none when `null`.
  final Widget? reason;

  /// A muted line after the fields, such as what the action changes.
  final String? note;

  /// A side effect of the action the user should know before confirming,
  /// drawn as a [StateLine] in the due-soon amber with a warning icon
  /// (never the colour alone); none when `null`. It does not block.
  final String? warning;

  /// The refusal shown under the fields; none when `null`.
  final String? error;

  /// The label of the primary button, the verb again.
  final String confirmLabel;

  /// Runs the action.
  final VoidCallback onConfirm;

  /// Whether the action is running: the buttons are disabled meanwhile.
  final bool busy;

  /// Whether the action destroys or replaces data: the primary button is
  /// then drawn in the error colour.
  final bool destructive;

  /// Whether the primary button is filled. A warning before a save
  /// ("Save anyway") is not: it must not invite to accept.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final contextLine = this.contextLine;
    final reason = this.reason;
    final note = this.note;
    final warning = this.warning;
    final error = this.error;
    return AlertDialog(
      scrollable: true,
      title: Text(title),
      content: Theme(
        // The fields of a dialog are outlined, like the fields of a form.
        data: theme.copyWith(
          inputDecorationTheme: theme.inputDecorationTheme.copyWith(
            border: const OutlineInputBorder(),
          ),
        ),
        child: Form(
          key: formKey,
          onChanged: onFormChanged,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (contextLine != null) Text(contextLine, style: muted),
              ...fields,
              if (reason != null) ...[const SizedBox(height: 8), reason],
              if (note != null) ...[
                const SizedBox(height: 16),
                Text(note, style: muted),
              ],
              if (warning != null) ...[
                const SizedBox(height: 16),
                StateLine(
                  icon: Icons.warning_amber_outlined,
                  text: warning,
                  color: theme.extension<StatusColors>()!.dueSoon,
                ),
              ],
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    error,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        if (filled)
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                  )
                : null,
            onPressed: busy ? null : onConfirm,
            child: Text(confirmLabel),
          )
        else
          TextButton(
            onPressed: busy ? null : onConfirm,
            child: Text(confirmLabel),
          ),
      ],
    );
  }
}
