---
paths:
  - "lib/data/**"
  - "lib/features/vehicles/**"
  - "lib/features/owners/**"
  - "lib/features/entries/**"
  - "lib/features/mileage/**"
  - "lib/features/reports/**"
  - "lib/features/maintenance/**"
  - "test/**"
---

Covers how history entries, refuels, consumption, odometer readings,
archived vehicles and make / model are implemented; moved from the old
`CLAUDE.md` §2 ("Drift and schema migrations").

# Entries, refuels, odometer, archive

- **History entries** (`log_entries`) are one table for every type. The
  km-required rule per type lives in `LogEntryType.requiresKm` and is
  enforced by the repository as well as the form. Filters: date range and
  types in SQL (indexes `(vehicle_id, entry_date)`, `(vehicle_id, type)`),
  text in Dart through `LogEntryFilter.matchesText` / `foldForSearch`, since
  SQLite ignores neither accents nor non-ASCII case. `LogEntryFilter.matches`
  is the reference both paths are tested against. `LogEntryRepository` has
  `watchByVehicle` and its one-shot twin `getByVehicle`.
- **Refuels** (`Docs/02_data_model.md`, "Repostaje";
  `Docs/04_maintenance_logic.md`, "Repostajes y consumos"). Four nullable
  columns of `log_entries`, added by `ALTER TABLE … ADD COLUMN`: `volume`
  (`REAL`, `NULL CHECK (volume >= 0)`, litres or **kg for CNG**, rounded to
  3 decimals by the repository), `full_tank`, `missed_previous` (booleans)
  and `fuel` (`RefuelFuel` codes `petrol`, `diesel`, `lpg`, `cng`, `other`
  through `RefuelFuelConverter`). In the model they are one
  `LogEntry.refuel` (`RefuelDetails`, `lib/data/models/refuel.dart`), `null`
  for every other type and for an electric vehicle's refuels; the insert
  companion leaves the four columns out when it is `null`. The vehicle's
  `FuelType` decides the fuels (`FuelTypeRefuels`: `refuelFuels`,
  `primaryRefuelFuel`, `hasFuelChoice`); `DriftLogEntryRepository` resolves
  them inside the transaction (`vehicleFuelTypeOf`, next to
  `vehicleStateOf`), defaults a refuel without fields to the primary fuel
  and a full tank, refuses a foreign fuel or a negative volume, and clears
  the fields when the type changes. `VehicleRepository.update` refuses a fuel
  type that does not allow the fuel of a live refuel
  (`VehicleFuelTypeConflictException` → `ActionError.fuelTypeConflict`,
  whose `ActionFailure.count` the message names). The v9 → v10 step fills
  every existing refuel (deleted ones too) with its vehicle's primary fuel,
  `full_tank = 1`, `missed_previous = 0` (`AppDatabase.fillExistingRefuels`,
  plain SQL, no audit row, `updated_at` untouched so the data stamp does not
  move). The price per unit and the consumption are never stored.
