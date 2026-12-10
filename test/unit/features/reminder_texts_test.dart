import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vehicle_history/data/models/calendar_date.dart';
import 'package:vehicle_history/data/models/reminder.dart';
import 'package:vehicle_history/data/models/reminder_kind.dart';
import 'package:vehicle_history/data/models/reminder_status.dart';
import 'package:vehicle_history/data/models/units.dart';
import 'package:vehicle_history/features/reminders/widgets/reminder_texts.dart';
import 'package:vehicle_history/l10n/app_localizations.dart';
import 'package:vehicle_history/shared/widgets/action_label.dart';
import 'package:vehicle_history/shared/utils/unit_formatter.dart';

/// The shared reminder texts (`Docs/08_recordatorios.md`, formatting
/// rules): years for multiples of 12 months, "no limit" for a disabled
/// axis, what is left or past in days or whole months, and the order of
/// the axes in a row. Every day is a calendar day: no time of day is ever
/// involved.
void main() {
  final es = lookupAppLocalizations(const Locale('es'));
  final units = UnitFormatter(
    preferences: UnitPreferences.international,
    l10n: es,
  );
  final miles = UnitFormatter(preferences: UnitPreferences.imperial, l10n: es);
  const today = CalendarDate(2026, 11, 3);

  // Dates are formatted through intl, as in the app.
  setUpAll(() => initializeDateFormatting('es'));

  /// A reminder with the given own warnings.
  Reminder reminder({int? leadDays, double? leadKm}) => Reminder(
        id: 'r',
        vehicleId: 'v',
        kind: ReminderKind.engineOil,
        title: 'Aceite',
        refIntervalKm: 15000,
        refIntervalMonths: 12,
        lastDoneDate: today,
        lastDoneKm: 100000,
        leadDays: leadDays,
        leadKm: leadKm,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      );

  /// A computed state due on [date] (seen from [today]) and / or with
  /// [remainingKm] left.
  ReminderDue due({
    CalendarDate? date,
    double? remainingKm,
    ReminderStatus status = ReminderStatus.ok,
  }) =>
      ReminderDue(
        status: status,
        effectiveDate: date,
        remainingDays: date == null ? null : today.daysUntil(date),
        effectiveKm: remainingKm == null ? null : 200000 + remainingKm,
        remainingKm: remainingKm,
      );

  group('periods and criteria', () {
    test('a multiple of 12 months reads in years', () {
      expect(periodText(12, es), '1 año');
      expect(periodText(24, es), '2 años');
      expect(periodText(60, es), '5 años');
      expect(periodText(18, es), '18 meses');
      expect(periodText(1, es), '1 mes');
    });

    test('one or both intervals, the distance first', () {
      String text({double? km, int? months}) =>
          criterionText(km: km, months: months, l10n: es, units: units);
      expect(text(km: 15000, months: 12), 'Cada 15.000\u00A0km o 1 año');
      expect(text(km: 15000, months: 18), 'Cada 15.000\u00A0km o 18 meses');
      expect(text(km: 15000), 'Cada 15.000\u00A0km');
      expect(text(months: 24), 'Cada 2 años');
    });

    test('a disabled axis reads as no limit, in the unit in use', () {
      expect(
        criterionText(
          km: 100000,
          months: null,
          disabledMonths: true,
          l10n: es,
          units: units,
        ),
        'Cada 100.000\u00A0km · sin límite de tiempo',
      );
      expect(
        criterionText(
          km: null,
          months: 24,
          disabledKm: true,
          l10n: es,
          units: miles,
        ),
        'Cada 2 años · sin límite de mi',
      );
    });

    test('after a label the line starts in lower case', () {
      expect(
        criterionText(
          km: 15000,
          months: 60,
          sentence: false,
          l10n: es,
          units: units,
        ),
        'cada 15.000\u00A0km o 5 años',
      );
    });
  });

  group('whole months', () {
    test('counts calendar months, rounded down', () {
      expect(
        wholeMonthsBetween(
          const CalendarDate(2026, 1, 3),
          const CalendarDate(2026, 3, 2),
        ),
        1,
      );
      expect(
        wholeMonthsBetween(
          const CalendarDate(2026, 1, 3),
          const CalendarDate(2026, 3, 3),
        ),
        2,
      );
      // 31 Jan + 3 months is clamped to 30 Apr.
      expect(
        wholeMonthsBetween(
          const CalendarDate(2026, 1, 31),
          const CalendarDate(2026, 4, 30),
        ),
        3,
      );
    });
  });

  group('what is left, in the detail', () {
    test('days below 60, whole months from 60', () {
      expect(
        remainingDateText(due(date: today.addDays(12)), es),
        'faltan 12 días',
      );
      expect(
        remainingDateText(due(date: today.addDays(1)), es),
        'falta 1 día',
      );
      expect(
        remainingDateText(due(date: today.addDays(59)), es),
        'faltan 59 días',
      );
      expect(
        remainingDateText(due(date: today.addDays(60)), es),
        'falta 1 mes',
      );
      expect(
        remainingDateText(due(date: today.addMonths(4)), es),
        'faltan 4 meses',
      );
    });

    test('past the date: ago, with the same rule; today', () {
      expect(
        remainingDateText(due(date: today.addDays(-3)), es),
        'hace 3 días',
      );
      expect(
        remainingDateText(due(date: today.addMonths(-7)), es),
        'hace 7 meses',
      );
      expect(remainingDateText(due(date: today), es), 'vence hoy');
      expect(remainingDateText(due(remainingKm: 10), es), isNull);
    });

    test('distance left, past, or reached exactly', () {
      expect(
        remainingDistanceText(due(remainingKm: 850), es, units),
        'faltan 850\u00A0km',
      );
      expect(
        remainingDistanceText(due(remainingKm: -1200), es, units),
        'hace 1.200\u00A0km',
      );
      expect(
        remainingDistanceText(due(remainingKm: 0), es, units),
        'vence hoy',
      );
      expect(remainingDistanceText(due(date: today), es, units), isNull);
    });
  });

  group('order of the axes in a row', () {
    const lead = ReminderLead();

    test('the axis in the worse state comes first', () {
      expect(
        dueAxesInOrder(
          reminder(),
          due(date: today.addDays(200), remainingKm: -50),
          lead,
        ),
        [DueAxis.distance, DueAxis.date],
      );
      expect(
        dueAxesInOrder(
          reminder(),
          due(date: today.addDays(-1), remainingKm: 5000),
          lead,
        ),
        [DueAxis.date, DueAxis.distance],
      );
    });

    test('in the same state, the nearer one in its own warning', () {
      // 12,000 km is 12 warnings of 1,000 km; 400 days are 13.3 of 30.
      expect(
        dueAxesInOrder(
          reminder(),
          due(date: today.addDays(400), remainingKm: 12000),
          lead,
        ),
        [DueAxis.distance, DueAxis.date],
      );
      // The reminder's own warning counts: 12,000 km is 2.4 of 5,000.
      expect(
        dueAxesInOrder(
          reminder(leadDays: 365, leadKm: 5000),
          due(date: today.addDays(400), remainingKm: 12000),
          lead,
        ),
        [DueAxis.date, DueAxis.distance],
      );
    });

    test('the date first on a tie', () {
      expect(
        dueAxesInOrder(
          reminder(),
          due(date: today.addDays(30), remainingKm: 1000),
          lead,
        ),
        [DueAxis.date, DueAxis.distance],
      );
    });
  });

  group('a close line of the history', () {
    // Noon UTC is the same local day in any time zone near Europe.
    String line(CalendarDate day, DateTime registeredAt, {double? km}) =>
        closeLineText(
          day: day,
          km: km,
          registeredAt: registeredAt,
          l10n: es,
          units: units,
        );

    test('registered the same day: the entry day once, with its km', () {
      expect(
        line(today, DateTime.utc(2026, 11, 3, 12), km: 190000),
        '3 nov 2026 · 190.000${nonBreakingSpace}km',
      );
    });

    test('registered another day: that day at the end, in brackets', () {
      expect(
        line(today, DateTime.utc(2026, 11, 5, 12), km: 190000),
        '3 nov 2026 · 190.000${nonBreakingSpace}km (registrado el 5 nov)',
      );
      // Another year carries its year.
      expect(
        line(const CalendarDate(2026, 12, 30), DateTime.utc(2027, 1, 2, 12)),
        '30 dic 2026 (registrado el 2 ene 2027)',
      );
    });

    test('without the entry: the registration day alone', () {
      expect(
        closeLineText(
          day: null,
          km: null,
          registeredAt: DateTime.utc(2026, 11, 5, 12),
          l10n: es,
          units: units,
        ),
        '5 nov 2026',
      );
    });
  });

  test('each history change has the colour of its meaning', () {
    // Docs/07, "Colores de acción": painted by meaning, not by name.
    expect(
      {for (final type in ReminderChangeType.values) type: type.meaning},
      {
        ReminderChangeType.create: ActionMeaning.born,
        ReminderChangeType.close: ActionMeaning.fulfilled,
        ReminderChangeType.complete: ActionMeaning.fulfilled,
        ReminderChangeType.snooze: ActionMeaning.deferred,
        ReminderChangeType.unsnooze: ActionMeaning.deferred,
        ReminderChangeType.applyOverride: ActionMeaning.ruleChanged,
        ReminderChangeType.restoreReference: ActionMeaning.ruleChanged,
        ReminderChangeType.edit: ActionMeaning.ruleChanged,
      },
    );
  });

  group('the due part of a row', () {
    const lead = ReminderLead();

    String row(ReminderDue state, [Reminder? of]) =>
        rowDueText(of ?? reminder(), state, lead, es, units);

    test('an axis after a future one drops its "en"', () {
      expect(
        row(due(date: today.addMonths(13), remainingKm: 12000)),
        'en 12.000\u00A0km · 13 meses',
      );
      expect(
        row(due(date: today.addDays(12), remainingKm: 30000)),
        'en 12 días · 30.000\u00A0km',
      );
    });

    test('past axes say ago; a future one after them keeps "en"', () {
      expect(
        row(due(date: today.addDays(-3), remainingKm: 2000)),
        'hace 3 días · en 2.000\u00A0km',
      );
      expect(row(due(remainingKm: 850)), 'en 850\u00A0km');
      expect(row(due(date: today)), 'vence hoy');
    });

    test('a completed one-shot reads its day', () {
      final done = reminder().copyWith(
        completedAt: DateTime.utc(2026, 10, 20, 12),
      );
      expect(row(due(status: ReminderStatus.completed), done), '20 oct 2026');
    });
  });

  // `Docs/08_recordatorios.md`, "Aplazamiento sin su eje".
  group('a snooze without its axis', () {
    final snoozed = reminder().copyWith(
      snoozeUntilDate: const CalendarDate(2026, 11, 30),
      snoozeUntilKm: 98000,
      snoozeReason: 'Taller cerrado',
    );

    test('the warning names each snooze the save cancels', () {
      expect(
        snoozeDropWarningText(
          date: const CalendarDate(2026, 11, 30),
          l10n: es,
          units: units,
        ),
        'Pospuesto hasta el 30 nov 2026. Al quitar el tiempo se anula el '
        'aplazamiento.',
      );
      expect(
        snoozeDropWarningText(km: 98000, l10n: es, units: units),
        'Pospuesto hasta 98.000 km. Al quitar el límite de km se anula '
        'el aplazamiento.',
      );
      // In miles the distance and the axis follow the unit.
      expect(
        snoozeDropWarningText(km: 160934.4, l10n: es, units: miles),
        'Pospuesto hasta 100.000 mi. Al quitar el límite de mi se anula '
        'el aplazamiento.',
      );
      expect(snoozeDropWarningText(l10n: es, units: units), isNull);
    });

    test('the history tells a cancelled snooze from the state before', () {
      ReminderChange change(Reminder r, ReminderChangeType type) =>
          ReminderChange.of(
            r,
            id: type.code,
            type: type,
            at: DateTime.utc(2026),
          );
      final before = change(snoozed, ReminderChangeType.snooze);
      final kmOnly = snoozed
          .copyWith(
            overrideActive: true,
            appliedIntervalKm: 15000,
            appliedIntervalMonths: null,
          )
          .withoutStaleSnooze();
      final override = change(kmOnly, ReminderChangeType.applyOverride);
      expect(
        snoozeCancelledTexts(override, before, es, units),
        ['aplazamiento hasta el 30 nov 2026 anulado'],
      );
      final timeOnly = snoozed
          .copyWith(refIntervalKm: null, lastDoneKm: null)
          .withoutStaleSnooze();
      expect(
        snoozeCancelledTexts(
          change(timeOnly, ReminderChangeType.edit),
          before,
          es,
          units,
        ),
        ['aplazamiento hasta 98.000 km anulado'],
      );
      // An unsnooze or a close says it in its own words; the first change
      // has no state before; a kept snooze cancels nothing.
      final cleared = snoozed.copyWith(
        snoozeUntilDate: null,
        snoozeUntilKm: null,
        snoozeReason: null,
      );
      expect(
        snoozeCancelledTexts(
          change(cleared, ReminderChangeType.unsnooze),
          before,
          es,
          units,
        ),
        isEmpty,
      );
      expect(snoozeCancelledTexts(override, null, es, units), isEmpty);
      expect(
        snoozeCancelledTexts(
          change(snoozed, ReminderChangeType.restoreReference),
          before,
          es,
          units,
        ),
        isEmpty,
      );
    });

    test('"Postponed until" reads only the snooze that still counts', () {
      expect(
        snoozedUntilText(snoozed, es, units),
        'Pospuesto hasta el 30 nov 2026 o 98.000 km',
      );
      final kmOnly = snoozed.copyWith(
        overrideActive: true,
        appliedIntervalKm: 15000,
        appliedIntervalMonths: null,
      );
      expect(
        snoozedUntilText(kmOnly, es, units),
        'Pospuesto hasta 98.000 km',
      );
    });
  });
}
