FEAT PROMPT 13b — Local notifications for reminders
Talk to me in Spanish. Code, identifiers, comments and commit messages in English. Commits without any Claude signature or attribution.
Goal
Step 13b of the roadmap: the phone shows a local notification when a reminder reaches its date, even with the app closed, and tapping it opens that reminder. Nothing else changes in how reminders work.

* Version: `0.16.0+21`
* Branch: `feature/local-notifications`
* Schema: v11, unchanged. No migration, no new table, no new column.
* Android only. iOS must keep compiling but is not configured or tested.

Read first: `CLAUDE.md`, `Docs/08_recordatorios.md`, `Docs/03_features.md` ("Recordatorios y notificaciones"), `Docs/06_settings_and_i18n.md`, `Docs/07_design_and_theming.md`. Where this prompt and the code disagree, the code wins; write down every deviation in the final report. Invent nothing.
Locked decisions

1. Only the date axis notifies. A due date by km cannot fire by itself (the app does not know the km in real time): it stays in-app only, as today. No notification when the odometer is updated.
2. Notifications are derived, never stored. Same principle as the reminder status. One pure function (the planner) takes the live reminders, today, the lead settings and the language, and returns the list of notifications to schedule. One service (the scheduler) cancels everything and schedules that list again. No table, no per-reminder flag.
3. What gets a notification: live, not completed reminders of vehicles that are active (not archived, not in the trash), that have an effective due date on the date axis. Effective = the same date the status calculation uses: single date, or anchor + applied/reference months, or the snooze date when that axis is snoozed. Reuse the existing domain code; do not reimplement the date maths.
4. Two notifications per reminder at most:
   * due soon: on (due date − lead days), using the reminder's own `lead_days` or the general `reminder_lead_days`. Skipped when the lead is 0 or when that day is today or already past.
   * due: on the due date. Skipped when that day is already past. A reminder that is already overdue gets nothing: the agenda and the badge cover it. No repeated nagging.
