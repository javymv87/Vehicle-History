# FEAT_PROMPT_11 — Units of measurement (settings, SI storage, single formatter)

You are working on **Vehicle History** (`C:\Code\Vehicle-History`, or `C:\WORK\Code\Vehicle-History` on the personal PC — detect which one you are in). Steps 1–10 are on `main` (last: step 10, vehicle archive, schema v8, version `0.10.0+12`). Updated roadmap:

| Step | Content |
| --- | --- |
| **11** | **Units of measurement** ← this prompt |
| 12 | Fuel consumption (full-tank chain) + km statistics between odometer readings |
| 13a | Reminders inside the app (table, list, states, mark-as-done) |
| 13b | Local notifications (`flutter_local_notifications`, deep links) |
| 14+ | Measurements, maintenance catalogue, PDF report |

Work autonomously. Stop **only** at the points marked **STOP**.

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Code, identifiers, comments, commits, PR texts in **English**; `Docs/` in **Spanish**; `CLAUDE.md` and `README.md` in **English**.
- Flutter / Dart through the pinned SDK (FVM, `.fvm/flutter_sdk/bin/…`). Never touch the global Flutter.
- All rules of `CLAUDE.md` apply, especially **Upgrade safety** (non-destructive migration, pre-upgrade copy, data-integrity test, schema-dump CI guard), audit log on every write, soft delete, UTC timestamps, calendar dates without timezone (`CalendarDateConverter`), no hard-coded user-facing strings (IT / ES / EN via ARB), `intl` formatting.
- **No new dependencies.** Everything here is done with `intl` and plain Dart.
- Commits: Conventional Commits, imperative, English, **no** `Co-Authored-By`, **no** "Generated with Claude Code" anywhere (commits, PR body, code). Squash-merge to `main` when CI is green.
- Version bump: `0.11.0+13`. Branch: `feature/units`.

---

## Goal

Add a global **units** setting so that every distance, volume, temperature, pressure and fuel-consumption figure in the app is **entered and displayed** in the unit the user chose, while the **database keeps storing SI values** (km, litres, °C, bar). Changing the setting never touches stored data.

---

## Fixed decisions (do not reopen)

### D1 — Storage is SI, always
- Distance in **km**, volume in **litres**, temperature in **°C**, pressure in **bar**.
- The database, the repositories, the domain rules and the backup package **do not know units exist**. Conversion happens only at the UI boundary: when parsing user input and when formatting output.
- Currency stays **EUR, fixed** (already decided). Showing "€/gal" when volume is in gallons is correct and expected.

### D2 — Precision
Round-trip must be exact from the user's point of view: typing `100 mi` must display `100 mi` after save (not `100.04`).
- Distance columns used for odometer readings and entry km must hold decimals (`REAL` in SQLite / `double` in Dart), **or** integers in metres. Pass 0 inspects what exists today and proposes the minimal change (see STOP 0).
- Volume (step 12) will be stored with 3 decimals; nothing to do now except making sure the formatter supports it.
- Display rounding: distance 0 decimals by default (1 for small values if needed), volume 2, temperature 1, pressure 1 (bar) / 0 (psi), consumption 1.

### D3 — Settings keys (table `settings`, no migration for these)
Five keys, string values:

| Key | Values | Default |
| --- | --- | --- |
| `unit_distance` | `km`, `mi` | `km` |
| `unit_volume` | `l`, `gal_us`, `gal_uk` | `l` |
| `unit_temperature` | `c`, `f` | `c` |
| `unit_pressure` | `bar`, `psi` | `bar` |
| `unit_consumption` | `l_100km`, `km_l`, `mpg_us`, `mpg_uk` | `l_100km` |

Missing key ⇒ default. No "preset" key is stored.

### D4 — Presets are derived, never stored
- **Internacional** = `km`, `l`, `c`, `bar`, `l_100km`.
- **Imperial** = `mi`, `gal_us`, `f`, `psi`, `mpg_us`.
- **Personalizado** = anything else.
- The settings screen computes which preset is active from the five keys every time it opens. Tapping a preset writes all five keys. Changing one magnitude writes only that key; the preset label updates to Personalizado automatically, and back to Internacional/Imperial if the values happen to match again.
- `gal_uk` and `mpg_uk` appear only in the per-magnitude pickers, never in a preset.
- Changing `unit_volume` does **not** change `unit_consumption`. If they are now inconsistent (e.g. gallons + L/100 km) show a soft hint under the consumption picker, nothing more.

### D5 — One formatter, no hand-written units
- Create a single service (`UnitFormatter` or equivalent, injected via Riverpod) exposing, for each magnitude: `format(valueSI) → String` with symbol, `formatValue(valueSI) → String` without symbol, `symbol()`, `parse(String userInput) → double SI`, and `toDisplay(valueSI) / toSI(valueDisplay)`.
- Conversion factors: 1 mi = 1.609344 km; 1 gal US = 3.785411784 L; 1 gal UK = 4.54609 L; °F = °C × 9/5 + 32; 1 bar = 14.503773773 psi. Consumption formulas derived from these (mpg US uses gal US, mpg UK uses gal UK).
- **Rule to enforce in code review of your own diff:** after this step, no screen, widget, dialog or PDF string may concatenate `km`, `L`, `°C`, `bar` or any other unit symbol by hand. Grep for them before shipping. Symbols live only in the formatter (as localised ARB strings where the symbol differs by language — it mostly does not, but keep the door open).
- Number formatting through `intl` (`NumberFormat`) with the app locale, as everywhere else.

