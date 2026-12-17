# FEAT_PROMPT_3b — Vehicle kind (incl. motorcycles), make / model catalogue, year, version, nationality picker (schema v2)

You are working on **Vehicle History** (`C:\Code\Vehicle-History`). Steps 1–3 are on `main`
(PRs #7–#10). This is a short step **3b** before step 4 (log entries). It contains the **first real
schema migration (v1 → v2)**.

Work autonomously. Stop **only** at the points marked **STOP**.

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Code, identifiers, comments, commits, PR texts in **English**;
  `Docs/` in **Spanish**.
- Flutter / Dart through the pinned SDK (`.fvm/flutter_sdk/bin/…`), real exit codes. Never touch the
  global Flutter.
- All rules of `CLAUDE.md` apply, especially **Upgrade safety**: no destructive migration, the
  pre-upgrade copy, the data-integrity test, the schema-dump CI guard. No hard-coded user-facing
  strings (IT / ES / EN).
- Dependencies: none, except **at most one** package for country names if Pass 4 justifies it.
- **Git and GitHub:** full cycle as in `CLAUDE.md`, with the **phone test session before the merge**.
  No AI attribution anywhere.

---

## Decisions already taken

### Vehicle catalogue source

- **VehiclesDB** (`github.com/vehiclesdb/vehiclesdb`), licence **CC BY 4.0**. Makes and models
  reconciled from official registers. Use kinds **`car`, `van`, `motorcycle` and `moped`**
  (scooters are very common in Italy). Trucks and buses are out.
- **Pinned release**, never `@latest`: pick the most recent release tag that is **at least two weeks
  old** and record it.
- **Bundled offline**: a Dart script in `tool/` (e.g. `tool/build_vehicle_catalog.dart`) downloads
  that pinned release's `dist/vehicles.json` (or `catalog/<kind>/…`), and writes a compact asset
  `assets/catalog/vehicle_catalog.json`: **per kind**, makes → models, each with `slug` and `name`, models sorted
  by popularity when available, then alphabetically. The asset is **committed**, so builds are
  offline and reproducible. Refreshing the catalogue = run the script with a new pinned tag. The app
  never goes online for this.
- **Attribution (required by CC BY):** commit the upstream `ATTRIBUTION.md` and the CC BY 4.0
  notice next to the asset, register it with `LicenseRegistry.addLicense`, and add a small
  **"About"** entry (app bar overflow menu on the home shell) that opens `showAboutDialog` → licences
  page. Credit line: *"Vehicle data by VehiclesDB (CC BY 4.0), built from official public
  registers."*
- **Spot-check** after building the asset: cars Fiat Punto, Fiat Panda, Toyota Yaris, Volkswagen
  Golf, Renault Clio, Dacia Sandero, Lancia Ypsilon; vans Fiat Ducato, Fiat Doblò; motorcycles /
  mopeds Honda SH, Piaggio Vespa, Piaggio Liberty, Yamaha MT-07, Ducati Monster must be present. If a common Italian model is missing,
  report it (custom entry covers it anyway); do not patch the asset by hand.

### Vehicle fields (schema v2)

| Field | Column | Storage | In the form |
| --- | --- | --- | --- |
| **Kind** | `kind` (text, **NOT NULL DEFAULT `'car'`**) | `car` / `van` / `motorcycle` / `moped`; existing v1 rows become `car` (non-destructive default) | **Required, first field**: segmented choice with icon + label; filters the make / model catalogue |
| Make | `make` (text) + `make_slug` (text, nullable) | `make` = display name always stored; `make_slug` = catalogue id, `null` for a custom make | **Required** |
| Model | `model` (text) + `model_slug` (text, nullable) | same pattern | **Required** |
| Year | `model_year` (int, nullable) | `CHECK (model_year BETWEEN 1886 AND 2100)` | Optional; form limits it to ≤ current year + 1 |
| Version / trim | `version` (text, nullable) | free text; covers engine **and** *allestimento* (e.g. "1.2 69 CV Lounge") | Optional |
| Nickname | existing | unchanged | Kept, **optional, moved to the end** of the form |

- `kind` has a default; the other new columns are **nullable in the database** (existing v1 rows have no make/model) — the
  form makes make and model required on create **and** on edit. Vehicles without make/model still
  open and show the plate; editing them asks for make and model.
- Storing the name as text is the source of truth for display: a future catalogue rename never
  changes what the user saw. The slug is only for matching the catalogue.

### Pickers (record in `Docs/03`)

- **Kind first:** changing the kind clears make and model (catalogue lists differ per kind).
- **Make:** searchable full-screen picker of the makes **of the chosen kind**. Search is case- and accent-insensitive and matches
  anywhere in the name. Most popular makes first, then alphabetical. Last option, always visible:
  **"Otra marca…"** → free text.
- **Model:** after choosing a catalogue make, a searchable picker of **that make's models**, with
  **"Otro modelo…"** always visible → free text. With a custom make, model is free text directly.
  Changing the make clears the model.
- **Nationality (owner):** searchable picker of all ISO 3166-1 countries with names in the **phone's
  language** (IT / ES / EN), plus **"Otra…"** → free text. Stored as the **alpha-2 code** (`IT`,
  `CU`, …) or, for "Otra…", as the typed text. **No schema change** (same text column): when
  displaying, a value that is a known code shows the localized country name, anything else is shown
  as typed (this keeps the free-text test data readable).
- Pattern for all three: **the list helps, it never blocks** — a custom value is always possible.

### List row

Kind icon, make + model as the main line (e.g. "Fiat Punto"), plate as secondary, then nickname if any, owner,
km. A vehicle without make/model shows the plate as the main line.

---

## Pass 0 — Branch and baseline

`main` up to date and clean → `git switch -c feature/vehicle-kind-and-catalog`. Identity, attribution
setting and pinned SDK checked. Baseline gates green.

## Pass 1 — Read and plan

`CLAUDE.md` (Upgrade safety, Riverpod / routing conventions), `Docs/02`, `03`, `05`, `07`,
`lib/data/`, `lib/features/vehicles/`, `lib/features/owners/`, `test/drift/`. VehiclesDB `SCHEMA.md`,
`ATTRIBUTION.md` and its releases. Short plan, continue.

## Pass 2 — Catalogue asset

The `tool/` script, the pinned release, the generated asset, attribution files, `pubspec.yaml`
assets entry, the spot-check. A small `VehicleCatalog` service (`lib/data/catalog/`) that loads the
asset once and offers search (pure Dart, unit-tested; loading isolated so tests use a fixture).
Report the asset size; if it exceeds ~3 MB, propose a slimmer projection before going on.

## Pass 3 — Schema v2 (first real migration)

1. Add the columns to `vehicles`, bump `schemaVersion` to **2**, run `make-migrations`, commit the v2
   dump and the generated step / test files.
2. The v1 → v2 step only **adds nullable columns** (non-destructive).
3. **Fill in the data-integrity test template** prepared in step 2: realistic v1 rows (owners,
   vehicles with all v1 fields, audit rows, a soft-deleted vehicle, an owner with a birth date) →
   migrate → every row and every v1 value intact, `kind` = `car`, the other new columns `null`, foreign keys valid, audit
   untouched.
4. Test that the **pre-upgrade copy** is created on a real v1 → v2 upgrade.
5. Domain models, DAOs, repositories updated; `create` / `update` accept the new fields; the
   `CHECK` on `model_year` tested.

## Pass 4 — Country names

Choose the smallest reliable way to get ISO 3166-1 alpha-2 codes with names in IT / ES / EN,
offline: either bundled data from **Unicode CLDR** (Unicode licence; attribution like above) or
**one** well-maintained package with those languages (≥ 2 weeks old release, compatible with
Flutter 3.44.8 / `meta` 1.18.0). Prefer bundled data if it is simple. Report the choice and why.

## Pass 5 — UI

Make, model, year, version fields and pickers in the vehicle form; nickname at the end; list row and
detail updated; nationality picker in the owner form and localized display in owner detail;
"About" entry. All strings in the three ARB files. Material 3, ≥ 48 dp targets, large text, dark
mode, 360 dp width.

## Pass 6 — Tests and gates

- Unit: catalogue filtered by kind; catalogue search (accents, case, substring, popularity order), custom make / model flows in
  the controller, country code ↔ name display incl. free-text fallback.
- Widget: make → model → save; "Otra marca…" → free text; "Otro modelo…"; changing make clears
  model; editing a v1 vehicle without make asks for it; nationality search ("cub" → Cuba in ES).
- Migration tests from Pass 3.
- Gates as in CI + clean-tree CI simulation (including the schema-dump guard). Note: on Windows,
  `make-migrations` can report a false CRLF difference (`core.autocrlf`); verify content, CI is the
  judge.

## Pass 7 — Documentation

- `Docs/01` (Spanish): state that the app manages cars, vans, motorcycles and mopeds.
- `Docs/04` (Spanish): one paragraph — motorcycles and mopeds have **their own path**: the future
  maintenance catalogue marks each maintenance type with the vehicle kinds it applies to (e.g. chain
  and valve clearance for motorcycles; brakes per axle stay valid as front / rear). Not implemented
  in this step.
- `Docs/02` (Spanish): new vehicle fields (including `kind`) and storage rule (name + optional catalogue id), nickname
  optional, nationality stored as ISO code or free text.
- `Docs/03` (Spanish): the pickers and the "the list helps, never blocks" rule.
- `CLAUDE.md`: catalogue pipeline (pinned VehiclesDB release, `tool/` script, committed asset,
  attribution, how to refresh) and the country-names source.
- `README.md`: credits section for VehiclesDB (and CLDR if used). "Status" and `Docs/00` "Estado":
  step 3b done, next step 4.

## Pass 8 — Commit, push, PR, CI (no merge yet)

One commit, e.g. `feat: add vehicle kind, make and model catalogue, year, version and country picker`.
Push, PR (template filled), CI green. **Do not merge yet.**

## Pass 9 — Phone test session (before the merge)

As in `CLAUDE.md` §9: install the debug build **over the existing app without uninstalling**
(this is the real v1 → v2 upgrade test on my test data), keep logs open, screenshots when useful.

Ask me to check, in Spanish:
1. My existing test vehicles and owners are all still there after the update.
2. Create a vehicle: Coche → Fiat → Punto → year → version; then a Moto (e.g. Honda → SH); then
   one with "Otra marca…"; check that changing the kind clears make and model.
3. Edit an old vehicle without make: it asks for make and model.
4. Owner nationality search in Spanish and after switching the phone to Italian.
5. About → licences shows the VehiclesDB credit.

Fix, reinstall (always without uninstalling), repeat until I say OK. Then wait for CI green,
`gh pr merge --squash --delete-branch` (no `Co-authored-by`), `git switch main && git pull`, show the
merge commit.

---

## Final report

In Spanish:
1. VehiclesDB release pinned, asset size, spot-check result (missing models, if any).
2. Country-names choice and why.
3. Migration v1 → v2: what the data-integrity test covers; result of the real upgrade on the phone.
4. Files created / modified, grouped by pass.
5. Decisions you took on your own and why.
6. Gates and CI result.
7. Issues from the phone test and fixes.
8. PR link and merge commit hash.
