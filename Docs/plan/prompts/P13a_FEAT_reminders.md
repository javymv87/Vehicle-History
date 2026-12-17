# FEAT PROMPT — Step 13a: in-app reminders (schema v11, `0.13.0+15`)

You are Claude Code working in the `Vehicle-History` repository
(`C:\Code\Vehicle-History` or `C:\WORK\Code\Vehicle-History`). Read
`CLAUDE.md` and every file under `Docs/` **before** touching anything. Talk to
the owner in **Spanish**; code, comments, commits and PR text in **English**;
`Docs/` in **Spanish**.

This prompt is organised in **passes**. Each pass ends at a **STOP**: show
the result, list the files touched, and wait. Never start the next pass on
your own. Every decision below is **locked**; anything not covered here is
an open question → stop and ask (CLAUDE.md §3 rule 5). Do not invent
product behaviour.

Branch `feature/reminders`, version `0.13.0+15` (`pubspec.yaml` and
`appVersion`), schema **v11**. One PR, squash-merged after the phone test.
Step 13b (local notifications, `flutter_local_notifications`, deep links)
is **out of scope**: do not add the dependency, do not schedule anything.

---

## 0. What a reminder is in this app

A **reminder** (`reminders` table) is the per-vehicle maintenance or legal
criterion the owner wants to be warned about. It implements, now, what
`Docs/02_data_model.md` and `Docs/04_maintenance_logic.md` describe as
`MaintenanceRule` ("Criterio configurado por vehículo") plus the one-shot
legal / document deadlines, with one deliberate simplification: the
**catalogue** of types is a fixed Dart enum (`ReminderKind`, §2) instead of
the user-editable `MaintenanceType` table, which stays "previsto" for a
later step. The reminder fields that `Docs/02` planned **on the entry**
("Recordatorio opcional… previsto para el paso 13a") are **not** added to
`log_entries`: a reminder is its own row, optionally linked to the entry
that last closed it.

Two layers, never merged:

- **Reference criterion** (`ref_*`): what the manufacturer's manual says
  (or what the owner typed). Written by the owner in the form, or by the
  AI-loading procedure of §7.
- **Applied criterion** (`applied_*`, behind `override_active`): what the
  app actually uses when the owner has **consciously overridden** the
  reference, with a mandatory reason. The reference is never lost and is
  always shown next to the applied one.

Plus a **snooze** (postpone this occurrence only, with a reason) and an
append-only **change history** (`reminder_changes`) so the owner can see
*why* every criterion decision was taken.

Status is **never stored**: computed on every read from the anchor, the
applied criterion, the snooze, the lead and the vehicle's
`current_odometer_km` (§3).

---

## 1. Data model (schema v11)

Follow CLAUDE.md "Upgrade safety" to the letter: bump `schemaVersion` to 11,
`make-migrations`, step in `app_database.steps.dart`, dump under
`drift_schemas/`, data-integrity test, never destructive. The v10 → v11 step
only **creates** the two tables and their indexes; it touches nothing else
and writes no audit row.

### 1.1 `reminders`

`TechnicalColumns` mixin (`id` UUID v4 text PK, `created_at`, `updated_at`
UTC ISO-8601 text, `deleted`, `deleted_at`) plus:

