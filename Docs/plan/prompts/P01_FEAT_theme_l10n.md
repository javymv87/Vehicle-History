# FEAT_PROMPT_1 — Environment check + Material 3 theme + gen_l10n skeleton

You are working on the Flutter project **Vehicle History** (repo `javymv87/Vehicle-History`,
package `vehicle_history`, local path `C:\Code\Vehicle-History`). This is step 1 of the agreed
implementation order:

1. **Material 3 theme + `gen_l10n` skeleton**  ← this prompt
2. Drift with only the `vehicles` and `owners` tables
3. First vertical feature (vehicles) end to end

Work autonomously through the passes below. Stop **only** at the points marked **STOP**,
report what you found, and wait for my answer.

---

## Decisions already taken (do not ask again)

These are not yet written in `CLAUDE.md` / `Docs/`. Recording them is part of this task (Pass 7).
Treat them as decided: they do **not** count as a conflict with the docs.

| Topic | Decision |
| --- | --- |
| Seed colour | **Deep blue**, starting value `Color(0xFF1F4E8C)`, defined once as a documented constant |
| Status colours | overdue → **red** · due soon → **amber** · ok → **green** |
| Status accessibility | colour is never the only signal: always paired with an icon **and** a text |
| ARB template language | **English** (`app_en.arb` is the template) |
| Fallback locale | **English** — used when the device locale is not `it`, `es` or `en` |
| Odometer field name | `Vehicle.km_attuale` (Italian, in `Docs/04`) becomes **`current_odometer_km`** (column) / `currentOdometerKm` (Dart). Only the docs change in this step; the table is created in step 2 |
| Owner documents in `Docs/03` | the truncated "permiso..." means the residence permit; the list must match `Docs/02`: driving licence, ID card, residence permit |
| Google Cloud note in `Docs/05` | "y en parte también la 1" means: mode 1 (`google_sign_in`) also needs an Android OAuth client ID (package name + SHA-1) and the consent screen for the Drive scope; only the browser + PKCE flow is specific to mode 2 |
| Implementation order | theme + l10n **first**, then Drift, then vehicles. `README.md` and `Docs/00_README.md` still list the data layer first: that text is stale and is corrected in Pass 7 |

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Every message, question, STOP report and the final report are in
  Spanish. Code, identifiers, comments, commit messages and PR texts stay in **English**;
  `Docs/` is in **Spanish**.
- **Flutter through FVM only.** This machine has a different global Flutter (3.35.5) for other
  projects. In this repo, run every command as `fvm flutter ...` / `fvm dart ...`, never bare
  `flutter` / `dart`. Never change the global Flutter installation.
- `CLAUDE.md` (repo root) and the `Docs/` folder are the source of truth. Read them before
  writing anything. If they conflict with this prompt or with each other, **except** for the
  points listed in the table above → **STOP** and report.
- All code, identifiers and comments in **English**. Code is always commented, following
  Effective Dart and Flutter best practices. `public_member_api_docs` is enabled.
- **No hard-coded user-facing strings.** Every visible string goes through ARB files (IT / ES / EN).
- **Git: only what Pass 0 explicitly authorises** (delete one merged branch, create and switch to
  the working branch). Apart from that you never commit, push, create or switch branches, or open
  PRs. You propose; I run git.
- Dependencies: this prompt is the explicit request (CLAUDE.md §2) to add **only**
  `flutter_localizations` (SDK) and `intl`, which `gen_l10n` requires.
  No Riverpod, go_router, Drift or any other package in this step.
- Do not touch `.github/`, the ruleset, the Android application ID, or the `environment.sdk`
  constraint in `pubspec.yaml`.

---

## Pass 0 — Machine and repository setup (authorised), then checks

This is the first run on this PC. You are authorised to do the setup below yourself. Run each
step, show the output, and continue. If a step needs administrator rights or an interactive
action you cannot complete from the shell → **STOP**, tell me exactly what to do (in Spanish),
and wait.

