# FEAT_PROMPT_5b — Trash: deleted vehicles, restore, permanent delete, 30-day cleanup (schema v5)

You are working on **Vehicle History** (`C:\Code\Vehicle-History`). Steps 1–5 are on `main`
(last: PR #13, `3ff7334`, schema v4). Roadmap to the first usable version:

| Step | Content |
| --- | --- |
| **5b** | **Trash**  ← this prompt |
| 6 | Export / import + fixed release signing key |

Work autonomously. Stop **only** at the points marked **STOP**.

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Code, identifiers, comments, commits, PR texts in **English**;
  `Docs/` in **Spanish**.
- Flutter / Dart through the pinned SDK (`.fvm/flutter_sdk/bin/…`). Never touch the global Flutter.
- All rules of `CLAUDE.md` apply, especially **Upgrade safety** (non-destructive migration,
  pre-upgrade copy, data-integrity test, schema-dump CI guard), audit log on every write, UTC
  timestamps, no hard-coded user-facing strings (IT / ES / EN), `intl` formatting.
- No new dependencies.
- **Git and GitHub:** full cycle as in `CLAUDE.md`, with the **phone test session before the merge**.
  No AI attribution anywhere.
- **Phone safety** (`CLAUDE.md` §9): only the Xiaomi `22101316G`, always `-t <id>`, model checked
  before every install. Another device or a mismatch → **STOP** and ask.

---

## Scope

**In:** `deleted_at` on every soft-deletable table (schema **v5**), confirmation dialog with
what will be lost when deleting a vehicle, a **Papelera** screen (restore, permanent delete,
empty), owner-delete rule, automatic physical cleanup after 30 days at app start.

**Out (do not start):** export / import, backup, reminders, images, measurements, maintenance
rules, Trash for single entries / readings / owners (they keep Undo only).

---

## Decisions already taken

### Data

| Topic | Decision |
| --- | --- |
| `deleted_at` | New nullable `TEXT` ISO-8601 UTC column on `owners`, `vehicles`, `log_entries`, `mileage_readings`. `NULL` when live. **Migration v4 → v5** adds the columns and backfills `deleted_at = updated_at` for every row with `deleted = 1`. Nothing else changes. Keep `deleted` (the backup design in `Docs/05` relies on it) |
| Soft delete | Every existing `delete` sets `deleted = 1` and `deleted_at = now`; every `restore` clears both. Undo snackbars stay as they are |
| **Trash contents** | The Trash shows **soft-deleted vehicles** only. A vehicle in the Trash carries its entries and readings with it (they are not flagged; they are simply hidden with it, as today) |
| Restore from Trash | Same `restore` as the Undo of the vehicle: refused with a message if the plate was taken by a live vehicle or the owner is no longer live. Everything of the vehicle is visible again |
| **Permanent delete** (one vehicle, or "Vaciar papelera") | Physical `DELETE` of the vehicle row **and every one of its `log_entries` and `mileage_readings` rows, whatever their own flags**, in one transaction, readings and entries first (FKs are `RESTRICT`). Irreversible, no Undo. One audit row per vehicle, operation `purge` (check the `operation` converter / any `CHECK`; if `audit_log` must be recreated, copy every row and prove it in the data-integrity test). No audit rows for the child rows |
| **30-day cleanup** | At app start, after the database is open and migrated, in one transaction: (1) vehicles with `deleted = 1` and `deleted_at` older than **30 days** → permanent delete as above; (2) `log_entries` and `mileage_readings` with `deleted = 1` and `deleted_at` older than 30 days whose vehicle is live → physical delete; (3) `owners` with `deleted = 1` and `deleted_at` older than 30 days and **no vehicle row** (live or not) referencing them → physical delete. Audit `purge` rows for vehicles and owners only. Any failure → log, roll back, the app still starts. Never runs more than once per app start |
| Owner delete rule | Deleting an owner is refused also when it has vehicles **in the Trash** (`deleted = 1`), with a typed error and the message "Tiene vehículos en la papelera: restáuralos o vacía la papelera" |
| Audit rows | Audit rows referencing purged entities stay (no FK). The audit log remains append-only |

### Screens (record in `Docs/03`, Spanish)

| # | Decision |
| --- | --- |
| U16 | **Delete-vehicle confirmation** replaces the current one: title with the vehicle name and plate, body "Se borrarán el vehículo, sus N entradas y sus M lecturas de km. Podrás recuperarlo desde la papelera durante 30 días." (counts of **live** entries and readings, plural forms in ARB). Confirm → existing Undo snackbar |
| U17 | **Papelera screen**, route `/trash`, reached from the overflow menu of the vehicles list ("Papelera", with the count when > 0). Each row: kind icon, make + model, plate, owner, "Borrado el 3 oct 2026", "Se eliminará en 27 días", counts of entries and readings. Actions per row: **Restaurar**, **Eliminar definitivamente** (confirmation dialog, destructive style). App bar action **Vaciar papelera** (confirmation with the number of vehicles). Empty state: "La papelera está vacía" |
| U18 | After **Restaurar**, snackbar "Vehículo restaurado" and the vehicle is back in the list. A refused restore shows the existing plate / owner messages |
| U19 | Material 3, ≥ 48 dp, dark mode, large text, 360 dp width; destructive actions use the error colour |

---

## Pass 0 — Branch and baseline

`main` up to date and clean → `git switch -c feature/trash`. Identity, attribution setting,
pinned SDK, phone-safety rule checked. Baseline gates green.

## Pass 1 — Read and plan

`CLAUDE.md`, `Docs/02`, `03`, `05`, `lib/data/`, `lib/features/vehicles/`, `lib/features/owners/`,
app start-up code (where the database is opened), `test/`. Check the `audit_log` `operation`
converter and constraints. Short plan, continue.

## Pass 2 — Schema v5

`deleted_at` columns, `schemaVersion` 5, `make-migrations`, v5 dump, generated steps / tests.
**Data-integrity test v4 → v5** with realistic v4 rows (owners incl. one deleted, vehicles incl.
one deleted, entries incl. one deleted, readings incl. one deleted, audit rows): everything
intact, `deleted_at` equals `updated_at` on deleted rows and is `NULL` on live rows, foreign keys
valid. Chains v1 → v5, v2 → v5, v3 → v5 pass.

## Pass 3 — Data layer

`deleted_at` on delete / restore in all four repositories. Vehicle repository:
`watchTrashed()` (with counts), `purge(id)`, `purgeAllTrashed()`. Owner rule. A `CleanupService`
(or similar) with `runStartupCleanup(now)` taking the clock as a parameter so tests can move it.
Wire it into app start-up.

## Pass 4 — UI

U16–U19. `lib/features/trash/{pages,widgets,controllers}`. Routes in `app_routes.dart` /
`app_router.dart`. Strings in the three ARB files (plurals included).

## Pass 5 — Tests and gates

- Unit (depth here): `deleted_at` set / cleared; trashed list and counts; restore from Trash
  (ok, plate taken, owner deleted); purge removes vehicle + all its children and nothing else,
  audit `purge` row, audit rows of the vehicle preserved; purge-all; owner delete refused with
  trashed vehicles; cleanup with a fake clock: exactly 30 days vs. 29 days 23 h, live-vehicle
  entries and readings older than 30 days deleted, children of a trashed-but-recent vehicle kept,
  owner purged only with no referencing vehicle rows, cleanup failure leaves the database
  unchanged, idempotent on a second run.
- Widget (sparingly): delete → dialog with counts → Undo; Papelera: restore; permanent delete
  with confirmation; empty state.
- Migration tests from Pass 2.
- Gates as in CI + clean-tree CI simulation.

## Pass 6 — Documentation

- `Docs/02` (Spanish): `deleted_at`, physical delete and when it happens.
- `Docs/05` (Spanish): a short section "Papelera y limpieza": what is physical, what is logical,
  the 30 days, and the note that the backup file carries the Trash inside it.
- `Docs/03` (Spanish): U16–U19.
- `CLAUDE.md`: schema v5 conventions, the cleanup at start-up, the `purge` operation.
- `README.md` "Status" + `Docs/00` "Estado": step 5b done, next step 6.

## Pass 7 — Commit, push, PR, CI (no merge yet)

One commit, e.g. `feat: add trash for deleted vehicles with restore, purge and 30-day cleanup`.
Push, PR, CI green. **Do not merge yet.**

## Pass 8 — Phone test session (before the merge)

Install over the existing app **without uninstalling** (real v4 → v5 upgrade on my data),
**only on the Xiaomi `22101316G`**, logs open. **Never delete my Fiat Punto during this test.**
Ask me to check, in Spanish:
1. Vehicles, owners, entries and readings are still there after the update.
2. Create a throw-away vehicle with two entries and one extra km reading. Delete it → dialog with
   the right counts → Undo → it is back with everything.
3. Delete it again, let the snackbar expire → Papelera from the menu shows it with its counts and
   "Se eliminará en 30 días". Try to delete its owner (if it is the only owner, create one for
   the test) → refused with the message. Restaurar → back with entries and readings.
4. Delete it once more → Papelera → Eliminar definitivamente → confirmation → gone; the Punto is
   untouched. Create and delete another one → Vaciar papelera.
5. Dark mode, phone language IT / EN, large text.

Fix, reinstall (always without uninstalling), repeat until I say OK. Then CI green →
`gh pr merge --squash --delete-branch` (no `Co-authored-by`) → `git switch main && git pull` → show
the merge commit.

---

## Final report

In Spanish:
1. Migration v4 → v5: what changed, backfill of `deleted_at`, whether `audit_log` had to be
   recreated, what the data-integrity test covers, result of the real upgrade on the phone.
2. Files created / modified, grouped by pass.
3. Decisions you took on your own and why.
4. Gates and CI result.
5. Issues from the phone test and fixes.
6. PR link and merge commit hash.

Step 6 (export / import + signing key) does not start until I ask for it.
