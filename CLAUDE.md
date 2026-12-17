# CLAUDE.md — Vehicle-History development guide

This file is the operating manual for any AI assistant or developer working on
this repository. Read it **before** writing or changing code. Rules that matter
only for some files live in `.claude/rules/` (§13).

The conceptual documentation in [`Docs/`](Docs/) (Spanish) is the **source of
truth** for product decisions. This file is the source of truth for **technical
rules and conventions**. If code and `Docs/` disagree, `Docs/` wins — report the
discrepancy instead of silently choosing.

## 1. Project identity

| Item | Value |
| --- | --- |
| App display name | `Vehicle History` |
| Repository | `Vehicle-History` |
| Dart package name | `vehicle_history` |
| Application id | `io.github.javymv87.vehicle_history` — fixed at `flutter create`, never change after publishing |
| Platform priority | Android first; iOS must stay possible (no Android-only APIs without an abstraction) |
| Users | Single user per device. No accounts, no multi-user, no server |
| Data location | On device. Cloud is used for backup only, never as the live store |
| Licence | None — all rights reserved. Deliberate decision, not an open point |

## 2. Tech stack

Flutter · Material 3 · Riverpod · `go_router` · Drift through `drift_flutter`
(SQLite) · `googleapis` (Google Drive) · `google_sign_in` / `flutter_appauth`
· `flutter_secure_storage` · `flutter_local_notifications` · `gen_l10n` · `intl`
· `file_picker` · `archive` · `image_picker` · `open_filex`. What each package
is for, and its pin: `.claude/rules/dependencies.md`.

