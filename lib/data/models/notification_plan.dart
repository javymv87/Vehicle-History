import 'calendar_date.dart';
import 'reminder.dart';
import 'reminder_status.dart';
import 'vehicle.dart';

/// A time of day, hour and minute, on the phone's clock: when the reminder
/// notifications are shown (`notification_time`).
///
/// A wall-clock time, not an instant: it has no date and no timezone.
class NotificationTime implements Comparable<NotificationTime> {
  /// Creates the time [hour]:[minute], on a 24-hour clock.
  const NotificationTime(this.hour, this.minute)
      : assert(hour >= 0 && hour <= 23, 'hour must be in 0..23'),
        assert(minute >= 0 && minute <= 59, 'minute must be in 0..59');

  /// Reads the stored `HH:mm` text; a missing or unreadable value (another
  /// shape, an hour that does not exist, written by a newer app) is
  /// [defaultTime].
  factory NotificationTime.fromCode(String? code) {
    final match = _pattern.firstMatch(code ?? '');
    if (match == null) return defaultTime;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return defaultTime;
    return NotificationTime(hour, minute);
  }

  /// The time of the notifications on a fresh install: 09:00.
  static const NotificationTime defaultTime = NotificationTime(9, 0);

  /// Exactly two digits, a colon and two digits.
  static final RegExp _pattern = RegExp(r'^(\d{2}):(\d{2})$');

  /// Hour of the day, 0 to 23.
  final int hour;

  /// Minute of the hour, 0 to 59.
  final int minute;

  /// The text stored in `settings`: `HH:mm` on a 24-hour clock.
  String get code => '${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')}';

  /// Minutes since midnight, for comparing two times of one day.
  int get _minuteOfDay => hour * 60 + minute;

  /// Whether this time is strictly later in the day than [other].
  bool isAfter(NotificationTime other) => _minuteOfDay > other._minuteOfDay;

  @override
  int compareTo(NotificationTime other) =>
      _minuteOfDay.compareTo(other._minuteOfDay);

  @override
  bool operator ==(Object other) =>
      other is NotificationTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => 'NotificationTime($code)';
}

/// The three notification settings of this phone (`notifications_enabled`,
/// `notification_time`, `notification_permission_asked`), as read from the
/// `settings` table.
class NotificationSettings {
  /// Creates the settings; the defaults are those of a fresh install.
  const NotificationSettings({
    this.enabled = true,
    this.time = NotificationTime.defaultTime,
    this.permissionAsked = false,
  });

  /// Reads the three stored values. Missing or unknown: notifications on
  /// (only the exact text `false` turns them off), 09:00, never asked (only
  /// the exact text `true` counts as asked).
  factory NotificationSettings.fromCodes({
    String? enabled,
    String? time,
    String? permissionAsked,
  }) =>
      NotificationSettings(
        enabled: enabled != 'false',
        time: NotificationTime.fromCode(time),
        permissionAsked: permissionAsked == 'true',
      );

  /// Whether the app schedules notifications at all.
  final bool enabled;

  /// The time of day every notification is shown at.
  final NotificationTime time;

  /// Whether the notification permission was already asked on this phone:
  /// it is asked once.
  final bool permissionAsked;

  @override
  bool operator ==(Object other) =>
      other is NotificationSettings &&
      other.enabled == enabled &&
      other.time == time &&
      other.permissionAsked == permissionAsked;

  @override
  int get hashCode => Object.hash(enabled, time, permissionAsked);

  @override
  String toString() => 'NotificationSettings(enabled: $enabled, '
      'time: ${time.code}, asked: $permissionAsked)';
}

/// Which of the two notifications of a reminder one is.
enum PlannedNotificationKind {
  /// The reminder enters "due soon": its due day minus the lead.
  dueSoon,

  /// The due day itself.
  due,
}

/// The localised texts of the notifications, fixed when they are scheduled
/// (hence a new plan when the language changes). The title needs none: it
/// is the reminder's own title.
abstract interface class NotificationTexts {
  /// The name of the notification channel, shown in the phone's settings.
  String get channelName;

  /// What the channel is for, shown under its name in the phone's settings.
  String get channelDescription;

  /// The body of the notification of the due day: the [vehicle] and "Due
  /// today".
  String dueToday(Vehicle vehicle);

  /// The body of the due-soon notification: the [vehicle] and "Due on
  /// 3 Jan 2027" for [dueDate].
  String dueOn(Vehicle vehicle, CalendarDate dueDate);
}

/// One notification to schedule: which reminder, on which day and at what
/// time, with its final texts. Derived on every resync and never stored
/// (`Docs/08_recordatorios.md`, "Notificaciones").
class PlannedNotification {
  /// Creates the notification. Normally built by [planNotifications].
  const PlannedNotification({
    required this.reminderId,
    required this.kind,
    required this.day,
    required this.time,
    required this.dueDate,
    required this.title,
    required this.body,
  });