**0.1 — Clean up the merged branch.** It was squash-merged in PR #6 (commit `7e1aa38`).
- Confirm you are on `main`, `git status` is clean, and `main` is up to date with `origin/main`
  (`git fetch` first). Otherwise → **STOP**.
- Delete the local branch: `git branch -D docs/translate-docs-to-spanish`. `-D` is needed because
  a squash merge leaves the branch "not merged" for git. Before deleting, verify with
  `gh pr view 6 --json state,mergedAt` that PR #6 is `MERGED`; if it is not → **STOP**.
- Delete the remote branch: `git push origin --delete docs/translate-docs-to-spanish`.
  If it no longer exists, that is fine: report it and continue.
- `gh` may not be on the PATH yet. If `gh` is not found, use
  `"/c/Program Files/GitHub CLI/gh.exe"` (Git Bash) or `& "C:\Program Files\GitHub CLI\gh.exe"`
  (PowerShell).

**0.2 — Create the working branch.** `git switch -c feature/theme-and-l10n` from the up-to-date
`main` (CLAUDE.md §10 naming: `feature/`, not `feat/`).

**0.3 — Install FVM, without touching the global Flutter.** The global Flutter on this PC
(3.35.5 in `C:\src\flutter`) is used by other projects and must stay exactly as it is.
- If `fvm --version` already works, skip the install.
- Otherwise install it **without administrator rights**: `dart pub global activate fvm`.
  Then make sure the pub-cache bin folder (`%LOCALAPPDATA%\Pub\Cache\bin`) is on the
  **user** PATH, both for the current shell and persistently (user-level, not system-level).
  If this fails, fall back to `choco install fvm`; if that needs admin rights → **STOP**.
- FVM creates symbolic links. Check whether Windows Developer Mode is on
  (`HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock`, value
  `AllowDevelopmentWithoutDevLicense` = 1). If it is off → **STOP** and ask me to enable it
  (Configuración → Sistema → Para desarrolladores → Modo de desarrollador). Do not try to change
  the registry yourself.

**0.4 — Pin Flutter 3.44.8 for this repo.**
- `fvm install 3.44.8`
- `fvm use 3.44.8` (accept the prompts it asks for: it writes `.fvmrc`, adds `.fvm/` to
  `.gitignore` and updates VS Code settings under the git-ignored `.vscode/`).
- `fvm flutter --version` must report **Flutter 3.44.8 / Dart 3.12.2**, the version pinned in
  `.github/workflows/ci.yml`. Otherwise → **STOP**.
- The global `flutter --version` must still report 3.35.5. If it changed → **STOP**.

**0.5 — Android licences.** I authorise you to accept the Android SDK licences on my behalf:
`yes | fvm flutter doctor --android-licenses` (Git Bash). If it cannot run non-interactively
→ **STOP** and ask me to run `fvm flutter doctor --android-licenses` myself.

**0.6 — Checks.**
1. `fvm flutter doctor -v`. Report anything that affects Android builds. iOS / Xcode and
   Visual Studio (Windows desktop) warnings are expected and can be ignored.
2. You are on `feature/theme-and-l10n`, and `git status` shows **only** the changes from
   `fvm use`: the new `.fvmrc` and the `.fvm/` entry in `.gitignore`. These belong to this PR and
   must be kept. Anything else → **STOP**.
3. `fvm flutter pub get` succeeds, and the **CI gates** (see Pass 6) pass **before** you change
   anything else (baseline). If the baseline fails → **STOP** and report.

## Pass 1 — Read and plan

Read fully:
- `CLAUDE.md`
- `Docs/00_README.md`, `Docs/06_settings_and_i18n.md`, `Docs/07_design_and_theming.md`
- `README.md`, `pubspec.yaml`, `analysis_options.yaml`, `.gitignore`, `.github/workflows/ci.yml`
- the full `lib/` tree and `test/`

