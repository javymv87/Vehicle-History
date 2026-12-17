# FEAT_PROMPT_5 — Odometer readings (`MileageReading`, schema v4)

You are working on **Vehicle History** (`C:\Code\Vehicle-History`). Steps 1–4 are on `main`
(last: PR #12, `4efc04c`, schema v3). Roadmap to the first usable version:

| Step | Content |
| --- | --- |
| **5** | **Odometer readings**  ← this prompt |
| 5b | Trash (deleted vehicles, restore, permanent delete, 30-day cleanup) — separate PR, later |
| 6 | Export / import + fixed release signing key |

Work autonomously. Stop **only** at the points marked **STOP**.

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Code, identifiers, comments, commits, PR texts in **English**;
  `Docs/` in **Spanish**.
- Flutter / Dart through the pinned SDK (`.fvm/flutter_sdk/bin/…`). Never touch the global Flutter.
- All rules of `CLAUDE.md` apply, especially **Upgrade safety** (non-destructive migration,
  pre-upgrade copy, data-integrity test, schema-dump CI guard), audit log on every write, soft
  delete, UTC timestamps, calendar dates without timezone, no hard-coded user-facing strings
  (IT / ES / EN), `intl` formatting.
- No new dependencies.
- **Git and GitHub:** full cycle as in `CLAUDE.md`, with the **phone test session before the merge**.
  No AI attribution anywhere.
- **Phone safety** (`CLAUDE.md` §9): install and run **only** on the Xiaomi `22101316G`, always
  `-t <id>`, model checked before every install. Another device or a mismatch → **STOP** and ask.

---

## Scope

**In:** `mileage_readings` table (schema **v4**) with one initial reading per vehicle, repository,
**Kilometraje** tab on the vehicle page, "Actualizar km" form, delete-last with undo, the
"update odometer?" offer from the entry form, two small rules in the entry form (future dates,
past entry with km above the current odometer), `.gitattributes`.

**Out (do not start):** Trash (step 5b), km-vs-time chart (reports step), export / import,
reminders, images, measurements, refuelling extra fields, maintenance rules.

---

## Decisions already taken

### Data (`Docs/02` and `Docs/04` describe `MileageReading`; these refine it)

| Topic | Decision |
| --- | --- |
| Table | `mileage_readings`: technical columns (`id`, `created_at`, `updated_at`, `deleted`), `vehicle_id` (FK → `vehicles.id`, `ON DELETE RESTRICT`), `reading_date` (`CalendarDate` as `TEXT yyyy-MM-dd`), `km` (int, `CHECK km >= 0`). No note field. Index `(vehicle_id, reading_date)` |
| Last reading | The live reading with the greatest `(reading_date, created_at)`. "Previous" readings are ordered the same way |
| **Initial reading** | Every vehicle always has at least one live reading. **Migration v3 → v4** inserts one reading per existing vehicle (**including soft-deleted vehicles**, so a future restore stays coherent): `km` = `vehicles.current_odometer_km`, `reading_date` = calendar date of `vehicles.created_at`. **Creating a vehicle** inserts its initial reading (today, the km typed in the form) in the same transaction. The initial reading is the **oldest live reading** of the vehicle; no flag column |
| `current_odometer_km` | Stays on `vehicles` as a cache: **always equal to the km of the last live reading**. Every reading write (create, delete, restore, edit) updates it in the same transaction. The vehicle form still cannot change it |
| New reading rules | `reading_date` ≤ today and ≥ `reading_date` of the last reading; `km` ≥ km of the last reading (equal allowed). Violations → typed `InvalidFieldException`s with distinct reasons, enforced in the repository, not only in the form |
| Big jump | `km` > last km + **50 000** is **not** rejected by the repository. The form asks for confirmation ("¿Seguro? Son X km más que la última lectura") before saving |
| Delete | Only the **last** reading, and **never the initial one** (a vehicle with one live reading has nothing deletable). Soft delete; `current_odometer_km` falls back to the new last reading. Typed errors: not last, is initial |
| Undo (restore) | Restores the deleted reading **only if** it would again be the last one (no live reading with a greater `(reading_date, created_at)` was added meanwhile) and the vehicle is live. Otherwise refused with a message ("Ya hay una lectura más reciente") |
| Edit | **Only when the vehicle has exactly one live reading** (the initial one): km and date can be corrected, date ≤ today. Any other reading is not editable (delete and re-enter) |
| Audit | `entity_type` = `mileageReading`; operations create / update / delete / restore, like entries. No `audit_log` change expected (no `CHECK` on `entity_type`) |
| Deleted vehicle | Its readings stay as they are and are not visible. No cascade (the Trash of step 5b builds on this) |
| Entry km stays separate | `log_entries.km` never writes a reading by itself (`Docs/02`, `Docs/04`). The only bridge is the explicit offer below |

### Entry form rules (changes to step 4)

| # | Decision |
| --- | --- |
| E1 | **Future dates** are allowed **only** for `legalDue`, `expense` and `note`. For `maintenance`, `repair`, `refuel`, `genericCheck` (and `measuredCheck`) the date must be ≤ today. Form **and** repository. Existing rows are not touched (no migration) |
| E2 | **Past entry with km above the current odometer** (entry date < last reading date and km > `current_odometer_km`): the odometer never goes backwards, so this is almost surely a typo → confirmation dialog ("Este km es mayor que el cuentakilómetros actual (X). ¿Guardar igualmente?"), **not** a block |
| E3 | **Offer to update the odometer.** After saving an entry (create **or** edit) when **all three** hold: km > `current_odometer_km`; entry date ≤ today; entry date ≥ last reading date → show a snackbar on the history page, ~8 s, "¿Actualizar el cuentakilómetros a 123.456 km?" with action **"Actualizar"**. Tapping it creates a reading with the entry's date and km (big-jump confirmation applies). Nothing happens otherwise; the entry is already saved either way |

### Screens (record in `Docs/03`, Spanish)

| # | Decision |
| --- | --- |
| U11 | Vehicle page tabs become **Historial** (default), **Kilometraje**, **Ficha**. The compact header keeps showing the current km (from `current_odometer_km`) |
| U12 | **Kilometraje tab:** list newest first; each row shows date, km (formatted with `intl`), and the difference with the previous reading ("+1.250 km"); the oldest row shows "Lectura inicial" instead of a difference. Lazy list |
| U13 | **FAB on the Kilometraje tab = "Actualizar km"** (on Historial it stays "Nueva entrada"). Route `/vehicles/:id/mileage/new`. Form: km (required, integer, hint with the last reading "Última: 123.456 km el 3 oct 2026"), date (default today, Material date picker limited to [last reading date, today]). Validation messages for km below last reading and date out of range; big-jump confirmation dialog |
| U14 | **Row actions** via tap → small bottom sheet: the last reading (when it is not the initial one) offers **"Borrar"** (confirmation + snackbar with Undo); the sole initial reading offers **"Corregir"** (same form, prefilled). Other rows show the reading and a short explanation that only the last one can be deleted |
| U15 | Opening the vehicle page with a `tab` query parameter (`?tab=mileage`) selects that tab, so the "Actualizar" action and future deep links can land on it |

### Repository hygiene

| # | Decision |
| --- | --- |
| G1 | Add `.gitattributes`: `* text=auto eol=lf`, Windows scripts (`*.bat`, `*.cmd`, `*.ps1`) `eol=crlf`, binaries (`*.png`, `*.jpg`, `*.jpeg`, `*.gif`, `*.webp`, `*.ico`, `*.jar`, `*.keystore`, `*.jks`, `*.ttf`, `*.otf`) `binary`. Run `git add --renormalize .`; if that changes files, commit them **separately** as `chore: normalize line endings` before the feature commit and list them in the report |

---

## Pass 0 — Branch and baseline

`main` up to date and clean → `git switch -c feature/mileage-readings`. Identity, attribution
setting, pinned SDK, phone-safety rule checked. Baseline gates green. Then **G1**.

## Pass 1 — Read and plan

`CLAUDE.md`, `Docs/02`–`04`, `lib/data/`, `lib/features/entries/`, `lib/features/vehicles/`,
`test/`. Check how the vehicle page builds its tabs and FAB, and how `create` of the vehicle
repository is wired, since both change. Short plan, continue.

## Pass 2 — Schema v4

`mileage_readings` table, `schemaVersion` 4, `make-migrations`, v4 dump, generated steps / tests.
Migration v3 → v4 **creates** the table and **inserts the initial readings** (one per vehicle row,
deleted or not) inside the migration transaction. **Data-integrity test v3 → v4** with realistic
v3 rows (owners, vehicles of several kinds incl. one soft-deleted, log entries of several types
incl. one soft-deleted, audit rows): everything intact, every vehicle has exactly one reading whose
km equals its `current_odometer_km`, foreign keys valid. Keep v1 → v2 and v2 → v3 green; the chain
v1 → v4 must pass.

## Pass 3 — Data layer

`MileageReading` model, DAO, `MileageReadingRepository` (interface + Drift):
`watchByVehicle(vehicleId)`, `getLast(vehicleId)`, `create`, `updateInitial`, `deleteLast`,
`restore`. Vehicle repository: `create` inserts the initial reading. Every write in one
transaction with its audit row and the `current_odometer_km` update. Entry repository: **E1**.

## Pass 4 — UI

U11–U15, E2, E3. `lib/features/mileage/{pages,widgets,controllers}` (as `CLAUDE.md` §4).
Routes in `app_routes.dart` / `app_router.dart`. Strings in the three ARB files. Material 3,
≥ 48 dp, large text, dark mode, 360 dp width.

## Pass 5 — Tests and gates

- Unit (depth here): initial reading on vehicle create; `current_odometer_km` invariant after every
  write; date and km rules (below last km, equal km, date before last, future date, same day);
  big jump **accepted** by the repository; delete-last ok, delete-not-last refused, delete-initial
  refused; restore ok vs. refused when a newer reading exists or the vehicle is deleted;
  `updateInitial` allowed with one reading, refused with two; audit rows; readings of a deleted
  vehicle hidden; E1 per type; E3 condition evaluation (pure function, all three cases).
- Widget (sparingly): update km → row appears and header km changes; delete + Undo; entry with
  higher km → snackbar → "Actualizar" → reading created; maintenance with future date rejected.
- Migration tests from Pass 2.
- Gates as in CI + clean-tree CI simulation (with `.gitattributes` the CRLF noise should be gone;
  CI is the judge).

## Pass 6 — Documentation

- `Docs/02` (Spanish): `mileage_readings` as it exists in v4 (initial reading, cache rule).
- `Docs/04` (Spanish), section "Kilometraje": initial reading, the 50 000 km threshold, edit only
  for the sole reading, the explicit offer from entries, future dates per type.
- `Docs/03` (Spanish): U11–U15, E1–E3.
- `CLAUDE.md`: schema v4 conventions, new routes, `.gitattributes` note.
- `README.md` "Status" + `Docs/00` "Estado": step 5 done, next 5b (Trash) then 6.

## Pass 7 — Commit, push, PR, CI (no merge yet)

One feature commit (plus the optional line-endings commit from G1), e.g.
`feat: add odometer readings with history, undo and update from entries`. Push, PR, CI green.
**Do not merge yet.**

## Pass 8 — Phone test session (before the merge)

Install over the existing app **without uninstalling** (real v3 → v4 upgrade on my data),
**only on the Xiaomi `22101316G`**, logs open. Ask me to check, in Spanish:
1. Vehicles, owners and entries are still there. The Fiat Punto's Kilometraje tab shows one
   "Lectura inicial" with its current km, and the header km is unchanged.
2. Actualizar km: a normal value; a lower value (blocked); a value +60 000 (confirmation, cancel);
   a date before the last reading (blocked).
3. Delete the last reading + Undo; try to delete the initial one (not offered).
4. Create an entry with km above the current odometer → snackbar → "Actualizar" → the reading
   appears and the header km updates. Create one without tapping it → nothing changes.
5. A past entry with km above the current odometer → warning, save anyway. A maintenance with a
   future date → rejected; a `legalDue` with a future date → accepted.
6. Dark mode, phone language IT / EN, large text.

Fix, reinstall (always without uninstalling), repeat until I say OK. Then CI green →
`gh pr merge --squash --delete-branch` (no `Co-authored-by`) → `git switch main && git pull` → show
the merge commit.

---

## Final report

In Spanish:
1. Migration v3 → v4: what changed, how the initial readings were inserted, what the
   data-integrity test covers, result of the real upgrade on the phone.
2. Files created / modified, grouped by pass; files touched by the line-endings normalization.
3. Decisions you took on your own and why.
4. Gates and CI result.
5. Issues from the phone test and fixes.
6. PR link and merge commit hash.

Step 5b (Trash) does not start until I ask for it.
