import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_history/data/models/calendar_date.dart';
import 'package:vehicle_history/data/models/notification_plan.dart';
import 'package:vehicle_history/data/models/vehicle.dart';
import 'package:vehicle_history/data/notifications/local_notification_scheduler.dart';

import '../../support/fake_notifications.dart';

/// The channel texts of the tests.
class _Texts implements NotificationTexts {
  const _Texts();

  @override
  String get channelName => 'Recordatorios';

  @override
  String get channelDescription => 'Recordatorios que llegan a su fecha';

  @override
  String dueToday(Vehicle vehicle) => 'today';

  @override
  String dueOn(Vehicle vehicle, CalendarDate dueDate) => 'on';
}

/// A planned notification of [reminderId] on [day] at 09:00.
PlannedNotification planned(String reminderId, CalendarDate day) =>
    PlannedNotification(
      reminderId: reminderId,
      kind: PlannedNotificationKind.due,
      day: day,
      time: NotificationTime.defaultTime,
      dueDate: day,
      title: 'Seguro',
      body: 'Fiat Punto · FS548KS · Vence hoy',
    );

/// What `LocalNotificationScheduler` asks the plugin, checked on the
/// plugin's own method channel: only the pending notifications are
/// cancelled, each one is scheduled inexactly at its wall-clock time in the
/// phone's zone, and the ids skip what is shown in the tray.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  final calls = <MethodCall>[];
  late List<Map<String, Object?>> shown;
  late Map<String, Object?>? launchDetails;
  late FakeDeviceTimeZone timeZone;
  late LocalNotificationScheduler scheduler;

  /// The phone's clock: 17 Dec 2030, 08:00 in Rome, the phone's zone here
  /// (the plugin itself refuses a date that is not ahead of the real clock,
  /// so the tests live in the future). An instant in UTC, so the tests do
  /// not depend on the zone of the machine that runs them.
  final now = DateTime.utc(2030, 12, 17, 7);

  setUp(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    calls.clear();
    shown = [];
    launchDetails = null;
    timeZone = FakeDeviceTimeZone();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'initialize' => true,
        'getActiveNotifications' => shown,
        'getNotificationAppLaunchDetails' => launchDetails,
        'areNotificationsEnabled' => true,
        'pendingNotificationRequests' => [
            {'id': 4, 'title': 't', 'body': 'b', 'payload': 'r1'},
          ],
        _ => null,
      };
    });
    scheduler = LocalNotificationScheduler(
      timeZone: timeZone,
      clock: () => now,
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  /// The names of the calls made, in order.
  List<String> methods() => [for (final call in calls) call.method];

  /// The arguments of the `zonedSchedule` calls, in order.
  List<Map<Object?, Object?>> scheduled() => [
        for (final call in calls)
          if (call.method == 'zonedSchedule')
            call.arguments as Map<Object?, Object?>,
      ];

  test('initialises with the vector icon', () async {
    await scheduler.initialize(onTap: (_) {});
    final arguments = calls.single.arguments as Map<Object?, Object?>;
    expect(calls.single.method, 'initialize');
    expect(arguments['defaultIcon'], 'ic_stat_directions_car');
  });

  test(
      'replaces only the pending ones and schedules each at its wall-clock '
      'time in the phone\'s zone, inexactly', () async {
    await scheduler.replacePending(
      [
        planned('r1', const CalendarDate(2030, 12, 17)),
        // After the change to summer time: still 09:00 on the wall.
        planned('r2', const CalendarDate(2031, 3, 31)),
      ],
      const _Texts(),
    );
    expect(methods(), [
      'cancelAllPendingNotifications',
      'getActiveNotifications',
      'zonedSchedule',
      'zonedSchedule',
    ]);
    final [first, second] = scheduled();
    expect(first['id'], 0);
    expect(first['title'], 'Seguro');
    expect(first['body'], 'Fiat Punto · FS548KS · Vence hoy');
    expect(first['payload'], 'r1');
    expect(first['timeZoneName'], 'Europe/Rome');
    expect(first['scheduledDateTime'], '2030-12-17T09:00:00');
    expect(second['id'], 1);
    expect(second['payload'], 'r2');
    expect(second['scheduledDateTime'], '2031-03-31T09:00:00');
    expect(second['scheduledDateTimeISO8601'], endsWith('+0200'));

    final specifics = first['platformSpecifics']! as Map<Object?, Object?>;
    expect(specifics['scheduleMode'], 'inexactAllowWhileIdle');
    expect(specifics['channelId'], 'reminders');
    expect(specifics['channelName'], 'Recordatorios');
    expect(specifics['icon'], 'ic_stat_directions_car');
    expect(specifics['importance'], Importance.defaultImportance.value);
  });

  test('an empty plan only cancels what is pending', () async {
    await scheduler.replacePending(const [], const _Texts());
    expect(methods(), ['cancelAllPendingNotifications']);
  });

  test('ids skip the notifications shown in the tray', () async {
    shown = [
      {'id': 0},
      {'id': 2},
    ];
    await scheduler.replacePending(
      [
        for (final id in ['a', 'b', 'c'])
          planned(id, const CalendarDate(2031, 1, 10)),
      ],
      const _Texts(),
    );
    expect([for (final s in scheduled()) s['id']], [1, 3, 4]);
    // Never the call that would also remove the shown ones.
    expect(methods(), isNot(contains('cancelAll')));
  });

  test('one that is no longer ahead of the clock is left out', () async {
    await scheduler.replacePending(
      [
        planned('past', const CalendarDate(2030, 12, 16)),
        planned('next', const CalendarDate(2030, 12, 18)),
      ],
      const _Texts(),
    );
    expect([for (final s in scheduled()) s['payload']], ['next']);
    // The id is still the position in the plan.
    expect(scheduled().single['id'], 1);
  });

  test('a zone the database does not know falls back to the current offset',
      () async {
    timeZone.zone = 'Mars/Olympus_Mons';
    await scheduler.replacePending(
      [planned('r1', const CalendarDate(2030, 12, 18))],
      const _Texts(),
    );
    expect(scheduled().single['timeZoneName'], 'Etc/UTC');
    timeZone.zone = null;
    await scheduler.replacePending(
      [planned('r1', const CalendarDate(2030, 12, 18))],
      const _Texts(),
    );
    expect(scheduled().last['timeZoneName'], 'Etc/UTC');
  });

  test('the test notification goes through the same channel, later', () async {
    await scheduler.scheduleTest(
      planned('r1', const CalendarDate(2031, 1, 10)),
      const _Texts(),
      delay: const Duration(minutes: 1),
    );
    final test = scheduled().single;
    expect(test['id'], LocalNotificationScheduler.testNotificationId);
    expect(test['payload'], 'r1');
    final specifics = test['platformSpecifics']! as Map<Object?, Object?>;
    expect(specifics['channelId'], 'reminders');
    expect(specifics['scheduleMode'], 'inexactAllowWhileIdle');
  });

  test('the pending list and the permission come from the system', () async {
    final pending = await scheduler.pending();
    expect(pending.single.id, 4);
    expect(pending.single.reminderId, 'r1');
    expect(await scheduler.permissionGranted(), isTrue);
  });

  test('the launch details give the reminder only for a notification launch',
      () async {
    expect(await scheduler.launchReminderId(), isNull);
    launchDetails = {'notificationLaunchedApp': false};
    expect(await scheduler.launchReminderId(), isNull);
    launchDetails = {
      'notificationLaunchedApp': true,
      'notificationResponse': {
        'notificationId': 3,
        'notificationResponseType': 0,
        'payload': 'r9',
      },
    };
    expect(await scheduler.launchReminderId(), 'r9');
  });
}
