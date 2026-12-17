import '../models/notification_plan.dart';

/// A notification the phone holds for a later time, as the system reports
/// it back: what the debug log compares with the plan.
class PendingNotification {
  /// Creates the entry.
  const PendingNotification({
    required this.id,
    this.title,
    this.body,
    this.reminderId,
  });

  /// The notification id it was scheduled with.
  final int id;

  /// Its title.
  final String? title;

  /// Its body.
  final String? body;

  /// The reminder it opens: its payload.
  final String? reminderId;

  @override
  String toString() => '#$id "$title" / "$body" -> $reminderId';
}

/// The phone's notifications, as far as the reminders need them
/// (`Docs/08_recordatorios.md`, "Notificaciones").
///
/// Behind an interface so the plan, the resync and the permission flow are
/// tested with a fake: the only implementation that touches the plugin is
/// `LocalNotificationScheduler`. Nothing here is stored by the app: the
/// pending notifications live in the system and are rebuilt from the data.
abstract interface class NotificationScheduler {
  /// Prepares the notifications, once per process and before any other
  /// call. [onTap] gets the reminder id of every notification tapped while
  /// the app is running, in the foreground or the background.
  Future<void> initialize({required void Function(String reminderId) onTap});

  /// The reminder id of the notification whose tap started the app (a cold
  /// start), or `null` when the app was opened any other way.
  Future<String?> launchReminderId();

  /// Whether the app may show notifications: the Android 13+ permission is
  /// granted and the user has not blocked them in the phone's settings.
  Future<bool> permissionGranted();

  /// Shows the system permission prompt (Android 13+) and answers whether
  /// notifications are allowed afterwards.
  Future<bool> requestPermission();

  /// Opens the app's notification page of the phone's settings.
  Future<void> openSystemSettings();

  /// Cancels every pending notification, leaving alone those already shown
  /// in the tray, and schedules [plan] in its place, inexactly, at each
  /// one's day and time on the phone's clock. Ids go by position in the
  /// plan. [texts] names the channel.
  Future<void> replacePending(
    List<PlannedNotification> plan,
    NotificationTexts texts,
  );

  /// The notifications currently pending in the system.
  Future<List<PendingNotification>> pending();

  /// Schedules [notification] once more, [delay] from now, through the same
  /// channel and with the same payload: the debug-only check of the whole
  /// path.
  Future<void> scheduleTest(
    PlannedNotification notification,
    NotificationTexts texts, {
    required Duration delay,
  });
}

/// The [NotificationScheduler] of a platform the app does not notify on
/// (anything but Android for now): never allowed, nothing scheduled,
/// nothing fails.
class NoopNotificationScheduler implements NotificationScheduler {
  /// Creates the scheduler. Stateless.
  const NoopNotificationScheduler();

  @override
  Future<void> initialize({
    required void Function(String reminderId) onTap,
  }) async {}

  @override
  Future<String?> launchReminderId() async => null;

  @override
  Future<bool> permissionGranted() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> openSystemSettings() async {}

  @override
  Future<void> replacePending(
    List<PlannedNotification> plan,
    NotificationTexts texts,
  ) async {}

  @override
  Future<List<PendingNotification>> pending() async => const [];

  @override
  Future<void> scheduleTest(
    PlannedNotification notification,
    NotificationTexts texts, {
    required Duration delay,
  }) async {}
}
