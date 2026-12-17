FIX PROMPT 8b — `last_modified_at` must reflect every data change
Talk to Javier in Spanish. Code, comments, commit messages and PR text in English, following CLAUDE.md.
Context
Step 8 (attachments, schema v7) is merged in `main` (PR #17, commit `6c5c409`). `BackupDao.lastModifiedAt()` (`lib/data/db/daos/backup_dao.dart`) currently returns `MAX(updated_at)` over `owners`, `vehicles`, `log_entries` and `mileage_readings` only.
This value is written as `last_modified_at` in `manifest.json` and will be the basis of the startup version guard of step 9 (Drive, "one copy wins": aligned / cloud newer / local newer / divergence). Two gaps make it unsafe for that:

1. Attachments are ignored. Adding, editing (caption, order) or deleting only attachments does not move the value, so a local copy with new photos would look "aligned" with an older cloud copy and those photos could be lost on a restore.
2. Physical deletions leave no trace. Purging a vehicle, deleting an item for good from the Trash, "Empty Trash" and the automatic 30-day cleanup remove rows, so `MAX(updated_at)` can even go down.

Javier's hard requirement: data must never be lost silently. This fix is a separate PR, before and independent of step 9. Do not start any step-9 work.
Decision (confirmed by Javier)
`last_modified_at` = the latest instant at which anything the user records changed:

* `updated_at` of `owners`, `vehicles`, `log_entries`, `mileage_readings` and `attachments` (deleted rows included, as today);
* the `at` of `audit_log` rows with operation `purge` (every physical deletion).

Excluded on purpose: the `settings` table (language, theme, last export date — a preference or technical metadata, and the last export date would otherwise change the value at every export) and `import` audit rows (after an import the data is the package's; counting the import would make a freshly restored copy look newer).
Tasks

1. Preflight. `main` up to date, clean tree. Check that `pubspec.yaml` is at `0.8.0+8`; if not, tell Javier and STOP.
2. Audit the physical-deletion paths. Find every code path that deletes rows for good (vehicle purge, single permanent delete from the Trash, Empty Trash, 30-day cleanup, anything else you find, attachments included). For each, confirm it writes a `purge` row in `audit_log` in the same transaction. Also confirm nothing ever deletes or prunes `audit_log` rows. STOP and report to Javier in Spanish: the list of paths, which ones already write `purge`, which don't. If any path is missing the audit row, or `audit_log` is pruned anywhere, propose the fix and wait for his OK.
3. Implement. Branch `fix/last-modified-at`.
   * Extend `lastModifiedAt()` to the definition above (add `attachments` to the accessor's tables and `readsFrom`, keep the text comparison of ISO-8601 UTC, which is valid for `audit_log.at` only if it is stored in the same format — verify it).
   * Add the missing `purge` audit rows found in task 2, if Javier approved them.
   * Update the doc comments of `lastModifiedAt()` and `BackupManifest.lastModifiedAt`.
   * No schema change, no new dependency, no change to the manifest shape or `format_version` (only the meaning gets wider; old packages stay readable).
4. Tests (repository/DAO level, per CLAUDE.md): the value moves forward when
   * an attachment is added, its caption or order is changed, it is deleted and the delete is undone, and nothing else changes;
   * each physical-deletion path of task 2 runs;
   * it does not move when only language, theme or the last export date change, and it is not taken from an `import` audit row;
   * it never goes backwards after a purge. Run the full suite and `flutter analyze`: all green, no warnings.
5. Docs. Update `Docs/02` / `Docs/05` (wherever `last_modified_at` is described) and `CLAUDE.md` if it mentions it. Docs in their current language.
6. Version `0.8.1+9`.
7. Phone check on Javier's Xiaomi 22101316G only (serial `<serial>`), installing over the app, never uninstalling; do not touch other devices on the network. With Javier: export, then add one photo to an existing entry and nothing else, export again, and show him that `last_modified_at` in the second manifest is later. Delete the test photo and both test packages afterwards (from the phone and the PC). STOP and report.
8. Merge. Commit (Conventional Commits, English, no Claude attribution, no "Generated with Claude Code" anywhere, PR description included), push, open the PR, squash-merge when `analyze-and-test` is green, delete the remote branch, update local `main`. Report the merge commit to Javier in Spanish.

After this, remind Javier to make a fresh export to his Google Drive: his only backup (22:10) predates both the test-vehicle purge and this fix.
