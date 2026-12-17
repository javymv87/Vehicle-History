# FEAT_PROMPT_3 — Vehicles and owners screens (Riverpod + go_router) + phone test session

You are working on **Vehicle History** (`C:\Code\Vehicle-History`). Step 3 of the roadmap to the
first usable version:

| Step | Content |
| --- | --- |
| 1 | Theme + `gen_l10n` — done (PR #7) |
| 2 | Drift data layer: owners, vehicles, audit log, upgrade safety — done (PR #8) |
| **3** | **Vehicles and owners screens (Riverpod + `go_router`)**  ← this prompt |
| 4 | Basic log entries |
| 5 | Odometer (`MileageReading`) |
| 6 | Export / import + fixed release signing key |

Work autonomously. Stop **only** at the points marked **STOP**.

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Code, identifiers, comments, commits, PR texts in **English**;
  `Docs/` in **Spanish**.
- **Flutter pinned by FVM.** `fvm.bat` always exits with code 0, even on failure. Run Flutter and
  Dart through the pinned SDK directly so exit codes are real: `.fvm/flutter_sdk/bin/flutter` and
  `.fvm/flutter_sdk/bin/dart` (or the path `fvm` reports). Verify it is 3.44.8 first. Never touch the
  global Flutter (3.35.5).
- `CLAUDE.md` and `Docs/` are the source of truth. The decisions below are already taken. Any other
  conflict → **STOP**.
- All rules of `CLAUDE.md` apply: English documented code, no hard-coded user-facing strings (every
  string in `app_en.arb`, `app_it.arb`, `app_es.arb`), formatting through `intl`, upgrade safety.
- Dependencies: this prompt is the explicit request to add **only** `flutter_riverpod` and
  `go_router` (no `riverpod_generator`, no `riverpod_annotation`, no other package; `path_provider`
  only if Decision D1 needs it as a direct dependency). Versions compatible with Flutter 3.44.8
  (note: `meta` is pinned at 1.18.0) and at least two weeks old. Report exact versions.
- **Git and GitHub:** full cycle as in `CLAUDE.md` (commit, push, PR, wait for CI, squash merge,
  delete branch). Never push to `main`, never force-push pushed history, never bypass the ruleset,
  never merge with a red check. **No AI attribution** anywhere.

---

## Decisions already taken

### Technical

| # | Decision |
| --- | --- |
| D1 | **Database location:** move the database to the **application support directory** (`getApplicationSupportDirectory`) through the option `drift_flutter` offers for it. Reason: on iOS the documents directory is user-visible and backed up to iCloud. No real data exists yet, so this is the cheap moment. Photo paths (future) are relative to the same directory: update the `photo_path` wording in `Docs/02` and `CLAUDE.md` |
| D2 | **CI:** remove the no-longer-supported `--delete-conflicting-outputs` flag from `ci.yml` (and from `CLAUDE.md` if mentioned). Only edit to `ci.yml` |
| D3 | **Riverpod without code generation.** `Notifier` / `AsyncNotifier`. Providers: `appDatabaseProvider` (opens `AppDatabase` once, `ref.onDispose(db.close)`), repository providers in `lib/data/`, screen controllers in each feature's `controllers/` (`CLAUDE.md` §4). One `ProviderScope` in `main.dart` |
| D4 | **Routing** in `lib/app/router/` with `go_router`: `/vehicles`, `/vehicles/new`, `/vehicles/:id`, `/vehicles/:id/edit`, `/owners`, `/owners/new`, `/owners/:id`, `/owners/:id/edit`. Ids come from the path. No anonymous `MaterialPageRoute` |
| D5 | **Startup errors:** if opening the database throws `DatabaseNewerThanAppException` or a migration fails, show a localized full-screen error explaining that data was not touched (the pre-upgrade copy exists), not a crash |
| D6 | Remove the temporary placeholder home page and its status-colour demo. Keep `StatusColors` (used later) and its tests |

### Product (record in `Docs/03_features.md`, Spanish)

| # | Decision |
| --- | --- |
| P1 | **Home = vehicle list.** A `NavigationBar` with two destinations: **Vehículos** and **Propietarios** |
| P2 | **Vehicle list row:** plate, nickname (if any), owner name, current km (formatted with `intl`), fuel type icon or label. Sorted by plate. Empty state with a short text and the add action |
| P3 | **Add always at hand:** a FAB on both lists (`Docs/07`) |
| P4 | **Vehicle form:** plate, nickname, owner, fuel type, current km (**only when creating**), recommended oil, manufacturer notes. Owner is a picker of existing owners **plus "New owner"**, which opens the owner form and comes back with the new owner selected. If no owner exists yet, the picker goes straight to "New owner" |
| P5 | **Edit vehicle:** same form without current km. The detail page shows the km read-only with a short note that it is updated from the odometer feature (step 5) |
| P6 | **Owner form:** first name (required), last name, birth date (Material date picker; stored as `CalendarDate`), nationality, phone, email, notes |
| P7 | **Owner detail** shows their vehicles (tap opens the vehicle) |
| P8 | **Validation** inline under each field, localized: plate required; duplicate plate (`DuplicatePlateException`) shown on the plate field; km required, integer ≥ 0; first name required |
| P9 | **Feedback (`Docs/03` toast rules):** brief snackbar on save; delete → snackbar **with Undo** for a few seconds; errors explicit and persistent enough to read. Deleting an owner with live vehicles → explicit message, nothing deleted |
| P10 | **Undo delete** restores the soft-deleted row. Add a `restore` method to the repositories. Audit it as `update` **unless** the audit `operation` column accepts new values without a schema change; never bump the schema version in this step for this. Report what you did |
| P11 | **Confirmation** dialog before deleting (in addition to Undo), because a vehicle carries all its history |
| P12 | Fuel type labels localized in the three languages |

---

## Pass 0 — Branch and baseline

1. `git fetch`, `git switch main && git pull`, `git status` clean. Then
   `git switch -c feature/vehicles-owners-ui`.
2. Identity `javymv87` + noreply, `.claude/settings.local.json` without attribution, pinned SDK
   3.44.8. Otherwise → **STOP**.
3. Baseline: `pub get`, `build_runner build`, format / analyze / test pass.

## Pass 1 — Read and plan

Read `CLAUDE.md`, `Docs/01`, `02`, `03`, `07`, `lib/`, `test/`, `ci.yml`. Check the current docs of
`flutter_riverpod`, `go_router` and `drift_flutter` (database directory option). Print a short plan
and continue.

## Pass 2 — Infrastructure

D1, D2, D3, D4, D5, D6. Dependencies added. `main.dart` stays minimal.

## Pass 3 — Owners feature (`lib/features/owners/`)

List, detail, form (create / edit), delete with confirmation + Undo, controllers, widgets.

## Pass 4 — Vehicles feature (`lib/features/vehicles/`)

List (home), detail, form (create / edit), owner picker with "New owner", delete with confirmation
+ Undo, controllers, widgets.

UI quality: Material 3 components, readable hierarchy (`Docs/07`), touch targets ≥ 48 dp, works
with large system text, light and dark mode, no overflow on a 360 dp wide screen.

## Pass 5 — Tests

Following `CLAUDE.md` §8 (depth where bugs are silent):
- Unit: controllers (create / update / delete / undo, error mapping to localized messages) against
  fake repositories; `restore` in the repositories (in-memory Drift), with its audit row.
- Widget, sparingly: one smoke test per screen; the vehicle creation flow including
  "New owner" → back with owner selected; duplicate plate error shown on the field; owner with
  vehicles cannot be deleted. Use `ProviderScope` overrides.
- Router: each route builds; unknown id shows a not-found state, not a crash.
- Startup error screen for `DatabaseNewerThanAppException`.

Gates (same as CI): format, `analyze --fatal-infos --fatal-warnings`, `test`, `build apk --debug`,
plus the clean-tree CI simulation (delete `*.g.dart`, `pub get`, `build_runner`, schema-dump guard,
analyze, test). Fix until green. Unclear failure → **STOP**.

## Pass 6 — Documentation

- `Docs/03_features.md` (Spanish): P1–P12 as a short section on vehicle and owner screens.
- `Docs/02` + `CLAUDE.md`: D1 (database and future photos in the application support directory).
- `CLAUDE.md`: Riverpod and routing conventions actually used, if they add anything to §4.
- `README.md` "Status" and `Docs/00` "Estado": step 3 done, next is step 4.

## Pass 7 — Commit and push (no merge yet)

One commit, e.g. `feat: add vehicles and owners screens`. No AI attribution. Push the branch and
open the PR (template filled). Wait for CI green. **Do not merge yet**: the phone test comes first.

## Pass 8 — Phone test session (before the merge)

1. `adb devices`. If no device is listed → **STOP** and tell me, in Spanish, step by step how to
   connect my Android phone (USB debugging, or wireless debugging on Android 11+ with
   `adb pair` / `adb connect`), then wait.
2. Install and run the debug build on the phone, keeping the logs visible to you
   (`flutter run -d <device>` in the background, or `adb install` + `adb logcat` filtered on the app).
3. Tell me what to try (short list in Spanish): create an owner, create a vehicle from the
   "New owner" shortcut, duplicate plate, edit, delete + Undo, owner with vehicles, dark mode,
   switch phone language IT / ES / EN, large text.
4. While I test, watch the logs. Take screenshots with `adb exec-out screencap -p > shot.png` and
   look at them when I report something visual or when an error appears.
5. When I report a problem: fix it on the branch, gates green, commit, push, reinstall. Repeat
   until I say it is OK. Remind me: **test data only** until step 6.
6. When I say OK: wait for CI green, `gh pr merge --squash --delete-branch` (subject = PR title,
   no `Co-authored-by`), `git switch main && git pull`, show the merge commit (author `javymv87`,
   no attribution).

---

## Final report

In Spanish:
1. Package versions added.
2. Files created / modified, grouped by pass.
3. How D1 was done and where the database file now lives.
4. How P10 (undo + audit) was done.
5. Decisions you took on your own and why.
6. Gate results and CI result.
7. Issues found during the phone test and their fixes.
8. PR link and merge commit hash.
