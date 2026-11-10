import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/log_entry.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/calendar_date_conversion.dart';
import '../../../shared/utils/localized_labels.dart';
import '../../../shared/utils/money.dart';
import '../../../shared/widgets/list_row.dart';
import '../../settings/controllers/settings_controller.dart';
import 'log_entry_type_icon.dart';

/// One row of a vehicle's history (`Docs/03_features.md`, U6, U24), a
/// `ListRow`: the type icon in the circle, the type with the cost (if any)
/// at the end of its line, then the date and the km (if any) with a small
/// reminder icon when the entry last closed a live reminder and a
/// paperclip with the number of attachments (if any), and muted the first
/// line of the description.
///
/// With very large text the cost wraps under the type instead of squeezing
/// it.
class LogEntryTile extends ConsumerWidget {
  /// Creates the row for [entry], calling [onTap] when tapped.
  const LogEntryTile({
    super.key,
    required this.entry,
    required this.onTap,
    this.attachmentCount = 0,
    this.closesReminder = false,
  });

  /// The entry shown.
  final LogEntry entry;

  /// Number of live attachments of the entry; the paperclip shows when it
  /// is above 0.
  final int attachmentCount;

  /// Whether the entry is the last closing entry of a live reminder.
  final bool closesReminder;

  /// Opens the entry detail.
  final VoidCallback onTap;

  /// The first non-blank line of [description], or `null`.
  static String? firstLine(String? description) {
    if (description == null) return null;
    for (final line in description.split('\n')) {
      if (line.trim().isNotEmpty) return line.trim();
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final units = unitFormatterOf(context, ref);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final date = entry.date.toLocalDateTime();
    final km = entry.km;
    final cost = entry.costCents;
    return ListRow(
      onTap: onTap,
      leading: Icon(entry.type.icon, semanticLabel: entry.type.label(l10n)),
      title: entry.type.label(l10n),
      value: cost == null ? null : formatEuroCents(cost, l10n.localeName),
      secondLine: Wrap(
        spacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            km == null
                ? l10n.dateValue(date)
                : l10n.entryDateAndKm(date, units.distance.format(km)),
            style: theme.textTheme.bodyMedium,
          ),
          if (closesReminder)
            Icon(
              Icons.event_available,
              size: 16,
              color: muted,
              semanticLabel: l10n.entryClosesReminderIcon,
            ),
          if (attachmentCount > 0)
            Semantics(
              label: l10n.attachmentCount(attachmentCount),
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.attach_file, size: 16, color: muted),
                  Text(
                    '$attachmentCount',
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
        ],
      ),
      thirdLine: firstLine(entry.description),
      thirdLineMaxLines: 1,
    );
  }
}
