---
paths:
  - "assets/**"
  - "tool/build_*.dart"
  - "lib/data/catalog/**"
  - "lib/app/data_licenses.dart"
  - "test/support/catalog_fixtures.dart"
  - "test/**/*catalog*"
  - "test/**/*countr*"
---

Covers the two bundled read-only data sets (vehicle catalogue, country
names) and how to refresh them; moved from the old `CLAUDE.md` §2
("Bundled reference data").

# Bundled reference data

Two read-only data sets ship as committed assets, built by scripts in `tool/`
and never fetched at runtime. Each script pins its source release; refreshing
means running it with a newer tag that is **at least two weeks old**, then
updating the pin in the script, the spot-check test and this file.

- **Vehicle catalogue** — `assets/catalog/vehicle_catalog.json`, from
  [VehiclesDB](https://github.com/vehiclesdb/vehiclesdb) release
  **`v2026.09.1`** (CC BY 4.0), built by
  `fvm dart run tool/build_vehicle_catalog.dart [tag]`. Kinds `car`, `van`,
  `motorcycle`, `moped`; per make: `slug`, `name`, a popularity score, and
  models as `[slug, name, globalDecile?]`. `VehicleCatalog`
  (`lib/data/catalog/`) does the ordering (20 most popular makes, then
  alphabetical; models by decile, then alphabetical) and the case- and
  accent-insensitive search. The script also writes `ATTRIBUTION.md` and
  `LICENSE.md` next to the asset; CC BY requires the visible credit, which
  is in About (`showAppAboutDialog`) and on the licence page
  (`registerDataLicenses`, `lib/app/data_licenses.dart`). Never edit the
  asset by hand: a missing model is covered by "Other model…".
- **Country names** — `assets/countries/country_names.json`, from
  [Unicode CLDR](https://github.com/unicode-org/cldr-json) release
  **`48.2.3`** (Unicode License v3), built by
  `fvm dart run tool/build_country_names.dart [tag]`: the 249 ISO 3166-1
  alpha-2 codes with names in `en`, `es`, `it`. Read through `CountryNames`.
  The owner's nationality is stored as the code, or as typed text through
  "Other…".

Tests use small fixtures (`test/support/catalog_fixtures.dart`) through
`vehicleCatalogProvider` / `countryNamesProvider` overrides; only the
spot-check tests read the real assets.