### D6 — Everything is affected, nothing is exempt
- Odometer readings (Kilometraje tab, initial reading, archive closing reading), km fields in every entry, "Update odometer to X?" dialog, the "jump > 50 000 km" confirmation, the archived-vehicle banner, vehicle header, lists, any existing summary.
- Domain rules keep comparing in SI. Thresholds shown to the user are converted and **rounded to a friendly number**: the 50 000 km rule displays as "30 000 mi" when imperial (comparison stays 50 000 km internally). Put the friendly display thresholds in one place next to the formatter, not scattered.
- Input fields show the active symbol as suffix and parse through the formatter. Validation messages show converted values.
- Temperature and pressure have no screens yet (step 14); only the setting, the formatter and tests exist for them now. Consumption likewise (step 12).

### D7 — Settings UI
- New section **Unidades** in the existing Settings screen, below language and theme: a segmented control / radio group Internacional · Imperial · Personalizado (Personalizado is display-only, cannot be tapped), then five dropdowns, one per magnitude, each showing the current value with its symbol. Changes apply immediately, no Save button, same pattern as language/theme.
- ARB strings for every label and symbol group (IT / ES / EN).

### D8 — Backup / Drive
- Nothing changes in the package or the manifest: values are SI. Settings keys travel in the DB as they already do. Two phones with different unit settings see identical data.

---

## Passes

### Pass 0 — Inspect and plan (then STOP)
1. Read `CLAUDE.md`, `Docs/06` (settings / i18n) and the Drift schema. List every column that stores distance (odometer readings, entry km, archive closing km, anything else) with its current SQL type.
2. List every place in `lib/` where a unit symbol (`km`, `L`, `°C`, `bar`, `l/100`, …) is hard-coded or where a number is formatted without going through a shared helper.
3. Decide and **propose** the D2 change:
   - If distance columns are already `REAL`/`double`: no schema change, schema stays v8.
   - If they are `INTEGER`: propose schema **v9** converting them to `REAL` (values copied as-is, km stay km), with the usual non-destructive migration, pre-upgrade copy and integrity test. Storing metres as integer is the alternative; say which one you recommend and why in two lines.
4. Report in Spanish: the two lists, the D2 proposal, the file layout you intend (formatter location, provider, tests), and any string in `Docs/` or `CLAUDE.md` that needs updating.

**STOP 0** — wait for my answer before touching code.

### Pass 1 — Formatter and settings
- Implement the formatter service and its Riverpod provider reading the five keys (reactive: changing a key re-renders everything).
- Unit tests for the formatter: every magnitude, both directions, round-trip exactness for representative values (`100 mi`, `12.5 gal US`, `35 psi`, `-5 °F`, `7.2 l/100km` ↔ `32.7 mpg US`), locale-aware parsing (comma vs dot).
- Settings keys with defaults, repository methods, audit log entries on change (code `settings` or the existing one).

### Pass 2 — Schema (only if STOP 0 decided v9)
- Migration v8 → v9, integrity test with a v8 fixture DB containing odometer readings and entries with km, schema-dump guard update, `CLAUDE.md` schema section update.
- Export/import: confirm a v8 package imports into v9 (already covered by "older schema is migrated"); add that case to the import tests.

### Pass 3 — Settings UI
- Implement D7. Preset derivation logic unit-tested (all five match ⇒ preset; one differs ⇒ Personalizado; back again ⇒ preset).

### Pass 4 — Sweep the app
- Replace every hard-coded symbol and every unconverted number found in Pass 0 with the formatter. Input fields: suffix + parse. Dialogs and validations: converted and friendly-rounded thresholds (D6).
- Run `flutter analyze`, all tests, and a final grep for stray symbols. Nothing hand-written may remain.

### Pass 5 — Docs
- `Docs/06` (Spanish): new section "Unidades" describing D1–D7 for users and the rule "la base de datos no conoce unidades".
- `Docs/00` "Estado" and `README.md` "Status": step 11 done, next 12 (fuel consumption + km stats), then 13a/13b reminders.
- `CLAUDE.md`: add the permanent rule "All physical quantities are stored in SI (km, L, °C, bar). Units are a UI concern handled exclusively by the unit formatter; never concatenate unit symbols by hand." Schema version line if v9.

### Pass 6 — Phone test (then STOP)
Build in debug with the project signing key, install over the current `0.10.0+12` on my phone (upgrade path, never uninstall), then give me a short checklist in Spanish and watch the logs while I test:
1. App opens, existing vehicles and odometer readings show the same km as before.
2. Settings → Unidades: Internacional is selected by default.
3. Change distance to millas → preset becomes Personalizado, odometer and entry km show miles, nothing else changes.
4. Add an odometer reading typing `100` miles over the last one → saved, list shows exactly what I typed, in miles.
5. Tap Internacional → everything back to km, the new reading shows the equivalent km with decimals hidden.
6. Tap Imperial → all five change; tap Internacional → all back.
7. "Update odometer?" dialog from an entry shows the converted value; the big-jump confirmation shows "30 000 mi" when imperial.
8. Export a package and import it back → values unchanged.
9. Drive: one automatic upload after the changes, no divergence.

**STOP 6** — wait for my "OK" (or the list of problems) before shipping.

### Pass 7 — Ship
- Fix whatever came out of the test, re-run analyze + tests.
- Commit(s), push `feature/units`, open the PR with a short English description (what, schema version, how tested), wait for CI, squash-merge, delete the branch. No AI attribution anywhere.
- Final report in Spanish: PR number, version, schema version, what was swept, anything deferred to step 12.
