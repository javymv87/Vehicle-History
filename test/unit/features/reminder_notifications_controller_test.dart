import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vehicle_history/data/data_providers.dart';
import 'package:vehicle_history/data/db/app_database.dart';
import 'package:vehicle_history/data/models/app_preferences.dart';
import 'package:vehicle_history/data/models/archive_reason.dart';
import 'package:vehicle_history/data/models/calendar_date.dart';
import 'package:vehicle_history/data/models/fuel_type.dart';
import 'package:vehicle_history/data/models/notification_plan.dart';
import 'package:vehicle_history/data/models/reminder.dart';
import 'package:vehicle_history/data/models/reminder_kind.dart';
import 'package:vehicle_history/data/models/setting_key.dart';
import 'package:vehicle_history/data/models/vehicle.dart';
import 'package:vehicle_history/data/models/vehicle_kind.dart';
import 'package:vehicle_history/data/repositories/settings_repository.dart';
import 'package:vehicle_history/features/reminders/controllers/reminder_notifications_controller.dart';
import 'package:vehicle_history/features/reminders/widgets/reminder_notification_texts.dart';
import 'package:vehicle_history/features/settings/controllers/settings_controller.dart';
import 'package:vehicle_history/l10n/app_localizations.dart';

import '../../support/fake_notifications.dart';
import '../data/test_support.dart';

