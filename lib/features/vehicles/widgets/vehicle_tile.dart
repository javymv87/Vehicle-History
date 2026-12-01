import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/localized_labels.dart';
import '../../../shared/widgets/list_row.dart';
import '../../../shared/widgets/state_line.dart';
import '../../../shared/widgets/vehicle_kind_icon.dart';
import '../../settings/controllers/settings_controller.dart';
import '../controllers/vehicle_list_controller.dart';

/// One row of the vehicle list, a `ListRow`: the kind icon in the circle,
/// make and model, then muted the plate with the current km, and the
/// nickname (unless it only repeats the make and model), the owner and
/// the fuel. On the archived list ([showArchive])
/// a second line says the archive reason, month and final km, in grey with
/// the archive icon (archived is never a state colour).
///
/// A vehicle without make and model (created at schema v1) shows its plate
/// as the main line instead.
class VehicleTile extends ConsumerWidget {
  /// Creates the row for [item], calling [onTap] when tapped.
  const VehicleTile({
    super.key,
    required this.item,
    required this.onTap,
    this.showArchive = false,
  });

  /// The vehicle shown, with its owner.
  final VehicleWithOwner item;

  /// Opens the vehicle detail.
  final VoidCallback onTap;

  /// Whether to show the archive line of an archived vehicle.
  final bool showArchive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final units = unitFormatterOf(context, ref);
    final vehicle = item.vehicle;
    final makeAndModel = vehicle.makeAndModel;
    final archiveLine =
        showArchive ? vehicle.archiveChipLabel(l10n, units) : null;
    final km = units.distance.format(vehicle.currentOdometerKm);
    // A nickname equal to the make and model would only repeat the title.
    final nickname = vehicle.nickname;
    final repeatsTitle = nickname != null &&
        makeAndModel != null &&
        nickname.trim().toLowerCase() == makeAndModel.trim().toLowerCase();
    return ListRow(
      onTap: onTap,
      leading: Icon(vehicle.kind.icon, semanticLabel: vehicle.kind.label(l10n)),
      title: makeAndModel ?? vehicle.plate,
      secondLine: archiveLine == null
          ? null
          : StateLine(
              icon: Icons.archive_outlined,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              text: archiveLine,
            ),
      thirdLine: makeAndModel == null
          ? km
          : l10n.vehicleHeaderSummary(vehicle.plate, km),
      moreLines: [
        joinParts(l10n, [
          if (!repeatsTitle) nickname,
          item.owner?.fullName,
          vehicle.fuelType.label(l10n),
        ]),
      ],
    );
  }
}
