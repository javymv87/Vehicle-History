import 'package:flutter/material.dart';

import '../../../data/models/trashed_vehicle.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/localized_labels.dart';
import '../../../shared/widgets/action_label.dart';
import '../../../shared/widgets/list_row.dart';
import '../../../shared/widgets/vehicle_kind_icon.dart';

/// One row of the Trash (U17), a `ListRow`: the kind icon in the circle,
/// make and model, when it was deleted in the colour of that action, then
/// muted the plate and the owner, how long it has left and what it
/// carries; under the row the two actions, Restore and Delete permanently.
class TrashedVehicleTile extends StatelessWidget {
  /// Creates the row for [item]. [now] (UTC) is the instant the days left
  /// are counted from.
  const TrashedVehicleTile({
    super.key,
    required this.item,
    required this.now,
    required this.onRestore,
    required this.onPurge,
  });

  /// The vehicle in the Trash.
  final TrashedVehicle item;

  /// Current instant, in UTC.
  final DateTime now;

  /// Brings the vehicle back.
  final VoidCallback onRestore;

  /// Asks to remove the vehicle for good.
  final VoidCallback onPurge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final vehicle = item.vehicle;
    final makeAndModel = vehicle.makeAndModel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListRow(
          leading: Icon(
            vehicle.kind.icon,
            semanticLabel: vehicle.kind.label(l10n),
          ),
          title: makeAndModel ?? vehicle.plate,
          // The deletion in its action colour; the timestamp shown as the
          // user's local day.
          secondLine: ActionLabel(
            meaning: ActionMeaning.gone,
            icon: Icons.delete_outline,
            word: l10n.trashDeleted,
            separator: l10n.partsSeparator,
            rest: l10n.dateValue(item.deletedAt.toLocal()),
          ),
          thirdLine: joinParts(l10n, [
            if (makeAndModel != null) vehicle.plate,
            item.owner.fullName,
          ]),
          moreLines: [
            l10n.trashPurgeIn(item.daysUntilPurge(now)),
            item.contents.trashLine(l10n),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          // Stacks the buttons vertically when they do not fit side by
          // side (narrow screens, large text).
          child: OverflowBar(
            alignment: MainAxisAlignment.end,
            overflowAlignment: OverflowBarAlignment.end,
            spacing: 8,
            children: [
              // Each action in the colour of what it means.
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: actionColor(ActionMeaning.gone, theme),
                ),
                onPressed: onPurge,
                icon: const Icon(Icons.delete_forever),
                label: Text(l10n.actionPurge),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: actionColor(ActionMeaning.fulfilled, theme),
                ),
                onPressed: onRestore,
                icon: const Icon(Icons.restore_from_trash),
                label: Text(l10n.actionRestore),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
