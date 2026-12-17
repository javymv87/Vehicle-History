---
paths:
  - "lib/data/backup/**"
  - "lib/data/drive/**"
  - "lib/data/db/**"
  - "lib/data/data_providers.dart"
  - "lib/features/backup/**"
  - "test/**/*backup*"
  - "test/**/*drive*"
  - "test/**/*import*"
  - "test/**/*export*"
  - "test/**/*sync*"
---

Covers the backup package (export / import), the runtime reopen and the
Google Drive copy; moved from the old `CLAUDE.md` §2 ("Drift and schema
migrations": `last_export_at`, "Backup package", "Import safety net",
"Closing and reopening at runtime", "Google Drive copy").

# Backup package and Google Drive

`Docs/05_sync_and_storage.md` is the product reference. The version stamp
`last_modified_at` is defined in `.claude/rules/database.md`.

- **`last_export_at` and the package:** `BackupService.exportPackage`
  writes it (the export instant) **before** `VACUUM INTO`, so the package
  carries its own export date and an import shows it. If the package is not
  saved (dialog cancelled or save failed) the controller calls
  `discardExport`, which puts the previous value back (kept in
  `ExportedPackage.previousLastExportAt`); a failure inside the export puts
  it back itself. The Backup page never shows an export that left no file.
- **Backup package** (`lib/data/backup/`): a
  zip with `manifest.json`, `vehicle_history.sqlite` (a `VACUUM INTO` copy
  through `BackupDao`) and `attachments/` with the file of **every**
  attachment row, live or deleted; `format_version` stays 1, the manifest
  has `counts.attachments` and `attachments_bytes` (0 when missing, as in a
  step-6 package) and `counts.reminders` (live, open
  reminders of live vehicles; 0 when missing, in the manifest and in the
  Drive properties alike, so an older copy holding the same data still
  compares equal in `evaluateSync`). `requiredTablesAt(11)` adds `reminders`
  and `reminder_changes`. **Never in memory:** `writeBackupPackage` streams the
  files into a temporary zip with `archive`'s `ZipFileEncoder`, the
  controller saves it through `NativeFiles.saveFile` and then deletes it
  (`deleteExport`); an import copies the picked file (streamed) next to the
  database and `BackupPackageReader` reads the zip's index, inflating one
  entry at a time to disk. Only `attachments/<plain name>` entries are
  accepted (`isAttachmentEntryName`). `BackupService` does the file work
  next to the database file, behind `BackupFiles` and
  `DatabaseFileInspector` (which opens a foreign file with no migration and
  lists its attachment paths). A newer schema or format, a damaged file or
  too little free space (`freeBytes`) is rejected; an older schema is
  migrated by `runSafeUpgrade`; files missing from the package are tolerated
  and reported (`ImportPreview.missingFiles`). Every rejection
  (`BackupRejectedException`) happens before anything is touched.
- **Import safety net:** the referenced attachment files are unpacked to
  `attachments.import.tmp/`; the previous import's `pre_import` material is
  set aside (`*.pre_import.previous*`); `VACUUM INTO` →
  `vehicle_history.pre_import.sqlite`, close, `attachments/` →
  `attachments.pre_import/`, the unpacked directory → `attachments/`, the
  database file replaced (deleting the old `-wal` / `-shm`), a new
  connection opened (migration, startup cleanup, `import` audit row), and
  only then the previous material deleted (only the latest is kept). Any
  failure after the copy puts back **both** the database (from `pre_import`,
  checked to open) and the attachments directory
  (`BackupImportFailedException`); if even that fails,
  `BackupRestoreFailedException` and the material stays. Temporary files
  (`*.tmp`) never start with `vehicle_history.pre_v`, so the pre-upgrade
  rotation never touches them.
