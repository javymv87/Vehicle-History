# REFACTOR PROMPT — Step 14a: shared archetype widgets (`0.13.2+17`, no schema, no visual change)

You are Claude Code in `Vehicle-History`. Read `CLAUDE.md`, `Docs/07_design_and_theming.md`
and `Docs/08_recordatorios.md` first. Spanish with the owner; code, commits and PR in
English; `Docs/` in Spanish.

Branch `refactor/shared-widgets`, version `0.13.2+17`, schema unchanged (v11). One PR,
squash-merged. Passes with **STOP**. This step changes **no pixel**: it moves the UI pieces
the reminder screens already use into `lib/shared/widgets/` so that every later screen
builds from them. The reminder screens must look exactly as they do in 0.13.1.

## Why

The reminder screens (PR #25) are the visual reference of the app. The owner wants every
screen type to follow them. Step 14 does that in four later PRs (details, forms, lists,
dialogs). This step is the foundation: the pieces, named, shared, documented, with the
reminder screens as their first consumer.

## The pieces to extract (names are locked)

| Widget | Comes from | Contract |
| --- | --- | --- |
| `AppCard` | `reminder_card.dart` | 16 dp radius, `surfaceContainer`, 16×18 padding, optional tint (`AppCardTint.ok / dueSoon / overdue / neutral`) that sets container, outline and foreground from the theme; child column with configurable gap |
| `SectionLabel` | the uppercase labels in the detail | labelSmall, uppercase, letter-spacing 0.6, `onSurfaceVariant`; optional trailing widget (a chip) |
| `StatusCard` | the status card of the detail | an `AppCard` with tint + state word with icon + hero value (headlineMedium 600) + muted line; or the two-column variant (`StatusCard.twoAxes`) |
| `StateLine` | the coloured second line of the tile | icon 16 dp + text in the state colour; used by tiles and headers |
| `AppChip` | Personalizado / Pospuesto / Menos exigente | small chip with optional leading icon, variants `neutral`, `warning` (amber container), `info` |
| `ListRow` | `reminder_tile.dart` | leading 40 dp circle icon, title, optional second and third lines, trailing column of chips; min height 72 dp, 16 dp padding, no divider |
| `ListSections` | the grouped list of the reminder tab | section header + rows, folded section variant with count |
| `EmptyState` | the empty view of the agenda | icon, line, optional second muted line (already in `async_value_view.dart`: move it here and keep `AsyncValueView` delegating) |
| `ActionLabel` | already `shared/widgets/action_label.dart` | unchanged |
| `HistoryLine` | the change rows of the detail | `ActionLabel` + the rest of the line + optional parenthetical |
| `ActionDialog` | the three reminder dialogs | title = verb, optional muted context line, body, `reason` field slot last, primary button labelled with the verb, secondary Cancelar |
| `FormSection` | the four cards of the reminder form | `AppCard` with a `SectionLabel` and a column of fields, 20 dp gap between sections |

Rule: a widget takes **theme roles**, never literal colours; every colour comes from
`ColorScheme` or the three state colours already defined for reminders (move those into
`lib/shared/theme/state_colors.dart` as a `ThemeExtension` if they are not one yet, with
light and dark values unchanged).

## Docs

`Docs/07_design_and_theming.md`, new section **"Arquetipos"**: the four screen types
(detalle, formulario, lista, diálogo) with one paragraph each on how they are built from the
widgets above, the widget table, and the rule: *una pantalla nueva o rehecha usa estos
widgets; si uno no sirve, se amplía el widget, no se copia*. `CLAUDE.md` §4: one line
pointing to that section and to `lib/shared/widgets/`. `Docs/00` Estado and README version.
Coherence audit of the files touched; report before fixing.

## Passes

**Pass 0 — Plan (STOP).** List, for each widget, the file it comes from and the reminder
widgets that will consume it; the `ThemeExtension` decision; the test files that change.
Confirm no behaviour, provider, repository or ARB change is needed (ARB keys must not
change). **STOP.**

**Pass 1 — Extract (STOP).** Create the widgets, make the reminder screens use them, delete
the local copies. Existing widget tests must pass **unchanged** (if a test needs a change,
stop and explain why). Add one golden-free smoke test per shared widget (build, find text,
light and dark). `dart format`, `flutter analyze`, full test suite. Local commit. **STOP.**

**Pass 2 — Docs (STOP).** As above. Local commit. **STOP.**

**Pass 3 — Phone check and ship.** CLAUDE.md §9. Install over 0.13.1, take adb screenshots of
the reminder detail (override case) and the vehicle tab in dark and light, and show them
next to the 0.13.1 look for the owner to confirm they are the same. Then CLAUDE.md §10:
`refactor(ui): extract shared archetype widgets`, PR, CI green, squash, delete branch,
`git switch main && git pull`.