5. Time of day: adjustable by the owner, 09:00 local time by default (setting in decision 12). All notifications use that same time. If a notification is planned for today and that time has passed, it is skipped (the app is open, the agenda shows it).
6. Inexact scheduling. Use the inexact, allow-while-idle Android mode. Do not request `SCHEDULE_EXACT_ALARM` or `USE_EXACT_ALARM`: day precision is enough.
7. Resync points (cancel all + schedule the plan). At app start once the database is open, and after anything that can change the plan: any reminder write (create, edit, override, restore reference, snooze, unsnooze, close, complete, delete, undo), vehicle archive / reactivate / trash / restore / purge, package import, Drive restore, a change of `reminder_lead_days`, of the language, of the notifications switch or of the notification time. Prefer one place that listens to the data rather than calls scattered in every screen. A failed resync never breaks the write that triggered it: it is logged and retried at the next start.
8. Survives a reboot: scheduled notifications are restored after the phone restarts (the plugin's boot receiver + `RECEIVE_BOOT_COMPLETED`).
9. Text, localised in IT / ES / EN through ARB, fixed at scheduling time (hence the resync on language change):
   * title: the reminder title;
   * body: vehicle ("Fiat Punto · FS548KS") and the state: "Vence hoy" for due, "Vence el 3 ene 2027" for due soon. Dates with the app's date format. Follow the format rules of Docs/08. One Android channel, "Recordatorios", default importance, with the app icon as small icon (a proper monochrome notification icon, not the launcher icon).
10. Tap = deep link to the reminder detail through `go_router`, also on a cold start (notification launch details). If the reminder no longer exists or its vehicle is in the trash, open the Reminders agenda instead. The payload carries the reminder id only.
11. Notification ids: Android needs an int and reminders use UUIDs. Because every resync cancels and rebuilds everything, ids are assigned by position in the plan. No mapping is stored.
12. Settings: two new keys, both phone scope like `drive_mobile_data` (they do not travel in the package and are kept on import):
   * `notifications_enabled` (`true` / `false`, no row = `true`);
   * `notification_time` (`HH:mm`, 24 h, no row or unknown value = `09:00`). In Ajustes → Recordatorios, under the two lead rows: a switch "Notificaciones", with a help line saying that only due dates by date notify and that km due dates show in the app; and a row "Hora del aviso" with the current value in the app's time format, which opens the Material time picker. The row is disabled while the switch is off. Changing the time takes effect at once (resync). No audit row for settings (Docs/06).
13. Permission (Android 13+ `POST_NOTIFICATIONS`): never asked at first launch. Asked the first time it makes sense: when the switch is on and at least one reminder would be scheduled — after saving such a reminder, or at start if they already exist. A short explanatory dialog (ActionDialog archetype) first, then the system prompt. Asked once: a phone-scope key remembers it. If the permission is missing, the switch row shows "Bloqueadas en los ajustes del teléfono" with an action that opens the system notification settings of the app. Without permission nothing is scheduled and nothing fails.
14. Backup and Drive: nothing about notifications goes into the package or the Drive properties. Package format stays 1.
15. Debug-only test action (`kDebugMode`, never in release): in Ajustes, "Probar notificación" schedules, through the same scheduler and channel, a notification one minute ahead for the first plannable reminder, so the whole path (fires with the app closed, tap opens the reminder) can be checked without waiting days.

Dependencies
`flutter_local_notifications` is already in the agreed stack. It needs a time-zone database and the phone's zone name, normally the `timezone` and `flutter_timezone` packages: these two are new and not in the stack, so list them at Pass 0 with the reason and the alternative, if any. Apply the two-week rule of CLAUDE.md §2 to all three (exact pin when the newest release is under two weeks old).
Do not write the plugin setup from memory: read the README and changelog of the exact version you pin (manifest receivers, permissions, core library desugaring in Gradle, initialisation, scheduling API, launch details) and follow them.
Passes
Local commit at the end of each pass. No push until I say "PR".
Pass 0 — Plan (STOP)

* Read the docs and the reminder code. Report: where the effective due date is computed and how the planner will reuse it; the single listening point for resync; the exact dependency versions and their publish dates; the Android manifest and Gradle changes; the route used for the deep link.
* List every point where this prompt does not match the code, with your proposal.
* STOP and wait for my approval.

Pass 1 — Domain

* The planner as a pure function, no plugin imports, with unit tests: periodic and single-date reminders, override with the time axis disabled (no notification), snooze on the date axis, own lead vs general lead, lead 0, lead day already past, due today before and after the notification time, a notification time other than the default, overdue, completed, deleted, archived vehicle, vehicle in the trash, km-only reminder, month-end adjustment (31 Jan + 1 month), the three languages for the texts.
* The new setting keys with their scope, defaults and unknown-value behaviour, with tests. Check that an import keeps them.

Pass 2 — Android and scheduler

* Dependencies, manifest, Gradle, channel, icon, initialisation.
* The scheduler behind an interface so tests use a fake. Resync wiring at all the points of decision 7, with tests that a write triggers a resync and that a failing scheduler does not fail the write.
* Deep link from a tap, warm and cold start, and the fallback to the agenda.

Pass 3 — UI

* The switch, the help line, the "Hora del aviso" row with its time picker, the permission flow and the blocked state in Ajustes, with the shared widgets and archetypes of Docs/07. The debug-only test action. All strings in the three ARB files.
* Widget tests for the switch states and for the time row (default shown, value changed, disabled with the switch off).

Pass 4 — Docs and coherence audit

* `Docs/08_recordatorios.md`: new section "Notificaciones" (what notifies, when, resync, permission, limits: km never notifies, inexact time, phone battery restrictions can delay it) and remove "no están aquí".
* `Docs/03`, `Docs/06` (the new keys and their scope), `Docs/00` (Estado and roadmap), `README.md`, `CLAUDE.md` where they mention notifications.
* Align the roadmap text with what the owner already decided, wherever the docs still say otherwise: after 13b come measurements with thresholds (thresholds from the vehicle manual, editable like reminders), then the customisable PDF report; later the consumption chart and the Drive copy selector. Discarded for good: the editable maintenance catalogue (`MaintenanceType`; `ReminderKind` + "Otro" covers it) and `OwnerDocument` with any licence / ID reminder (the owner's documents are his attachments). Docs/00, Docs/03 and Docs/08 still present these as planned.
* Report every inconsistency found and fixed.

Pass 5 — Phone (STOP before PR)
The phone is connected by cable or wireless debugging and unlocked. Do all you can alone through adb; tell me "Conecta el teléfono" and wait if it is not there.

1. Install 0.16.0+21 over 0.15.0+20 without uninstalling. Data intact.
2. The Punto has no reminders now. Create through the app UI the test reminders you need (single date tomorrow, periodic due in a few days with a lead, one km-only, one already overdue).
3. Check the permission dialog and the system prompt appear once, in light and dark, and take screenshots of the Ajustes section in its three states (on, off, blocked).
4. Verify the pending notifications match the planner (plugin pending list in the debug log, and `dumpsys alarm` for the package).
5. Use "Probar notificación": close the app (swipe it away), wait, confirm with `dumpsys notification` and a screenshot of the shade that it fired, tap it and confirm the reminder detail opens. Repeat with the app in the background.
6. Reboot the phone and check the pending list is restored.
7. Delete a test reminder and check its notifications are gone; change the language and check the pending texts changed; change the notification time and check the pending notifications moved to the new time, then put it back to 09:00.
8. Delete every test reminder and entry you created, through the app UI, and leave the phone clean. Remove your temporary files from phone and PC.
9. `flutter analyze` and the full test suite green.
10. STOP. Final report in Spanish:
   * what was done per pass, numbered decisions and deviations;
   * what you could not verify (in particular whether the phone's battery saver delays or blocks notifications when the app has been closed for a long time — say what the owner should set if so);
   * "Qué mirar tú": a three-minute checklist on the phone, with the screenshots to compare.

When I answer "PR": push, open the PR, wait for `analyze-and-test` green, squash-merge, delete the branch, back to `main`.
Never

* No schema change, no migration, no write to the audit log for settings.
* No exact-alarm permission, no foreground service, no background worker.
* No notification for km due dates.
* No AI inside the app, no import feature for reminders.
* No dependency beyond the three named above without asking at Pass 0.
* No hard-coded user-facing string; no colour without icon and text.
* No direct write to the phone's database.
