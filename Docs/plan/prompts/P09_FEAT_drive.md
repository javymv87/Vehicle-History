# FEAT_PROMPT_9 — Google Drive backup with version guard ("Strada A")

You are working on **Vehicle History** (`C:\Code\Vehicle-History`). Steps 1–8 and fix 8b are on
`main` (last: PR #18, `ad77fd3`, schema v7, version 0.8.1+9).

| Step | Content |
| --- | --- |
| **9** | **Automatic Google Drive backup with the startup version guard**  ← this prompt |
| 10 | Reminders |

Work autonomously. Stop **only** at the points marked **STOP**. Keep the plan tight and the commits readable.

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Code, identifiers, comments, commits, PR texts in **English**; `Docs/` in **Spanish**.
- Flutter / Dart only through the pinned SDK (`fvm` / `.fvm/flutter_sdk/bin/…`). Never touch the global Flutter.
- All rules of `CLAUDE.md` apply: no hard-coded user-facing strings (IT / ES / EN), `intl` formatting, audit log, UTC timestamps, layering (controllers never call `googleapis` or a plugin directly), the two-week rule for every dependency version, zero analyzer warnings.
- **Data must never be lost silently.** The only automatic action allowed is the **upload in the "only local changed" case** (see "Already decided"). Download is **never** automatic, there is **never** a merge, and every action that would replace data the other side does not contain needs an explicit confirmation. Every download goes through the existing import safety net.
- **No schema change** unless I approve it at a STOP.
- **Secrets:** never read, print or commit `android/key.properties`, any `.jks` / `.keystore`, OAuth tokens or client secrets. Tokens are never stored in plain files or `settings` and are never logged, not even in debug.
- **Git and GitHub:** full cycle as in `CLAUDE.md` §10, with the **phone test session before the merge**. No AI attribution anywhere (commits, PR body, no "Generated with Claude Code").
- **The phone is NOT connected** while you work. Do not run `adb` until I tell you it is connected. When I do: only my Xiaomi `22101316G` (serial `<serial>`), model and serial checked before every install, always **over** the installed app, **never uninstall**, never touch any other physical device on the network. Wireless adb on this phone drops often: see the notes in your memory. An Android **emulator on this PC** is allowed for the test session (Pass 9).

---

## Already decided (Docs/05, CLAUDE.md §5)

- Two backup paths live side by side, for different uses: the **manual export / import** of steps 6–8 stays exactly as it is, and this step adds the **automatic Drive copy** (app linked to the account).
- One copy wins ("Strada A"): backup / restore of the **whole package** (the step-8 zip: database + every attachment), not a sync between two phones. No merging.
- The guard compares the local stamp and the cloud metadata with the **last common point** (the state at the last successful upload or download). Cases:
  - **aligned** → nothing.
  - **only local changed** (cloud still equal to the last common point) → **automatic upload**, no dialog: the cloud copy being replaced is already contained in the local data. A discreet status line on the Backup page is enough.
  - **only cloud changed** → offer download (local replaced), never automatic.
  - **divergence** (both changed since the last common point) → honest warning that either direction loses data, the user chooses. Nothing automatic.
  - **no common point but a cloud copy exists** (first link, new phone, after an account change or a reinstall) → nothing automatic; show both sides (dates, counts) and let the user choose upload, download or "Ahora no". On a new phone with an empty database, download is the obvious choice to put first, but still not preselected as a default.
  - **cloud copy from a newer schema** → no download offered; tell the user to update the app. Automatic upload is also suspended in this case.
  - **no cloud copy** → first upload (automatic once an account is linked, since nothing can be lost).
  - **no account** → nothing.
- At startup the app reads **only the cloud metadata** (never downloads the package).
- Manual "Subir a Drive" / "Descargar de Drive" at any time, with the same protections.
- Two account-linking modes: **system account picker** (`google_sign_in`, default) and **manual account** (OAuth 2.0 Authorization Code + PKCE in the system browser / Custom Tab, `flutter_appauth`; never a WebView; the app never sees the password; the account is not added to Android).
- The linked account is always shown ("Copia vinculada a: …") with **Cambiar de cuenta** (explicit warning: the old backup stays in the old account) and **Desvincular**. Both reset the last common point.
- The local version stamp is `last_modified_at` (`BackupDao.lastModifiedAt`, fixed in 8b): data tables and attachments plus `purge` rows; settings and imports excluded.
- Upload and download are **streamed** (never the whole package in memory), like the step-8 export / import.

---

## Pass 0 — Branch and baseline

`main` up to date and clean → `git switch -c feature/drive-backup`. Pinned SDK and attribution settings checked. Baseline gates green (`dart format`, `flutter analyze`, `flutter test`).

## Pass 1 — Read, research and decide (**STOP**)

Read `CLAUDE.md`, `Docs/02`, `03`, `05`, `06`, `lib/data/backup/`, `lib/features/backup/`, `lib/data/data_providers.dart`, the settings repository, `android/app/` (manifest, `build.gradle.kts` without reading `key.properties`).

Check on pub.dev (versions and release dates, two-week rule) `googleapis`, `google_sign_in`, `flutter_appauth`, `flutter_secure_storage` and whatever the auth bridge needs (e.g. `extension_google_sign_in_as_googleapis_auth` or `http`), plus what each needs in the manifest / Gradle. Note what the current `google_sign_in` major version requires on Android (Credential Manager, a Web `serverClientId`, the separate authorization call for Drive scopes). Then **STOP** and send me, in Spanish, a short report with your recommendation for each open decision below, and wait for my answers:

1. **Last common point without a version counter.** Docs/05 mentions "a number that grows by 1 with every change". Proposal: no counter and no schema change. The cloud file carries its stamp in Drive `appProperties` (`last_modified_at`, `schema_version`, `app_version`, `device_id`), so the check reads only the file metadata. Locally, settings keys record the **last common point**: the local stamp, the cloud stamp (or Drive `version` / `modifiedTime` of the file, say which is safer) and the account at the last successful upload or download. Local changed = local stamp ≠ recorded local stamp; cloud changed = cloud value ≠ recorded cloud value. Confirm or propose otherwise, and update Docs/05 accordingly.
2. **Where the file lives:** `drive.appdata` (hidden app folder, invisible to me in Drive) or `drive.file` (a visible folder "Vehicle History" created by the app, which I can also download by hand). Recommend one, with the consent-screen consequences.
3. **History.** Because the upload is automatic, a bad local change (a mistaken purge, a wrong import) would be uploaded too. Recommend how many previous packages to keep (N) and how the user restores an older one from the app.
4. **When the automatic upload runs:** e.g. at startup after the guard, a few minutes after the last change while the app is open (debounced), and when the app goes to the background; whether a background job (WorkManager) is worth it in this step or not. Also: what happens offline or on error (retry later, discreet notice, never a blocking dialog), and that the guard never blocks the start or the router.
5. **Mobile data:** upload / download only on Wi-Fi, ask, or always (a setting with a sensible default).
6. **Encryption of the cloud package** (CLAUDE.md "No SQLCipher": "evaluated in the backup step"). Options: none (Drive account security), or password-based encryption (a password I must not forget: lost password = lost backup). Recommend.
7. **Manual account (mode 2) in this step or later.** If it doubles the work, propose doing mode 1 now and mode 2 in a step 9b. If mode 2 is deferred, say whether `flutter_secure_storage` is still needed in this step (do not add a dependency nobody uses yet).
8. The short ordered plan of sub-features you will follow.

## Pass 2 — Google Cloud setup guide (**STOP**)

I do the Google Cloud Console work myself. Write me a step-by-step guide in Spanish:

- Project, enable the Drive API.
- OAuth consent screen: type, scopes of the chosen option, test users. **Publishing status:** explain the difference between "Testing" and "In production" for my case. In "Testing", refresh tokens for non-basic scopes expire after 7 days, which would force me to re-link every week. Tell me whether the chosen scope is non-sensitive and whether I can switch to "In production" without Google verification, and what screen I would see when linking.
- The OAuth client IDs needed for the chosen modes: Android client (package `io.github.javymv87.vehicle_history` + **SHA-1 of the signing certificate**; debug and release builds use the same fixed key, so one Android client is enough), plus a **Web client** if `google_sign_in` needs a `serverClientId`, plus the AppAuth redirect URI if mode 2 is in.
- A second Google account added as test user (needed for the "Cambiar de cuenta" test), if the status stays "Testing".

For the SHA-1: give me the `keytool -list -v` command to run **myself** on my release keystore in `C:\Keys` (tell me to check the exact file name and alias). Never run it yourself, never ask for the keystore password. I paste you only the SHA-1 fingerprint (public) and the client IDs. Client IDs go in a committed Dart constant or Gradle placeholder (they are public). Anything secret never goes in the repo. Then **STOP** until I give you the IDs.

## Pass 3 — Dependencies

Add the chosen packages **one at a time**, each pinned per the two-week rule, with the manifest / Gradle changes they need. Debug build must compile (`fvm flutter build apk --debug`; CI does not build Android).

## Pass 4 — Data layer

- `DriveAccount` model, `DriveAuthService` (sign in, silent sign in, sign out / unlink, current account email) behind an interface with a fake. Token handling as decided in Pass 1, never in plain files or `settings`.
- `DriveBackupClient` behind an interface with an in-memory fake: find the package, read its metadata only, upload streamed (resumable) with `appProperties`, download streamed to a temp file next to the database, keep / prune history as decided.
- `SyncGuard`: a **pure** function from (local stamp, cloud metadata or none, last common point or none, app schema version, account) to `aligned / localChanged / cloudChanged / diverged / noCommonPoint / cloudTooNew / noCloudCopy / noAccount`. Exhaustively unit-tested; this is the heart of the step.
- `AutoBackupScheduler` (or similar): runs the automatic upload only for `localChanged` and `noCloudCopy`, respects the mobile-data setting, never runs two uploads at once, retries later after a failure.
- Upload = existing `writeBackupPackage` → client upload → record the last common point only after the upload is confirmed. Download = client download → existing import (preview, confirmation, safety net, `pre_import`) → record the last common point only after a successful import. A failure in the middle leaves the previous last common point untouched.
- Settings keys added (codes, no schema change) and documented.

## Pass 5 — UI

- **Backup page:** "Google Drive" section: linked account or "Vincular cuenta", date of the last successful upload / download, state from the guard (in words, including "copia automática al día" / "pendiente de subir" / "error, se reintentará"), buttons **Subir a Drive** / **Descargar de Drive**, **Cambiar de cuenta**, **Desvincular**, the mobile-data setting, and the history (restore an older copy) if kept. Progress and cancellation states. The local export / import of steps 6–8 stays as it is.
- **Startup check:** after `databaseReadyProvider`, never before. Dialogs only for `cloudChanged`, `diverged`, `noCommonPoint` and `cloudTooNew` (Spanish texts as in Docs/05, updated where this prompt changes the design). Divergence and no-common-point dialogs: both options and "Ahora no", none preselected as default.
- Confirmations always say what will be replaced and the dates on both sides.
- Strings in the three ARB files; Material 3, ≥ 48 dp, dark mode, large text, 360 dp.

## Pass 6 — Tests and gates

- Unit (depth): `SyncGuard` every case and edge (no cloud copy, first link with an existing cloud copy, empty local database, equal stamps, clock skew irrelevant because stamps are compared as recorded values, divergence, newer cloud schema); automatic upload only in the allowed cases, never with a dialog-worthy case, respects the mobile-data setting, no concurrent uploads, retry after failure; upload / download orchestration with fakes (last common point recorded only on success, failures leave it untouched, download always goes through the import safety net, tokens never logged); account change and unlink reset the last common point.
- Widget (sparingly): backup page with and without an account; the startup dialogs; divergence and no-common-point dialogs have no default.
- Gates as in CI + clean-tree simulation; `fvm flutter build apk --debug`.

## Pass 7 — Documentation

`Docs/05` (the final design of the guard, the automatic upload and the last common point, file location, history, encryption decision, offline behaviour), `Docs/03` (screens), `Docs/06` if settings change, `CLAUDE.md` (dependencies and why, auth, token rule, guard, where state lives), `README.md` "Status" + `Docs/00` "Estado": step 9 done, next step 10. Version `0.9.0+10` and `appVersion`.

## Pass 8 — Commit, push, PR, CI (no merge yet)

One commit, e.g. `feat: add Google Drive backup with startup version guard`. Push, PR from the template, CI green. **Do not merge yet.**

## Pass 9 — Phone test session (before the merge)

**Wait until I tell you the phone is connected.** Then: model and serial check, install over the app, logs dumped with `logcat -d` after each step (do not rely on a background logcat), and verify every step in the pulled database / settings, not only on my word. **Never delete my Fiat Punto data.** Before starting, ask me to make a local export to Download (safety copy) and check it.

To simulate a second device, use an **Android emulator on this PC** (Google Play system image, signed in with my same Google account, the same signed APK, so the same SHA-1 works). Before step 6, propose the emulator setup to me and wait for my OK. Never use another physical device.

1. Upgrade from 0.8.1: data intact, nothing uploaded, the Backup page shows "no account".
2. Link my account (mode 1); account shown; no token in any file you can read through `run-as` (check `shared_prefs`, `files` and the database).
3. First upload (automatic, no cloud copy yet); the file exists in Drive (where decided); metadata correct.
4. Restart the app: **aligned**, no dialog.
5. Change one caption → **automatic upload** at the moment decided in Pass 1, no dialog → restart → aligned. Repeat with the mobile-data setting if Wi-Fi-only was chosen (upload waits on mobile data).
6. Emulator, first link with the existing cloud copy → **no common point** dialog → download → my data on the emulator, `pre_import` present.
7. **Cloud changed:** change something on the emulator so it uploads → restart the phone → download offered, not automatic → download → data as in the cloud, `pre_import` present.
8. **Divergence:** phone offline, change something; emulator changes something else and uploads; phone back online → restart → honest dialog, "Ahora no" changes nothing on either side, and **no automatic upload** happened.
9. History: restore the previous copy from the app (if kept).
10. Offline (airplane mode): start and manual actions fail gracefully; a pending automatic upload is retried once back online; nothing lost.
11. Change account (second test account) → warning shown → last common point reset → no automatic upload over an existing copy in that account; Unlink.
12. Mode 2 (if in this step).
13. Dark mode, IT / EN, large text on the Backup page and the dialogs.

Fix, reinstall, repeat until I say OK. Then CI green → `gh pr merge --squash --delete-branch` (no `Co-authored-by`) → `git switch main && git pull` → show the merge commit. Cleanup: delete the test packages and APKs from the phone and the PC, the test copies in Drive that are not my real backup (list them and ask before deleting anything there), and **wipe the emulator** (it holds my data and my account).

---

## Final report

In Spanish:
1. The guard: final rule, last common point, where the cloud metadata lives, when the automatic upload runs.
2. Auth: modes implemented, token handling, what happens on change / unlink.
3. Streaming of upload / download and the reuse of the import safety net; history.
4. Dependencies with versions and release dates; manifest / Gradle changes; Google Cloud setup done (publishing status included).
5. Files created / modified, grouped by pass.
6. Decisions you took on your own and why.
7. Gates and CI result.
8. Phone test: issues and fixes.
9. PR link and merge commit hash.

Step 10 (reminders) does not start until I ask for it.
