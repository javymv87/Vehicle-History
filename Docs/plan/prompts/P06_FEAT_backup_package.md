# FEAT_PROMPT_6 — Backup package export / import, settings table, fixed signing key (schema v6)

You are working on **Vehicle History** (`C:\Code\Vehicle-History`). Steps 1–5b are on `main`
(last: PR #14, `8693f30`, schema v5). Roadmap:

| Step | Content |
| --- | --- |
| **6** | **Export / import as a package, `settings` table, fixed signing key**  ← this prompt |
| 7 | Settings screen: in-app language |
| 8 | Attachments (entries, vehicles, owners) |
| 9 | Google Drive backup |

Work autonomously. Stop **only** at the points marked **STOP**.

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Code, identifiers, comments, commits, PR texts in **English**;
  `Docs/` in **Spanish**.
- Flutter / Dart through the pinned SDK (`.fvm/flutter_sdk/bin/…`). Never touch the global Flutter.
- All rules of `CLAUDE.md` apply, especially **Upgrade safety** (non-destructive migration,
  pre-upgrade copy, data-integrity test, schema-dump CI guard), audit log on every write, UTC
  timestamps, no hard-coded user-facing strings (IT / ES / EN), `intl` formatting.
- **Dependencies:** exactly two new ones are allowed in this step, `file_picker` and `archive`
  (latest stable, pinned with `^`). Nothing else.
- **Secrets:** never read, print, echo or commit `android/key.properties` or any `.jks`. You may
  only check that the files **exist**. Never ask me for a password in the chat.
- **Git and GitHub:** full cycle as in `CLAUDE.md`, with the **phone test session before the merge**.
  No AI attribution anywhere.
- **Phone safety** (`CLAUDE.md` §9): only the Xiaomi `22101316G`, always `-t <id>`, model checked
  before every install. Another device or a mismatch → **STOP** and ask.

---

## Scope

**In:** backup package format, export, import with safety net, `settings` table (schema **v6**),
"Copia de seguridad" screen, Gradle signing with a fixed key for **debug and release**, one-time
signature switch on my phone, version bump.

**Out (do not start):** language setting (step 7), attachments (step 8), Drive (step 9), the
Strada A version metadata (comes with Drive).

---

## Decisions already taken

### Package format (record in `Docs/05`, Spanish)

| Topic | Decision |
| --- | --- |
| File | A `.zip`, named `vehicle-history-YYYYMMDD-HHmm.zip` (local time) |
| Contents | `manifest.json`, `vehicle_history.sqlite`, `attachments/` (empty directory entry for now; step 8 fills it without changing the format) |
| `manifest.json` | `format_version` (1), `schema_version` (Drift `schemaVersion` of the exported database), `app_version` (from `pubspec`), `exported_at` (ISO-8601 UTC), `counts` (`owners`, `vehicles`, `log_entries`, `mileage_readings`, live rows only), `last_modified_at` (max `updated_at` across the four tables, or `null`) |
| Database copy | Produced with `VACUUM INTO` into a temporary file in the app support directory, so the copy is consistent whatever the WAL state. Temporary files are deleted afterwards, also on failure |
| Everything goes | The copy is the whole database, Trash and audit log included (`Docs/05`, "La copia lleva la papelera dentro") |

### Export

| Topic | Decision |
| --- | --- |
| Flow | "Exportar" → build the package → `file_picker` save dialog (Android SAF, bytes) → the user picks the location (Downloads, Drive, anything). Cancel is not an error |
| After success | Snackbar "Copia exportada" and `last_export_at` stored in `settings` |

### Import (safety net)

| Topic | Decision |
| --- | --- |
| Pick | `file_picker`, zip files |
| Validation, before touching anything | Valid zip; `manifest.json` present with `format_version` 1; `vehicle_history.sqlite` present with the SQLite header; `PRAGMA integrity_check` = `ok` on a temporary copy; `schema_version` ≤ current app schema (**newer → rejected**: "Este archivo viene de una versión más nueva de la app"); the expected tables exist. Any failure → clear message, nothing changed |
| Confirmation | Dialog with the manifest data: "Este archivo contiene 2 vehículos, 41 entradas y 7 lecturas; última modificación 18 oct 2026. **Importar sustituye todos los datos actuales.**" Destructive style |
| Replace | Close the database → copy the current file to `vehicle_history.pre_import.sqlite` (overwriting an older one) → put the imported file in place (delete stale `-wal` / `-shm`) → reopen → the normal `runSafeUpgrade` migrates an older schema (its own `pre_v<n>` copy applies) → startup cleanup runs as on any start |
| Failure after replace | Any error while reopening or migrating → the `pre_import` copy is put back, the database reopened, message "No se pudo importar; tus datos no han cambiado". Prove it in tests |
| After success | Riverpod database providers invalidated, navigation reset to the vehicles list, snackbar "Copia importada" |
| Audit | One audit row with operation `import` (entity type `database`, or the closest the converter allows) written **after** the import into the imported database. Check converters / constraints as in step 5b |

### `settings` table (schema v6)

| Topic | Decision |
| --- | --- |
| Table | `settings`: `key` (text PK), `value` (text, nullable), `updated_at` (UTC). No `deleted`, no audit. Migration v5 → v6 only creates it |
| Keys now | `last_export_at`. Step 7 adds the language. A small typed `SettingsRepository` (`read(key)`, `write(key, value)`, `watch(key)`) |
| Data-integrity test v5 → v6 | Realistic v5 rows of every table (incl. deleted rows with `deleted_at`, audit rows): all intact, `settings` empty, chains v1 → v6 … v5 → v6 pass, real upgrade of a v5 file with its pre-upgrade copy |

### Screen (record in `Docs/03`, Spanish)

| # | Decision |
| --- | --- |
| U20 | **"Copia de seguridad"** page, route `/backup`, from the app menu. Shows "Última exportación: 20 oct 2026, 18:30" (or "Nunca"), a short explanation of what the package contains, buttons **Exportar** and **Importar**, and a progress indicator while working. Material 3, ≥ 48 dp, dark mode, large text, 360 dp |

### Signing (Android only)

| Topic | Decision |
| --- | --- |
| Key | **I generate it myself** (see Pass 7). Stored outside the repo at `C:\Keys\vehicle-history-release.jks`; `android/key.properties` points to it. Both are git-ignored (`android/key.properties`, `*.jks`, `*.keystore`) |
| Gradle | `android/app/build.gradle` (or `.kts`) loads `key.properties` **if present** and uses that signing config for **both `debug` and `release`** build types. If absent (CI, a PC without the key), the default debug signing applies and the build still succeeds. Release keeps minify / shrink settings as they are today (do not enable obfuscation in this step) |
| Why both | A single app on the phone: every build, debug or release, installs over the previous one |
| One-time switch | The app currently on my phone is signed with the default debug key, so the first build with the new key cannot install over it. Pass 9 does the switch **once**, using export / import as the real end-to-end test (test data only) |
| Version | `pubspec.yaml` `version: 0.6.0+6`. Convention recorded in `CLAUDE.md`: every merged step bumps the minor and the build number (`0.7.0+7`, …) |

---

## Pass 0 — Branch and baseline

`main` up to date and clean → `git switch -c feature/backup-package-and-signing`. Identity,
attribution setting, pinned SDK, phone-safety rule checked. Baseline gates green.

## Pass 1 — Read and plan

`CLAUDE.md`, `Docs/02`, `03`, `05`, `06`, `lib/data/` (how the database is opened, where
`runSafeUpgrade` and the startup cleanup live, `databaseReadyProvider`), the app menu, `android/`.
Decide how the database can be **closed and reopened** at runtime without restarting the app.
Short plan, continue.

## Pass 2 — Schema v6

`settings` table, `schemaVersion` 6, `make-migrations`, v6 dump, generated steps / tests,
data-integrity test as above.

## Pass 3 — Dependencies and data layer

Add `file_picker` and `archive`. `SettingsRepository`. A `BackupService` with
`exportPackage()` → bytes + suggested file name, `inspectPackage(bytes)` → manifest or a typed
validation error, `importPackage(bytes)` → replace with the safety net above. Pure Dart where
possible (zip, manifest, validation) so it is unit-testable without a device; the file-system
and `file_picker` parts behind small interfaces with fakes.

## Pass 4 — Signing and version

Gradle signing config (key absent on this PC until Pass 7 → verify the fallback builds),
`.gitignore` entries, `version: 0.6.0+6`.

## Pass 5 — UI

U20. `lib/features/backup/{pages,widgets,controllers}`. Route, menu item, strings in the three
ARB files.

## Pass 6 — Tests and gates

- Unit (depth here): manifest round-trip; package built from a real in-memory/temporary database
  contains the three entries and a readable, consistent copy; validation rejects: not a zip,
  missing manifest, wrong `format_version`, missing database, corrupt database, newer schema;
  accepts an older schema and migrates it (import a v4 fixture → v6, data intact, `pre_v` copy);
  import failure after replace restores `pre_import` and the original data; `last_export_at`
  written; audit `import` row; startup cleanup runs after import.
- Widget (sparingly): backup page states (never exported / exported), export cancel, import
  confirmation dialog, rejection message.
- Migration tests from Pass 2.
- Gates as in CI + clean-tree CI simulation. CI must build with no key present.

## Pass 7 — **STOP: signing key**

Ask me, in Spanish, to generate the key and place the files. Give me exactly these instructions:

1. In a terminal (not in Claude Code): `mkdir C:\Keys` and
   `keytool -genkeypair -v -keystore C:\Keys\vehicle-history-release.jks -alias vehiclehistory -keyalg RSA -keysize 2048 -validity 10000`
   (use the `keytool` of the JDK bundled with Android Studio if none is on PATH). Choose a
   password and keep it, with a copy of the `.jks`, in my password manager.
2. Create `C:\Code\Vehicle-History\android\key.properties` with `storeFile=C:/Keys/vehicle-history-release.jks`,
   `storePassword=…`, `keyPassword=…`, `keyAlias=vehiclehistory`.
3. Tell you when done.

Then only check that both files exist and that `git status` does not list them. Do a debug build
and confirm with `apksigner verify --print-certs` (or `keytool -printcert -jarfile`) that the APK
is signed with the new certificate; show me its **SHA-1**, I will need it for Drive later.

## Pass 8 — Commit, push, PR, CI (no merge yet)

One commit, e.g. `feat: add backup package export and import, settings table and fixed signing key`.
Push, PR, CI green (no key in CI). **Do not merge yet.**

## Pass 9 — Phone test session (before the merge)

Two parts, **only on the Xiaomi `22101316G`**, logs open.

**Part A — upgrade v5 → v6 with the old signature.** Build with `key.properties` temporarily
renamed (default debug signing), install **over** the existing app without uninstalling. Ask me
to check, in Spanish:
1. All data intact; "Copia de seguridad" shows "Nunca".
2. Exportar → save to Downloads → the file exists, size plausible; the page shows the date.
3. Importar the same file → confirmation with counts → data unchanged, snackbar.
4. Importar an **older** package: pull `vehicle_history.pre_v4.sqlite` from the app support
   directory with `adb run-as`, wrap it in a package with `schema_version` 4, push it to the
   phone, import it → migrated to v6, the data of that time appears; then import the Downloads
   package again to come back.
5. Importar a wrong file (any `.zip` that is not ours) → rejected, nothing changed.
6. Dark mode, phone language IT / EN, large text.

**Part B — one-time signature switch.** Restore `key.properties`. Ask me to export a fresh
package from the phone to Downloads and confirm it is there. Then **STOP** and ask for my OK
before `adb -t <id> uninstall <applicationId>`. After my OK: uninstall, install the build signed
with the new key, open the app (empty), Importar the package from Downloads → everything is back.
Verify with `adb shell dumpsys package <applicationId>` that the installed signature is the new
one. From now on every install is over the app, never uninstalling.

Fix, reinstall, repeat until I say OK. Then CI green → `gh pr merge --squash --delete-branch`
(no `Co-authored-by`) → `git switch main && git pull` → show the merge commit.

## Pass 10 — Documentation (inside the PR, before Pass 8)

- `Docs/05` (Spanish): replace the "Mientras no exista la copia en Drive" paragraph with the
  package format, the import safety net and the rule "newer schema rejected, older migrated".
- `Docs/06` (Spanish): the `settings` table.
- `Docs/03` (Spanish): U20.
- `CLAUDE.md`: new dependencies and why, signing (both build types, fallback, secrets never in
  git), version bump convention, how to close / reopen the database at runtime.
- `README.md` "Status" + `Docs/00` "Estado": step 6 done, next step 7.

---

## Final report

In Spanish:
1. Migration v5 → v6 and the data-integrity test; result of the real upgrade on the phone.
2. Package format as implemented; how the database is closed and reopened; what the safety net
   restores and when.
3. Files created / modified, grouped by pass.
4. Decisions you took on your own and why.
5. Gates and CI result.
6. Phone test: Parts A and B, issues and fixes, the certificate SHA-1.
7. PR link and merge commit hash.

Step 7 (language setting) does not start until I ask for it.