| Column | Type | Rule |
| --- | --- | --- |
| `vehicle_id` | TEXT NOT NULL | FK `vehicles.id` `ON DELETE RESTRICT` |
| `kind` | TEXT NOT NULL | `ReminderKind` code through `ReminderKindConverter` |
| `title` | TEXT NOT NULL | shown everywhere; the form prefills it with the kind's localised name |
| `note` | TEXT NULL | free text (severe-use intervals, what the manual says, …) |
| `source` | TEXT NOT NULL | `ReminderSource`: `manual` (typed in the app) / `generated` (written by the loading procedure, §7) |
| `manual_ref` | TEXT NULL | where in the manual it comes from ("p. 174, Piano di manutenzione") |
| `ref_interval_km` | REAL NULL | `CHECK (ref_interval_km > 0)`, km (SI) |
| `ref_interval_months` | INTEGER NULL | `CHECK (ref_interval_months > 0)` |
| `due_date` | TEXT NULL | `CalendarDate`; **one-shot reminders only** |
| `last_done_date` | TEXT NULL | `CalendarDate`; the anchor (day of the last intervention) |
| `last_done_km` | REAL NULL | `CHECK (last_done_km >= 0)`, km |
| `last_entry_id` | TEXT NULL | FK `log_entries.id` `ON DELETE SET NULL` (the entry that last closed it; informative, the anchor is **copied**, not derived) |
| `override_active` | BOOLEAN NOT NULL DEFAULT 0 | |
| `applied_interval_km` | REAL NULL | `CHECK (applied_interval_km > 0)`; ignored while `override_active = 0`; `NULL` with override active = **this axis disabled** |
| `applied_interval_months` | INTEGER NULL | same semantics |
| `override_reason` | TEXT NULL | mandatory in the repository when activating the override |
| `override_at` | TEXT NULL | UTC instant |
| `lead_days` | INTEGER NULL | `CHECK (lead_days >= 0)`; per-reminder override of the global lead (§4) |
| `lead_km` | REAL NULL | `CHECK (lead_km >= 0)`, km |
| `snooze_until_date` | TEXT NULL | `CalendarDate` |
| `snooze_until_km` | REAL NULL | km |
| `snooze_reason` | TEXT NULL | mandatory in the repository when snoozing |
| `completed_at` | TEXT NULL | UTC instant; one-shot reminders only, set when closed |

Table constraints (`customConstraints`, CLAUDE.md §2):

- **Recurring xor one-shot:**
  `CHECK ((due_date IS NULL) = (ref_interval_km IS NOT NULL OR ref_interval_months IS NOT NULL))`.
- **Anchor mandatory on recurring:**
  `CHECK (due_date IS NOT NULL OR last_done_date IS NOT NULL)` and
  `CHECK (ref_interval_km IS NULL OR last_done_km IS NOT NULL)`
  (a km interval needs a km anchor).
- **Override never disables both axes:**
  `CHECK (override_active = 0 OR applied_interval_km IS NOT NULL OR applied_interval_months IS NOT NULL)`.
- **Completed only when one-shot:** `CHECK (completed_at IS NULL OR due_date IS NOT NULL)`.

