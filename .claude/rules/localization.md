---
paths:
  - "lib/l10n/**"
  - "l10n.yaml"
  - "lib/features/settings/**"
  - "lib/app/**"
---

Covers the `gen_l10n` set-up, the ARB files and how the in-app language and
theme are applied; moved from the old `CLAUDE.md` §7 ("Localisation") and
§2 ("Language and theme providers").

# Localisation, language and theme

## ARB files and gen_l10n

- `gen_l10n` with `.arb` files under `lib/l10n/`, configured by `l10n.yaml` at
  the repository root. The generated `AppLocalizations` classes are written to
  `lib/l10n/` too (no synthetic package).
- **Template language: English.** `app_en.arb` is the template: it defines
  every key, each with an `@key` description. `app_it.arb` and `app_es.arb`
  carry the same keys.
- **Fallback locale: `en`.** The device locale is matched by language code
  (`it_CH` → `it`); any other language falls back to English.
- **Generated files are not committed.** `lib/l10n/app_localizations*.dart` is
  git-ignored: with `generate: true` in `pubspec.yaml`, `flutter pub get`
  regenerates them (already formatted, `format: true` in `l10n.yaml`), which is
  all CI needs before analysing.
- Add every new string to all three `.arb` files in the same change. A missing
  translation is a bug, not a follow-up.

## Language and theme providers

(`features/settings/controllers/settings_controller.dart`):
`languageSettingProvider` / `themeSettingProvider` stream the stored value
only once `databaseReadyProvider` is `AsyncData`, so at start the app
shows the device language and theme until the database is open (no wrong
language after the splash), and during the reopen after an import they
keep their previous value, then follow the imported rows (they depend on
`appDatabaseProvider` through the repository). A read error is logged and
swallowed (`handleError`), which leaves them without a value = `system`.
`appLocaleProvider` (`Locale?`, `null` = device) and
`appThemeModeProvider` (`ThemeMode`) feed `MaterialApp.locale` /
`themeMode`; `SettingsController` writes. Formatting follows the chosen
locale because it goes through `Localizations.localeOf` /
`l10n.localeName`, never `Intl.defaultLocale`.