/// The resync of the reminder notifications (`Docs/08_recordatorios.md`,
/// "Notificaciones") on a real in-memory database and a fake scheduler:
/// every change that can alter the plan replaces what is pending, and a
/// scheduler that fails never fails the write that caused it.
void main() {
  late AppDatabase db;
  late FakeNotificationScheduler scheduler;
  late FakeDeviceTimeZone timeZone;
  late ProviderContainer container;
  late ReminderNotificationsController controller;
  late Vehicle punto;

  /// The phone's clock: 17 Dec 2026, 08:00.
  var now = DateTime(2026, 12, 17, 8);

  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('es');
  });

  /// The texts of [language], as the host widget gives them.
  void useLanguage(String language) => controller.useTexts(
        L10nNotificationTexts(lookupAppLocalizations(Locale(language))),
        language: language,
      );

  /// Lets the stream queries and the resync run.
  Future<void> settle() async {
    await container.read(databaseReadyProvider.future);
    // The streams emit and the resync awaits the fake several times.
    for (var i = 0; i < 5; i++) {
      await pumpEventQueue();
    }
  }

  /// What is pending, as `kind@day time` lines.
  List<String> pending() => [
        for (final n in scheduler.pendingPlan)
          '${n.kind.name}@${n.day.toIso8601String()} ${n.time.code}',
      ];

  /// Creates a one-shot reminder of [kind] due on [due], warning
  /// [leadDays] days before.
  Future<Reminder> addOneShot(
    CalendarDate due, {
    ReminderKind kind = ReminderKind.roadTax,
    int leadDays = 0,
  }) =>
      container.read(reminderRepositoryProvider).create(
            vehicleId: punto.id,
            draft: ReminderDraft(
              kind: kind,
              title: 'Road tax',
              dueDate: due,
              leadDays: leadDays,
            ),
          );

  setUp(() async {
    now = DateTime(2026, 12, 17, 8);
    db = openTestDatabase();
    scheduler = FakeNotificationScheduler();
    timeZone = FakeDeviceTimeZone();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) => db),
        ...memoryFileOverrides(),
        notificationSchedulerProvider.overrideWithValue(scheduler),
        deviceTimeZoneProvider.overrideWithValue(timeZone),
        notificationClockProvider.overrideWithValue(() => now),
      ],
    );
    // As the host widget does: an active listener keeps the controller's
    // own listeners running.
    container.listen(reminderNotificationsControllerProvider, (_, __) {});
    controller =
        container.read(reminderNotificationsControllerProvider.notifier);
    await container.read(databaseReadyProvider.future);
    final owner = await container
        .read(ownerRepositoryProvider)
        .create(firstName: 'Mario');
    punto = await container.read(vehicleRepositoryProvider).create(
          plate: 'FS548KS',
          kind: VehicleKind.car,
          make: 'Fiat',
          model: 'Punto',
          ownerId: owner.id,
          currentOdometerKm: 85000,
          fuelType: FuelType.petrolLpg,
        );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  /// Starts the notifications in English, as at app start.
  Future<void> start() async {
    useLanguage('en');
    await controller.start();
    await settle();
  }

  group('resync', () {
    test('at start, with what the data already hold', () async {
      await addOneShot(const CalendarDate(2027, 3, 31), leadDays: 7);
      await start();
      expect(scheduler.initialisations, 1);
      expect(pending(), [
        'dueSoon@2027-03-24 09:00',
        'due@2027-03-31 09:00',
      ]);
      expect(scheduler.channelName, 'Reminders');
      expect(
        scheduler.pendingPlan.first.body,
        'Fiat Punto · FS548KS · Due on Mar 31, 2027',
      );
    });

    test('nothing runs before the language is known', () async {
      await addOneShot(const CalendarDate(2027, 3, 31));
      await controller.start();
      await settle();
      expect(scheduler.replacements, isEmpty);
      useLanguage('en');
      await settle();
      expect(pending(), ['due@2027-03-31 09:00']);
    });

    test(
        'waits for the texts of the stored language: never an instant in '
        'the device language', () async {
      await container
          .read(settingsRepositoryProvider)
          .writeLanguage(AppLanguage.spanish);
      await addOneShot(const CalendarDate(2027, 3, 31));
      // At start the app still shows the device language (English here).
      await start();
      expect(scheduler.replacements, isEmpty);

      // The app has switched to the stored language.
      useLanguage('es');
      await settle();
      expect(scheduler.replacements, hasLength(1));
      expect(scheduler.channelName, 'Recordatorios');
      expect(
        scheduler.pendingPlan.single.body,
        'Fiat Punto · FS548KS · Vence hoy',
      );
    });

    test('after every reminder write', () async {
      await start();
      expect(pending(), isEmpty);
      final reminders = container.read(reminderRepositoryProvider);

      final tax = await addOneShot(const CalendarDate(2027, 3, 31));
      await settle();
      expect(pending(), ['due@2027-03-31 09:00']);

      await reminders.snooze(
        tax.id,
        untilDate: const CalendarDate(2027, 4, 15),
        reason: 'later',
      );
      await settle();
      expect(pending(), ['due@2027-04-15 09:00']);

      await reminders.unsnooze(tax.id);
      await settle();
      expect(pending(), ['due@2027-03-31 09:00']);

      await reminders.delete(tax.id);
      await settle();
      expect(pending(), isEmpty);

      await reminders.restore(tax.id);
      await settle();
      expect(pending(), ['due@2027-03-31 09:00']);
    });

    test('when the vehicle is archived, reactivated, trashed or restored',
        () async {
      await addOneShot(const CalendarDate(2027, 3, 31));
      await start();
      final vehicles = container.read(vehicleRepositoryProvider);
      expect(pending(), hasLength(1));

      await vehicles.archive(
        punto.id,
        reason: ArchiveReason.sold,
        date: const CalendarDate(2024, 1, 1),
      );
      await settle();
      expect(pending(), isEmpty);

      await vehicles.reactivate(punto.id);
      await settle();
      expect(pending(), hasLength(1));

      await vehicles.delete(punto.id);
      await settle();
      expect(pending(), isEmpty);

      await vehicles.restore(punto.id);
      await settle();
      expect(pending(), hasLength(1));
    });

    test('when the switch, the time or the general lead change', () async {
      // No lead of its own: the general one applies.
      await container.read(reminderRepositoryProvider).create(
            vehicleId: punto.id,
            draft: const ReminderDraft(
              kind: ReminderKind.roadTax,
              title: 'Road tax',
              dueDate: CalendarDate(2027, 3, 31),
            ),
          );
      await start();
      final settings = container.read(settingsControllerProvider.notifier);
      expect(pending(), [
        'dueSoon@2027-03-01 09:00',
        'due@2027-03-31 09:00',
      ]);

      await settings.setReminderLeadDays(10);
      await settle();
      expect(pending(), [
        'dueSoon@2027-03-21 09:00',
        'due@2027-03-31 09:00',
      ]);

      await settings.setNotificationTime(const NotificationTime(19, 30));
      await settle();
      expect(pending(), [
        'dueSoon@2027-03-21 19:30',
        'due@2027-03-31 19:30',
      ]);

      await settings.setNotificationsEnabled(false);
      await settle();
      expect(pending(), isEmpty);
      expect(
        container.read(reminderNotificationsControllerProvider).plan,
        isEmpty,
      );

      await settings.setNotificationsEnabled(true);
      await settle();
      expect(pending(), hasLength(2));
    });

    test('when the language changes: the texts are fixed when scheduled',
        () async {
      await addOneShot(const CalendarDate(2027, 3, 31), leadDays: 7);
      await start();
      useLanguage('es');
      await settle();
      expect(scheduler.channelName, 'Recordatorios');
      expect(
        [for (final n in scheduler.pendingPlan) n.body],
        [
          'Fiat Punto · FS548KS · Vence el 31 mar 2027',
          'Fiat Punto · FS548KS · Vence hoy',
        ],
      );
    });

    test('back in the foreground: a new day or another time zone', () async {
      await addOneShot(const CalendarDate(2026, 12, 18), leadDays: 1);
      await start();
      // Today is the due-soon day, so only the due day is pending.
      expect(pending(), ['due@2026-12-18 09:00']);
      final before = scheduler.replacements.length;

      // Nothing changed: the pending notifications are left alone.
      controller.refresh();
      await settle();
      expect(scheduler.replacements, hasLength(before));

      // The phone moved to another zone: scheduled again there.
      timeZone.zone = 'America/New_York';
      controller.refresh();
      await settle();
      expect(scheduler.replacements, hasLength(before + 1));

      // The next day after the time: nothing is left to notify.
      now = DateTime(2026, 12, 18, 10);
      controller.refresh();
      await settle();
      expect(pending(), isEmpty);
    });
  });

  group('a scheduler that fails', () {
    test('never fails the write, and the next resync recovers', () async {
      await start();
      scheduler.failure = StateError('no alarms today');

      final tax = await addOneShot(const CalendarDate(2027, 3, 31));
      await settle();
      // The write is in the database; nothing was scheduled.
      expect(
        await container.read(reminderRepositoryProvider).getById(tax.id),
        isNotNull,
      );
      expect(pending(), isEmpty);

      scheduler.failure = null;
      controller.refresh();
      await settle();
      expect(pending(), ['due@2027-03-31 09:00']);
    });
  });

  group('permission', () {
    test('missing and never asked: prompts once something is schedulable',
        () async {
      scheduler.granted = false;
      await start();
      // Nothing to schedule: nothing to ask.
      expect(
        container
            .read(reminderNotificationsControllerProvider)
            .promptPermission,
        isFalse,
      );

      await addOneShot(const CalendarDate(2027, 3, 31));
      await settle();
      final state = container.read(reminderNotificationsControllerProvider);
      expect(state.promptPermission, isTrue);
      expect(state.permissionGranted, isFalse);
      // Without the permission nothing is scheduled.
      expect(pending(), isEmpty);
    });

    test('accepted: the system prompt is shown and the plan is scheduled',
        () async {
      scheduler.granted = false;
      await addOneShot(const CalendarDate(2027, 3, 31));
      await start();

      await controller.answerPermissionPrompt(accepted: true);
      await settle();
      expect(scheduler.permissionRequests, 1);
      expect(
        await db.settingsDao.readValue(SettingKey.notificationPermissionAsked),
        'true',
      );
      final state = container.read(reminderNotificationsControllerProvider);
      expect(state.promptPermission, isFalse);
      expect(state.permissionGranted, isTrue);
      expect(pending(), ['due@2027-03-31 09:00']);
    });

    test('refused: asked once, never again, nothing scheduled', () async {
      scheduler
        ..granted = false
        ..grantsOnRequest = false;
      await addOneShot(const CalendarDate(2027, 3, 31));
      await start();

      await controller.answerPermissionPrompt(accepted: true);
      await settle();
      await addOneShot(
        const CalendarDate(2027, 5, 1),
        kind: ReminderKind.insurance,
      );
      await settle();
      final state = container.read(reminderNotificationsControllerProvider);
      expect(scheduler.permissionRequests, 1);
      expect(state.promptPermission, isFalse);
      expect(state.permissionGranted, isFalse);
      // The plan is known, but nothing is pending.
      expect(state.plan, hasLength(2));
      expect(pending(), isEmpty);
    });

    test('cancelling the explanation also counts as asked', () async {
      scheduler.granted = false;
      await addOneShot(const CalendarDate(2027, 3, 31));
      await start();

      await controller.answerPermissionPrompt(accepted: false);
      await settle();
      expect(scheduler.permissionRequests, 0);
      expect(
        container
            .read(reminderNotificationsControllerProvider)
            .promptPermission,
        isFalse,
      );
      expect(
        await db.settingsDao.readValue(SettingKey.notificationPermissionAsked),
        'true',
      );
    });

    test('allowed later in the phone\'s settings: scheduled on return',
        () async {
      scheduler.granted = false;
      await addOneShot(const CalendarDate(2027, 3, 31));
      await start();
      await controller.answerPermissionPrompt(accepted: false);
      await settle();

      await controller.openSystemSettings();
      expect(scheduler.settingsOpened, 1);
      scheduler.granted = true;
      controller.refresh();
      await settle();
      expect(pending(), ['due@2027-03-31 09:00']);
    });
  });

  group('taps', () {
    test('a notification tapped while the app runs', () async {
      final tax = await addOneShot(const CalendarDate(2027, 3, 31));
      await start();
      scheduler.tap(tax.id);
      expect(
        container
            .read(reminderNotificationsControllerProvider)
            .tappedReminderId,
        tax.id,
      );
      expect((await controller.reminderOf(tax.id))?.vehicleId, punto.id);
      controller.clearTap();
      expect(
        container
            .read(reminderNotificationsControllerProvider)
            .tappedReminderId,
        isNull,
      );
    });

    test('the notification that started the app', () async {
      final tax = await addOneShot(const CalendarDate(2027, 3, 31));
      scheduler.launchReminder = tax.id;
      await start();
      expect(
        container
            .read(reminderNotificationsControllerProvider)
            .tappedReminderId,
        tax.id,
      );
    });

    test('a reminder that is gone, or whose vehicle is in the Trash', () async {
      final tax = await addOneShot(const CalendarDate(2027, 3, 31));
      await start();
      expect(await controller.reminderOf('missing'), isNull);
      await container.read(vehicleRepositoryProvider).delete(punto.id);
      expect(await controller.reminderOf(tax.id), isNull);
    });
  });

  group('test notification (debug)', () {
    test('schedules the first of the plan through the scheduler', () async {
      await addOneShot(const CalendarDate(2027, 3, 31));
      await start();
      expect(await controller.scheduleTest(), isTrue);
      expect(scheduler.tests.single.title, 'Road tax');
    });

    test('nothing to schedule, or no permission: refused', () async {
      await start();
      expect(await controller.scheduleTest(), isFalse);
      scheduler.granted = false;
      await addOneShot(const CalendarDate(2027, 3, 31));
      await settle();
      expect(await controller.scheduleTest(), isFalse);
      expect(scheduler.tests, isEmpty);
    });
  });
}