Indexes: `(vehicle_id, deleted)`, `(vehicle_id, kind)`, and the **partial
unique index** that enforces `Docs/04` ("un tipo ya asignado a un vehículo no
vuelve a aparecer"):

```sql
CREATE UNIQUE INDEX reminders_one_per_kind
  ON reminders (vehicle_id, kind)
  WHERE deleted = 0 AND completed_at IS NULL
    AND kind NOT IN ('other', 'other_document');
```

Create it with a `customStatement` in the migration step **and** in
`onCreate`; the repository checks the same rule first and throws
`ReminderKindAlreadyUsedException` (→ `ActionError.reminderKindInUse`), so
the index is the safety net for external writers (§7), never the user's
error message.

### 1.2 `reminder_changes` (append-only, like `audit_log`)

| Column | Type | Rule |
| --- | --- | --- |
| `id` | TEXT PK | UUID v4 |
| `reminder_id` | TEXT NOT NULL | FK `reminders.id` `ON DELETE RESTRICT` |
| `changed_at` | TEXT NOT NULL | UTC instant |
| `change_type` | TEXT NOT NULL | `ReminderChangeType`: `create`, `edit`, `override`, `restoreReference`, `snooze`, `unsnooze`, `close`, `complete` |
| `reason` | TEXT NULL | the owner's words (override / snooze) |
| `entry_id` | TEXT NULL | the entry of a `close` / `complete`, no FK |
| `last_done_date`, `last_done_km`, `ref_interval_km`, `ref_interval_months`, `override_active`, `applied_interval_km`, `applied_interval_months`, `snooze_until_date`, `snooze_until_km` | as in `reminders` | **the reminder's state after the change** (a snapshot; the state before is the previous row) |

Index `(reminder_id, changed_at)`. No `deleted` flag, no `updated_at`. Rows
are written **in the same transaction** as the reminder write they describe;
the first row of every reminder is its `create`. The repository is the
only writer inside the app.

### 1.3 Audit log

New `AuditEntityType.reminder` (code `reminder`) with the usual `create`,
`update`, `delete`, `restore`, `purge`. `reminder_changes` rows get **no**
audit row (they are history themselves). The converter change needs no
schema change (CLAUDE.md §2).

### 1.4 Trash, purge, archive, stamp

- Soft delete of a reminder: Undo snackbar, physical delete by the 30-day
  cleanup with a `purge` audit row, like entries. Deleting a reminder
  deletes nothing else.
- `TrashDao.purgeVehicle`: delete the vehicle's `reminder_changes`, then
  `reminders`, before the entries (FKs are RESTRICT). The Trash dialog and
  the Trash row count them: "sus N entradas, M lecturas, K adjuntos y R
  recordatorios" (singular / plural, three languages).
- A reminder of a trashed vehicle is hidden with it; of an **archived**
  vehicle is read-only (`vehicleStateOf` guard in the repository →
  `VehicleArchivedException`) and **excluded** from the Home list and the
  badge (`VehiclesDao.isActive`), as `Docs/02` "Archivo de vehículos" says.
- `BackupDao.lastModifiedAt`: add `reminders.updated_at` (deleted rows
  included). `reminder_changes` does not count (every change also bumps the
  reminder's `updated_at`).
- Manifest and Drive properties: add `counts.reminders` (live reminders of
  live vehicles, `completed_at IS NULL`); a package or a cloud copy without
  the key reads it as 0, exactly like `counts.attachments`. `format_version`
  stays 1. The import preview sentence adds "y R recordatorios" only when
  R > 0.

### 1.5 Domain models (`lib/data/models/`)

- `reminder.dart`: `Reminder` (immutable), `ReminderSource`,
  `ReminderChange`, `ReminderChangeType`. No code generation.
- `reminder_kind.dart`: `ReminderKind` (§2) with `code`, `group`
  (`ReminderKindGroup`), `appliesTo(VehicleKind, FuelType)`,
  `closingEntryTypes` (§5), `uniquePerVehicle` (false for `other`,
  `other_document`).
- `reminder_status.dart`: pure functions of §3, fully unit-tested.

---

## 2. `ReminderKind` — the fixed catalogue

Codes are **stable text** (never `Enum.name`). Localised names in the three
ARB files, grouped for the picker. Applicability is a **UI filter only**: the
picker shows the kinds that apply to the vehicle's `VehicleKind` and
`FuelType`, with a "Mostrar todos" toggle (the list helps, never blocks,
`Docs/03`); the repository accepts any kind. Legend: C = car / van,
M = motorcycle / moped, A = all vehicle kinds; D = diesel, E = electric,
G = petrol + LPG, N = petrol + CNG, H = hybrid / plug-in hybrid.

**engine**: `engine_oil` (A, not E) · `oil_filter` (A, not E) · `air_filter`
(A, not E) · `fuel_filter` (A, not E) · `cabin_filter` (C) · `spark_plugs`
(A, not D, not E) · `glow_plugs` (A, D) · `timing_belt` (A, not E) ·
`timing_chain_check` (A, not E) · `auxiliary_belt` (A, not E) ·
`valve_clearance` (A, not E) · `crankcase_breather` (A, not E) ·
`throttle_body_clean` (A, not E) · `dpf_check` (A, D) · `adblue_refill`
(C, D) · `engine_mounts_check` (A)

**cooling**: `coolant` (A) · `radiator_check` (A) · `cooling_hoses` (A)

**transmission**: `gearbox_oil` (A, not E) · `transmission_fluid` (C, not E;
automatic / CVT / DCT) · `clutch_fluid` (A, not E) · `clutch_check` (A,
not E) · `differential_oil` (C) · `transfer_case_oil` (C) · `cv_boots_check`
(C) · `drive_chain_lube` (M) · `drive_chain_kit` (M; chain + sprockets) ·
`drive_belt` (M) · `cvt_rollers_belt` (M) · `final_drive_oil` (M; shaft
drive) · `reduction_gear_oil` (A, E or H)

**brakes**: `brake_fluid` (A) · `brake_pads_front` · `brake_pads_rear` ·
`brake_discs_front` · `brake_discs_rear` · `brake_shoes_front` ·
`brake_shoes_rear` · `brake_drums_front` · `brake_drums_rear` (all A) ·
`parking_brake_adjust` (C) · `brake_hoses` (A)

**suspension** (suspension & steering): `shock_absorbers` (A) · `fork_oil`
(M) · `steering_head_bearings` (M) · `swingarm_pivot` (M) · `wheel_bearings`
(A) · `ball_joints_tie_rods` (C) · `power_steering_fluid` (C, not E) ·
`wheel_alignment` (C)

**wheels**: `tyres_replace` (A) · `tyres_rotation` (C) · `tyres_seasonal_swap`
(C) · `tyre_pressure_check` (A) · `wheel_balancing` (A)

**electrical**: `battery_12v` (A) · `battery_check` (A) · `lights_check` (A)
· `wiper_blades` (C) · `washer_fluid` (C) · `ac_gas_recharge` (C) ·
`ac_system_disinfect` (C) · `key_fob_battery` (C)

**fuelExhaust**: `fuel_lines_check` (A, not E) · `exhaust_check` (A, not E)
· `evap_system_check` (A, not D, not E) · `fuel_injector_clean` (A, not E)

**gasSystem**: `lpg_filter` (G) · `lpg_injectors_check` (G) ·
`lpg_tank_replace` (G) · `cng_filter` (N) · `cng_cylinder_inspection` (N) ·
`gas_system_inspection` (G or N)

**highVoltage**: `hv_battery_check` (A, E or H) · `hv_battery_coolant` (A, E
or H) · `charging_port_check` (A, E or plug-in hybrid)

**legal**: `inspection` (A; revisione) · `road_tax` (A; bollo) · `insurance`
(A) · `superbollo` (C) · `other_document` (A; **not unique**)

**general**: `scheduled_service` (A; the whole "tagliando" as one item) ·
`inspection_checklist` (A; the annual inspection list of motorcycle manuals)
· `other` (A; **not unique**)

Brakes per axle (`CLAUDE.md` §5) are honoured by separate kinds, one per
component and axle, each with its own deadline; the "container only if the
wearing part exists" rule of `Docs/04` is **not** enforced in 13a (noted in
Docs as pending for the catalogue step). Owner documents (driving licence,
ID) are **not** reminders in 13a: `vehicle_id` is NOT NULL; they come with
`OwnerDocument` (step 14+).

---

## 3. Status (pure, tested, never stored)

Inputs: the reminder, `today` (`CalendarDate.localDayOf(clock)`), the
vehicle's `current_odometer_km`, the global lead (§4).

```
intervalKm     = override_active ? applied_interval_km     : ref_interval_km
intervalMonths = override_active ? applied_interval_months : ref_interval_months

dueDate = one-shot ? due_date
        : intervalMonths == null ? null : last_done_date + intervalMonths
dueKm   = intervalKm == null ? null : last_done_km + intervalKm

referenceDueDate / referenceDueKm = the same with ref_* (for display only)

effectiveDate = snooze_until_date ?? dueDate
effectiveKm   = snooze_until_km   ?? dueKm
leadDays = lead_days ?? global;  leadKm = lead_km ?? global

overdue  if (effectiveDate != null && effectiveDate < today)
       || (effectiveKm   != null && currentKm >= effectiveKm)
dueSoon  if (effectiveDate != null && daysUntil(effectiveDate) <= leadDays)
       || (effectiveKm   != null && effectiveKm - currentKm <= leadKm)
ok       otherwise
completed (one-shot with completed_at) → never listed as active
```

"First of the two wins" (`CLAUDE.md` §5) is exactly this: either axis alone
decides. Calendar-month arithmetic lives in `CalendarDate.addMonths`, day
clamped to the target month (31 Jan + 1 → 28/29 Feb), tested. The result
also carries `remainingDays`, `remainingKm`, and `laxerThanReference`
(override active and, on at least one axis, the applied criterion falls due
later than the reference or that axis is disabled) for the discreet warning
icon of §6.

Colour is state only, always with icon and text (`Docs/07`): overdue = error
red, dueSoon = amber, ok = green.

---

## 4. Settings

Two new **shared** keys (`SettingScope.shared`, they travel in the package
like `language`): `reminder_lead_days` (default 30) and `reminder_lead_km`
(default 1000, stored in km as plain text). Settings page: a new
**Recordatorios** section under Unidades, two rows ("Avisar N días antes",
"Avisar N km antes", the km row through the unit formatter, whole numbers
in the chosen unit, `suffixText` symbol). Update `Docs/06` tables.

---

## 5. Repository rules (`ReminderRepository`, Drift implementation)

Every write: `vehicleStateOf` guard, audit row, `reminder_changes` row, one
transaction. Failures are typed exceptions mapped to `ActionError`.

- **create / update** (reference criterion, title, note, lead overrides,
  anchor): validates the CHECKs above before SQLite does; `last_done_date`
  ≤ today; `due_date` of a one-shot may be in the future; unique kind per
  vehicle (§1.1). Editing the reference writes an `edit` change row.
- **override(reminder, appliedKm?, appliedMonths?, reason)**: at least one
  axis; reason mandatory, non-blank; sets `override_active = 1`,
  `override_at = now`; change row `override`. Editing an active override is
  the same call. **restoreReference**: clears the four override columns
  (keeps the history); change row `restoreReference`.
- **snooze(reminder, untilDate?, untilKm?, reason)**: at least one axis;
  each given value must be **later than the current due value on that
  axis** (a snooze that does not postpone is refused:
  `InvalidFieldException`); reason mandatory; change row `snooze`.
  **unsnooze** clears the three columns, change row `unsnooze`.
- **close(reminder, entry)** — the only way a recurring reminder moves on:
  the entry must belong to the same vehicle, be live, dated **today or
  earlier**, and of a type in `kind.closingEntryTypes`:
  `maintenance` / `repair` for every non-legal kind, `legalDue` / `expense`
  for the `legal` group. The entry's km is required when the reminder has a
  km interval (`InvalidFieldException`). Effect in one transaction:
  `last_done_date = entry.date`, `last_done_km = entry.km`,
  `last_entry_id = entry.id`, snooze cleared, override **kept**; change row
  `close` with `entry_id`. A one-shot reminder instead gets
  `completed_at = now` (change row `complete`).
  The anchor is a **copy**: editing the entry later never moves the
  reminder; the owner re-anchors from the reminder's own form.
- **markDone(reminder, date, km?, costCents?, description)**: shortcut that
  creates the closing entry (type `maintenance` for non-legal kinds,
  `legalDue` for the legal group; date ≤ today; km mandatory under the same
  rule) through `LogEntryRepository.create` and then `close`, nested in one
  transaction. After it, the usual E3 odometer offer of `Docs/03` applies
  (the entry has km above the current reading).
- **delete / restore**: soft, with the live-vehicle checks of the other
  repositories. The unique index does not block a restore unless another
  live reminder of the same kind appeared meanwhile → refused with the
  usual message pattern ("Ya hay un recordatorio de este tipo").
- Reads: `watchByVehicle(id)` (live, with completed ones flagged),
  `watchActiveAcrossVehicles()` (live, not completed, vehicle active —
  joins `vehicles` for make / model / plate / odometer), `watchChanges(id)`,
  `countActive()` for the badge. Status is computed in a provider layer
  (`reminderStatusProvider`), never in the DAO.

---

## 6. UI (Material 3, three languages, 360 dp, dark mode, large text)

Routes through `AppRoutes` only: `/reminders` (new shell destination),
`/vehicles/:id/reminders/new`, `/vehicles/:id/reminders/:reminderId`,
`/vehicles/:id/reminders/:reminderId/edit`; `new` before `:reminderId`;
both ids in the path (13b deep links will use them).

- **Home shell**: a third `NavigationBar` destination **Recordatorios**
  between Vehículos and Propietarios, with a badge = overdue + dueSoon
  across active vehicles (no badge at 0). The page lists reminders of all
  active vehicles grouped **Vencidos / Próximos / Al día** (overdue first,
  then by remaining days, then remaining km); each row: kind icon, title,
  vehicle (make + model, plate), the due line ("vence el 12 mar 2027 ·
  1.250 km" / "vencido hace 3 días" / "en 850 km"), chips **Personalizado**
  (override active, with the discreet warning icon when
  `laxerThanReference`) and **Pospuesto**. Empty state: one short text.
  The Drive banner of `HomeShell` stays as it is.
- **Vehicle page**: new tab **Recordatorios** (`VehicleTab.reminders`,
  `?tab=reminders`) right after Historial — order: Historial, Recordatorios,
  Kilometraje, Informes, Documentos, Ficha. Same rows as Home without the
  vehicle line; a folded **Completados (n)** section at the bottom for
  closed one-shots. FAB on this tab: **Nuevo recordatorio**. Archived
  vehicle: everything visible, no FAB, no actions (`vehicleReadOnlyProvider`).
- **Form** (create / edit): kind picker (full-screen `showSearchablePicker`,
  grouped, filtered by applicability, "Mostrar todos" toggle, "Otro…" pinned
  → kind `other` with a free title), title (prefilled), a segmented choice
  **Periódico / Fecha única**; periodic: interval km and/or months (at
  least one), anchor date (date picker, ≤ today, default today) and anchor
  km (whole number in the chosen unit, default the current reading, required
  when a km interval is set); one-shot: due date (may be future); lead
  override (two optional fields, "Usar el ajuste general" when empty);
  note; manual reference. In edit mode the reference criterion **is**
  editable (it is the owner's data) and the form says, under the fields,
  that the applied criterion is changed from the detail page.
- **Detail**: header (kind icon, title, vehicle); the status line in colour
  with icon; **Próximo vencimiento** (date and / or km, remaining); when
  overridden, **Criterio aplicado** large and **Criterio de referencia**
  small below it with the reference due ("Según el fabricante vencería el
  3 mar 2028 / a los 185.000 km") and the warning icon when laxer; when
  snoozed, "Pospuesto hasta el … / … km · motivo"; **Ancla**: date, km and
  a link to the closing entry when `last_entry_id` resolves; note and manual
  reference; source as a small label ("Cargado desde el manual" /
  "Creado a mano"). Actions (app bar + overflow): **Marcar hecho** (dialog:
  date, km, cost, description prefilled with the title), **Posponer** /
  **Quitar aplazamiento** (dialog: date and / or km, reason), **Personalizar
  criterio** / **Editar criterio** / **Restaurar referencia** (dialog: the
  two applied fields each with a "Desactivar este criterio" switch, reason
  mandatory, and a one-line summary of what changes), **Editar**,
  **Eliminar** (confirmation + Undo). Section **Historial del
  recordatorio**: the change rows, newest first, one line each ("3 nov 2026
  · Criterio personalizado · 80.000 km, tiempo desactivado · «no llego a
  100.000 en 5 años»").
- **Entry form**: for types `maintenance`, `repair`, `legalDue`, `expense`
  on an active vehicle with at least one live, uncompleted reminder whose
  `closingEntryTypes` contains the type: an optional field **Cierra el
  recordatorio** (picker of those reminders, sorted by status, "Ninguno"
  default). Saving runs `close` in the same transaction as the entry (an
  inline error if km is required and empty). On edit, an entry that already
  closed a reminder shows a read-only line ("Cerró: Aceite de motor") with
  the hint that the anchor is changed from the reminder; no unlinking. No
  after-save offer: the field is the one, explicit, manual way (CLAUDE.md
  "keep it manual").
- **History row** (`Docs/03`, U6): a small reminder icon when a live
  reminder has `last_entry_id = entry.id`.
- Feedback follows `Docs/03` (short toast on save, Undo on delete, long
  errors). Every string in the three ARB files, every unit through
  `UnitFormatter`, every date through `intl`.

---

## 7. Loading reminders from the manual (documentation + tooling, no app code)

The owner's decision: **no AI inside the app and no import feature**. The
reminders of a vehicle are written by Claude Code **directly into the
database file of an exported backup package**, which the owner then imports
on the phone. This pass makes that procedure part of the repository so it
never depends on anyone's memory.

Deliverables:

1. **`Docs/08_recordatorios.md`** (Spanish): the reminder model and rules of
   §§0–6 in product language (it becomes the source of truth for this
   feature, referenced from `Docs/00`, `02`, `03`, `04`), and a final
   section **"Carga desde el manual (procedimiento)"** that states, in this
   order:
   - Preconditions: the phone runs a version with schema ≥ 11; the owner
     exports the package from the phone that holds the latest data; the zip
     reaches the PC (cable, or "Guardar como" into a Drive folder that the
     PC syncs). The live database is **never** edited through `adb`.
   - Claude Code reads the manual PDF, locates the scheduled-maintenance
     table, and proposes one row per item: `kind` (from §2; `other` + title
     when nothing fits), title, `ref_interval_km`, `ref_interval_months`
     (the **normal-use** column; severe-use values go into `note`),
     `manual_ref`, note. Then it **asks the owner** which vehicle (plate),
     and the anchor of every row (date and km of the last time it was done;
     when unknown, the owner chooses the registration date and the initial
     reading, and the note says so). Items with a "first time at X, then
     every Y" pattern are loaded with the interval that applies **now**,
     with a note; after the first closing the owner edits the interval (the
     model has one interval by design). **STOP for approval** before any
     write; nothing is invented.
   - The write: open `vehicle_history.sqlite` from the zip with the SQL
     tool recorded in the runbook (see Pass 0), `PRAGMA foreign_keys = ON`,
     one transaction, the statements of `tool/reminders/insert_reminder.sql`
     (one `reminders` row, its `reminder_changes` `create` row and its
     `audit_log` `create` row per item), UUID v4 lowercase, `source =
     'generated'`, km in km (SI), `CalendarDate` as `yyyy-MM-dd`, timestamps
     in **the exact text format of an existing row** of the same file (copy
     it, do not derive it from documentation), `override_*`, `snooze_*`,
     `lead_*`, `last_entry_id`, `completed_at` left NULL; never touch
     `user_version`, any other table or an existing reminder; then
     `PRAGMA integrity_check` and `PRAGMA foreign_key_check` must be clean.
     The partial unique index refuses a duplicate kind: resolve it with the
     owner, never by deleting.
   - `manifest.json`: set `last_modified_at` to the newest `updated_at` just
     written and `counts.reminders`; leave everything else.
   - Re-zip: copy every other entry **unchanged and streamed** (attachments
     can be hundreds of MB), replace only `vehicle_history.sqlite`; the
     entry names stay flat (`manifest.json`, `vehicle_history.sqlite`,
     `attachments/<name>`).
   - On the phone: Copia de seguridad → Importar → check the Recordatorios
     tab → **Subir a Drive** (after a manual import the guard says "sin
     punto común": confirm). Other phones: update the app first, then
     Restaurar desde Drive.
   - Never: edit a package of another schema version; write `applied_*` or
     snoozes (they are the owner's); change the reference of an existing
     reminder without the owner (that is an `edit` from the app).
2. **`tool/reminders/insert_reminder.sql`**: the three INSERTs with named
   placeholders (`:id`, `:vehicle_id`, …), English comments, the single
   source the runbook and the test below use.
3. **`.claude/commands/load-reminders.md`**: a Claude Code slash command
   (`/load-reminders <manual.pdf> <package.zip>`) whose body says: read
   `Docs/08_recordatorios.md`, section "Carga desde el manual", and follow
   it pass by pass with its STOP. Nothing else lives there.
4. **Test** `test/unit/data/reminders_runbook_sql_test.dart`: reads the SQL
   file, fills the placeholders for two realistic items (one km + months,
   one months only), runs them with `customStatement` on an in-memory v11
   database that already has a vehicle, and asserts through
   `ReminderRepository` and the status functions that they read back, that
   the unique index refuses a duplicate kind and that `lastModifiedAt`
   moved. This is what keeps the runbook honest when the schema evolves.

---

## Passes

### Pass 0 — Read, check, plan (STOP)

1. Read `CLAUDE.md`, all of `Docs/`, `lib/data/db/`, `lib/data/backup/`,
   `lib/data/drive/sync_guard.dart`, the entries feature and the Settings
   page. List every place that enumerates the main tables (stamp, counts,
   purge, Trash counts, import preview, data-integrity test, Drive
   properties) — each one is a change in this step.
2. Environment: check which SQL tool the PC has for the runbook
   (`sqlite3` CLI on PATH, or Python 3 with its `sqlite3` module). Report
   it. If neither exists, propose installing the official SQLite tools zip
   and **stop**; do not install anything on your own.
3. Confirm `ReminderKind` can resolve applicability against the existing
   `VehicleKind` and `FuelType` codes (show the mapping).
4. Present the plan: files to create / change per pass, the schema DDL, the
   CHECKs, the provider names, the routes, the ARB key list. **STOP.**

### Pass 1 — Schema, models, repository, status (STOP)

Schema v11, migration, dumps, data-integrity test, DAO, repository,
`ReminderKind`, status functions, settings keys. Tests: repository (every
rule of §5, unique index, archive guard, close with each entry type, snooze
refusal, override with both axes disabled refused), status (all branches of
§3, month clamping, lead per reminder vs global, snooze precedence,
`laxerThanReference`), migration v10 → v11, stamp includes reminders,
purge order. Quality gates green. **STOP.**

### Pass 2 — UI (STOP)

Routes, Home destination + badge, vehicle tab, form, detail with its
dialogs and history, entry-form field, history-row icon, Settings section,
Trash counts, ARB strings in it / es / en. One smoke widget test per new
page. **STOP.**

### Pass 3 — Backup, Drive, import (STOP)

Manifest `counts.reminders`, Drive properties, import preview sentence,
`sameContent` comparison tolerant of the missing key, round-trip test
export → import of a package with reminders and change rows. **STOP.**

### Pass 4 — Documentation and runbook (STOP)

`Docs/08_recordatorios.md`, `tool/reminders/insert_reminder.sql`,
`.claude/commands/load-reminders.md`, the runbook test. Update: `Docs/00`
(index entry, "Estado" paragraph, roadmap row 13a → hecho, 13b next),
`Docs/02` (`reminders` and `reminder_changes` as implemented; `MaintenanceRule`
→ "implementado en el paso 13a como `reminders`, ver doc 08"; `MaintenanceType`
→ "lista fija `ReminderKind` por ahora, catálogo editable previsto"; the
LogEntry "Sin recordatorio todavía" paragraph → the entry-level fields were
replaced by the table; relations summary), `Docs/03` ("Recordatorios y
notificaciones" rewritten as implemented, the history-row icon, the new
Home destination, the Trash sentence), `Docs/04` ("Criterio configurado por
vehículo" and "Cómo saltan los vencimientos" → implemented, pointing to
doc 08; brakes note), `Docs/05` (`counts.reminders`, stamp), `Docs/06` (the
two keys, Settings section), `README.md` status and roadmap, `CLAUDE.md`
(§2 "Settled for the database" v11 paragraph with the two tables, CHECKs,
unique index, stamp, purge order; §4 `reminders/` feature already listed;
§5 a short "Reminders" block: two layers, status never stored, close only
through an entry, loading procedure is `Docs/08`). Run the same coherence
audit as step 12 across `Docs/`, README and CLAUDE.md and report every
discrepancy before fixing it. **STOP.**

### Pass 5 — Phone test (STOP)

CLAUDE.md §9 "Phone safety" word for word. Install the debug build over the
existing app on the owner's phone (model `22101316G`), logs open. Script
for the owner (Spanish): create a periodic reminder with both axes on the
Punto; see it in the tab, in Home and the badge; override it (disable time,
80.000 km, reason) and check the detail shows both criteria and the warning
icon; snooze and unsnooze; close it from a new maintenance entry through
the form field; mark another one done from the detail and accept the
odometer offer; create a one-shot and complete it; delete + Undo; move the
vehicle to the Trash and back; Settings leads; language switch; export →
import round trip; Subir a Drive. Fix and reinstall until the owner is
satisfied. **STOP.**

### Pass 6 — Ship

CLAUDE.md §10 cycle: commit (Conventional Commits, no AI attribution), push,
PR with the template, `analyze-and-test` green, squash-merge, delete the
branch, `git switch main && git pull`. Then tell the owner, in Spanish:
the other phone must be updated to `0.13.0+15` before Restaurar desde
Drive, and the first real load (`/load-reminders` with the Punto manual) is
a **separate session** after this merge.

---

## Acceptance checklist

- [ ] Schema v11 with `reminders`, `reminder_changes`, CHECKs, partial
      unique index; migration from a real v10 file keeps every row.
- [ ] Status pure and tested; never stored; first-of-two wins; month
      clamping; snooze precedence; lead global + override.
- [ ] Override keeps the reference visible; reason mandatory; history rows
      for every change; restore keeps the history.
- [ ] A recurring reminder moves only through an entry (form field or Mark
      done); the anchor is a copy; one-shots complete.
- [ ] Archived vehicles: read-only and excluded from Home; Trash counts and
      purge order; 30-day cleanup with `purge` rows.
- [ ] `last_modified_at` includes reminders; manifest / Drive counts; import
      preview; round-trip test.
- [ ] Settings keys shared; Settings section; unit-aware km lead.
- [ ] Three languages complete; no hard-coded strings or unit symbols.
- [ ] `Docs/08` + SQL template + slash command + runbook test; Docs, README,
      CLAUDE.md coherent (audit reported).
- [ ] Phone test done by the owner; PR squash-merged with CI green.
