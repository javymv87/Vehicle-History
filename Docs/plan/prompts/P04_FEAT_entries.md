# FEAT_PROMPT_4 — Basic log entries: history, form, filters, undo (schema v3)

You are working on **Vehicle History** (`C:\Code\Vehicle-History`). Steps 1–3b are on `main`
(last: PR #11, `6563231`, schema v2). Roadmap to the first usable version:

| Step | Content |
| --- | --- |
| **4** | **Basic log entries**  ← this prompt |
| 5 | Odometer (`MileageReading`) |
| 6 | Export / import + fixed release signing key |

Work autonomously. Stop **only** at the points marked **STOP**.

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Code, identifiers, comments, commits, PR texts in **English**;
  `Docs/` in **Spanish**.
- Flutter / Dart through the pinned SDK (`.fvm/flutter_sdk/bin/…`). Never touch the global Flutter.
- All rules of `CLAUDE.md` apply, especially **Upgrade safety** (non-destructive migration,
  pre-upgrade copy, data-integrity test, schema-dump CI guard), audit log on every write, soft
  delete, UTC timestamps, calendar dates without timezone, **money as integer cents in euros**,
  no hard-coded user-facing strings (IT / ES / EN), `intl` formatting.
- No new dependencies.
- **Git and GitHub:** full cycle as in `CLAUDE.md`, with the **phone test session before the merge**.
  No AI attribution anywhere.
- **Phone safety (new rule):** install and run **only** on my phone, Xiaomi model `22101316G`.
  Check `adb devices -l` and the model before every install. If another device is listed or the
  model does not match → **STOP** and ask. Never connect to, install on, or run commands against
  any other device found on the network. Record this rule in `CLAUDE.md` §9.

---

## Scope

**In:** `LogEntry` table (schema **v3**), repository, the history list per vehicle, entry detail,
create / edit / delete with undo, filters (date range, types, text).

**Out (later steps, do not start):** reminders and notifications, images (`EntryImage`),
measurements (`Measurement`), refuelling extra fields (litres, price/litre), expense line items,
`MileageReading`, maintenance rules.

---

## Decisions already taken

### Data (`Docs/02` already describes `LogEntry`; these refine it)

| Topic | Decision |
| --- | --- |
| Table | `log_entries`: technical columns (`id`, `created_at`, `updated_at`, `deleted`), `vehicle_id` (FK → `vehicles.id`, `ON DELETE RESTRICT`), `entry_date` (`CalendarDate` as `TEXT yyyy-MM-dd`), `km` (int, nullable, `CHECK km >= 0`), `type` (text enum), `description` (text, nullable), `cost_cents` (int, nullable, `CHECK cost_cents >= 0`) |
| No reminder columns yet | The reminder fields (`Docs/02`) are added in the reminders step with their own migration. Storing a reminder that never notifies would mislead |
| Types (enum values) | `maintenance`, `repair`, `legalDue`, `refuel`, `expense`, `measuredCheck`, `genericCheck`, `note` (the 8 types of `Docs/02`) |
| `measuredCheck` hidden | Exists in the enum but is **not offered** in the form until the measurements step (it would be a check without its measurement) |
| Km required by type | **Required** for `maintenance`, `repair`, `refuel`, `genericCheck`; **optional** for `legalDue`, `expense`, `note`. Never fed into `MileageReading` (`Docs/02`) |
| Indexes | `(vehicle_id, entry_date)`; `(vehicle_id, type)` |
| Audit | Entries are audited like owners / vehicles (create / update / delete / restore). If `audit_log.entity_type` has a `CHECK` that does not accept a new value, the v3 migration recreates `audit_log` **copying every row** (Drift table-recreation, non-destructive) and the data-integrity test proves no audit row is lost |
| Deleted vehicle | Its entries stay as they are and are simply not visible (the vehicle is not reachable). Restoring the vehicle makes them visible again. No cascade |
| Undo on an entry | Restore; refused with a message if the vehicle has been deleted in the meantime |

### Screens (record in `Docs/03`, Spanish)

| # | Decision |
| --- | --- |
| U1 | **Opening a vehicle shows its history first.** The vehicle page has two tabs: **Historial** (default) and **Ficha** (the existing detail). A compact header always shows kind icon, make + model, plate, current km |
| U2 | **FAB on the vehicle page = "Nueva entrada"** (the shell FAB stays for the lists) |
| U3 | **Quick form, few taps** (`Docs/01` guiding principle). Order: type (chips with icon, one tap), date (**default today**, Material date picker), km, cost, description. Save button always reachable |
| U4 | **Km helper:** the km field shows a one-tap chip "Usar km actual (123.456)" with the vehicle's current odometer. Never prefilled silently |
| U5 | **Cost:** euros typed with the locale decimal separator (`,` in IT / ES, `.` in EN), at most 2 decimals, stored as cents; shown with `intl` currency format |
| U6 | **List row** (`Docs/03`): type icon + label, date, km (if any), first line of the description, cost (if any). Newest first (`entry_date` desc, then `created_at` desc). Grouped by month with a small header ("Octubre 2026") |
| U7 | **Detail:** all fields; edit and delete (confirmation + snackbar with Undo) |
| U8 | **Filters:** a filter button opens a bottom sheet with date range, type multi-select (chips) and text. Active filters appear as chips above the list, each removable, plus **"Quitar filtros"**. Text search: case- and accent-insensitive, substring, on the description (reuse `search_text.dart`). Filters combine (AND). Empty result shows "Ninguna entrada con estos filtros" + reset |
| U9 | **Empty history:** short text + the FAB |
| U10 | **Validation:** type required; date required; km integer ≥ 0 and required for the types listed above; cost ≥ 0 with at most 2 decimals |

---

## Pass 0 — Branch and baseline

`main` up to date and clean → `git switch -c feature/log-entries`. Identity, attribution setting,
pinned SDK checked. Baseline gates green.

## Pass 1 — Read and plan

`CLAUDE.md`, `Docs/01`–`04`, `07`, `lib/data/`, `lib/features/`, `test/`. Check `audit_log`'s
current constraints. Short plan, continue.

## Pass 2 — Schema v3

`log_entries` table, `schemaVersion` 3, `make-migrations`, v3 dump, generated steps / tests.
Migration v2 → v3 only **creates** the table (plus the `audit_log` recreation **only** if needed).
**Data-integrity test v2 → v3** with realistic v2 rows (owners, vehicles of several kinds with and
without make / model, soft-deleted rows, audit rows): everything intact after migration, foreign
keys valid. Keep the v1 → v2 test green (the chain v1 → v3 must also pass).

## Pass 3 — Data layer

`LogEntry` domain model, `LogEntryType` enum, DAO, `LogEntryRepository` (interface + Drift):
`watchByVehicle(vehicleId, filter)`, `getById`, `create`, `update`, `delete`, `restore`. The filter
is a small immutable value (date range, set of types, text). Typed errors (`EntityNotFoundException`,
vehicle deleted on restore, …). Every write in one transaction with its audit row. Km-required rule
enforced in the repository too, not only in the form.

## Pass 4 — UI

U1–U10. `lib/features/log_entries/` (`ui/`, `controllers/`, `widgets/`). Routes:
`/vehicles/:id` (tabs), `/vehicles/:id/entries/new`, `/vehicles/:id/entries/:entryId`,
`/vehicles/:id/entries/:entryId/edit`. Strings in the three ARB files (type labels too). Material 3,
≥ 48 dp, large text, dark mode, 360 dp width, long lists scroll smoothly (lazy list).

## Pass 5 — Tests and gates

- Unit (depth here): repository CRUD + filters (each filter alone and combined, accents in text,
  date range inclusive on both ends, types multi), km-required rule per type, cost cents
  conversion (`12,5` → 1250, `12.50` in EN, rejects 3 decimals and negatives), ordering, audit rows,
  restore refused when vehicle deleted, entries of a deleted vehicle hidden, restored with it.
- Widget (sparingly): quick create flow (type → km chip → cost → save → appears under the right
  month), filters sheet → chips → "Quitar filtros", delete + Undo, edit.
- Migration tests from Pass 2.
- Gates as in CI + clean-tree CI simulation. (Windows CRLF false positive on `make-migrations`:
  verify content; CI is the judge.)

## Pass 6 — Documentation

- `Docs/02` (Spanish): the refinements of the data table above.
- `Docs/03` (Spanish): U1–U10.
- `CLAUDE.md`: phone safety rule (§9); anything new in conventions.
- `README.md` "Status" + `Docs/00` "Estado": step 4 done, next step 5.

## Pass 7 — Commit, push, PR, CI (no merge yet)

One commit, e.g. `feat: add basic log entries with history, filters and undo`. Push, PR, CI green.
**Do not merge yet.**

## Pass 8 — Phone test session (before the merge)

Install over the existing app **without uninstalling** (real v2 → v3 upgrade on my test data),
**only on the Xiaomi `22101316G`**, logs open, screenshots when useful. Ask me to check, in
Spanish:
1. All my vehicles and owners are still there after the update.
2. Open a vehicle → Historial tab → create entries of several types, using the "Usar km actual"
   chip; a `legalDue` without km; a cost with comma.
3. Month grouping and order; open, edit, delete + Undo.
4. Filters: by type, by date range, by text with and without accents; remove one chip;
   "Quitar filtros".
5. Dark mode, phone language IT / EN, large text.

Fix, reinstall (always without uninstalling), repeat until I say OK. Then CI green →
`gh pr merge --squash --delete-branch` (no `Co-authored-by`) → `git switch main && git pull` → show
the merge commit.

---

## Final report

In Spanish:
1. Migration v2 → v3: what changed, whether `audit_log` had to be recreated, what the
   data-integrity test covers, result of the real upgrade on the phone.
2. Files created / modified, grouped by pass.
3. Decisions you took on your own and why.
4. Gates and CI result.
5. Issues from the phone test and fixes.
6. PR link and merge commit hash.