- **Consumption** (`lib/data/models/fuel_consumption.dart`, pure Dart):
  `FuelChain.build` / `FuelChain.allOf` derive the full-tank chain of each
  fuel on every read (`fuelChainsProvider`, `features/reports/`); a node is
  a full tank with a volume; `FuelSegment` has its `SegmentProblem` (missed
  refuel, missing volume or km, no distance, no volume) and the suspicious
  flag (≥ 3 computable segments, > 40 % from the chain's average);
  `ChainSummary` averages total over total; `RefuelRole` says what one
  refuel is (closes a segment, first full tank, partial, …). The reports'
  filter and figures are in `report_filter.dart`: `DateRangeFilter` /
  `KmRangeFilter` (a segment belongs only when its opening **and** closing
  refuel fall inside), `ConsumptionReport` (coverage: X = the valid
  segments, Y = the filter's real extent, `uncoveredKm` = Y − X),
  `FuelSpendReport`, `DistanceReport`. The refuel form's amount / volume /
  price link is `RefuelTriangle` (`features/entries/controllers/`), pure and
  unit-tested; the soft checks are `RefuelChecks`.
- **Future dates** of entries: only `legalDue`, `expense` and `note`
  (`LogEntryType.allowsFutureDate`); work types must be dated today or
  earlier, in the form and the repository. "Today" is
  `CalendarDate.localDayOf` of the injected UTC clock (`localToday`), the
  one explicit timestamp → day conversion.
- **Odometer readings** (`mileage_readings`) are independent of the
  entries: an entry's km never writes a reading by itself; the only bridge
  is the explicit "Update" offer after saving an entry
  (`shouldOfferOdometerUpdate`). Every vehicle has at least one live
  reading, its initial one (the oldest, no flag column): inserted by
  `DriftVehicleRepository.create` in the same transaction, and for existing
  vehicles, deleted ones included, by the v3 → v4 migration
  (`AppDatabase.insertInitialReadings`, no audit row). The last reading is
  the greatest `(reading_date, created_at)`. `vehicles.current_odometer_km`
  is a cache always equal to the last live reading's km: every reading
  write (`create`, `updateInitial`, `deleteLast`, `restore`) updates it in
  the same transaction, without touching the vehicle's `updated_at`. Rules
  (`MileageReadingRepository`): a new reading is on or after the last day,
  never after today, with km ≥ the last; only the last reading is
  deletable, never the initial one; Undo only while it would again be the
  last; correcting only while it is the sole reading. Refusals are
  `InvalidFieldException` reasons or `MileageReadingRuleException`. A jump
  above `bigOdometerJumpKm` (50 000) is accepted by the repository and
  confirmed by the UI (`odometer_checks.dart`). The entry form warns, never
  blocks, when an entry has more km than the first reading of a later day
  (`laterReadingBelowEntryKm`).
- **Archived vehicles** (`Docs/02_data_model.md`, "Archivo de
  vehículos"): `vehicles.archived_at` (a **`CalendarDate`**, `yyyy-MM-dd`,
  never an instant), `archive_reason` (`ArchiveReason` codes through
  `ArchiveReasonConverter`), `archive_note`, `archived_km`
  (`NULL CHECK (archived_km >= 0)`), all `NULL` while active. *Active* =
  `deleted = 0 AND archived_at IS NULL`: the one expression
  `VehiclesDao.isActive`, behind `watchActive` (the main list) and, negated
  over live rows, `watchArchived`; the reminders of Home reuse it. `getById` /
  `watchById` / `watchByOwner` return archived vehicles too.
  `VehicleRepository.archive` runs in one transaction: with a km it first
  calls `MileageReadingRepository.create` (a nested drift transaction, so
  the reading rules refuse the whole archive), then writes the four columns
  and the `archive` audit row; `reactivate` clears them (`reactivate` row)
  and leaves every reading alone. **Read-only guard:** the entry, reading,
  attachment and reminder repositories check `vehicleStateOf`
  (`lib/data/db/vehicle_state.dart`, one shared query; `targetStateOf` for
  attachment targets) before every write and throw
  `VehicleArchivedException` (`ActionError.vehicleArchived`); only
  `delete`, `restore`, `reactivate`, the Trash purge, the startup cleanup
  and the import bypass it (they never go through those writes). UI:
  `vehicleReadOnlyProvider` / `attachmentTargetReadOnlyProvider` hide every
  add / edit / delete affordance; the vehicle page's overflow menu holds
  Archive or Reactivate plus Move to Trash; the archived list is
  `/vehicles/archived` (declared before `/:id`); the forms refuse an
  archived vehicle reached by deep link.
- **Make and model** are stored as the display name (always) plus an
  optional catalogue slug (`make_slug`, `model_slug`; `null` when typed by
  hand). The name is the source of truth for display; the slug only matches
  the catalogue.
