import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_history/app/router/app_routes.dart';
import 'package:vehicle_history/data/models/calendar_date.dart';
import 'package:vehicle_history/data/models/reminder.dart';
import 'package:vehicle_history/data/models/reminder_kind.dart';
import 'package:vehicle_history/data/models/setting_key.dart';
import 'package:vehicle_history/data/models/units.dart';

import '../support/fake_repositories.dart';
import '../support/pump_app.dart';

/// The Settings page (U21): current values, and language and theme applied
/// at once.
void main() {
  late BackupFakes fakes;

  setUp(() => fakes = BackupFakes());

  /// Pumps the app on the Settings page, the device in English.
  Future<void> pumpSettings(WidgetTester tester) async {
    await pumpApp(
      tester,
      FakeStore(),
      location: AppRoutes.settings,
      backup: fakes,
    );
  }

  /// Opens the dialog of the tile [setting] and taps [option].
  Future<void> choose(
    WidgetTester tester,
    String setting,
    String option,
  ) async {
    await tester.tap(find.text(setting));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(option),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the menu of the vehicle list opens Settings', (tester) async {
    await pumpApp(tester, FakeStore(), backup: fakes);
    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);
  });

  testWidgets('shows the stored values, System when absent', (tester) async {
    fakes.settings.values[SettingKey.theme] = 'dark';
    await pumpSettings(tester);

    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Language'),
        matching: find.text('System'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Theme'),
        matching: find.text('Dark'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'the language dialog names each language in its own language, and '
      'choosing Español switches the app at once', (tester) async {
    await pumpSettings(tester);
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    for (final name in ['System', 'Italiano', 'Español', 'English']) {
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(name),
        ),
        findsOneWidget,
      );
    }
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();

    expect(fakes.settings.values[SettingKey.language], 'es');
    expect(find.text('Ajustes'), findsOneWidget);
    expect(find.text('Idioma'), findsOneWidget);
    expect(find.text('Español'), findsOneWidget);
  });

  testWidgets('choosing Dark changes the theme mode at once', (tester) async {
    await pumpSettings(tester);
    MaterialApp app() => tester.widget(find.byType(MaterialApp));
    expect(app().themeMode, ThemeMode.system);

    await choose(tester, 'Theme', 'Dark');

    expect(fakes.settings.values[SettingKey.theme], 'dark');
    expect(app().themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text('Theme'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('Cancel keeps the current value', (tester) async {
    await pumpSettings(tester);
    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(fakes.settings.values, isEmpty);
  });

  group('units', () {
    /// The preset the segmented button shows as selected.
    Set<UnitPreset> selectedPreset(WidgetTester tester) => tester
        .widget<SegmentedButton<UnitPreset>>(
          find.byKey(const ValueKey('unit-preset')),
        )
        .selected;

    /// The subtitle of the tile [title].
    String subtitleOf(WidgetTester tester, String title) {
      final tile =
          tester.widget<ListTile>(find.widgetWithText(ListTile, title));
      return (tile.subtitle! as Text).data!;
    }

    /// Scrolls the section into view.
    Future<void> reveal(WidgetTester tester) async {
      await tester.scrollUntilVisible(find.text('Fuel consumption'), 200);
      // The reminders section below lets the scroll overshoot: bring the
      // presets back under the app bar.
      await tester.ensureVisible(find.byKey(const ValueKey('unit-preset')));
      await tester.pumpAndSettle();
    }

    testWidgets('International is selected by default, every unit SI',
        (tester) async {
      await pumpSettings(tester);
      await reveal(tester);

      expect(selectedPreset(tester), {UnitPreset.international});
      expect(subtitleOf(tester, 'Distance'), 'Kilometres (km)');
      expect(subtitleOf(tester, 'Volume'), 'Litres (L)');
      expect(subtitleOf(tester, 'Temperature'), 'Celsius (°C)');
      expect(subtitleOf(tester, 'Pressure'), 'Bar (bar)');
      expect(
        subtitleOf(tester, 'Fuel consumption'),
        'Litres per 100 km (L/100 km)',
      );
      expect(find.byKey(const ValueKey('unit-consumption-hint')), findsNothing);
    });

    testWidgets('changing one unit makes the preset Custom, and back again',
        (tester) async {
      await pumpSettings(tester);
      await reveal(tester);

      await choose(tester, 'Distance', 'Miles (mi)');
      expect(fakes.settings.values, {SettingKey.unitDistance: 'mi'});
      expect(selectedPreset(tester), {UnitPreset.custom});
      expect(subtitleOf(tester, 'Distance'), 'Miles (mi)');
      expect(subtitleOf(tester, 'Volume'), 'Litres (L)');

      await choose(tester, 'Distance', 'Kilometres (km)');
      expect(selectedPreset(tester), {UnitPreset.international});
    });

    testWidgets('a preset writes all five units at once', (tester) async {
      await pumpSettings(tester);
      await reveal(tester);

      await tester.tap(find.text('Imperial'));
      await tester.pumpAndSettle();
      expect(fakes.settings.values, {
        SettingKey.unitDistance: 'mi',
        SettingKey.unitVolume: 'gal_us',
        SettingKey.unitTemperature: 'f',
        SettingKey.unitPressure: 'psi',
        SettingKey.unitConsumption: 'mpg_us',
      });
      expect(selectedPreset(tester), {UnitPreset.imperial});
      expect(subtitleOf(tester, 'Volume'), 'US gallons (gal)');
      expect(
        subtitleOf(tester, 'Fuel consumption'),
        'Miles per US gallon (mpg)',
      );

      await tester.tap(find.text('International'));
      await tester.pumpAndSettle();
      expect(fakes.settings.values[SettingKey.unitDistance], 'km');
      expect(fakes.settings.values[SettingKey.unitConsumption], 'l_100km');
      expect(selectedPreset(tester), {UnitPreset.international});
    });

    /// Whether the Custom segment is enabled.
    bool customEnabled(WidgetTester tester) => tester
        .widget<SegmentedButton<UnitPreset>>(
          find.byKey(const ValueKey('unit-preset')),
        )
        .segments
        .singleWhere((s) => s.value == UnitPreset.custom)
        .enabled;

    testWidgets(
        'Custom shows as selected only while active, and tapping it '
        'changes nothing', (tester) async {
      fakes.settings.values[SettingKey.unitDistance] = 'mi';
      await pumpSettings(tester);
      await reveal(tester);
      expect(selectedPreset(tester), {UnitPreset.custom});
      expect(customEnabled(tester), isTrue);

      await tester.tap(find.text('Custom'));
      await tester.pumpAndSettle();
      expect(fakes.settings.values, {SettingKey.unitDistance: 'mi'});
      expect(selectedPreset(tester), {UnitPreset.custom});

      await tester.tap(find.text('International'));
      await tester.pumpAndSettle();
      expect(selectedPreset(tester), {UnitPreset.international});
      expect(customEnabled(tester), isFalse);
    });

    testWidgets('a volume that disagrees with the consumption unit only hints',
        (tester) async {
      await pumpSettings(tester);
      await reveal(tester);

      await choose(tester, 'Volume', 'US gallons (gal)');
      expect(fakes.settings.values, {SettingKey.unitVolume: 'gal_us'});
      expect(
        subtitleOf(tester, 'Fuel consumption'),
        'Litres per 100 km (L/100 km)',
      );
      expect(
        find.byKey(const ValueKey('unit-consumption-hint')),
        findsOneWidget,
      );

      await choose(tester, 'Fuel consumption', 'Miles per US gallon (mpg)');
      expect(find.byKey(const ValueKey('unit-consumption-hint')), findsNothing);
    });
  });

  group('reminders', () {
    testWidgets('the leads read 30 days and 1,000 km, and are stored',
        (tester) async {
      await pumpSettings(tester);
      final days = find.text('Warn 30 days before');
      await tester.scrollUntilVisible(days, 200);
      expect(find.text('Warn 1,000\u00A0km before'), findsOneWidget);

      await tester.tap(days);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('whole-number-field')),
        '15',
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(fakes.settings.values[SettingKey.reminderLeadDays], '15');
      expect(find.text('Warn 15 days before'), findsOneWidget);
    });
  });

  group('notifications', () {
    /// The switch, the time row and the row of the blocked state.
    final enabledSwitch = find.byKey(const ValueKey('notifications-enabled'));
    final timeRow = find.byKey(const ValueKey('notification-time'));
    final blockedRow = find.byKey(const ValueKey('notifications-blocked'));
    final testRow = find.byKey(const ValueKey('notification-test'));

    /// Pumps Settings on [store] and scrolls to the notification rows.
    Future<void> pumpNotifications(
      WidgetTester tester, [
      FakeStore? store,
    ]) async {
      await pumpApp(
        tester,
        store ?? FakeStore(),
        location: AppRoutes.settings,
        backup: fakes,
      );
      await tester.scrollUntilVisible(timeRow, 200);
      await tester.pumpAndSettle();
    }

    /// A store with one reminder due by date, far ahead: something to
    /// schedule.
    FakeStore storeWithReminder() {
      final store = FakeStore();
      final owner = store.addOwner('Mario');
      final vehicle = store.addVehicle('AB123CD', ownerId: owner.id);
      store.addReminder(
        Reminder(
          id: 'rem-tax',
          vehicleId: vehicle.id,
          kind: ReminderKind.roadTax,
          title: 'Road tax',
          dueDate: const CalendarDate(2099, 1, 1),
          createdAt: store.now,
          updatedAt: store.now,
        ),
      );
      return store;
    }

    testWidgets('on by default, at 09:00, with the help line', (tester) async {
      await pumpNotifications(tester);
      expect(tester.widget<SwitchListTile>(enabledSwitch).value, isTrue);
      expect(
        find.text(
          'Only reminders due by date notify; those due by distance are '
          'shown in the app.',
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: timeRow, matching: find.text('09:00')),
        findsOneWidget,
      );
      expect(tester.widget<ListTile>(timeRow).enabled, isTrue);
      expect(blockedRow, findsNothing);
    });

    testWidgets('off: stored, the time row disabled, nothing left pending',
        (tester) async {
      await pumpNotifications(tester, storeWithReminder());
      expect(fakes.notifications.pendingPlan, isNotEmpty);

      await tester.tap(enabledSwitch);
      await tester.pumpAndSettle();
      expect(fakes.settings.values[SettingKey.notificationsEnabled], 'false');
      expect(tester.widget<SwitchListTile>(enabledSwitch).value, isFalse);
      expect(tester.widget<ListTile>(timeRow).enabled, isFalse);
      expect(fakes.notifications.pendingPlan, isEmpty);

      // A disabled row opens nothing.
      await tester.tap(timeRow);
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsNothing);

      await tester.tap(enabledSwitch);
      await tester.pumpAndSettle();
      expect(fakes.settings.values[SettingKey.notificationsEnabled], 'true');
      expect(fakes.notifications.pendingPlan, isNotEmpty);
    });

    testWidgets('the time row shows the stored time and stores a new one',
        (tester) async {
      fakes.settings.values[SettingKey.notificationTime] = '07:05';
      await pumpNotifications(tester, storeWithReminder());
      expect(
        find.descendant(of: timeRow, matching: find.text('07:05')),
        findsOneWidget,
      );

      await tester.tap(timeRow);
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      // Typed rather than dialled: the keyboard entry of the picker.
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), '19');
      await tester.enterText(fields.at(1), '30');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(fakes.settings.values[SettingKey.notificationTime], '19:30');
      expect(
        find.descendant(of: timeRow, matching: find.text('19:30')),
        findsOneWidget,
      );
      // The pending notifications moved to the new time.
      expect(
        {for (final n in fakes.notifications.pendingPlan) n.time.code},
        {'19:30'},
      );
    });

    testWidgets('Cancel in the time picker keeps the time', (tester) async {
      await pumpNotifications(tester);
      await tester.tap(timeRow);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(
        fakes.settings.values.containsKey(SettingKey.notificationTime),
        isFalse,
      );
    });

    testWidgets(
        'blocked: said with icon and words, opens the phone\'s settings, '
        'and goes away once allowed there', (tester) async {
      fakes.notifications.granted = false;
      fakes.settings.values[SettingKey.notificationPermissionAsked] = 'true';
      await pumpNotifications(tester, storeWithReminder());

      expect(blockedRow, findsOneWidget);
      expect(find.text("Blocked in the phone's settings"), findsOneWidget);
      expect(
        find.descendant(
          of: blockedRow,
          matching: find.byIcon(Icons.notifications_off_outlined),
        ),
        findsOneWidget,
      );
      expect(fakes.notifications.pendingPlan, isEmpty);

      await tester.tap(blockedRow);
      await tester.pumpAndSettle();
      expect(fakes.notifications.settingsOpened, 1);
      // Never the system prompt again.
      expect(fakes.notifications.permissionRequests, 0);

      // Allowed in the phone's settings; the app comes back.
      fakes.notifications.granted = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(blockedRow, findsNothing);
      expect(fakes.notifications.pendingPlan, isNotEmpty);
    });

    testWidgets('not blocked while the switch is off or nothing was asked',
        (tester) async {
      fakes.notifications.granted = false;
      await pumpNotifications(tester);
      expect(blockedRow, findsNothing);

      fakes.settings.values[SettingKey.notificationPermissionAsked] = 'true';
      fakes.settings.values[SettingKey.notificationsEnabled] = 'false';
      await pumpNotifications(tester);
      expect(blockedRow, findsNothing);
    });

    testWidgets('the debug test notification says what it did', (tester) async {
      await pumpNotifications(tester);
      await tester.scrollUntilVisible(testRow, 200);
      await tester.tap(testRow);
      await tester.pumpAndSettle();
      expect(
        find.text('Nothing to test: no notification is pending'),
        findsOneWidget,
      );
      expect(fakes.notifications.tests, isEmpty);
    });

    testWidgets('the debug test notification schedules the first of the plan',
        (tester) async {
      await pumpNotifications(tester, storeWithReminder());
      await tester.scrollUntilVisible(testRow, 200);
      await tester.tap(testRow);
      await tester.pumpAndSettle();
      expect(
        find.text('Test notification in about one minute'),
        findsOneWidget,
      );
      expect(fakes.notifications.tests.single.title, 'Road tax');
    });
  });
}
