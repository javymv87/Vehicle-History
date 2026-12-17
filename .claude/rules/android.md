---
paths:
  - "android/**"
  - "lib/data/platform/**"
---

Covers the Android project: the app's native channels, manifest
permissions, notification receivers and icon, OAuth redirect, backup rules
and signing; moved from the old
`CLAUDE.md` §2 ("Tech stack": "Native channel" and the step-8 / 9 / 9b
notes; "Signing (Android)").

# Android: native channels, manifest, signing

## Native channels

**Native channel** (`MainActivity.kt`, Android only, wrapped by
`NativeFiles` in `lib/data/platform/native_files.dart`, faked in tests):
`vehicle_history/files` with `saveFile(sourcePath, suggestedName,
mimeType)` — `ACTION_CREATE_DOCUMENT`, then a copy to the chosen `Uri`
through `contentResolver.openOutputStream` in 64 KB chunks off the main
thread, answering `saved` / `cancelled` / an error —,
`saveFilesToFolder(files)` — `ACTION_OPEN_DOCUMENT_TREE`, then each file
copied the same way into a new document of the folder
(`DocumentsContract.createDocument`, which renames rather than overwrites),
answering the number saved or `null` when cancelled —,
`shareFiles(files)` — copies under their names to `cache/share/<n>/`,
then `ACTION_SEND` / `ACTION_SEND_MULTIPLE` through `ShareFileProvider`, a
`FileProvider` subclass (so it never merges with the one `open_filex`
declares) whose `res/xml/share_paths.xml` exposes `cache/share/` only — and
`freeBytes(path)` (`StatFs`). A `files` argument is a list of
`{path, name, mimeType}` (`NativeFile`). Used for the backup package and
for "Save to…" / "Share" of attachments, which can be too large to pass
through a channel as bytes. A second channel, `vehicle_history/network`
(`NetworkState`, `lib/data/platform/network_state.dart`), answers
`networkState()` = `none` / `metered` / `unmetered`
(`ConnectivityManager.isActiveNetworkMetered`) for the mobile-data setting
of the automatic Drive copy. A third channel, `vehicle_history/timezone`
(`DeviceTimeZone`, `lib/data/platform/device_time_zone.dart`), answers
`timeZoneId()` = `TimeZone.getDefault().id` (an IANA name), read again at
every notification resync; no `flutter_timezone`. CI does not build Android: compile it with
`fvm flutter build apk --debug` after touching it.

Saving files goes through this channel, **not** through `file_picker`.

## Manifest and Gradle

- `CAMERA` is declared in the manifest and requested by `image_picker`.
- The manifest removes, with
  `tools:node="remove"`, the `READ_EXTERNAL_STORAGE` / `READ_MEDIA_*`
  permissions `open_filex` declares: the app only opens files in its own
  private directory. `open_filex` opens a file through its own
  `FileProvider`.
- The manifest declares `INTERNET` (Flutter's template has it
  only in the debug / profile manifests) and `ACCESS_NETWORK_STATE`.
- `appAuthRedirectScheme` in `android/app/build.gradle.kts`
  is the reversed Android client id (`flutter_appauth`).
- `res/xml/backup_rules.xml` and `data_extraction_rules.xml` keep the two
  `shared_prefs` files of `flutter_secure_storage` (`FlutterSecureStorage.xml`,
  `FlutterSecureKeyStorage.xml`) out of Android's own backup and device
  transfer; everything else is backed up as before.
- **Notifications** (`flutter_local_notifications`): the manifest declares
  `RECEIVE_BOOT_COMPLETED` and the plugin's two receivers,
  `ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver`
  (boot, package replaced, quick boot), so pending notifications survive a
  reboot; `POST_NOTIFICATIONS` and `VIBRATE` come from the plugin's own
  manifest. **Never** `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`, a
  foreground service or WorkManager: scheduling is
  `inexactAllowWhileIdle`. The small icon is the vector
  `res/drawable/ic_stat_directions_car.xml` (white, monochrome, not the
  launcher icon), kept in release builds by `res/raw/keep.xml`. The plugin
  needs core library desugaring (`isCoreLibraryDesugaringEnabled`,
  `desugar_jdk_libs`) and `multiDexEnabled` in
  `android/app/build.gradle.kts`.
- Android has no
  ephemeral Custom Tab through these plugins, so the browser may keep the
  Google session (the UI says so once after linking).
- `MainActivity` has
  **no** `android:taskAffinity=""` (Flutter's template adds it): with it,
  Google's redirect lands in a new task where AppAuth has no pending request
  and the sign-in never returns to the app.

## Signing

`android/app/build.gradle.kts` loads
`android/key.properties` **if present** and signs **both `debug` and
`release`** with that fixed key, so every build installs over the previous
one (a different signature forces an uninstall, which deletes the data). The
keystore lives outside the repository (`C:\Keys\vehicle-history-release.jks`
on the owner's PC); `key.properties` and every `*.jks` / `*.keystore` are
git-ignored. Never read, print or commit them, and never ask for their
passwords. Without the file (CI, another PC) the build falls back to the
default debug signing and still succeeds. Release keeps the default minify /
shrink settings; obfuscation is not enabled.