Confirm where theme and l10n files live according to the folder structure in `CLAUDE.md` §4:
- theme → `lib/app/theme/`
- ARB files and `gen_l10n` output → `lib/l10n/`
- app root widget → `lib/app/app.dart` (`main.dart` must stay a minimal entry point only)

Print a short plan (files to create, modify, move or delete) and continue without stopping.

## Pass 2 — Localisation skeleton (`gen_l10n`)

- Add `flutter_localizations` (sdk: flutter) and `intl` (the version pinned by
  `flutter_localizations`, e.g. `fvm flutter pub add intl:any`). Set `flutter: generate: true`.
- Create `l10n.yaml` following current Flutter guidance **for 3.44.8**. The synthetic package is
  deprecated or removed, so generated code lives in the source tree, under `lib/l10n/`.
  - `arb-dir: lib/l10n`, `template-arb-file: app_en.arb`
  - set `format: true` (or the equivalent for this version) so the output passes
    `dart format --set-exit-if-changed`.
- Create `app_en.arb` (template), `app_it.arb` and `app_es.arb` with a minimal key set:
  `appTitle` (= "Vehicle History" in all three), plus the keys the placeholder home page needs
  (the three status labels, e.g. `statusOverdue`, `statusDueSoon`, `statusOk`).
  Every key in the template gets an `@key` description. All three files get every key.
- **Generated files policy.** `.gitignore` currently ignores only `*.g.dart`; `gen_l10n` output
  does not match it. Verify on 3.44.8 whether `fvm flutter pub get` alone (CI runs plain `flutter pub get`, which is all it runs before
  analysing) regenerates the localisation files when `generate: true` is set.
  - If it does → git-ignore the generated files with a commented entry in `.gitignore`,
    consistent with the existing `*.g.dart` policy.
  - If it does not → commit them, and make sure they are formatted.
  - Do **not** edit `ci.yml` either way. Report the choice and the evidence.
- Remove `lib/l10n/.gitkeep` once the folder has real files.
- iOS: add `CFBundleLocalizations` (it, es, en) to `ios/Runner/Info.plist`, as Flutter recommends
  for localised apps. Do not change anything else in iOS.

## Pass 3 — Material 3 theme

- Create the theme module in `lib/app/theme/` (e.g. `app_theme.dart`, plus a separate file for the
  extension if it reads better), with:
  - one documented seed constant (deep blue, `0xFF1F4E8C`);
  - light and dark `ThemeData` built from that seed via `ColorScheme.fromSeed`
    (`Brightness.light` / `Brightness.dark`), Material 3;
  - a `ThemeExtension` (e.g. `StatusColors`) holding **overdue = red, due soon = amber,
    ok = green** for both brightnesses, plus the matching "on" colours for text/icons drawn on
    them. Choose tones with sufficient contrast (WCAG AA) on the theme surfaces in both modes,
    and report the final hex values;
  - `copyWith` and `lerp` implemented correctly;
  - a dartdoc comment on the extension stating the rule that colour is never the only signal.
- `ThemeMode.system` for now. The user override (System / Light / Dark) belongs to the Settings
  feature, which needs persistence that does not exist yet. Leave one clear English comment
  stating this. **Do not** implement persistence.
- Remove `lib/app/theme/.gitkeep` once the folder has real files.

## Pass 4 — App shell

- Move `VehicleHistoryApp` out of `main.dart` into `lib/app/app.dart`. `main.dart` keeps only
  `main()` and the `runApp` call.
- `VehicleHistoryApp` is a `MaterialApp` with:
  - `onGenerateTitle` using `appTitle` (no hard-coded title);
  - `localizationsDelegates` and `supportedLocales` from the generated `AppLocalizations`;
  - a `localeResolutionCallback` (or equivalent) that falls back to **English** when the device
    locale is not supported. Matching is by language code, so `it_CH` resolves to `it`;
  - `theme`, `darkTheme`, `themeMode: ThemeMode.system`.
- Use a minimal placeholder home page, clearly documented as temporary, that shows the localised
  title and a sample of the three status states (icon + localised text + colour), so I can
  check theme and l10n by eye in light and dark mode.
