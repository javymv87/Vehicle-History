# FEAT_PROMPT_7 — Settings: in-app language and theme, small fixes

You are working on **Vehicle History** (`C:\Code\Vehicle-History`). Steps 1–6 are on `main`
(last: PR #15, `edecf9e`, schema v6). Roadmap:

| Step | Content |
| --- | --- |
| **7** | **Settings screen: language and theme**  ← this prompt |
| 8 | Attachments (entries, vehicles, owners) |
| 9 | Google Drive backup |

Work autonomously. Stop **only** at the points marked **STOP**. This is a small step: no schema
change, no new dependency.

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Code, identifiers, comments, commits, PR texts in **English**;
  `Docs/` in **Spanish**.
- Flutter / Dart through the pinned SDK (`.fvm/flutter_sdk/bin/…`). Never touch the global Flutter.
- All rules of `CLAUDE.md` apply. No hard-coded user-facing strings (IT / ES / EN).
- **No new dependencies.** The schema stays at **v6**.
- **Secrets:** never read, print or commit `android/key.properties` or any `.jks`.
- **Git and GitHub:** full cycle as in `CLAUDE.md`, with the **phone test session before the merge**.
  No AI attribution anywhere.
- **Phone safety** (`CLAUDE.md` §9): only the Xiaomi `22101316G`, always `-t <id>`, model checked
  before every install, always **over** the installed app, never uninstalling. Another device or a
  mismatch → **STOP** and ask.

---

## Decisions already taken

### Settings (record in `Docs/06`, Spanish; `Docs/06` already describes the screen)

| Topic | Decision |
| --- | --- |
| Keys | `language` with values `system` / `it` / `es` / `en`; `theme` with values `system` / `light` / `dark`. Stable codes, never Dart enum names on disk. Absent row = `system` |
| Language | Drives `MaterialApp.locale`: `system` = `null` (device locale, English fallback as today). Changing it applies **immediately**, no restart; dates, numbers and amounts follow the chosen locale through `intl` |
| Theme | Drives `MaterialApp.themeMode`. Applies immediately. Light and dark themes stay the ones in `Docs/07`; nothing changes visually except the mode |
| Imported settings | `settings` lives in the database, so importing a package brings its `language` and `theme` with it and the app switches at once after the import (the providers already rebuild on `appDatabaseProvider` invalidation; make sure the locale / theme providers do too) |
| Startup | Settings are read once the database is open; until then the app shows the system locale and theme, so there is no flash of a wrong language after the splash. If the read fails, fall back to `system` and log |
| No audit, no soft delete | As `Docs/06` says |

### Screen (record in `Docs/03`, Spanish)

| # | Decision |
| --- | --- |
| U21 | **"Ajustes"** page, route `/settings`, item in the app menu next to Copia de seguridad, Papelera and Acerca de. Two settings, each a list tile with the current value that opens a radio-button dialog: **Idioma** (Sistema, Italiano, Español, English — each language name written in its own language) and **Tema** (Sistema, Claro, Oscuro). Material 3, ≥ 48 dp, dark mode, large text, 360 dp |

### Small fixes from step 6

| # | Decision |
| --- | --- |
| F1 | **`last_export_at` is written before the `VACUUM INTO` copy**, so the exported package carries its own export date and an import shows that date instead of "Nunca". If the export is then cancelled or fails, keep the written value (an attempt is still the last export the user made) **unless** you find that misleading in the UI; if so, write it after the copy succeeds but **into the copy too**. Document which you did |
| F2 | **`archive` version hygiene:** pin the newest version that was published **at least 14 days ago** (check pub.dev release dates with `dart pub outdated` / the changelog; a version I already approved is fine if older than that). If no such version is compatible with the current code, keep 4.5.2 and say so. Record the rule in `CLAUDE.md`: new dependency versions must be at least two weeks old |
| F3 | `pubspec.yaml` `version: 0.7.0+7` and the `appVersion` constant |

---

## Pass 0 — Branch and baseline

`main` up to date and clean → `git switch -c feature/settings-language-theme`. Identity,
attribution setting, pinned SDK, phone-safety rule checked. Baseline gates green.

## Pass 1 — Read and plan

`CLAUDE.md`, `Docs/06`, `Docs/07`, `lib/app*` (where `MaterialApp`, locale and theme are set),
`SettingsRepository`, the app menu, the backup service (for F1). Short plan, continue.

## Pass 2 — Settings model and providers

Typed `AppLanguage` and `AppTheme` enums with stable codes, parse unknown values as `system`.
`SettingsRepository` gains typed accessors. Riverpod providers for locale and theme mode that
watch the settings rows and survive `appDatabaseProvider` invalidation.

## Pass 3 — Wire the app

`MaterialApp.locale` and `themeMode` from the providers. Startup behaviour as decided.

## Pass 4 — UI

U21. `lib/features/settings/{pages,widgets,controllers}`. Route, menu item, strings in the
three ARB files.

## Pass 5 — Fixes

F1, F2, F3.

## Pass 6 — Tests and gates

- Unit: code ↔ enum round-trip, unknown value → `system`, repository read / write / watch,
  providers react to a write and to a database invalidation (simulate an import), F1 (the
  package manifest / database carries `last_export_at`).
- Widget (sparingly): settings page shows current values; choosing Español changes a visible
  label at once; choosing Oscuro changes `themeMode`; menu item present.
- Gates as in CI + clean-tree CI simulation.

## Pass 7 — Documentation

- `Docs/06` (Spanish): keys `language` and `theme`, the "applies immediately" and "comes with the
  package" behaviour, the startup rule.
- `Docs/03` (Spanish): U21.
- `CLAUDE.md`: settings providers, the two-week rule for dependency versions, F1.
- `README.md` "Status" + `Docs/00` "Estado": step 7 done, next step 8.

## Pass 8 — Commit, push, PR, CI (no merge yet)

One commit, e.g. `feat: add settings screen with in-app language and theme`. Push, PR, CI
green. **Do not merge yet.**

## Pass 9 — Phone test session (before the merge)

Install **over** the installed app, **only on the Xiaomi `22101316G`**, logs open. If adb
install is refused by MIUI, give me the APK path and I install it from Archivos. Ask me to
check, in Spanish:
1. Data intact; Ajustes shows Idioma = Sistema and Tema = Sistema.
2. Idioma → Español: the whole app switches at once, dates and amounts in Spanish format. Then
   English, then Italiano, then Sistema.
3. Tema → Oscuro, Claro, Sistema: immediate.
4. Export a package, change the language, import the package → language comes back to what the
   package had; Copia de seguridad shows the package's export date, not "Nunca".
5. Close the app completely and reopen: the chosen language and theme are there from the first
   screen.
6. Large text at 360 dp on the Ajustes page and its dialogs.

Fix, reinstall, repeat until I say OK. Then CI green → `gh pr merge --squash --delete-branch`
(no `Co-authored-by`) → `git switch main && git pull` → show the merge commit.

---

## Final report

In Spanish:
1. How locale and theme are wired and how they survive an import.
2. F1 and F2 as done (and the `archive` version chosen, with its release date).
3. Files created / modified, grouped by pass.
4. Decisions you took on your own and why.
5. Gates and CI result.
6. Phone test: issues and fixes.
7. PR link and merge commit hash.

Step 8 (attachments) does not start until I ask for it.
