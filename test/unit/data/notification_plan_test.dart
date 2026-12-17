import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vehicle_history/data/db/app_database.dart';
import 'package:vehicle_history/data/models/archive_reason.dart';
import 'package:vehicle_history/data/models/calendar_date.dart';
import 'package:vehicle_history/data/models/fuel_type.dart';
import 'package:vehicle_history/data/models/log_entry_type.dart';
import 'package:vehicle_history/data/models/notification_plan.dart';
import 'package:vehicle_history/data/models/reminder.dart';
import 'package:vehicle_history/data/models/reminder_kind.dart';
import 'package:vehicle_history/data/models/reminder_status.dart';
import 'package:vehicle_history/data/models/vehicle.dart';
import 'package:vehicle_history/data/models/vehicle_kind.dart';
import 'package:vehicle_history/data/repositories/drift_log_entry_repository.dart';
import 'package:vehicle_history/data/repositories/drift_mileage_reading_repository.dart';
import 'package:vehicle_history/data/repositories/drift_owner_repository.dart';
import 'package:vehicle_history/data/repositories/drift_reminder_repository.dart';
import 'package:vehicle_history/data/repositories/drift_vehicle_repository.dart';
import 'package:vehicle_history/data/repositories/reminder_closer.dart';
import 'package:vehicle_history/features/reminders/widgets/reminder_notification_texts.dart';
import 'package:vehicle_history/l10n/app_localizations.dart';

import 'test_support.dart';

/// Texts that only say which body it is, so the plan can be checked
/// without a language.
class _PlainTexts implements NotificationTexts {
  const _PlainTexts();

  @override
  String get channelName => 'channel';

  @override
  String get channelDescription => 'description';

  @override
  String dueToday(Vehicle vehicle) => '${vehicle.plate} today';

  @override
  String dueOn(Vehicle vehicle, CalendarDate dueDate) =>
      '${vehicle.plate} on ${dueDate.toIso8601String()}';
}

/// The Punto of the tests, active unless [archivedAt] is given.
Vehicle punto({CalendarDate? archivedAt, double km = 85000}) => Vehicle(
      id: 'v1',
      plate: 'FS548KS',
      kind: VehicleKind.car,
      make: 'Fiat',
      model: 'Punto',
      ownerId: 'o1',
      currentOdometerKm: km,
      fuelType: FuelType.petrolLpg,
      archivedAt: archivedAt,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );

/// A recurring reminder done on [lastDone] at 80 000 km, every [km] km and
/// / or [months] months.
Reminder recurring({
  String id = 'r1',
  double? km,
  int? months = 12,
  CalendarDate lastDone = const CalendarDate(2026, 1, 10),
  int? leadDays,
}) =>
    Reminder(
      id: id,
      vehicleId: 'v1',
      kind: ReminderKind.engineOil,
      title: 'Aceite de motor',
      refIntervalKm: km,
      refIntervalMonths: months,
      lastDoneDate: lastDone,
      lastDoneKm: km == null ? null : 80000,
      leadDays: leadDays,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );

/// A one-shot reminder due on [due].
Reminder oneShot(CalendarDate due, {String id = 'r2', int? leadDays}) =>
    Reminder(
      id: id,
      vehicleId: 'v1',
      kind: ReminderKind.roadTax,
      title: 'Seguro',
      dueDate: due,
      leadDays: leadDays,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );

