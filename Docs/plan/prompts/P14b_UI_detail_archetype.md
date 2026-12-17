UI PROMPT — Step 14b: the detail archetype on every detail screen (`0.14.0+18`, no schema)
You are Claude Code in `Vehicle-History`. Read `CLAUDE.md`, `Docs/07_design_and_theming.md` (sections "Una tarjeta por pregunta", "Colores de acción", "Arquetipos") and `Docs/08_recordatorios.md` (the detail as reference) first. Spanish with the owner; code, commits and PR in English; `Docs/` in Spanish.
Branch `ui/details`, version `0.14.0+18`, schema unchanged (v11). No repository, DAO, provider logic or ARB meaning changes: this step moves, groups and restyles what the screens already show, using only the shared widgets of step 14a (`AppCard`, `SectionLabel`, `StatusCard`, `StateLine`, `AppChip`, `ListRow`, `ListSections`, `EmptyState`, `HistoryLine`). If a shared widget needs an option it lacks, extend the widget (and its smoke test); never copy it. Every piece of information visible today stays visible after (it may move or fold).
How this run works
The owner is away. Pass 0 stops for his approval; after that, run Pass 1, 2 and 3 without stopping, with a local commit per pass and no push, PR or merge. Pass 3 ends with the screenshots and the review page; the owner reviews tonight and decides.
Design brief — the three screens
The rule is the reminder detail's: one card per question, the most important question first, no label that repeats what the value already says, 20 dp between cards, uppercase `SectionLabel` only on cards that hold several values.
1. Vehicle → Ficha tab (`vehicle_detail_page.dart`, the Ficha view)
Most important question: what is this vehicle and where is it now.

1. Status card (`StatusCard`, neutral tint; tinted when archived): hero = current odometer in the chosen unit ("171.000 km"), muted line = date of the last reading and its source ("lectura del 3 nov 2026" / "desde una entrada"); when archived, the state word "Archivado" with the archive icon and date instead of the muted line.
2. Identificación card: matrícula, marca y modelo, año, VIN/telaio, colore — two-column value rows (label muted left, value right), only the filled ones.
3. Motor y combustible card: tipo de vehículo, combustible (and second fuel when bifuel), cilindrata/potenza when present, the fuel-unit overrides when set.
4. Propietario card: one `ListRow` with the owner (tap → owner page).
5. Notas paragraph when present; Adjuntos stay where they are (Documentos tab).
6. Actions stay in the app bar / overflow as today.

2. Entry detail (`log_entry_detail_page.dart`)
Most important question: what was done, when, and what it cost.

1. Header row: entry-type icon in the 48 dp circle, type name + vehicle "Fiat Punto · FS548KS" (titleMedium), muted line with the closed reminder ("Cerró: Aceite de motor") when there is one, with the reminder link.
2. Status card (neutral; `ok` tint only for a refuel whose stretch consumption is valid): hero = the description (or the type name if no description); under it a two-column grid: Fecha / Km (and Coste as a third column when present). For a refuel the grid is Litros · €/l · Coste on the first row and Fecha · Km on the second.
3. Combustible card (refuel only): stretch consumption with its `StateLine` (ok / suspicious), the "X km de Y" coverage line, full tank yes/no, missed fill-up flag.
4. Medición card (measured check only): value with unit and the note.
5. Notas paragraph when present.
6. Adjuntos: the existing grid, inside an `AppCard` with `SectionLabel` "ADJUNTOS (n)".
7. Overflow unchanged.

3. Owner detail (`owner_detail_page.dart`)
Most important question: who is this and which vehicles are theirs.

1. Header row: person icon in the circle, name (titleMedium), muted line with phone / email when present.
2. Vehículos: `ListSections` with one `ListRow` per active vehicle (icon by vehicle kind, make + model, second line plate · current odometer, chip "Archivado" never here) and the folded Archivados (n) section exactly as today.
3. Datos card: the remaining fields (address, fiscal code, notes) only when filled.
4. Documentos: the attachment grid in an `AppCard` with `SectionLabel`, as in the entry.
5. Empty vehicles: `EmptyState` with the existing text.

Passes
Pass 0 — Plan (STOP). For each of the three screens, paste the list of fields and sections it shows today (from the code, not from Docs), map every one to a block of the brief above, and flag anything the brief forgot or got wrong (a field that does not exist, a section I placed badly). Propose the fix; do not invent new information. List the widget tests you will have to touch and why. STOP and wait for the owner.
Pass 1 — Screens. Implement the three screens. Widget tests: update only finders that looked for structure that moved; every test change explained in one line in the commit body. Gates green. Local commit.
Pass 2 — Docs. `Docs/03_features.md` (the three screens as they are now), `Docs/07` "Arquetipos → Detalle" with the three as examples, `Docs/00` Estado, README and CLAUDE.md version line. Coherence audit; fix what the audit finds (report it in the commit body). Local commit.
Pass 3 — Screenshots and review page (no phone interaction beyond navigation). CLAUDE.md §9: `adb devices -l`, model check, install over 0.13.2. Before installing, capture the before of the three screens in dark and light on 0.13.2; after installing, the after. Screens: Ficha of the Punto, the detail of one maintenance entry and of one refuel entry, the owner page. Switch theme through Settings and restore Oscuro at the end. Do not create, edit or delete any data. Then write `review/14b.html` in the repo root (untracked, not committed): one row per screen, before left / after right, dark then light, numbered, with one line on what changed and why. End with the section "Qué mirar tú": the numbered list to answer with "N ok" or "N rehacer: …", and anything you could not verify.
Stop there. Do not push. The owner will answer by number; apply his changes, recapture only the screens he named, and wait for "PR" before CLAUDE.md §10.
