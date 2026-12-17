# FEAT_PROMPT_12 — Fuel consumption, refuel fields (schema v10), Reports section

You are working on **Vehicle History** (`C:\Code\Vehicle-History`, or `C:\WORK\Code\Vehicle-History` on the personal PC — detect which one you are in). Steps 1–11 are on `main` (last: step 11, units of measurement, PR #22, schema v9, version `0.11.0+13`). Roadmap:

| Step | Content |
| --- | --- |
| **12** | **Fuel consumption + refuel fields + Reports section (per vehicle)** ← this prompt |
| 13a | Reminders inside the app |
| 13b | Local notifications |
| 14+ | Measurements, maintenance catalogue, PDF report (built on the Reports of this step) |

Work autonomously. Stop **only** at the points marked **STOP**.

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Code, identifiers, comments, commits, PR texts in **English**; `Docs/` in **Spanish**; `CLAUDE.md` and `README.md` in **English**.
- Flutter / Dart through the pinned SDK (FVM). Never touch the global Flutter.
- All rules of `CLAUDE.md` apply: **Upgrade safety** (non-destructive migration, pre-upgrade copy, data-integrity test, schema-dump CI guard), audit log on every write, soft delete, UTC timestamps, calendar dates via `CalendarDateConverter`, no hard-coded user-facing strings (IT / ES / EN), `intl` formatting, **all physical quantities stored in SI and formatted only through `UnitFormatter`** (step 11 rule — no hand-written unit symbols).
- **No new dependencies.** No chart library: charts are deferred.
- Commits: Conventional Commits, English, **no** `Co-Authored-By`, **no** "Generated with Claude Code" anywhere. Squash-merge when CI is green.
- Version bump: `0.12.0+14`. Branch: `feature/fuel-consumption`. Schema: **v10**.

---

## Goal

1. Refuel entries get their fuel fields (volume, full-tank flag, missed-refuel flag, fuel for bifuel vehicles) and the amount / volume / price-per-unit triangle in the form.
2. Consumption is **derived, never stored**, by the **full-tank chain** method: between two consecutive full tanks of the same fuel, using the odometer km already recorded on each refuel entry.
3. A new **Reports** section inside the vehicle detail, read-only, holding three reports with a shared filter: consumption, fuel spend, km over time.
4. The functional documentation (`Docs/00`–`07`, `CLAUDE.md`, `README.md`) is **audited for coherence** against what has been decided and implemented in steps 5–12, and fixed where it contradicts.

---

## Fixed decisions (do not reopen)

### D1 — Method: full-tank chain, odometer-based
- A **segment** runs from one full-tank refuel to the next full-tank refuel **of the same fuel**, in chronological order (entry date, then `created_at` for same-day ties).
- Segment km = odometer km of the closing refuel − odometer km of the opening refuel (the `log_entries.km` each refuel already requires).
- Segment volume = volume of the closing refuel **plus every partial (non-full) refuel of that fuel in between**. The opening refuel's volume belongs to the previous segment.
- Segment days = date difference.
- Consumption = volume / km, shown through `UnitFormatter.consumption` (L/100 km, km/L, mpg US, mpg UK per setting). Cost per distance = sum of amounts of the same entries / km, as € per 100 km or per mile according to the distance unit.
- A segment is **invalid** when: any refuel in `(opening, closing]` has `missed_previous = true`; km ≤ 0; volume ≤ 0; any involved refuel lacks km or volume. Invalid segments are listed but excluded from averages.
- A segment is **suspicious** (shown in amber, still counted) when the vehicle has ≥ 3 valid segments and this one deviates more than 40 % from the vehicle average. Never auto-excluded.
- Vehicle average = total volume / total km over valid segments (not the mean of segment consumptions).
- The first full tank has no segment: the UI says so ("A partir del siguiente lleno verás el consumo").
- The old `Docs/04` method (trip km per fill, consumption = trip km ÷ litres, no automatic total) is **retired**; see Pass 0.

### D2 — Fuel per vehicle and per refuel
The vehicle's existing mandatory fuel type decides the chains:

| Vehicle fuel type | Chains / refuel fuel choice | Volume unit |
| --- | --- | --- |
| petrol, diesel, other | one chain; no selector | volume (L / gal per setting) |
| hybrid, plug-in hybrid | one chain, fuel = petrol; no selector | volume |
| petrol + LPG | two chains; refuel form shows a selector petrol / LPG | volume |
| petrol + CNG | two chains; selector petrol / CNG | CNG in **kg** (no conversion, fixed), petrol in volume |
| electric | no chain; a refuel entry is just an expense: no fuel fields in the form, no Consumption report | — |

- New column `log_entries.fuel` (text code: `petrol`, `diesel`, `lpg`, `cng`, `other`; NULL for non-refuel entries). On save it is always filled for refuels: the vehicle's primary fuel, or the selected one on bifuel vehicles. Migration fills existing refuels with the vehicle's primary fuel (petrol for bifuel and hybrids; `other` for other; NULL for electric).
- Changing a vehicle's fuel type when it already has refuels with a fuel the new type does not allow is **blocked** with a message (same spirit as "cannot delete an owner with vehicles").
- CNG consumption shows as kg/100 km or km/kg following the consumption setting's shape; mpg settings fall back to km/kg for CNG with no error.

### D3 — Schema v10 (columns on `log_entries`, all NULL for non-refuel entries)
| Column | Type | Rule |
| --- | --- | --- |
| `volume` | REAL NULL, CHECK ≥ 0 | litres (or kg for CNG), stored with 3 decimals |
| `full_tank` | BOOLEAN NULL | refuels default `true`; migration sets `true` on existing refuels |
| `missed_previous` | BOOLEAN NULL | refuels default `false`; migration sets `false` on existing refuels |
| `fuel` | TEXT NULL | see D2; migration fills existing refuels |

Price per unit is **not stored**. Amount is the existing `cost_cents`. Migration v9 → v10 adds the columns and runs the fill for existing refuels in the same migration. Pre-upgrade copy, integrity test with a v9 fixture, schema dump, import of a v9 package: all as usual.

### D4 — Refuel form (type = refuel)
- Fields in order: date, odometer km (already required), **fuel** (only on bifuel vehicles, pre-selected to petrol), **volume**, **price per unit** (form-only), **amount** (existing), **Depósito lleno** switch (default on), **Me salté un repostaje antes de este** checkbox (default off, with a one-line helper text), description, attachments.
- **Triangle**: the user fills any two of amount / volume / price per unit; the third is computed live and stays editable. Editing one of the three recomputes the last-edited-last one (track which two the user touched last). Price shown per display volume unit (€/L, €/gal, €/kg), computed from SI values.
- Volume is optional: without it the entry is saved as a plain expense and stays out of the chain (no error). With `full_tank` on and no volume, the switch is ignored for the chain.
- Volume input: decimals allowed (2 for display), parsed through `UnitFormatter.volume`. Existing step-11 integer rule for km stays.
- Soft validations (warn, never block): price per litre outside 0.5–3.5 €/L equivalent; volume > 200 L; same for kg.
- Existing refuel entries open with the new fields empty / default and can be completed.
- Electric vehicles: refuel type keeps only the existing fields.

### D5 — After saving a refuel
- Right after saving (and in the entry detail), if the entry closes a segment, show the segment: consumption, km, days, cost per distance. If it is the first full tank: the "next full tank" message. If the segment is invalid: say why in one line. If suspicious: amber line "Consumo muy distinto de la media. ¿Faltó un repostaje?" linking to the edit form (the flag is set only from the form; reports never write).
- The entry detail of a partial refuel says it is counted in the next full tank's segment.

### D6 — Reports section (vehicle detail, option 1)
- New tab/entry **Informes** in the vehicle detail, next to Historial and Kilometraje (use whatever navigation pattern those two use). Read-only. Visible on archived vehicles too.
- Shared **filter** at the top with two mutually exclusive modes, chosen with a segmented control: **Fechas** (presets: Todo · 12 meses · 90 días · Personalizado with two date pickers) or **Tramo de km** (two odometer values, prefilled with the vehicle's first and last reading, entered in the display unit). Default: Fechas · Todo. The filter is in-memory UI state, not a setting.
- A segment belongs to a filter when its closing refuel falls inside it (date mode) or its closing km falls inside it (km mode).
- **Report 1 — Consumo**: hidden on electric vehicles. Summary card: vehicle average consumption, average cost per distance, total volume, total spent, number of valid segments, and an explicit **coverage line**: "Media calculada sobre X km (N días) de los Y km (M días) del tramo" — X and N are the sum of the valid segments only. Averages are computed **only** over valid segments; km, days and refuels that fall in invalid segments or outside any segment are never estimated, interpolated or assumed, and the coverage line makes that visible. Then the segment list, newest first: opening → closing dates, km, volume, consumption, cost, state badge (valid / invalid with reason / suspicious in amber). On bifuel vehicles a fuel chip switches between the two chains. Tapping a row opens the closing refuel entry.
- **Report 2 — Gasto en carburante**: total spent, number of refuels, average price per unit, spend per month (table, no chart) for the filtered refuels (all refuels with an amount, chain or not).
- **Report 3 — Km frente a tiempo**: from odometer readings in the filter: total km, days, km/day, km/month; list of consecutive readings with km and days between them (same-day readings grouped, never divide by zero).
- Everything through `UnitFormatter`; money through the existing money helpers.

### D7 — Kilometraje tab
- Unchanged, except each row also shows the days since the previous reading. The range logic lives in Reports.

### D8 — Reminders (for context, not for this step)
- No km/day projection will be built: reminders will trigger when the odometer passes their km threshold or their date arrives. Do not leave hooks for projection.

### D9 — Backup / Drive / import
- New columns travel like any other. A v9 package imports into v10 (migration applies on import as usual). No manifest change.

---

## Passes

### Pass 0 — Documentation coherence audit and plan (then STOP)
This pass is as important as the code, and it is the one where skimming costs the most. **Before starting it, tell me in one line that Pass 0 needs the highest effort level and ask me to confirm it is set** (you cannot change it yourself; I will). Quality bar for the report: every item has file, line, what it says, what it should say; a report with no file/line references, or that concludes "everything is coherent" without having listed what was checked file by file, is incomplete — do not deliver it, redo the audit. For Passes 1–7 a normal effort level is fine; say so when Pass 0 is accepted so I can lower it. Read **every** file in `Docs/` (`00`–`07`), `CLAUDE.md` and `README.md` end to end, plus the current schema and the entry form. Then produce, in Spanish:

1. **Contradictions with what is implemented today** (steps 5–11): any sentence describing behaviour, fields, rules or screens that the code does differently or that no longer exists. Known example: `Docs/04` "Repostajes y consumos" describes the retired trip-km method and says the total is not computed. Also check `Docs/02` LogEntry refuel fields, `Docs/03` features list, `Docs/01` concept, `Docs/06` settings/units, `Docs/05` sync wording that still mentions "km entero", `Docs/00` roadmap and status, `README.md` status.
2. **Contradictions with the decisions of this prompt** (D1–D9): sentences that will become false once step 12 ships.
3. **Internal contradictions** between docs (two files saying different things about the same rule).
4. For each item: file, line, what it says, what it should say, and whether you will fix it in this step or it belongs to a later step (reminders, measurements, catalogue, PDF). Only items that are false **today or after this step** get fixed now; planned-future sections stay, clearly marked as not implemented yet.
5. Your implementation plan: migration, chain-calculation service (pure Dart, in `lib/data/...` or `lib/domain/...` following the existing layout), form changes, reports feature folder, tests. Flag any design choice that `Docs/` forbids.

**STOP 0** — wait for my answer. I will confirm the list of doc fixes before you touch anything.

### Pass 1 — Schema v10 and model
- Columns, Drift migration v9 → v10 with the fill of existing refuels, pre-upgrade copy, integrity test (v9 fixture with refuels on petrol, bifuel and electric vehicles), schema dump + CI guard, import test with a v9 package.
- Model: `LogEntry` fields, fuel code enum, mapping vehicle fuel type → allowed fuels + unit kind (volume / mass).

### Pass 2 — Chain calculation service
- Pure Dart, no Flutter: input = a vehicle's refuel entries (live ones) + fuel; output = ordered segments with state (valid / invalid+reason / suspicious), vehicle average, totals. Filter helpers for date range and km range.
- Unit tests covering: simple chain; partial in the middle; `missed_previous` breaking a segment; first full tank; same-day ties; missing volume/km; suspicious detection threshold; bifuel chains independent; electric → no chain; averages as total/total.

### Pass 3 — Refuel form and entry detail (D4, D5)
- Triangle logic unit-tested as a pure controller. Widget tests for the form in petrol, bifuel and electric vehicles.

### Pass 4 — Reports section (D6) and Kilometraje days (D7)
- Feature folder `features/reports/`. Widget tests: filter modes, empty states, electric vehicle hides Consumo, archived vehicle shows reports read-only.

### Pass 5 — Docs
- Apply exactly the doc fixes confirmed at STOP 0. Rewrite `Docs/04` "Repostajes y consumos" for D1–D5. `Docs/02` LogEntry refuel columns and v10 note. `Docs/03` Informes section. `Docs/00` status and roadmap; `README.md` status. `CLAUDE.md`: schema v10 in §2, version `0.12.0+14`.

### Pass 6 — Phone test (then STOP)
Build debug with the project key, install with `install -r` over `0.11.0+13`, open logs, then give me this checklist in Spanish:
1. App opens; existing entries and readings unchanged; existing refuels show empty fuel fields.
2. New refuel on the Punto: type amount and price → litres computed; change litres → price recomputed. Save with full tank → "next full tank" message.
3. Second refuel, partial, saved → detail says it counts in the next full tank.
4. Third refuel, full → after save shows consumption, km, days; same figures in Informes → Consumo with a 3-row list.
5. Edit the third refuel, tick "me salté uno" → segment invalid in Informes; untick → valid again.
6. Settings → Imperial → consumption shows mpg, €/gal, miles; back to Internacional.
7. Informes filter: Fechas 90 días vs Todo; Tramo de km with two readings; Gasto en carburante and Km frente a tiempo show sensible numbers.
8. Export a package and import it back; values unchanged. Drive: one upload, no divergence.
9. Delete the test refuels (Deshacer works), confirm Informes updates.

**STOP 6** — wait for my OK.

### Pass 7 — Ship
Fix findings, analyze + tests, commit, push, PR with a short English description (what, schema v10, docs audited, how tested), CI, squash-merge, delete branch. Final report in Spanish: PR number, version, schema, doc fixes applied, anything deferred.