Toolchain: **Flutter 3.44.8** (stable) · **Dart 3.12.2**, pinned in `.fvmrc`
through [FVM](https://fvm.app): run every local command as `fvm flutter ...` /
`fvm dart ...`, never a bare global `flutter` / `dart` (it may differ).

Dependencies are added **one at a time, on explicit request**, never as a
side effect of implementing a feature; naming a package in this section does
not authorise adding it before it is used. **Two-week rule:** every
dependency version (and every pinned tool or data source) must have been
published **at least 14 days earlier** (`.claude/rules/dependencies.md`).

Line endings: `.gitattributes` stores every text file with LF (`* text=auto
eol=lf`), Windows scripts with CRLF and images, fonts and keystores as binary,
so a Windows checkout produces the same bytes as CI.

Releases: the Android `versionCode` (the build number after `+` in
`pubspec.yaml`) must increase with every release. Every merged roadmap step
bumps the minor version and the build number by one, a revision between steps
the patch version and the build number, and both update `appVersion`
(`lib/shared/constants/app_version.dart`) in the same change; a test fails if
they differ. Every release: `Docs/plan/02_planner.md`.

Signing: `android/key.properties`, `*.jks` and `*.keystore` are git-ignored;
never read, print or commit them, and never ask for their passwords
(`.claude/rules/android.md`).

## 3. Non-negotiable rules

1. **English code.** Identifiers, file names, branch names and commit messages
   are always in English.
2. **English comments, always.** Every class, public method and non-obvious
   field carries a `///` doc comment. Inline comments wherever the logic is not
   self-evident. No undocumented code lands in the repository.
3. **Framework and language best practices, always.** Effective Dart naming and
   style, `const` constructors where possible, `dart format` on everything,
   zero `flutter analyze` warnings, idiomatic Flutter widget composition. If a
   request conflicts with a best practice, say so *before* implementing it.
4. **No hard-coded user-facing strings.** Everything visible to the user is
   externalised for localisation (IT / ES / EN).
5. **Stop and ask.** When a requirement is ambiguous or a decision is not
   covered by `Docs/`, stop and ask. Do not invent product behaviour.
6. **Ship through the full cycle.** When a task is finished and every
   quality gate (§8) is green, the assistant runs the whole cycle described
   in §10: commit on the working branch, push it, open the PR, wait for
   `analyze-and-test`, squash-merge, delete the branch. Commits use English
   Conventional Commits in the imperative mood with **no AI attribution** (no
   `Co-Authored-By` trailer, no "Generated with" line). Hard limits: never
   push to `main` directly, never force-push, never rewrite pushed history,
   never bypass the ruleset (no `--admin`, no disabling checks), never merge
   unless `analyze-and-test` is green.

### Guiding principle: keep it simple, keep it manual

The owner of this project prefers explicit user control over cleverness. Do not
add automatic calculations, automatic data propagation or "helpful" inference
unless `Docs/` asks for it. When in doubt, the simpler and more predictable
behaviour is the correct one.

## 4. Folder structure

```
lib/main.dart   # minimal entry point only
lib/app/        # router/ (navigation), theme/ (one seed colour)
lib/data/       # db/ (Drift), models/, repositories/ (the only access path to
                # persisted data), backup/, drive/, attachments/, platform/
lib/features/   # pages/ widgets/ controllers/ per feature
lib/l10n/       # .arb files, gen_l10n output
lib/shared/     # widgets/ (the archetypes of Docs/07), utils/, constants/
test/           # unit/, widget/, drift/, support/
assets/         # images/, icons/, catalog/, countries/
Docs/           # Spanish conceptual documentation (source of truth)
```

## 5. Domain rules that must not be broken

These encode decisions already taken. Changing them requires an explicit
decision, not a refactor (each links to where it is developed).

- **Vehicles and owners:** multiple vehicles, each linked to one owner; the owner's
  documents are its attachments (dated owner documents: discarded, [IN-47](Docs/plan/01_intake.md#in-47)).
- **One unified entry model:** a base entry (date, mileage, cost, notes,
  photos) plus type-specific fields; do **not** create a table per entry type.
  Reminders are their own table; an entry can close one ([Docs/02](Docs/02_data_model.md), "LogEntry").
- **Maintenance:** the shared catalogue is the fixed `ReminderKind` list; a
  type assigned to a vehicle leaves that vehicle's picker; km, time or both,
  and **the first of the two to fall due wins**; brakes **per axle**, each
  component with its own deadline ([Docs/04](Docs/04_maintenance_logic.md)).
- **Measurement checks:** numeric value + unit stored as history, with an
  optional low threshold that triggers an alert ([PRD-15](Docs/plan/prd/PRD-15_mediciones_umbrales.md)).
- **Fuel economy:** the full-tank chain per fuel, derived on every read,
  **never stored**; an incomplete segment is **listed but never averaged**
  and nothing is estimated; an outlier is flagged, never excluded; the
  average is total ÷ total; the fuel spend only sums typed amounts
  ([Docs/04](Docs/04_maintenance_logic.md), "La cadena de llenos").
- **Archive ≠ Trash:** archived = **strictly read-only**, enforced in the
  repositories; only Reactivate (always allowed, no confirmation, touches no
  reading) and Move to Trash; out of everything "current" through the single
  `VehiclesDao.isActive`; the final km **is** an odometer reading; reasons
  are a fixed list ([Docs/02](Docs/02_data_model.md), "Archivo de vehículos").
- **Odometer history** (`MileageReading`): an independent series, updated
  **only** by an explicit user action, **never** fed by an entry's km;
  only the last reading is deletable ([Docs/04](Docs/04_maintenance_logic.md), "Kilometraje").
- **Audit log:** every create, modify and delete recorded with timestamp and
  operation type, kept for future reference ([Docs/02](Docs/02_data_model.md), "AuditLog").
- **Reminders:** reference and applied criterion, never merged (override
  with a mandatory reason; the reference is never lost and always shown);
  status computed on every read, never stored; a recurring reminder moves
  only through an entry, explicitly, and its anchor is a **copy**; loaded
  from a manual only by the procedure of `Docs/08`, no AI inside the app;
  date deadlines notify on the phone (derived on every resync, never
  stored; no exact alarm, no background work), km-based ones only
  highlight ([Docs/08](Docs/08_recordatorios.md)).
- **Backup and sync ("Strada A"):** a version guard. No automatic merging,
  ever: one copy wins. When **both changed since the last common point**, warn
  honestly that either direction loses data and let the user choose; never
  resolve silently. The only automatic action is
  the upload at start; download is never automatic ([Docs/05](Docs/05_sync_and_storage.md), "Strada A").
- **Drive account:** two linking modes, one at a time, no client secret
  ever; **tokens only in secure storage** (mode 1 none, mode 2 its refresh
  token and nothing else), never in the database, a file, plain preferences
  or a log; unlinking mode 2 revokes and wipes even when the revocation
  fails ([Docs/05](Docs/05_sync_and_storage.md), "Vinculación de la cuenta").

## 6. UI and theming

Material 3 from one seed colour, the archetype widgets, the action colours and
the Reports tab: `.claude/rules/ui-archetypes.md` ([Docs/07](Docs/07_design_and_theming.md)).

## 7. Localisation

Locales **it**, **es**, **en**; English is the template and the fallback
(ARB files, language and theme: `.claude/rules/localization.md`).

## 8. Quality gates

Before reporting a task as finished: `dart format .`, `flutter analyze` (must
be clean), `flutter test`. `analysis_options.yaml` adds to `flutter_lints` a
stricter set (`prefer_const_constructors`, `public_member_api_docs`,
`require_trailing_commas`, `avoid_print`, …). Never disable a lint to make
output green — raise it instead.

**What deserves a test.** Depth is deliberate, not uniform: put the effort
where a silent bug is expensive and the user cannot spot it by eye.
**Repositories — always**, against an in-memory Drift database. **Domain
logic — always, thoroughly**: due-date computation (km, time, and the "first
of the two to fall due wins" rule), per-axle brake sub-deadlines, the
full-tank-chain consumption, the odometer rules (no reading lower than the
last one, deletion only of the most recent) and the backup version guard.
**Schema migrations — always**, against the committed schema dumps.
**Widgets — sparingly**: one smoke test per screen that it builds, plus a
test for genuinely tricky interaction; no widget tests that merely restate
the widget tree. Coverage percentage is not a target and must not be used as
one.

## 9. Working method

- Work in small, reviewable steps. Finish one, show it, stop.
- Show the list of files created or modified at the end of every task.
- Never proceed to the next step on your own initiative.
- Prefer editing existing files over creating parallel ones.
- Keep this file and `.claude/rules/` up to date when a convention changes.
- The roadmap (next steps, delivery history, versions) lives only in the
  planner, `Docs/plan/02_planner.md` (see §12).
- **Phone test session before the merge** for every step with visible UI:
  the assistant installs the debug build on the owner's phone
  (`fvm flutter run` / `adb`), keeps the logs open, and takes screenshots
  with `adb exec-out screencap -p` when useful; the owner reports what they
  see, and the assistant fixes and reinstalls until the owner is satisfied.
- **Phone safety.** Install and run **only** on the owner's phone, Xiaomi
  model `22101316G`. Before every install, check `adb devices -l` and the
  model (`adb -s <serial> shell getprop ro.product.model`); always pass
  `-s <serial>` / `-d <id>`. If another device is listed or the model does
  not match, **stop and ask**. Never connect to, install on, or run commands
  against any other device found on the network. Install over the existing
  app (`adb install -r` / `fvm flutter run`), **never uninstall**: that
  deletes the data.
- **Language of communication.** The assistant talks to the owner in
  **Spanish**. Code, identifiers, comments, commit messages and PR texts stay
  in **English**; `Docs/` is in **Spanish**.

## 10. Contribution workflow

`main` is protected by a repository ruleset (`main-protection`): direct
pushes are rejected, and force pushes and branch deletion are blocked. Every
change starts from an up-to-date `main`, on a dedicated branch named
`<type>/<short-kebab-description>`, where `<type>` is one of `feature`,
`fix`, `chore`, `docs`, `test`, `refactor`, and goes through a pull request
towards `main` (the PR template checklist applies). Merging requires the
`analyze-and-test` check to be green **and** the branch to be up to date with
`main` (strict status checks). No required reviewers: the single developer
self-merges once CI is green.

At the end of every task the assistant runs this cycle itself, within the
hard limits of §3 rule 6:

1. Commit (no AI attribution) and `git push -u origin <branch>`.
2. `gh pr create --base main`, filling `.github/pull_request_template.md`.
3. `gh pr checks --watch`. If the branch is behind `main`,
   `gh pr update-branch` and wait again. If CI is red, read
   `gh run view --log-failed`, fix on the branch, push, and wait (at most two
   rounds before stopping to ask).
4. Green → `gh pr merge --squash --delete-branch`, subject = PR title, short
   body, no `Co-authored-by` lines.
5. `git switch main && git pull`, and delete the local branch.

## 11. Data type conventions

Decided. Do not introduce a second representation alongside these. **Money**
is stored as **integer cents** (`int`), never as `double` (floating point
accumulates error across sums). Conversion happens only at the boundary, in the
formatter and the input parser (`shared/utils/money.dart`); never do arithmetic
on a formatted value. The parser takes at most two decimals, `,` or `.` as the decimal
separator, never a thousands separator, so an ambiguous `1.234` is refused
rather than misread. The currency is the **euro**, fixed — no currency column
and no setting; formatting follows the selected locale through `intl`
(`1.234,56 €` in Italian and Spanish, `€1,234.56` in English).

**Calendar dates** (a service, a refuelling, a document expiry, an odometer
reading) are days, not instants: the `CalendarDate` value type (year, month,
day), stored as `yyyy-MM-dd` text through a `TypeConverter`, with no timezone
and no time component, never converted between timezones, never a
`DateTime`. **Technical timestamps** (`created_at`, `updated_at`, backup
metadata) are instants: `DateTime` in **UTC**, stored as ISO-8601 text, taken
by repositories from the injected UTC clock, converted to local time only for
display. Never compare a calendar date directly against a technical
timestamp, and never derive one from the other by truncation without an
explicit conversion. All date and number formatting goes through `intl`;
never assemble a date string by hand.

**Physical quantities** are stored in SI (km, litres, kg, °C, bar, L/100 km)
and never in any other unit below the UI; units are handled exclusively by
`UnitFormatter`, and a unit symbol is **never concatenated by hand**
(`.claude/rules/units.md`).

**Identifiers** are device-generated UUID v4 (`uuid` package, `Docs/02`), not
auto-increment integers, stored as a `TEXT` primary key. **Enums** are stored as
text through a `TypeConverter` with explicit codes, never through `Enum.name`
or the index, so renaming a Dart value cannot change what is on disk.

## 12. Planning

- `Docs/plan/` holds the planning, in Spanish; `Docs/01–08` (the "base
  document") describe only how the app is **today**, with no step history.
- **Flow: intake → PRD → prompt → PR** (every request an `IN-NN` entry of
  `Docs/plan/01_intake.md`; one step = one PRD = one prompt = one PR; on
  merge the PRD becomes `fusionado`, the intake entry `hecho`, the planner
  records PR, version, schema and real hours, and `Docs/01–08` are updated
  in the same PR) and the **frozen PRD** rule (a merged PRD is never edited;
  only a `> Superado en parte por PRD-YY (reason).` or `> Corregido después
  por PR #NN (reason).` line at its top; a fix has no PRD of its own): see
  [`Docs/plan/00_documento_base.md`](Docs/plan/00_documento_base.md#flujo-intake--prd--prompt--pr).
- **Possible defects.** When the code contradicts a recorded decision of the
  owner (a PRD, the intake), report it and open an intake entry "posible
  defecto"; it is fixed first and apart, in its own `fix` PR, before the next step.

## 13. Path-scoped rules

One topic per file, none repeated; each loads when a file matching its
`paths` frontmatter is read or edited:

- `database.md` — Drift, migrations, upgrade safety, audit, Trash, DAOs.
- `domain-records.md` — entries, refuels, consumption, odometer, archive.
- `reminders.md` — reminder tables, snooze, status, closing, loading,
  notifications.
- `attachments.md` — attachment files, staging, sweep, selection mode.
- `backup-and-drive.md` — backup package, import, reopen, Drive copy.
- `units.md` — SI storage, `UnitFormatter`, unit symbols, distance fields.
- `architecture.md` — layers, controllers, Riverpod, routing, feedback.
- `ui-archetypes.md` — archetype widgets, theme, action colours, Reports.
- `localization.md` — ARB files, language and theme providers.
- `android.md` — native channels, manifest, notifications, OAuth
  redirect, signing.
- `dependencies.md` — two-week rule, what each package is for, pins.
- `reference-data.md` — bundled vehicle catalogue and country names.
