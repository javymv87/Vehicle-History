FIX PROMPT — 13a UI revision: reminders screens (`0.13.1+16`, no schema change)
You are Claude Code in `Vehicle-History`. Read `CLAUDE.md`, `Docs/07_design_and_theming.md` and `Docs/08_recordatorios.md` first. Spanish with the owner; code, commits and PR in English; `Docs/` in Spanish.
Branch `fix/reminders-ui`, version `0.13.1+16`, schema unchanged (v11, no migration, no DAO or repository change; everything here is presentation and providers). One PR, squash-merged after the phone test. Passes with STOP; nothing outside this prompt.
The owner reviewed the 13a screens on his phone and approved a redesign of the reminder detail on a design canvas. The rule behind every change here: one card per question, the most important question first, no label that repeats what the value already says.
1. Reminder detail (`reminder_detail_page.dart`) — rebuild to the approved layout
Top to bottom, 20 dp between blocks, 20 dp side padding, cards with 16 dp radius on `surfaceContainer`:

1. App bar: back · title (kind title, ellipsis) · actions: Marcar hecho (check-circle), Editar (pencil), overflow (Posponer / Quitar aplazamiento, Personalizar / Editar criterio, Restaurar referencia, Eliminar). No action is removed, they only move.
2. Header row: kind icon in a 48 dp circle · vehicle "Fiat Punto · FS548KS" (titleMedium) · under it, in `onSurfaceVariant`: the origin, "Creado a mano" or "Del manual · p. 174" (`manual_ref` when present, else the source label). The reminder title is not repeated here (it is in the app bar).
3. Status card, tinted by state (ok green, dueSoon amber, overdue red; container + outline from the state colour at low alpha, text in the state colour, icon always): first line the state word with icon ("Al día" / "Vence pronto" / "Vencido"); then the next due as the hero number (headlineMedium, 600): with one axis, that value and under it a muted line "faltan 100.000 km · sin límite de tiempo" (or "faltan 4 meses" / "hace 3 días"); with two axes, a 2-column grid "Por km" / "Por fecha", each with its value (headlineSmall) and its remaining line. This card replaces the current status line and the "Próximo vencimiento" block.
4. Criterio card:
   * no override: label "CRITERIO" (labelSmall, uppercase, `onSurfaceVariant`), the reference in one line (titleMedium) "Cada 15.000 km o 12 meses", and a muted line "Según el fabricante" plus the note when it exists ("· uso severo: 7.500 km").
   * override active: label "CRITERIO APLICADO" with, right-aligned, the chip Menos exigente (amber container, warning icon) only when `laxerThanReference`; the applied criterion (titleMedium) "Cada 100.000 km · sin límite de tiempo"; the reason and date muted ("«motivo» · personalizado el 3 nov 2026"); a 1 dp divider; the reference muted "Fabricante: cada 100.000 km o 5 años" and only for the axes that differ a second muted line "Por tiempo vencería el 3 nov 2031" / "Por km vencería a los 300.000 km"; then a right-aligned text button Restaurar referencia (it stays in the overflow too).
   * snoozed (either case): one more muted line inside this card, "Pospuesto hasta el 30 nov 2026 · «taller cerrado»", and the chip Pospuesto next to the label.
5. Última vez card: one row: history icon · label "ÚLTIMA VEZ" over "3 nov 2026 · 200.000 km" · trailing text link Ver la entrada when `last_entry_id` resolves. One-shot reminders: this card shows "Vence el 31 mar 2027" instead, and "Completado el …" when completed.
6. Historial del recordatorio: a collapsed outlined row with the change count ("2 cambios") and a chevron; expands in place to the existing change list. Collapsed by default.
7. Note and `manual_ref` beyond what the header shows: a plain muted paragraph after Última vez, only when a note exists.

Removed from the page: the per-field grey labels ("Fecha", "Cuentakilómetros", "Por distancia"), the duplicated manufacturer line for an axis equal to the applied one, the floating "Creado a mano", the always-open history, the loose warning sentence.
2. Formatting rules (shared, `reminder_texts.dart`)

