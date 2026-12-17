import 'package:vehicle_history/data/models/notification_plan.dart';
import 'package:vehicle_history/data/notifications/notification_scheduler.dart';
import 'package:vehicle_history/data/platform/device_time_zone.dart';

/// A [NotificationScheduler] that only remembers what it was asked: the
/// phone's pending notifications, the permission and the calls, so tests
/// check the resync without the plugin.
class FakeNotificationScheduler implements NotificationScheduler {
  /// Whether the phone lets the app notify.
  bool granted = true;

  /// What the system prompt answers; it also becomes [granted].
  bool grantsOnRequest = true;

  /// The reminder of the notification that started the app, if any.
  String? launchReminder;

  /// When set, [replacePending] throws it.
  Object? failure;

  /// What is pending now.
  List<PlannedNotification> pendingPlan = const [];

  /// Every plan [replacePending] received, in order.
  final List<List<PlannedNotification>> replacements = [];

  /// The channel name of the last [replacePending].
  String? channelName;

  /// The test notifications scheduled.
  final List<PlannedNotification> tests = [];

  /// How many times each call was made.
  int initialisations = 0;

  /// How many times the system prompt was shown.
  int permissionRequests = 0;

  /// How many times the phone's settings were opened.
  int settingsOpened = 0;

  void Function(String reminderId)? _onTap;

  /// Taps the notification of [reminderId] while the app is running.
  void tap(String reminderId) => _onTap!(reminderId);

  @override
  Future<void> initialize({
    required void Function(String reminderId) onTap,
  }) async {
    initialisations++;
    _onTap = onTap;
  }

  @override
  Future<String?> launchReminderId() async => launchReminder;

  @override
  Future<bool> permissionGranted() async => granted;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return granted = grantsOnRequest;
  }

  @override
  Future<void> openSystemSettings() async => settingsOpened++;

  @override
  Future<void> replacePending(
    List<PlannedNotification> plan,
    NotificationTexts texts,
  ) async {
    final failure = this.failure;
    if (failure != null) throw failure;
    replacements.add(plan);
    pendingPlan = plan;
    channelName = texts.channelName;
  }

  @override
  Future<List<PendingNotification>> pending() async => [
        for (final (index, n) in pendingPlan.indexed)
          PendingNotification(
            id: index,
            title: n.title,
            body: n.body,
            reminderId: n.reminderId,
          ),
      ];

  @override
  Future<void> scheduleTest(
    PlannedNotification notification,
    NotificationTexts texts, {
    required Duration delay,
  }) async {
    tests.add(notification);
  }
}

/// A [DeviceTimeZone] with a zone the test sets.
class FakeDeviceTimeZone implements DeviceTimeZone {
  /// The zone the phone is in.
  String? zone = 'Europe/Rome';

  @override
  Future<String?> currentId() async => zone;
}
