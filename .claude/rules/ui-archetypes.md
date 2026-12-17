---
paths:
  - "lib/features/**/pages/**"
  - "lib/features/**/widgets/**"
  - "lib/shared/**"
  - "lib/app/theme/**"
  - "test/widget/**"
---

Covers the shared archetype widgets, the theme and the action colours;
moved from the old `CLAUDE.md` §4 ("Archetype widgets") and §6 ("UI and
theming").

# UI: archetypes, theme, action colours

## Archetype widgets

Every new or reworked screen is built from the
shared widgets of `lib/shared/widgets/` described in
`Docs/07_design_and_theming.md`, "Arquetipos" (detail, form, list and
dialog): when one does not fit, extend the widget, never copy it. They take
theme roles only (`ColorScheme` and the `StatusColors` theme extension of
`lib/app/theme/`), never literal colours.

- **Detail.** The reminder screens, the vehicle Details tab, the entry
  detail and the owner page are built on it, with `StatusCard` (no state,
  facts grid, text hero), `ListSections(embedded:)`, `DetailField.row`,
  `AppCard(padding:)` and `AppCard(action:)` (a 40 dp icon button laid over
  the label row).
- **Form.** Every form is `FormSection` cards (20 dp at the sides and between
  cards); a `FormSection` leaves 16 dp under its label.
- **List.** Every list of records is `ListRow`s in a `ListSections` (which
  builds lazily; `ListRow(value:, moreLines:, thirdLineMaxLines:)`, a
  `ListSection` without a title, `ListSections(footer:)`).
- **Dialog.** Every
  confirmation is an `ActionDialog` through `confirmAction` /
  `confirmDelete` (`shared/widgets/feedback.dart`): the title is the action
  and its object ("Delete entry", "Move to Trash"), never a question; the
  primary button is the verb, the title itself when it fits beside Cancel,
  else the verb alone (`confirmLabel:`, "Restore"); a muted context line
  says what it acts on only when the message does not already name it;
  `ActionDialog(destructive:)` paints the primary button in the error
  colour. `ActionDialog(warning:)` is an amber `StateLine` with a
  warning icon, a side effect said before confirming. A warning before a save (`confirmAction(warning: true)`,
  `ActionDialog(filled: false)`) is titled with what is wrong ("Unusual
  refuel") and its "Save anyway" is a plain text button. The fields of an
  `ActionDialog` are outlined, like form fields.
- "OK" explanations (`showInfoDialog`) and dialogs that ask for a value
  (text, number, radio choice, full-screen pickers) are not actions and keep
  their own shape.

## Theme and colours

- Material 3, with **one seed colour** generating both the light and the dark
  palette.
- Default to the OS theme, with a user override in settings.
- Actions are painted by meaning, never by name (`Docs/07`, "Colores de
  acción"): born = primary, fulfilled = the ok green, deferred = the
  due-soon amber, rule changed = tertiary, gone = error; always icon + the
  word in colour and medium weight + the rest of the line in the normal
  colour, through `ActionLabel` / `actionColor`
  (`lib/shared/widgets/action_label.dart`).

## Reports

Each vehicle has an in-app, read-only Reports tab
(consumption, fuel spend, distance over time). The PDF reports (expenses,
by type, fuel, general) come later, built on them.
