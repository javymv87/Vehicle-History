import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/calendar_date.dart';
import '../models/notification_plan.dart';
import '../platform/device_time_zone.dart';
import 'notification_scheduler.dart';

/// [NotificationScheduler] on `flutter_local_notifications`, Android only
/// (`.claude/rules/android.md`): one channel, the vector small icon, and
/// inexact alarms that the plugin's boot receiver restores after a restart.
///
/// The only code that imports the plugin. It never asks for the exact-alarm
/// permission: a notification may come some minutes late, never on another
/// day.
class LocalNotificationScheduler implements NotificationScheduler {
  /// Creates the scheduler on [plugin] (the plugin's own singleton by
  /// default), reading the phone's zone from [timeZone] and the current
  /// instant from [clock].
  LocalNotificationScheduler({
    required DeviceTimeZone timeZone,
    FlutterLocalNotificationsPlugin? plugin,
    DateTime Function() clock = DateTime.now,
  })  : _timeZone = timeZone,
        _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _clock = clock;

  /// Id of the single notification channel. Never change it: the user's
  /// choices in the phone's settings (sound, silence) hang from it.
  static const String channelId = 'reminders';

  /// The drawable of the small icon (`res/drawable/`), kept in release
  /// builds by `res/raw/keep.xml`.
  static const String smallIcon = 'ic_stat_directions_car';

  /// Id of the debug-only test notification, far above any plan position.
  static const int testNotificationId = 2000000000;

  final DeviceTimeZone _timeZone;
  final FlutterLocalNotificationsPlugin _plugin;
  final DateTime Function() _clock;

  /// Whether the time-zone database has been loaded into memory.
  bool _zonesLoaded = false;

  /// The Android side of the plugin; `null` on any other platform.
  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<void> initialize({
    required void Function(String reminderId) onTap,
  }) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(smallIcon),
      ),
      onDidReceiveNotificationResponse: (response) {
        final reminderId = response.payload;
        if (reminderId != null && reminderId.isNotEmpty) onTap(reminderId);
      },
    );
  }

  @override
  Future<String?> launchReminderId() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    final reminderId = details.notificationResponse?.payload;
    return reminderId == null || reminderId.isEmpty ? null : reminderId;
  }

  @override
  Future<bool> permissionGranted() async =>
      await _android?.areNotificationsEnabled() ?? false;

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? false;

  @override
  Future<void> openSystemSettings() async {
    await _plugin.openAppNotificationSettings();
  }

  @override
  Future<void> replacePending(
    List<PlannedNotification> plan,
    NotificationTexts texts,
  ) async {
    // Only what has not been shown yet: a notification already in the tray
    // stays until the user deals with it.
    await _plugin.cancelAllPendingNotifications();
    if (plan.isEmpty) return;
    final location = await _location();
    final shown = {
      for (final active in await _plugin.getActiveNotifications())
        if (active.id != null) active.id!,
    };
    final ids = assignNotificationIds(plan.length, shown);
    final details = _details(texts);
    for (final (index, notification) in plan.indexed) {
      final at = _instant(location, notification.day, notification.time);
      // The plan was made a moment ago; one that fell due meanwhile would
      // be refused by the plugin, and the app is open anyway.
      if (!at.isAfter(_clock())) continue;
      await _schedule(ids[index], notification, at, details);
    }
  }

  @override
  Future<List<PendingNotification>> pending() async => [
        for (final request in await _plugin.pendingNotificationRequests())
          PendingNotification(
            id: request.id,
            title: request.title,
            body: request.body,
            reminderId: request.payload,
          ),
      ];

  @override
  Future<void> scheduleTest(
    PlannedNotification notification,
    NotificationTexts texts, {
    required Duration delay,
  }) async {
    final location = await _location();
    final local = _clock().add(delay);
    final at = location == null
        ? tz.TZDateTime.from(local, tz.UTC)
        : tz.TZDateTime.from(local, location);
    await _schedule(testNotificationId, notification, at, _details(texts));
  }

  /// Schedules [notification] with [id] at [at], inexactly and allowed
  /// while the phone is idle: no exact-alarm permission is ever needed.
  Future<void> _schedule(
    int id,
    PlannedNotification notification,
    tz.TZDateTime at,
    NotificationDetails details,
  ) =>
      _plugin.zonedSchedule(
        id: id,
        title: notification.title,
        body: notification.body,
        payload: notification.reminderId,
        scheduledDate: at,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );

  /// The one channel, named in the language of [texts], with the default
  /// importance. Scheduling with a new name renames the existing channel.
  NotificationDetails _details(NotificationTexts texts) => NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          texts.channelName,
          channelDescription: texts.channelDescription,
          icon: smallIcon,
        ),
      );

  /// The phone's zone in the time-zone database, read again on every call,
  /// or `null` when the phone does not say or names a zone the database
  /// does not know.
  Future<tz.Location?> _location() async {
    if (!_zonesLoaded) {
      tzdata.initializeTimeZones();
      _zonesLoaded = true;
    }
    final id = await _timeZone.currentId();
    if (id == null) return null;
    try {
      return tz.getLocation(id);
    } on tz.LocationNotFoundException catch (error) {
      debugPrint('Unknown time zone "$id", using the current offset: $error');
      return null;
    }
  }

  /// The instant of [time] on [day] by the phone's clock: the wall-clock
  /// time in [location], which follows that zone's daylight saving rules on
  /// that day. Without a location, the same wall-clock time as Dart's local
  /// time zone gives it.
  ///
  /// This is the one place a calendar day becomes an instant, and only to
  /// hand it to the system alarm; nothing derived from it is stored.
  tz.TZDateTime _instant(
    tz.Location? location,
    CalendarDate day,
    NotificationTime time,
  ) =>
      location == null
          ? tz.TZDateTime.from(
              DateTime(day.year, day.month, day.day, time.hour, time.minute),
              tz.UTC,
            )
          : tz.TZDateTime(
              location,
              day.year,
              day.month,
              day.day,
              time.hour,
              time.minute,
            );
}
