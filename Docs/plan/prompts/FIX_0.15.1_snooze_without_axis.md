FIX — Snooze left active when an override removes the time axis (0.15.1+21)
Talk to Javier in Spanish. Code, identifiers, comments and the commit message in English. Follow `CLAUDE.md` (single source of rules) and `Docs/08_recordatorios.md` (source of truth for reminders).
Context
During Pass 0 of step 13b (local notifications) a defect of step 13a was found:

* A reminder can be snoozed for one occurrence (`snoozeUntilDate`, with a mandatory reason, logged in the reminder history).
* An override can later change the applied criterion so that the time axis is disabled (e.g. timing belt "100,000 km or 5 years" → applied "80,000 km", time off).
* The override does not clear the snooze, and `evaluateReminder()` computes `effectiveDate = snoozeUntilDate ?? dueDate`. So the reminder keeps showing a date due (the snoozed date) and a date-based status even though, by the applied criterion, time no longer counts.

Javier's rule: what is left over from an old step is fixed first and in its own PR, before the new step. Step 13b is paused after its Pass 0 and resumes after this fix is merged. Step 13b's planner reuses `evaluateReminder()`, so it will inherit the correct behaviour automatically.
Locked decisions (Javier)

1. Domain rule. A date snooze only has meaning while the reminder has a date due. If the applied criterion has no time axis (km only), the snooze is ignored: no effective date, the status comes from the km axis alone. A one-off date reminder keeps its time axis by definition, so this does not apply to it.
2. Two layers, both required:
   * Evaluation (robustness): `evaluateReminder()` ignores `snoozeUntilDate` when the applied criterion has no time axis. This also covers rows already inconsistent on the phone or in a backup package, without any migration.
   * Write (consistent data): when an override is saved that leaves the reminder without a time axis and the reminder has an active snooze, the snooze is cleared in the same transaction, and this is recorded in the reminder history as part of the override event (e.g. "snooze until X cancelled"). The original snooze entry stays in history untouched — history is append-only.
3. Warning in the override dialog. If the reminder is snoozed and the new criterion removes the time axis, the dialog shows, before saving, an amber line (icon + text, never colour alone): "Pospuesto hasta {date}. Al quitar el tiempo se anula el aplazamiento." (translated ES/IT/EN in the ARB files). No extra confirmation dialog.
4. Out of scope: an override that keeps the time axis but changes the interval keeps the snooze as it is (it postpones one occurrence, still meaningful). Restoring the manufacturer criterion later does not bring the cancelled snooze back.
5. No schema change (stays v11). If recording the cancellation in history needs a new column, a new table or a new enum value stored in the DB that would require a migration → STOP and explain the options before writing code.
6. Version `0.15.1+21`. Branch `fix/snooze-without-time-axis`. Step 13b then becomes `0.16.0+22`.

Pass 0 — Plan (STOP)
Read `Docs/08`, `lib/data/models/reminder_status.dart` (`reminderDueDate`, `evaluateReminder`), the override and snooze write paths in the reminder repository/controllers, the history model and the override dialog. Then report to Javier, in Spanish and briefly:

* exactly where each of the two layers goes;
* how the history records the cancellation (existing event type/fields? confirm no schema change);
* whether any other path can leave a snooze without a time axis (import, Drive restore, editing a reminder's mode/kind, closing with an entry) and how it is handled — the evaluation layer must cover all of them;
* the list of tests you will add;
* any difference between this prompt and the code, with a proposal (the code wins; invent nothing).

Do not create the branch or touch files before Javier approves.
Pass 1 — Domain + write path

* Evaluation layer in `evaluateReminder()`.
* Write layer in the override save, same transaction, history entry.
* Unit tests (repositories and domain logic, per `CLAUDE.md`), at least:
   * km-only applied criterion + snooze → no effective date, status from km;
   * time axis kept + snooze → snooze still applies (unchanged behaviour);
   * one-off date reminder + snooze → unchanged;
   * saving an override that removes time with an active snooze → snooze cleared, history has the override with the cancellation, the old snooze entry is intact;
   * saving an override that removes time without a snooze → no cancellation line;
   * an inconsistent row (km-only + snooze, as in an old backup) → evaluated correctly without touching the data.
* All existing reminder tests stay green.

Local commit, no push.
Pass 2 — UI + ARB + docs

* Amber warning line in the override dialog (decision 3), ES/IT/EN in ARB, no hard-coded strings, widget test for the warning shown / not shown.
* `Docs/08`: write the rule (snooze only meaningful with a time axis; cleared when an override removes it; evaluation ignores it in any case).
* Version `0.15.1+21` in `pubspec.yaml`; `Docs/00` "Estado" and README "Status" if they list the version.
* `flutter analyze` clean, `flutter test` all green.

Local commit, no push.
Pass 3 — Phone (STOP before the PR)
Javier's rule: test on the phone before merging (no exception declared for this fix).

1. When ready say: "Listo para el teléfono; conéctalo." and wait.
2. Install over 0.15.0 without uninstalling; check in the logs that the app opens with the data intact (schema v11, no migration).
3. Prepare the case from the app's UI via adb (never by writing the DB directly): a periodic test reminder with km + months, snooze it, then an override that turns time off. Take light-mode screenshots of: the override dialog with the amber warning, the reminder detail after saving (no date due, status by km), and the history.
4. Give Javier a 2-minute checklist in Spanish, then wait for his "PR".
5. After his "PR": delete the test reminder from the UI, push, open the PR, wait for green CI, squash-merge, delete the branch, pull `main`.

Commit message (Conventional Commits, English, imperative, no Claude attribution — no Co-Authored-By, no "Generated with"): `fix(reminders): drop the snooze when an override removes the time axis (0.15.1)`
Final report (Spanish)
What changed, the tests added, PR number and merge commit, and one line: "Listo para retomar el 13b como 0.16.0+22."
