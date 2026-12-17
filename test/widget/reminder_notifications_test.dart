import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_history/data/models/calendar_date.dart';
import 'package:vehicle_history/data/models/reminder.dart';
import 'package:vehicle_history/data/models/reminder_kind.dart';
import 'package:vehicle_history/data/models/setting_key.dart';
import 'package:vehicle_history/features/reminders/pages/reminder_detail_page.dart';
import 'package:vehicle_history/features/reminders/pages/reminder_list_page.dart';
import 'package:vehicle_history/features/vehicles/pages/vehicle_list_page.dart';
import 'package:vehicle_history/shared/utils/calendar_date_conversion.dart';
import 'package:vehicle_history/shared/widgets/action_dialog.dart';

import '../support/fake_repositories.dart';
import '../support/pump_app.dart';

/// The reminder notifications in the running app
/// (`Docs/08_recordatorios.md`, "Notificaciones"): a tap opens the
/// reminder, also on a cold start, and the permission is explained once.
void main() {
  late FakeStore store;
  late BackupFakes fakes;
  late String vehicleId;

  /// Today on the phone: the plan is derived against the real day.
  final today = calendarDateOf(DateTime.now());

  setUp(() {
    store = FakeStore();
    fakes = BackupFakes();
    final owner = store.addOwner('Mario');
    vehicleId = store
        .addVehicle('AB123CD', ownerId: owner.id, make: 'Fiat', model: 'Punto')
        .id;
  });

  /// A one-shot reminder due in 40 days: always something to schedule.
  Reminder addTax() => store.addReminder(
        Reminder(
          id: 'rem-tax',
          vehicleId: vehicleId,
          kind: ReminderKind.roadTax,
          title: 'Road tax',
          dueDate: today.addDays(40),
          createdAt: store.now,
          updatedAt: store.now,
        ),
      );

  testWidgets('the plan of the data is scheduled at start', (tester) async {
    addTax();
    await pumpApp(tester, store, backup: fakes);
    expect(fakes.notifications.initialisations, 1);
    expect(
      [for (final n in fakes.notifications.pendingPlan) n.kind.name],
      ['dueSoon', 'due'],
    );
    expect(
      fakes.notifications.pendingPlan.last.body,
      'Fiat Punto · AB123CD · Due today',
    );
    expect(fakes.notifications.channelName, 'Reminders');
  });

  group('a tap', () {
    testWidgets('opens the reminder on top of what is shown', (tester) async {
      addTax();
      await pumpApp(tester, store, backup: fakes);
      expect(find.byType(VehicleListPage), findsOneWidget);

      fakes.notifications.tap('rem-tax');
      await tester.pumpAndSettle();
      expect(find.byType(ReminderDetailPage), findsOneWidget);
      expect(find.text('Road tax'), findsWidgets);

      // Back returns to where the user was.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ReminderDetailPage), findsNothing);
      expect(find.byType(VehicleListPage), findsOneWidget);
    });

    testWidgets('on the reminder already shown opens nothing more',
        (tester) async {
      addTax();
      await pumpApp(tester, store, backup: fakes);
      fakes.notifications.tap('rem-tax');
      await tester.pumpAndSettle();
      fakes.notifications.tap('rem-tax');
      await tester.pumpAndSettle();
      expect(find.byType(ReminderDetailPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ReminderDetailPage), findsNothing);
    });

    testWidgets('that started the app opens its reminder', (tester) async {
      addTax();
      fakes.notifications.launchReminder = 'rem-tax';
      await pumpApp(tester, store, backup: fakes);
      expect(find.byType(ReminderDetailPage), findsOneWidget);
    });

    testWidgets('on a reminder that no longer exists opens the agenda',
        (tester) async {
      await pumpApp(tester, store, backup: fakes);
      fakes.notifications.tap('gone');
      await tester.pumpAndSettle();
      expect(find.byType(ReminderListPage), findsOneWidget);
      expect(find.byType(ReminderDetailPage), findsNothing);
    });
  });

  group('permission', () {
    testWidgets('is explained first, then asked to the system, once',
        (tester) async {
      addTax();
      fakes.notifications.granted = false;
      await pumpApp(tester, store, backup: fakes);

      expect(find.byType(ActionDialog), findsOneWidget);
      expect(find.text('Allow notifications'), findsOneWidget);
      expect(fakes.notifications.permissionRequests, 0);
      expect(fakes.notifications.pendingPlan, isEmpty);

      await tester.tap(find.widgetWithText(FilledButton, 'Allow'));
      await tester.pumpAndSettle();
      expect(find.byType(ActionDialog), findsNothing);
      expect(fakes.notifications.permissionRequests, 1);
      expect(
        fakes.settings.values[SettingKey.notificationPermissionAsked],
        'true',
      );
      expect(fakes.notifications.pendingPlan, hasLength(2));
    });

    testWidgets('cancelled: never asked again', (tester) async {
      addTax();
      fakes.notifications.granted = false;
      await pumpApp(tester, store, backup: fakes);

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(fakes.notifications.permissionRequests, 0);
      expect(
        fakes.settings.values[SettingKey.notificationPermissionAsked],
        'true',
      );

      // Another reminder would be schedulable: still no dialog.
      store.addReminder(
        Reminder(
          id: 'rem-insurance',
          vehicleId: vehicleId,
          kind: ReminderKind.insurance,
          title: 'Insurance',
          dueDate: const CalendarDate(2099, 1, 1),
          createdAt: store.now,
          updatedAt: store.now,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ActionDialog), findsNothing);
      expect(fakes.notifications.pendingPlan, isEmpty);
    });

    testWidgets('is not asked while nothing would be scheduled',
        (tester) async {
      fakes.notifications.granted = false;
      await pumpApp(tester, store, backup: fakes);
      expect(find.byType(ActionDialog), findsNothing);
    });
  });
}