/// The reminder notification planner (`Docs/08_recordatorios.md`,
/// "Notificaciones"): only the date axis, at most two notifications per
/// reminder, nothing for a date already past.
void main() {
  const today = CalendarDate(2026, 12, 17);
  const early = NotificationTime(8, 0);
  const late = NotificationTime(10, 30);

  /// The plan of [reminders] on [today] at [now], all on [vehicle].
  List<PlannedNotification> plan(
    List<Reminder> reminders, {
    Vehicle? vehicle,
    NotificationTime now = early,
    ReminderLead lead = const ReminderLead(),
    NotificationTime time = NotificationTime.defaultTime,
    NotificationTexts texts = const _PlainTexts(),
  }) =>
      planNotifications(
        reminders: [
          for (final reminder in reminders)
            ActiveReminder(reminder: reminder, vehicle: vehicle ?? punto()),
        ],
        today: today,
        now: now,
        lead: lead,
        time: time,
        texts: texts,
      );

  /// The plan as `kind@day time` lines.
  List<String> lines(List<PlannedNotification> plan) => [
        for (final n in plan)
          '${n.kind.name}@${n.day.toIso8601String()} ${n.time.code}',
      ];

  group('what is planned', () {
    test('a recurring reminder: due soon by the general lead, then due', () {
      // Done on 10 Jan 2026, every 12 months: due on 10 Jan 2027.
      final result = plan([recurring()]);
      expect(
        lines(result),
        // The general lead is 30 days: 11 Dec 2026 is already past, so
        // only the due day is left.
        ['due@2027-01-10 09:00'],
      );
      expect(
        lines(plan([recurring()], lead: const ReminderLead(days: 10))),
        ['dueSoon@2026-12-31 09:00', 'due@2027-01-10 09:00'],
      );
      expect(result.single.reminderId, 'r1');
      expect(result.single.title, 'Aceite de motor');
      expect(result.single.dueDate, const CalendarDate(2027, 1, 10));
    });

    test('a one-shot reminder: its own date', () {
      final result = plan(
        [oneShot(const CalendarDate(2027, 3, 31))],
      );
      expect(
        lines(result),
        ['dueSoon@2027-03-01 09:00', 'due@2027-03-31 09:00'],
      );
      expect(result.first.body, 'FS548KS on 2027-03-31');
      expect(result.last.body, 'FS548KS today');
    });

    test('the reminder\'s own lead wins over the general one', () {
      expect(
        lines(
          plan(
            [oneShot(const CalendarDate(2027, 3, 31), leadDays: 7)],
          ),
        ),
        ['dueSoon@2027-03-24 09:00', 'due@2027-03-31 09:00'],
      );
    });

    test('a lead of 0 plans only the due day', () {
      expect(
        lines(
          plan([oneShot(const CalendarDate(2027, 3, 31), leadDays: 0)]),
        ),
        ['due@2027-03-31 09:00'],
      );
      expect(
        lines(
          plan(
            [oneShot(const CalendarDate(2027, 3, 31))],
            lead: const ReminderLead(days: 0),
          ),
        ),
        ['due@2027-03-31 09:00'],
      );
    });

    test('the due-soon day is skipped when it is today or past', () {
      // 30 days before 16 Jan 2027 is today.
      expect(
        lines(plan([oneShot(const CalendarDate(2027, 1, 16))])),
        ['due@2027-01-16 09:00'],
      );
      // One day later it is tomorrow.
      expect(
        lines(plan([oneShot(const CalendarDate(2027, 1, 17))])),
        ['dueSoon@2026-12-18 09:00', 'due@2027-01-17 09:00'],
      );
    });

    test('month-end: 31 Jan + 1 month falls on the last day of February', () {
      final reminder = recurring(
        months: 1,
        lastDone: const CalendarDate(2027, 1, 31),
        leadDays: 3,
      );
      expect(
        lines(plan([reminder])),
        ['dueSoon@2027-02-25 09:00', 'due@2027-02-28 09:00'],
      );
    });

    test('a date snooze replaces the due day of both notifications', () {
      final snoozed =
          oneShot(const CalendarDate(2026, 12, 20), leadDays: 5).copyWith(
        snoozeUntilDate: const CalendarDate(2027, 1, 5),
        snoozeReason: 'taller cerrado',
      );
      final result = plan([snoozed]);
      expect(
        lines(result),
        ['dueSoon@2026-12-31 09:00', 'due@2027-01-05 09:00'],
      );
      expect(result.first.dueDate, const CalendarDate(2027, 1, 5));
    });

    test('the plan is sorted by day, then reminder, then kind', () {
      final result = plan(
        [
          oneShot(const CalendarDate(2027, 2, 1), id: 'b', leadDays: 0),
          oneShot(const CalendarDate(2026, 12, 20), id: 'c', leadDays: 2),
          oneShot(const CalendarDate(2026, 12, 20), id: 'a', leadDays: 0),
        ],
      );
      expect(
        [for (final n in result) '${n.reminderId}:${n.kind.name}'],
        ['c:dueSoon', 'a:due', 'c:due', 'b:due'],
      );
    });
  });

  group('the time of day', () {
    test('due today before the time: planned for today', () {
      expect(
        lines(plan([oneShot(today, leadDays: 0)], now: early)),
        ['due@2026-12-17 09:00'],
      );
    });

    test('due today at or after the time: skipped', () {
      expect(plan([oneShot(today)], now: late), isEmpty);
      expect(
        plan([oneShot(today)], now: NotificationTime.defaultTime),
        isEmpty,
      );
    });

    test('another time than the default moves every notification', () {
      const evening = NotificationTime(19, 45);
      expect(
        lines(
          plan(
            [
              oneShot(today, id: 'a'),
              oneShot(const CalendarDate(2026, 12, 25), id: 'b', leadDays: 3),
            ],
            now: late,
            time: evening,
          ),
        ),
        [
          'due@2026-12-17 19:45',
          'dueSoon@2026-12-22 19:45',
          'due@2026-12-25 19:45',
        ],
      );
    });
  });

  group('what gets nothing', () {
    test('a reminder whose date is past', () {
      expect(plan([oneShot(const CalendarDate(2026, 12, 16))]), isEmpty);
      expect(
        plan([recurring(lastDone: const CalendarDate(2025, 6, 1))]),
        isEmpty,
      );
    });

    test('a km-only reminder, however close or past its km', () {
      expect(plan([recurring(km: 15000, months: null)]), isEmpty);
      expect(
        plan(
          [recurring(km: 15000, months: null)],
          vehicle: punto(km: 200000),
        ),
        isEmpty,
      );
    });

    test('an override that disables the time axis', () {
      final overridden = recurring(km: 15000).copyWith(
        overrideActive: true,
        appliedIntervalKm: 20000,
        appliedIntervalMonths: null,
        overrideReason: 'poco uso',
      );
      expect(plan([overridden]), isEmpty);
    });

    test('a date snooze left on an axis the criterion no longer has', () {
      // Written by a version before 0.15.1: the snooze is ignored, so
      // nothing is planned for its day.
      final stale = recurring(km: 15000).copyWith(
        overrideActive: true,
        appliedIntervalKm: 20000,
        appliedIntervalMonths: null,
        overrideReason: 'poco uso',
        snoozeUntilDate: const CalendarDate(2027, 2, 1),
        snoozeReason: 'antes',
      );
      expect(plan([stale]), isEmpty);
    });

    test('a completed one-shot reminder', () {
      final done = oneShot(const CalendarDate(2027, 3, 31)).copyWith(
        completedAt: DateTime.utc(2026, 12, 1),
      );
      expect(plan([done]), isEmpty);
    });

    test('a reminder of an archived vehicle', () {
      expect(
        plan(
          [oneShot(const CalendarDate(2027, 3, 31))],
          vehicle: punto(archivedAt: const CalendarDate(2026, 12, 1)),
        ),
        isEmpty,
      );
    });
  });

  test('the km never count: overdue by km still notifies by date', () {
    // 80 000 + 15 000 km is long past at 200 000 km; the date is not.
    final result = plan(
      [recurring(km: 15000, leadDays: 0)],
      vehicle: punto(km: 200000),
    );
    expect(lines(result), ['due@2027-01-10 09:00']);
  });

  group('texts', () {
    setUpAll(() async {
      await initializeDateFormatting('es');
      await initializeDateFormatting('it');
      await initializeDateFormatting('en');
    });

    /// The bodies of a reminder due on 3 Jan 2027 in [language].
    List<String> bodies(String language) => [
          for (final n in plan(
            [oneShot(const CalendarDate(2027, 1, 3), leadDays: 5)],
            texts: L10nNotificationTexts(
              lookupAppLocalizations(Locale(language)),
            ),
          ))
            n.body,
        ];

    test('Spanish', () {
      expect(bodies('es'), [
        'Fiat Punto · FS548KS · Vence el 3 ene 2027',
        'Fiat Punto · FS548KS · Vence hoy',
      ]);
    });

    test('Italian', () {
      expect(bodies('it'), [
        'Fiat Punto · FS548KS · Scade il 3 gen 2027',
        'Fiat Punto · FS548KS · Scade oggi',
      ]);
    });

    test('English', () {
      expect(bodies('en'), [
        'Fiat Punto · FS548KS · Due on Jan 3, 2027',
        'Fiat Punto · FS548KS · Due today',
      ]);
    });

    test('the title is the reminder\'s own, and the channel is localised', () {
      final texts = L10nNotificationTexts(
        lookupAppLocalizations(const Locale('es')),
      );
      expect(texts.channelName, 'Recordatorios');
      expect(
        plan([oneShot(const CalendarDate(2027, 1, 3))], texts: texts)
            .first
            .title,
        'Seguro',
      );
    });
  });

  group('notification ids', () {
    test('positions in the plan', () {
      expect(assignNotificationIds(3, const {}), [0, 1, 2]);
      expect(assignNotificationIds(0, const {4}), isEmpty);
    });

    test('ids shown in the tray are skipped', () {
      expect(assignNotificationIds(4, const {0, 2, 9}), [1, 3, 4, 5]);
    });
  });

  group('NotificationTime', () {
    test('code round trip', () {
      expect(const NotificationTime(7, 5).code, '07:05');
      expect(NotificationTime.fromCode('07:05'), const NotificationTime(7, 5));
      expect(
        NotificationTime.fromCode('23:59'),
        const NotificationTime(23, 59),
      );
    });

    test('a missing or unreadable value is 09:00', () {
      for (final code in [null, '', '9:00', '24:00', '12:60', 'noon', '0900']) {
        expect(
          NotificationTime.fromCode(code),
          NotificationTime.defaultTime,
          reason: '$code',
        );
      }
    });
  });

  group('from the repository', () {
    late AppDatabase db;
    late FakeClock clock;
    late DriftVehicleRepository vehicles;
    late DriftLogEntryRepository entries;
    late DriftReminderRepository reminders;
    late Vehicle fiat;
    late Vehicle panda;

    setUp(() async {
      db = openTestDatabase();
      // Noon UTC on 17 Dec 2026, the same local day in any timezone.
      clock = FakeClock(DateTime.utc(2026, 12, 17, 12));
      final owners =
          DriftOwnerRepository(db.ownersDao, db.auditLogDao, clock: clock.call);
      vehicles = DriftVehicleRepository(
        db.vehiclesDao,
        db.mileageReadingsDao,
        db.trashDao,
        db.auditLogDao,
        readingRepository: DriftMileageReadingRepository(
          db.mileageReadingsDao,
          db.auditLogDao,
          clock: clock.call,
        ),
        attachmentFiles: MemoryAttachmentStore(),
        clock: clock.call,
      );
      final closer = ReminderCloser(db.remindersDao, db.auditLogDao);
      entries = DriftLogEntryRepository(
        db.logEntriesDao,
        db.auditLogDao,
        attachments: attachmentWriterOf(db),
        reminders: closer,
        clock: clock.call,
      );
      reminders = DriftReminderRepository(
        db.remindersDao,
        db.auditLogDao,
        entries: entries,
        closer: closer,
        clock: clock.call,
      );
      final mario = await owners.create(firstName: 'Mario');
      fiat = await vehicles.create(
        plate: 'FS548KS',
        kind: VehicleKind.car,
        ownerId: mario.id,
        currentOdometerKm: 85000,
        fuelType: FuelType.petrolLpg,
      );
      panda = await vehicles.create(
        plate: 'EF456GH',
        kind: VehicleKind.car,
        ownerId: mario.id,
        currentOdometerKm: 1000,
        fuelType: FuelType.diesel,
      );
    });

    tearDown(() => db.close());

    /// A one-shot reminder of [kind] due on 31 Mar 2027 on [vehicle].
    Future<Reminder> add(ReminderKind kind, Vehicle vehicle) {
      clock.advance();
      return reminders.create(
        vehicleId: vehicle.id,
        draft: ReminderDraft(
          kind: kind,
          title: kind.code,
          dueDate: const CalendarDate(2027, 3, 31),
          leadDays: 0,
        ),
      );
    }

    /// The reminder ids of the plan of what the repository lists as active.
    Future<Set<String>> planned() async => {
          for (final n in planNotifications(
            reminders: await reminders.watchActiveAcrossVehicles().first,
            today: today,
            now: early,
            lead: const ReminderLead(),
            time: NotificationTime.defaultTime,
            texts: const _PlainTexts(),
          ))
            n.reminderId,
        };

    test(
        'deleted and completed reminders, and those of an archived or '
        'trashed vehicle, get nothing', () async {
      final tax = await add(ReminderKind.roadTax, fiat);
      final insurance = await add(ReminderKind.insurance, fiat);
      final inspection = await add(ReminderKind.inspection, fiat);
      final pandaTax = await add(ReminderKind.roadTax, panda);
      expect(
        await planned(),
        {tax.id, insurance.id, inspection.id, pandaTax.id},
      );

      await reminders.delete(insurance.id);
      clock.advance();
      final paid = await entries.create(
        vehicleId: fiat.id,
        date: const CalendarDate(2026, 12, 16),
        type: LogEntryType.legalDue,
      );
      await reminders.close(inspection.id, paid.id);
      expect(await planned(), {tax.id, pandaTax.id});

      await vehicles.archive(
        panda.id,
        reason: ArchiveReason.sold,
        date: const CalendarDate(2026, 12, 17),
      );
      expect(await planned(), {tax.id});

      await vehicles.delete(fiat.id);
      expect(await planned(), isEmpty);
    });
  });
}