- Plain `MaterialApp` is fine for now. `go_router` and Riverpod are introduced in step 3.

## Pass 5 — Tests

- Unit tests in `test/unit/` for the theme: light and dark schemes come from the same seed and have
  the correct brightness; `StatusColors` is present in both themes; `lerp` behaves correctly
  (t = 0, t = 1, null other).
- Unit test for the locale resolution: `it`, `es`, `en` resolve to themselves; an unsupported
  locale (e.g. `de`) resolves to `en`.
- Widget test in `test/widget/`: the app builds and shows the localised `appTitle` for
  `it`, `es` and `en`.
- Update `test/smoke_test.dart` to the new import path (`package:vehicle_history/app/app.dart`).
  Keep it meaningful; do not delete it.

## Pass 6 — Quality gates (same as CI)

Run and report:
- `fvm dart format --output=none --set-exit-if-changed .` → no changes
- `fvm flutter analyze --fatal-infos --fatal-warnings` → **zero issues**
- `fvm flutter test` → all green
- `fvm flutter build apk --debug` → builds

If anything fails and the fix is not obvious → **STOP** and report.

## Pass 7 — Documentation alignment

`Docs/` is in **Spanish**; `CLAUDE.md` and `README.md` stay in **English**. Edit only what follows.

- `Docs/07_design_and_theming.md`, section "Color" ("Colore" before the translation): record that the seed is **deep blue**
  (with its value) and that the "ok" state is **green** (replacing the "green / neutral" option).
- `Docs/06_settings_and_i18n.md`: record that English is the ARB template language and the
  fallback language when the device language is not one of the three.
- `CLAUDE.md` §2, toolchain line: record that the Flutter version is pinned in `.fvmrc` and that
  local commands run through FVM (`fvm flutter` / `fvm dart`).
- `CLAUDE.md` §9: add a rule that the assistant talks to the owner in **Spanish**, while code,
  comments, commits and PR texts stay in English and `Docs/` is in Spanish.
- `CLAUDE.md` §7: add the template language (`app_en.arb`), the fallback locale (`en`),
  the location of `l10n.yaml`, and the generated-files policy you chose in Pass 2.
- `README.md` "Status" and `Docs/00_README.md` "Estado": reflect that the theme and localisation
  skeleton is done, and fix the next steps to the agreed order (Drift with `vehicles` and
  `owners`, then the vehicles feature).

- `Docs/03_features.md`, "Recordatorios y notificaciones", automatic reminders: replace
  "permiso de conducir, permiso..." with the three owner documents of `Docs/02`
  (permiso de conducir, documento de identidad, permiso de residencia).
- `Docs/05_sync_and_storage.md`, "Nota administrativa (Google Cloud Console)": replace
  "(Modalidad 2, y en parte también la 1)" with an explicit statement in Spanish: both modes need
  the app registered in Google Cloud Console with the consent screen (Drive scope); mode 1 needs an
  Android OAuth client ID (package name + SHA-1 of the signing certificate); mode 2 additionally
  uses the browser + PKCE flow. Keep the rest of the paragraph unchanged.
- `Docs/04_maintenance_logic.md`, "Repostajes y consumos": replace `Vehicle.km_attuale` with
  `Vehicle.current_odometer_km`. Search all of `Docs/`, `CLAUDE.md` and `README.md` for any other
  `km_attuale` and replace it the same way.

Make no other edits.

---

## Final report

In Spanish. Give me:
1. Environment summary (Flutter version, doctor status).
2. Files created, modified, moved or deleted, grouped by pass.
3. Decisions you took on your own and why (generated-files policy, status colour hex values, etc.).
4. Gate results (format, analyze, test, build).
5. Suggested commit message (Conventional Commits, English, imperative), e.g.
   `feat: add Material 3 theme and gen_l10n skeleton`
6. Suggested PR title and a short PR description that fits `.github/pull_request_template.md`.

Do not commit or push.
