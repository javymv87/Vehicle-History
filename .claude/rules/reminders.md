---
paths:
  - "lib/data/**"
  - "lib/features/reminders/**"
  - "lib/features/entries/**"
  - "tool/reminders/**"
  - "test/**"
---

Covers how reminders are implemented (tables, status, closing, loading,
notifications);
moved from the old `CLAUDE.md` §2 ("Drift and schema migrations",
"Reminders").

# Reminders

`Docs/08_recordatorios.md` is the source of truth.

- **Tables.** `reminders` (`TechnicalColumns` + vehicle, `kind`,
  title, note, `source`, `manual_ref`, the reference `ref_interval_km` /
  `ref_interval_months` or a one-shot `due_date`, the anchor
  `last_done_date` / `last_done_km`, `last_entry_id` → `log_entries`
  `ON DELETE SET NULL`, the override `override_active` /
  `applied_interval_*` / `override_reason` / `override_at`, the own lead
  `lead_days` / `lead_km`, the snooze `snooze_until_*` / `snooze_reason`,
  `completed_at`) and the append-only `reminder_changes` (one row per write,
  in the same transaction, with the state **after** the change; codes
  `ReminderChangeType`, Dart `applyOverride` = code `override`).
- **Table CHECKs** (all `customConstraints`, the table was created whole):
  recurring xor one-shot; an anchor day on recurring ones and an anchor km
  with any km axis, reference **or applied**; an override never disables
  both axes; only a one-shot completes; a non-blank title.
- **Snooze.** A snooze counts only on
  an axis the criterion in use has (`Reminder.hasTimeAxis` /
  `hasKmAxis`, `activeSnoozeUntilDate` / `activeSnoozeUntilKm`, which
  `evaluateReminder`, `isSnoozed` and the screens read); every write that
  can remove an axis (override, edit, restore reference) stores
  `withoutStaleSnooze()`, and the history shows the cancellation by
  comparing the change's snapshot with the one before (no schema
  change).
- **One per kind.** The partial unique index
  `reminders_one_per_kind` (one live, open reminder per kind and vehicle,
  `other` / `other_document` excepted) is a `@TableIndex.sql`, so it is in
  the dump; the repository checks the rule first
  (`ReminderKindAlreadyUsedException` → `ActionError.reminderKindInUse`).
- **Catalogue.** `ReminderKind` (`lib/data/models/reminder_kind.dart`) is the fixed
  catalogue of 85 kinds in 12 groups, with `appliesTo` (a picker filter
  only), `closingEntryTypes`, `markDoneEntryType` and `uniquePerVehicle`;
  a test pins the exact list, which the loading procedure writes.
- **Status** is
  **never stored**: `evaluateReminder` (`reminder_status.dart`, pure) with
  `CalendarDate.addMonths` (day clamped), the global `ReminderLead`
  (`reminderLeadProvider`) and the vehicle's `current_odometer_km`.
- **Closing.** `ReminderCloser` (`lib/data/repositories/`) is the one close, joined to
  the transaction of `DriftLogEntryRepository.create` / `update`
  (`closesReminderId`) and used by `DriftReminderRepository.close` /
  `markDone`; `ReminderCloser.checkEntry` is pure, so the entry form and
  the mark-done dialog show its refusals inline. Rule refusals are
  `ReminderRuleException` (`ActionError.reminderRule`) or
  `InvalidFieldException` reasons (`beforeAnchor`, `belowAnchor`,
  `notLater`, `required`). Once a `close` change exists
  (`ReminderRepository.hasBeenClosed`), `update` refuses a change of kind
  or of recurring / one-shot (`ReminderRule.alreadyClosed`) and the form
  disables both (`ReminderFormData.kindLocked`).
- **Notifications** (`Docs/08`, "Notificaciones") are **derived, never
  stored**: no table, no column, no audit row. `planNotifications`
  (`lib/data/models/notification_plan.dart`, pure) derives the plan from
  `watchActiveAcrossVehicles`, the lead and the phone's
  `NotificationSettings`: date axis only (`evaluateReminder(...)
  .effectiveDate`; the km never add nor remove one), at most a due-soon and
  a due notification per reminder, texts through the `NotificationTexts`
  interface (`L10nNotificationTexts` in `features/reminders/widgets/`, so
  the data layer imports no l10n). `ReminderNotificationsController`
  (kept alive) is the **only** resync point: it listens to the reminders,
  the lead and the settings, the `ReminderNotificationsHost` widget
  (`app.dart`) gives it the language, the start and the resume, and a
  resync (which waits for the stored language, `notificationLanguageProvider`,
  so nothing is scheduled in the device language at start) replaces only
  the pending notifications through the
  `NotificationScheduler` interface (`lib/data/notifications/`:
  `LocalNotificationScheduler` on Android, `NoopNotificationScheduler`
  elsewhere, `FakeNotificationScheduler` in tests). No screen or repository
  calls the scheduler; a resync error is logged, never thrown. Ids are the
  position in the plan, skipping the ones shown in the tray; the payload is
  the reminder id only. The three settings keys are `device` scope. Never
  an exact-alarm permission, a foreground service or a background worker.
- **Loading from a manual.** Reminders are loaded from a manual only by the
  procedure of `Docs/08` on an exported package
  (`tool/reminders/insert_reminder.sql`, `/load-reminders`,
  `reminders_runbook_sql_test.dart`), never by app code.