- **Closing and reopening at runtime:** `AppDatabase.close` is idempotent
  and closes the connection without waiting for the stream queries: drift's
  own close waits for every stream's done event, which a listener paused by
  Riverpod (a screen that is not visible) never takes, so it could hang.
  After an import (success or failure, not a rejection) the controller
  invalidates `appDatabaseProvider` and awaits `databaseReadyProvider`: a new
  `AppDatabase` opens the file, the cleanup runs as on any start, and every
  repository and screen provider rebuilds on the new connection (the router
  shows the progress indicator meanwhile). Anything that outlives this
  captures its messenger and `GoRouter` before the import starts.
- **Google Drive copy** (`lib/data/drive/`). `DriveAuthService` links the account
  in one mode and hands out access tokens (`DriveTokenProvider`):
  `GoogleDriveAuthService` is mode 1 (google_sign_in, **no token stored**),
  `ManualDriveAuthService` mode 2 (flutter_appauth, the refresh token in
  `RefreshTokenStore` / `SecureRefreshTokenStore`, access token in memory,
  `invalid_grant` → token deleted + `DriveAuthorizationRequiredException`,
  unlink revokes at Google then deletes in any case, a failed revocation is
  `DriveRevocationFailedException`). The mode is `DriveAccount.mode`, stored
  as `drive_auth_mode` (absent = `system`); `DriveSyncService.link(mode:)`
  refuses another mode while one is linked, `unlink` returns `false` when
  the revocation failed; `DriveAuthRouter` gives the Drive client the
  tokens of the linked account's mode. Tokens are never logged (event names
  and error codes only); `DriveHttpClient` adds the bearer token and on a
  401 gets a fresh one and resends once (bodies up to 16 MB are buffered for
  that, so a 4 MB chunk of a resumable upload survives an expiry).
  `DriveBackupClient` finds packages by `appProperties` (`vh_role=backup`,
  scope `drive.file`, visible folder "Vehicle History" found the same way),
  uploads resumable and downloads streamed. Every upload carries
  `upload_id`, `last_modified_at`, `schema_version`, `app_version`,
  `device_id` and the counts, `reminders` included
  (`CloudBackup.propertiesOf`). The last common
  point lives in the `drive_sync_*` settings (`DriveSettings` extension) and
  is written only after Drive confirmed an upload or after a successful
  restore (stamp read after the reopen). `evaluateSync` (`sync_guard.dart`)
  is the pure guard: `noAccount`, `noCloudCopy`, `cloudTooNew`,
  `noCommonPoint`, `aligned` (also when stamps and counts are equal:
  `sameContent`, recorded as the new point), `localChanged`,
  `cloudChanged`, `diverged`. `DriveSyncService` orchestrates link /
  unlink (both clear the point), check, upload (re-lists first and stops
  with `DriveCloudChangedException` if the latest copy is not the expected
  one; never over a newer schema; keeps the last `driveKeptCopies` = 3),
  and restore of the latest copy through `BackupService.importPackage`.
  `runStartupAutoUpload` is the **only automatic action**: once per start
  (`DriveController.runAtStartup`, from `DriveStartup` in the app builder,
  after `databaseReadyProvider`), upload only for `localChanged` /
  `noCloudCopy`, on an unmetered network unless `drive_mobile_data`; no
  retries, a failure shows in the status line until the next start. Right
  after linking an account with no copy, the first upload runs at once.
  The status reaches the UI as `DriveViewState` (kept-alive
  `driveControllerProvider`); `cloudChanged` / `diverged` show the home
  banner (`DriveBanner` in `HomeShell`). `BackupLock`
  (`backupLockProvider`, independent of the connection) lets one backup
  operation (export, import, upload, restore) run at a time; the startup
  upload skips if busy. The Drive package is built by
  `BackupService.buildDrivePackage`, which does not touch
  `last_export_at`. No encryption of the cloud package (Google account
  security; a deliberate decision). Google Cloud: OAuth clients Android
  (package + SHA-1 of the fixed key) and Web (`driveServerClientId` in
  `drive_config.dart`, public; its secret is never used or committed).