* Months that are a multiple of 12 render as years: "5 años", "1 año"; otherwise "18 meses". Everywhere: detail, tiles, history lines, form hints, dialogs.
* A disabled axis under override reads "sin límite de tiempo" / "sin límite de km".
* Remaining: "faltan 850 km" / "faltan 12 días" / "faltan 4 meses" (months when ≥ 60 days, days otherwise); overdue: "hace 3 días" / "hace 1.200 km"; today: "vence hoy".
* Intervals: "Cada 15.000 km o 12 meses" (both), "Cada 15.000 km", "Cada 2 años".

3. Home → Recordatorios becomes an agenda

* Lists only overdue and dueSoon reminders of active vehicles, sections Vencidos / Próximos, ordered by urgency as today. "Al día" items are not listed.
* Empty state: "Nada pendiente" and, under it, "N recordatorios al día" (N > 0) or "Crea recordatorios desde la pestaña de cada vehículo" (N = 0).
* The badge keeps its meaning (same count as the list).
* No FAB (unchanged).

4. Vehicle → Recordatorios keeps the full plan
Sections Vencidos / Próximos / Al día and the folded Completados (n); FAB as today. This is where everything lives; Home only points at what is urgent.
5. Tile (`reminder_tile.dart`), both lists
Leading: kind icon in a 40 dp circle. Title (bodyLarge). Second line, in the state colour with its icon (16 dp): "Vencido · hace 3 días" / "Pronto · en 850 km" / "Al día · en 12.000 km · 10 meses" (the axis that comes first, then the other if any). In Home a third muted line with the vehicle ("Fiat Punto · FS548KS"). Trailing: small chips Personalizado (warning icon when laxer) and Pospuesto stacked, nothing else. Min height 72 dp, 16 dp horizontal padding, dividers off, 4 dp between tiles.
6. Form and dialogs — same language, no logic change

* Form: group the fields in cards with 20 dp gaps: Tipo y título (kind picker, title) · Criterio (Periódico | Fecha única segmented control; then intervals + anchor or the due date) · Aviso (the two lead fields with "Usar el ajuste general" as hint) · Notas (note, manual reference). Field labels stay; helper text only where a rule exists ("Obligatorio con intervalo de km").
* Dialogs (Marcar hecho, Posponer, Personalizar criterio): title = the action verb; one muted sentence of context at the top (for Personalizar: the reference criterion; for Posponer: the current due); fields; reason always last; primary button = the verb ("Posponer", "Personalizar", "Marcar hecho"), secondary "Cancelar". Personalizar: each axis is a row with its field and a "Sin límite" switch; the summary line under the fields stays.
* Restaurar referencia keeps its confirmation.

7. Docs

* `Docs/08_recordatorios.md` → sección "Pantallas": rewrite Inicio (agenda), Vehículo, Detalle (the seven blocks of §1) and the tile; add the formatting rules of §2 as a short list.
* `Docs/07_design_and_theming.md`: add the rule "una tarjeta por pregunta; la más importante arriba; sin etiquetas que repitan el valor" and the state-tinted card as the pattern for status.
* `Docs/00` Estado, `README.md` version, `CLAUDE.md` version line. Coherence audit of the three files you touched; report discrepancies before fixing.

Passes
Pass 0 — Read and plan (STOP). List the widgets and providers you will touch, confirm no DAO/repository/schema change is needed (if you think one is, stop and ask), and show the ARB keys added / removed per language.
Pass 1 — Texts and tile (STOP). §2 formatting (unit-tested, including 12 / 24 / 18 months, hours of the day never involved, disabled axes), §5 tile, §3 agenda provider and empty state, §4 sections. Widget tests updated. Quality gates green. Local commit.
Pass 2 — Detail, form, dialogs (STOP). §1 and §6. Smoke tests of the detail in the three states (no override / override laxer / snoozed) and of a one-shot. Gates green. Local commit.
Pass 3 — Docs (STOP). §7. Local commit.
Pass 4 — Phone (STOP). CLAUDE.md §9 word for word. After installing, take screenshots over adb (`adb exec-out screencap -p`) of: Home agenda with items and empty, the vehicle tab, the detail without override, with laxer override, snoozed, a one-shot, the form, and the three dialogs; show them to the owner before he touches the phone. Fix and reinstall until approved.
Pass 5 — Ship. CLAUDE.md §10: Conventional Commit `fix(ui): …`, PR, CI green, squash, delete branch, `git switch main && git pull`.
