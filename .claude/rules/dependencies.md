---
paths:
  - "pubspec.yaml"
  - "pubspec.lock"
  - ".fvmrc"
---

Covers why each package is in `pubspec.yaml`, what it is used for and the
current pins, and the two-week rule in full; moved from the old `CLAUDE.md`
§2 ("Tech stack"). The one-at-a-time rule is in `CLAUDE.md` §2.

# Dependencies

**Two-week rule for versions.** A dependency version (new package, upgrade,
or the version of a pinned tool or data source) must have been published on
pub.dev **at least 14 days earlier**; check the release date on pub.dev
(`https://pub.dev/api/packages/<name>` lists `published` per version). When
the newest version is younger, pin the newest one that is old enough with an
exact constraint (e.g. `archive: 4.3.0`), and relax the pin once a newer one
qualifies.

- **Backup package:** `file_picker` (the system "save
  as" / "open" dialogs, Android Storage Access Framework, so the app needs no
  storage permission and the user picks Downloads, Drive or any provider) and
  `archive` (builds and reads the `.zip` in pure Dart, so the package format is
  unit-tested without a device). `archive` is pinned with an exact
  constraint (`archive: 4.3.0`) under the two-week rule. The app version for
  the manifest is the
  constant `appVersion` (`lib/shared/constants/app_version.dart`), kept equal
  to `pubspec.yaml` by a test, rather than another plugin.
- **Attachments:** `image_picker` (camera and gallery photos,
  resized on the phone to at most 2000 × 2000 px at JPEG quality 85; Android
  13+ photo picker, so no storage permission) and `open_filex` (opens a PDF or
  other attachment with the phone's app; pinned to
  `4.7.0`, 5.0.0 being under two weeks old when it was chosen).
  `file_picker` is still used for picking files and the
  package to import, but **no longer for saving**: saving goes through the
  native channel (`.claude/rules/android.md`). No image, thumbnail, share or
  permission library: thumbnails are `Image.file` with `cacheWidth`.
- **Google Drive copy, mode 1:**
  `googleapis` 17.0.0 (Drive v3: metadata queries, resumable upload,
  streamed download), `google_sign_in` 7.2.0 (Credential Manager account
  picker + Identity `AuthorizationClient` for the scope), its implementations
  pinned by the two-week rule (`google_sign_in_android: 7.2.17`,
  `google_sign_in_ios: 6.3.6`), `google_sign_in_platform_interface` 3.1.0
  (asked directly for a token by the stored email, so no account sheet at
  every start) and `http` 1.6.0 (the bearer-token client). No
  `googleapis_auth` / extension package, no `connectivity_plus`, no
  WorkManager.
- **Google Drive copy, mode 2:** `flutter_appauth` 12.1.0
  (AppAuth-Android 0.11.1: Authorization Code + PKCE S256 in a Custom Tab,
  token refresh) and `flutter_secure_storage` 11.2.0
  (the refresh token only, AES-GCM with an Android Keystore-wrapped key).
- **Reminder notifications:** `flutter_local_notifications` pinned to the
  exact `22.3.3` (inexact zoned scheduling, the boot receiver, the tap
  payload): 23.x would force a newer `compileSdk` / Android Gradle Plugin,
  so the pin stays until the toolchain moves. `timezone` `^0.11.2` (the
  time-zone database and the `TZDateTime` the plugin schedules with) is a
  direct dependency because the code imports it. No `flutter_timezone`
  (the zone name comes from the app's own native channel), no
  `permission_handler`, no WorkManager.
