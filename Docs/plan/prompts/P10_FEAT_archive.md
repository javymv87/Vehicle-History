FEAT PROMPT 10 — Archived vehicles (sold, scrapped, stolen, …)
You are working in the Vehicle History repo (`javymv87/Vehicle-History`). Read `CLAUDE.md` and the docs in `Docs/` (schema, trash, odometer, backup) before touching anything. Talk to Javier in Spanish. Code, identifiers, comments and commit messages in English. Follow the branch, commit and PR rules in `CLAUDE.md`. Work autonomously; stop only at the STOP gates below.
Roadmap change
This step becomes step 10; reminders/notifications move to step 11. Reminders must be built knowing about archived vehicles, so archive goes first. Update `Docs/00` "Estado" and `README.md` "Status" accordingly in Pass 5.
Goal
Let the user archive a vehicle that is no longer theirs or no longer in use, keeping its whole history (entries, odometer readings, attachments, trash state) and getting it out of the way in the main list — the way a chat app shows "Archived chats" at the bottom.
Archive is not the trash:

* Trash = mistake, purged after the retention period.
* Archive = finished, kept forever, read-only until reactivated. The two are independent: an archived vehicle can still be moved to the trash, and a vehicle restored from the trash keeps whatever archive state it had.

Fixed decisions (do not change, do not ask)

* Schema v8: add to `vehicles`
   * `archived_at` (ISO date-time, nullable; null = active)
   * `archive_reason` (text enum, nullable): `none`, `sold`, `scrapped`, `stolen`, `destroyed`, `given_away`, `lease_ended`, `other`
   * `archive_note` (text, nullable)
   * `archived_km` (integer, nullable) Migration adds the four columns, no data transformation. Export/import, Drive backup and the change log carry them like any other vehicle column; no special handling.
* Reasons are a fixed list, never free text. `other` + note is the escape hatch. Display labels (ARB, IT/ES/EN): IT "Nessuno / Venduto / Rottamato / Rubato / Distrutto (incidente) / Ceduto / Fine noleggio-leasing / Altro" — ES and EN equivalents.
* Archive dialog (from the vehicle detail screen, action "Archivia"): reason (required, default `none`), date (required, default today, not in the future), final km (optional, pre-filled with the latest odometer reading of that vehicle; empty if there are no readings), note (optional).
   * The final km field is an odometer reading: when it is filled (pre-filled counts), archiving inserts a normal odometer reading with that value dated `archived_at`, through the same code path and with the same validation as adding a reading by hand (so a value lower than the latest reading, or any other rule the readings screen enforces, is rejected with the same error and blocks the dialog). Equal to the latest reading is fine: the reading is still inserted, it marks the closing date. Empty → no reading.
   * `archived_km` is also stored on the vehicle as a snapshot for the banner/chip, same value as the inserted reading.
* Archived = strictly read-only. Everything is visible (entries, readings, attachments, per-vehicle screens), but no add/edit/delete actions on entries, readings or attachments, and vehicle fields are not editable. The only actions are "Riattiva" and "Sposta nel cestino". No "archive" shortcut that bypasses the dialog.
* Reactivate ("Riattiva"): always allowed, no confirmation; clears the four columns. Does not touch any odometer reading, including the one created at archive time.
* Archived vehicles are excluded from anything "current": the main list, counters, any default vehicle selection, and — to be enforced in step 11 — reminders. Make the exclusion a single, obvious query/filter so step 11 can reuse it.
* Trash interaction: "Sposta nel cestino" on an archived vehicle works as today. A vehicle in the trash is never shown in the archived list. Restore from trash → it reappears in the archived list if `archived_at` is set, in the main list otherwise.
* Version `0.10.0+12`. Branch `feature/vehicle-archive`.
* No new dependencies.

UI