  /// The reminder it is about: the whole payload, so a tap opens it.
  final String reminderId;

  /// Due soon or due.
  final PlannedNotificationKind kind;

  /// The day it is shown.
  final CalendarDate day;

  /// The time of [day] it is shown at, on the phone's clock.
  final NotificationTime time;

  /// The reminder's effective due day (the snooze day when postponed).
  final CalendarDate dueDate;

  /// The reminder's title.
  final String title;

  /// The vehicle and the state, already localised.
  final String body;

  @override
  bool operator ==(Object other) =>
      other is PlannedNotification &&
      other.reminderId == reminderId &&
      other.kind == kind &&
      other.day == day &&
      other.time == time &&
      other.dueDate == dueDate &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode =>
      Object.hash(reminderId, kind, day, time, dueDate, title, body);

  @override
  String toString() => 'PlannedNotification(${kind.name}, '
      '${day.toIso8601String()} ${time.code}, reminder: $reminderId, '
      '"$title" / "$body")';
}

/// Derives the notifications to schedule from the live reminders
/// (`Docs/08_recordatorios.md`, "Notificaciones").
///
/// Pure: no clock, no plugin, no I/O. [reminders] are the live, open
/// reminders of the active vehicles (`watchActiveAcrossVehicles`); a
/// completed reminder or an archived vehicle that slips in is skipped
/// anyway. [today] and [now] are the phone's day and time of day, [lead]
/// the global warning, [time] the time of day of every notification and
/// [texts] the localised bodies.
///
/// Only the date axis notifies: the effective due day is the one the status
/// uses (`evaluateReminder`: the one-shot date, the anchor plus the months
/// in use, or the date snooze while that axis exists). A reminder without a
/// date axis gets nothing, and the km never count, not even to skip one
/// that is already overdue by km. At most two per reminder:
///
/// - **due soon**, on the due day minus the reminder's own lead in days or
///   the global one: skipped with a lead of 0 and when that day is today or
///   past;
/// - **due**, on the due day: skipped when that day is past, and today once
///   [time] is no longer ahead of [now].
///
/// So a reminder whose date is past gets nothing: no repeated nagging. The
/// result is sorted by day, then reminder id, then kind, so the same data
/// always give the same plan.
List<PlannedNotification> planNotifications({
  required Iterable<ActiveReminder> reminders,
  required CalendarDate today,
  required NotificationTime now,
  required ReminderLead lead,
  required NotificationTime time,
  required NotificationTexts texts,
}) {
  final plan = <PlannedNotification>[];
  for (final ActiveReminder(:reminder, :vehicle) in reminders) {
    if (reminder.isCompleted || vehicle.isArchived) continue;
    // The same date the status calculation uses; the odometer only feeds
    // the km axis, which is ignored here.
    final dueDate = evaluateReminder(
      reminder,
      today: today,
      currentKm: vehicle.currentOdometerKm,
      lead: lead,
    ).effectiveDate;
    if (dueDate == null || dueDate.isBefore(today)) continue;

    final leadDays = reminder.leadDays ?? lead.days;
    if (leadDays > 0) {
      final soonDay = dueDate.addDays(-leadDays);
      if (soonDay.isAfter(today)) {
        plan.add(
          PlannedNotification(
            reminderId: reminder.id,
            kind: PlannedNotificationKind.dueSoon,
            day: soonDay,
            time: time,
            dueDate: dueDate,
            title: reminder.title,
            body: texts.dueOn(vehicle, dueDate),
          ),
        );
      }
    }
    if (dueDate.isAfter(today) || time.isAfter(now)) {
      plan.add(
        PlannedNotification(
          reminderId: reminder.id,
          kind: PlannedNotificationKind.due,
          day: dueDate,
          time: time,
          dueDate: dueDate,
          title: reminder.title,
          body: texts.dueToday(vehicle),
        ),
      );
    }
  }
  return plan
    ..sort((a, b) {
      final byDay = a.day.compareTo(b.day);
      if (byDay != 0) return byDay;
      final byReminder = a.reminderId.compareTo(b.reminderId);
      if (byReminder != 0) return byReminder;
      return a.kind.index.compareTo(b.kind.index);
    });
}

/// The notification ids of a plan of [count] notifications: their positions
/// (0, 1, 2…), skipping the ids in [taken] — the notifications already
/// shown in the phone's tray, which a resync leaves alone and must not
/// overwrite. No mapping is stored: every resync rebuilds the plan.
List<int> assignNotificationIds(int count, Set<int> taken) {
  final ids = <int>[];
  for (var id = 0; ids.length < count; id++) {
    if (!taken.contains(id)) ids.add(id);
  }
  return ids;
}
