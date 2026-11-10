import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_history/app/router/app_routes.dart';
import 'package:vehicle_history/data/models/archive_reason.dart';
import 'package:vehicle_history/data/models/calendar_date.dart';
import 'package:vehicle_history/data/models/fuel_type.dart';
import 'package:vehicle_history/data/models/log_entry_type.dart';
import 'package:vehicle_history/data/models/refuel.dart';
import 'package:vehicle_history/data/models/vehicle_kind.dart';
import 'package:vehicle_history/features/vehicles/controllers/vehicle_tab_controller.dart';

import '../support/fake_repositories.dart';
import '../support/pump_app.dart';

/// Every screen must fit a 360 dp wide phone with very large system text,
/// in light and dark mode. A layout overflow fails the test.
void main() {
  late FakeStore store;
  late String ownerId;
  late String vehicleId;
  late String entryId;
  late String refuelId;

  setUp(() {
    store = FakeStore();
    ownerId = store
        .addOwner('Maria Antonietta', lastName: 'Fernández de la Fuente')
        .id;
    vehicleId = store
        .addVehicle(
          'AB123CD',
          ownerId: ownerId,
          km: 1234567,
          fuelType: FuelType.pluginHybrid,
          nickname: 'The family car for long trips',
          kind: VehicleKind.moped,
          make: 'Mercedes-Benz',
          makeSlug: 'mercedes-benz',
          model: 'Classe A 180 d Automatic Premium',
        )
        .id;
    entryId = store
        .addEntry(
          vehicleId,
          date: const CalendarDate(2026, 10, 19),
          type: LogEntryType.legalDue,
          km: 1234567,
          costCents: 99999999,
          description: 'Bollo auto pagato in tabaccheria con carta di credito, '
              'ricevuta conservata nel cassetto del cruscotto',
        )
        .id;
    store.addEntry(
      vehicleId,
      date: const CalendarDate(2026, 9, 1),
      type: LogEntryType.genericCheck,
    );
    // A refuel with the widest figures, for the status card's grid.
    refuelId = store
        .addEntry(
          vehicleId,
          date: const CalendarDate(2026, 9, 15),
          type: LogEntryType.refuel,
          km: 1234000,
          costCents: 99999999,
          refuel: const RefuelDetails(
            fuel: RefuelFuel.petrol,
            volume: 12345.678,
            missedPrevious: true,
          ),
        )
        .id;
    store.addReading(
      vehicleId,
      date: const CalendarDate(2026, 10, 1),
      km: 1299999,
    );
    // A vehicle in the Trash, with the longest names.
    final trashed = store.addVehicle(
      'ZZ999ZZ',
      ownerId: ownerId,
      kind: VehicleKind.van,
      make: 'Mercedes-Benz',
      model: 'Classe A 180 d Automatic Premium',
    );
    store.deletedVehicles.add(trashed.id);
    store.vehicleDeletedAt[trashed.id] = DateTime.now().toUtc();
    // An archived vehicle, with the longest archive line.
    final archived = store.addVehicle(
      'YY888YY',
      ownerId: ownerId,
      km: 1234567,
      fuelType: FuelType.pluginHybrid,
      nickname: 'The family car for long trips',
      make: 'Mercedes-Benz',
      model: 'Classe A 180 d Automatic Premium',
    );
    store.vehicles[archived.id] = archived.copyWith(
      archivedAt: const CalendarDate(2026, 9, 30),
      archiveReason: ArchiveReason.leaseEnded,
      archivedKm: 1234567.0,
    );
  });

  final locations = <String, String Function()>{
    'vehicle list': () => AppRoutes.vehicles,
    'archived list': () => AppRoutes.archivedVehicles,
    'vehicle detail': () => AppRoutes.vehicle(vehicleId),
    'mileage tab': () => AppRoutes.vehicle(vehicleId, tab: VehicleTab.mileage),
    'mileage form': () => AppRoutes.newMileageReading(vehicleId),
    'vehicle form': () => AppRoutes.newVehicle,
    'vehicle edit': () => AppRoutes.editVehicle(vehicleId),
    'entry form': () => AppRoutes.newEntry(vehicleId),
    'details tab': () => AppRoutes.vehicle(vehicleId, tab: VehicleTab.details),
    'entry detail': () => AppRoutes.entry(vehicleId, entryId),
    'refuel detail': () => AppRoutes.entry(vehicleId, refuelId),
    'entry edit': () => AppRoutes.editEntry(vehicleId, entryId),
    'refuel edit': () => AppRoutes.editEntry(vehicleId, refuelId),
    'owner list': () => AppRoutes.owners,
    'owner detail': () => AppRoutes.owner(ownerId),
    'owner form': () => AppRoutes.newOwner,
    'owner edit': () => AppRoutes.editOwner(ownerId),
    'trash': () => AppRoutes.trash,
    'backup': () => AppRoutes.backup,
    'settings': () => AppRoutes.settings,
  };

  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: location) in locations.entries) {
      testWidgets('$name fits 360 dp with 2x text (${brightness.name})',
          (tester) async {
        tester.view
          ..physicalSize = const Size(360, 720)
          ..devicePixelRatio = 1;
        tester.platformDispatcher
          ..textScaleFactorTestValue = 2
          ..platformBrightnessTestValue = brightness;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);

        await pumpApp(
          tester,
          store,
          location: location(),
          locale: const Locale('it'),
        );

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('make picker fits 360 dp with 2x text (${brightness.name})',
        (tester) async {
      tester.view
        ..physicalSize = const Size(360, 720)
        ..devicePixelRatio = 1;
      tester.platformDispatcher
        ..textScaleFactorTestValue = 2
        ..platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpApp(
        tester,
        store,
        location: AppRoutes.newVehicle,
        locale: const Locale('it'),
      );
      await tester.tap(find.byKey(const ValueKey('make-field')));
      await tester.pumpAndSettle();

      expect(find.text('Più diffuse'), findsOneWidget);
      expect(find.text('Altra marca…'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'filters, active chips and details tab fit 360 dp with 2x text '
        '(${brightness.name})', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 720)
        ..devicePixelRatio = 1;
      tester.platformDispatcher
        ..textScaleFactorTestValue = 2
        ..platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpApp(
        tester,
        store,
        location: AppRoutes.vehicle(vehicleId),
        locale: const Locale('it'),
      );
      await tester.tap(find.byTooltip('Filtra'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (final type in ['Manutenzione', 'Scadenza legale', 'Controllo']) {
        final chip = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(type),
        );
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pump();
      }
      await tester.enterText(find.byType(TextField), 'tabaccheria');
      await tester.ensureVisible(find.text('Applica'));
      await tester.tap(find.text('Applica'));
      await tester.pumpAndSettle();
      expect(find.text('Rimuovi filtri'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Scheda'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'the delete dialog fits 360 dp with 2x text '
        '(${brightness.name})', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 720)
        ..devicePixelRatio = 1;
      tester.platformDispatcher
        ..textScaleFactorTestValue = 2
        ..platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpApp(
        tester,
        store,
        location: AppRoutes.vehicle(vehicleId),
        locale: const Locale('it'),
      );
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sposta nel cestino'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
    });

    testWidgets(
        'the archive dialog fits 360 dp with 2x text (${brightness.name})',
        (tester) async {
      tester.view
        ..physicalSize = const Size(360, 720)
        ..devicePixelRatio = 1;
      tester.platformDispatcher
        ..textScaleFactorTestValue = 2
        ..platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpApp(
        tester,
        store,
        location: AppRoutes.vehicle(vehicleId),
        locale: const Locale('it'),
      );
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Archivia'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
    });

    testWidgets('Trash dialogs fit 360 dp with 2x text (${brightness.name})',
        (tester) async {
      tester.view
        ..physicalSize = const Size(360, 720)
        ..devicePixelRatio = 1;
      tester.platformDispatcher
        ..textScaleFactorTestValue = 2
        ..platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpApp(
        tester,
        store,
        location: AppRoutes.trash,
        locale: const Locale('it'),
      );
      for (final action in [
        find.text('Elimina definitivamente').first,
        find.byTooltip('Svuota cestino'),
      ]) {
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        await tester.tap(action);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Annulla'));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('Settings dialogs fit 360 dp with 2x text (${brightness.name})',
        (tester) async {
      tester.view
        ..physicalSize = const Size(360, 720)
        ..devicePixelRatio = 1;
      tester.platformDispatcher
        ..textScaleFactorTestValue = 2
        ..platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpApp(
        tester,
        store,
        location: AppRoutes.settings,
        locale: const Locale('it'),
      );
      for (final setting in ['Lingua', 'Tema']) {
        await tester.tap(find.text(setting));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
        // Every option is a tap target of at least 48 dp.
        for (final tile in tester.widgetList<RadioListTile<Object?>>(
          find.byWidgetPredicate((w) => w is RadioListTile),
        )) {
          expect(
            tester.getSize(find.byWidget(tile)).height,
            greaterThanOrEqualTo(48),
          );
        }
        await tester.tap(find.text('Annulla'));
        await tester.pumpAndSettle();
      }
    });
  }
}
