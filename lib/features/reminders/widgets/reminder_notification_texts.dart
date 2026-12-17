import '../../../data/models/calendar_date.dart';
import '../../../data/models/notification_plan.dart';
import '../../../data/models/vehicle.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/calendar_date_conversion.dart';
import '../../../shared/utils/localized_labels.dart';
import 'reminder_texts.dart';

/// The [NotificationTexts] in the language of an [AppLocalizations]
/// (`Docs/08_recordatorios.md`, "Notificaciones"): the body is the vehicle
/// line of the reminder rows ("Fiat Punto · FS548KS") and the state, "Due
/// today" or "Due on 3 Jan 2027", the date in the app's date format.
class L10nNotificationTexts implements NotificationTexts {
  /// Creates the texts in the language of [l10n].
  const L10nNotificationTexts(this.l10n);

  /// The localisations the texts come from.
  final AppLocalizations l10n;

  /// The language of the texts: a new one means a new plan.
  String get localeName => l10n.localeName;

  @override
  String get channelName => l10n.notificationChannelName;

  @override
  String get channelDescription => l10n.notificationChannelDescription;

  @override
  String dueToday(Vehicle vehicle) =>
      joinParts(l10n, [vehicleLine(vehicle, l10n), l10n.notificationDueToday]);

  @override
  String dueOn(Vehicle vehicle, CalendarDate dueDate) => joinParts(l10n, [
        vehicleLine(vehicle, l10n),
        l10n.notificationDueOn(dueDate.toLocalDateTime()),
      ]);
}
