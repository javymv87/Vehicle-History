---
paths:
  - "lib/**"
  - "test/**"
---

Covers physical quantities and how units of measurement are implemented
(SI storage, `UnitFormatter`, distance fields); moved from the old
`CLAUDE.md` §11 ("Physical quantities") and §2 ("Units of measurement").

# Physical quantities and units

All physical quantities are stored in SI: distances in **km**, volumes in
**litres**, masses in **kg** (CNG refuels, whose `volume` column holds kg),
temperatures in **°C**, pressures in **bar**, fuel consumption in
**L/100 km** (kg/100 km for CNG). The database, the repositories, the domain rules and the
backup package never see any other unit. Units are a UI concern handled
exclusively by the unit formatter (`UnitFormatter`, below): user input is
parsed through it and every displayed value
is formatted through it, in the units chosen in Settings. **Never
concatenate a unit symbol by hand** in a screen, widget, dialog, ARB string
or report: symbols come from the formatter, and a grep for stray `km`,
`L`, `°C`, `bar`, `mpg` in `lib/` is part of reviewing any UI change.

## Units of measurement

`Docs/06_settings_and_i18n.md`, "Unidades de medida".

- The four distance columns
  (`mileage_readings.km`, `log_entries.km`, `vehicles.current_odometer_km`,
  `vehicles.archived_km`) are `REAL` / `double`, so a value typed
  in miles is stored as its exact km; the v8 → v9 step recreates the three
  tables with `TableMigration` and copies every row as it is.
- The five
  units are `UnitPreferences` (`lib/data/models/units.dart`: the unit enums
  with their codes and conversion factors, the derived `UnitPreset`, and
  the friendly display thresholds such as `friendlyBigOdometerJump`, the
  only place such thresholds live).
- `UnitFormatter`
  (`lib/shared/utils/unit_formatter.dart`) builds one `QuantityFormatter`
  per quantity (`format` with symbol, `formatValue`, `symbol`, `parse` to
  SI with either decimal separator, `inputText` for an edit field,
  `toDisplay` / `toSI`); symbols are ARB strings. Widgets get it through
  `unitFormatterOf(context, ref)` in `build` (it watches the kept
  `unitPreferencesProvider`, next to the language and theme providers) and
  `readUnitFormatter` in callbacks and `didChangeDependencies`. It
  also has `mass` (kg, fixed, CNG only), `gasConsumption` (kg/100 km
  or km/kg after the shape of the consumption setting; mpg falls back to
  km/kg), `fuelQuantity` / `fuelConsumption` per `RefuelFuel`,
  `formatUnitPrice` / `unitPriceSymbol` / `unitPriceToSI` (€/L, €/gal, €/kg)
  and `formatCostPerDistance` (€/100 km, or €/mi in miles); a price per unit
  is parsed by `tryParseUnitPrice` (`money.dart`, up to 3 decimals: a rate,
  never stored, so the integer-cents rule is untouched).
- Distance
  fields accept whole numbers in the chosen unit, show the symbol as
  `suffixText` and parse with `sameAs:` the reading they are compared
  against, so re-typing a shown value never falls below it by rounding.
  Domain rules compare in km; dialogs show converted values and the
  friendly threshold (`bigOdometerJumpThreshold`).
- Settings: the
  `UnitsSection` of the Settings page (preset segments, one radio-dialog
  tile per quantity, the volume / consumption mismatch hint).