* Main vehicle list: active vehicles only. When at least one archived vehicle exists (and is not in the trash), a single discreet row at the bottom, "Archiviati (n)", with an archive icon, leading to the archived list. No row when n = 0.
* Archived list: same card as the main list, plus a chip with reason + month/year (e.g. "Venduto · mar 2026") and, when present, the final km. Tapping opens the normal detail screen in read-only mode.
* Detail screen (archived): a fixed grey banner under the app bar with the archive icon: "Archiviato il 12 mar 2026 · Venduto · 184.300 km" (km omitted when null, note shown on a second line when present) and a "Riattiva" button. All add/edit affordances hidden (not just disabled). Overflow menu keeps "Sposta nel cestino".
* Detail screen (active): "Archivia" in the overflow menu, opening the dialog above.
* Colour only for state, always with icon/text. All strings in ARB (IT/ES/EN). Dates and numbers through the existing locale formatting.

Pass 0 — Read before coding (STOP)
Read the vehicle model/repository, the odometer-reading insert path, the trash logic, the export/import manifest handling and the change-log hooks. Report in a few lines: where the four columns go, where the "current vehicles" filter will live, how the odometer reading will be inserted at archive time, and anything in the existing code that contradicts the fixed decisions above.
STOP 0 — Wait for Javier.
Pass 1 — Data
Migration v7 → v8, model, repository methods: `archive(vehicleId, reason, date, km?, note?)` (transactional, with the optional reading insert), `reactivate(vehicleId)`, and the "active vehicles" / "archived vehicles" queries. Change-log entries for archive and reactivate.
Pass 2 — UI
Main list row, archived list, detail banner, archive dialog, read-only mode on every per-vehicle screen (entries, readings, attachments). Check every entry point that can create or modify data for a vehicle and make sure it is gated by the archived state, including deep paths (e.g. attachment picker, quick add from a list).
Pass 3 — Tests

* Migration v7 → v8 on a v7 fixture; export/import round-trip preserves the four columns; a v7 export imports into v8 with nulls.
* `archive`: stores the snapshot and inserts a reading dated `archived_at` whenever km is filled (greater or equal to latest); rejects km lower than latest with the readings' own validation error and writes nothing; no reading when empty; `reactivate` clears columns and keeps readings.
* Lists: active excludes archived; archived excludes trashed; restore from trash lands in the right list.
* Widget tests: archived detail shows banner and no add/edit actions; main list shows the "Archiviati" row only when n > 0.
* `flutter analyze` clean; all existing tests green.

Pass 4 — Phone test (STOP)
Build debug on the project signing key as usual. Script for Javier:

1. Open an existing vehicle → Archivia → reason "Venduto", today, km pre-filled; leave km, add a note → confirm. Vehicle disappears from the main list; "Archiviati (1)" row appears; a reading with today's date and the same km is now the last one in the readings list.
2. Open it from the archived list: banner correct, no add/edit buttons anywhere (entries, readings, attachments).
3. Riattiva → back in the main list, banner gone, everything editable again.
4. Archive again with km lower than the latest reading → blocked with the usual readings error. Correct to a greater value → a new reading with that value and today's date appears in the readings list.
5. Riattiva → the reading from step 4 is still there.
6. Archive again, then "Sposta nel cestino" → gone from both lists; restore from trash → back in the archived list.
7. Export → import on the same phone (or Drive upload → restore) → archive state preserved.

STOP 4 — Wait for Javier's results. Fix in the same branch.
Pass 5 — Docs and ship

* Docs: new section on archive (data, rules, trash interaction, final km = odometer reading); `Docs/00` "Estado" and `README.md` "Status": 10 = archive done, 11 = reminders next.
* `CLAUDE.md`: add the archive rules to the domain-rules section (read-only, independent from trash, excluded from "current", filter to reuse for reminders).
* Commit (English, Conventional Commits, no Co-Authored-By, no "Generated with"), push, PR to `main`, wait for CI, squash-and-merge when green. Report the PR number and remind Javier to install the build on both phones.
