---
paths:
  - "lib/**"
  - "test/**"
---

Covers the layering, what a controller is, the Riverpod conventions and
routing / user feedback; moved from the old `CLAUDE.md` §4 ("Layering
rule", "What a `controllers/` file is", "Riverpod conventions",
"Routing"). The data layer itself is in `.claude/rules/database.md`.

# Architecture: layers, Riverpod, routing

## Layering

**Layering rule.** Models, database and repositories live **only** in `data/`
and are shared between features. Everything under `features/` is presentation:
screens, feature-local widgets, and the state that drives them. A feature never
talks to the database directly — always through a repository.

**What a `controllers/` file is.** A controller is a Riverpod notifier holding
the state of one screen, or of one screen-sized piece of UI, and exposing the
actions that screen can perform. It calls repositories; it never touches Drift,
`googleapis` or any plugin directly. It contains no widgets.

## Riverpod conventions

- Providers live next to what they expose: repository providers in `data/`,
  screen controllers in that feature's `controllers/`.
- Prefer `Notifier` / `AsyncNotifier` over `StateProvider` for anything with
  more than a single field or a single action.
- Widgets read state with `ref.watch` and trigger behaviour with
  `ref.read(...).method()`. No business logic inside `build`.
- A single `ProviderScope` wraps the app in `main.dart`. Never hold a
  `ProviderContainer` in a global variable.
- No code generation (`riverpod_generator` / `riverpod_annotation` are not
  used). Data providers (`appDatabaseProvider`, `databaseReadyProvider`,
  repository providers) are in `lib/data/data_providers.dart`.
- Read state that only mirrors the database is a `StreamProvider` /
  `FutureProvider` (`.autoDispose`, `.family` for an id from the path), so
  screens refresh after every write. Forms use an `AsyncNotifier` family
  keyed by the edited id (`null` = create) whose `save` returns an
  `ActionResult`; controllers map exceptions to `ActionError` and widgets
  turn it into a localised message (`shared/utils/`). Never show raw
  exceptions.
- Screen-scoped state that is not in the database, such as the history
  filters, is a `Notifier` family keyed by the id from the path and
  auto-disposed with the page (`logEntryFilterProvider`).
- Deletion controllers (`…DeletionController`) are **kept alive**: the Undo
  snackbar outlives the page that deleted, so its callback holds the
  notifier, read before popping, never the page's `ref`. A kept-alive
  actions controller holding delete / Undo together with other actions
  (`ReminderActionsController`) is equally valid when a page has several
  actions that outlive it.
- Tests override `databaseReadyProvider` and the repository providers
  (`test/support/`), never the DAOs.

## Routing

`go_router`, configured under `app/router/`. Every route that can
be the target of a notification takes its identifiers from the path, so a
reminder can deep-link straight to the entry that produced it. Outside that
configuration, do not navigate with anonymous `MaterialPageRoute`.

- Paths are built only through `AppRoutes` (`app/router/app_routes.dart`).
- The lists live in a `StatefulShellRoute` under the `NavigationBar`
  (`HomeShell`, which also owns the add FAB): Vehicles, Reminders (an
  agenda of the overdue and due-soon reminders, `reminderAgendaProvider` /
  `ReminderAgenda`, whose length is the badge, `reminderBadgeCountProvider`;
  no FAB) and Owners. Details and forms are
  top-level routes pushed full screen on top of it; `…/new` is declared
  before `…/:id`. History entries are nested under their vehicle
  (`/vehicles/:id/entries/new`, `…/entries/:entryId`, `…/:entryId/edit`), so
  both ids are in the path; an entry reached through another vehicle's path
  is not found. Odometer readings follow the same pattern
  (`/vehicles/:id/mileage/new`, `…/mileage/:readingId/edit`), and so do
  reminders (`/vehicles/:id/reminders/new`, `…/reminders/:reminderId`,
  `…/:reminderId/edit`). The vehicle page has six tabs (`VehicleTab`:
  history, reminders, mileage, reports, documents, details), opened through
  the `tab` query parameter
  (`AppRoutes.vehicle(id, tab: …)`, e.g. `?tab=mileage`), and owns its FAB:
  "Update km" on Mileage, "New reminder" on Reminders, "Add document" on
  Documents, none on the read-only Reports, "New entry" otherwise. The Reports filter
  (`reportFilterProvider`, screen state, never stored) is kept alive by the
  vehicle page while it is open. The image viewer is the
  top-level route `/attachments/:attachmentId` (`AppRoutes.attachment`). An action that outlives its page (the odometer offer) asks the
  open vehicle page for a tab through `vehicleTabRequestProvider`.
- Screens are opened with `context.push`, so Back returns to where the user
  was. A form pops with the saved id (`context.popOrGo`), which is how the
  vehicle form gets the owner created through "New owner".
- A tapped reminder notification is opened by `ReminderNotificationsHost`
  (above the router, in `app.dart`): `router.push` of the reminder's path
  on top of what is shown, also on a cold start, or `router.go` to the
  Reminders agenda when the reminder is gone.
- An unknown id renders a not-found page, never an exception; an unknown
  path renders the router's `errorBuilder`.
- User feedback follows `Docs/03_features.md` through
  `shared/widgets/feedback.dart`: short snackbar on save, Undo snackbar
  after a delete (shown on the app-wide `ScaffoldMessenger`), long errors
  with a close button, dialogs for confirmations and blocking explanations.
- Pickers inside a form (make, model, nationality) are full-screen dialogs
  (`showSearchablePicker`, `shared/widgets/searchable_picker.dart`), not
  routes: a transient choice with nothing to deep-link to. They always end
  with a pinned "Other…" option for free text: the list helps, never blocks.
- Long forms use `SingleChildScrollView` + `Column`, not a lazy `ListView`:
  `Form.validate` only checks fields that are built.
- An offer after a save (`showOfferSnackBar`, 8 s) runs its action after
  the form is gone: it captures the messenger, the `GoRouter` (whose
  navigator shows any dialog) and a kept-alive controller before popping.
