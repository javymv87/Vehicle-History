# DOCS_PROMPT — Translate `Docs/` from Italian to Spanish

You are working on the Flutter project **Vehicle History** (repo `javymv87/Vehicle-History`,
local path `C:\Code\Vehicle-History`). This is a **documentation-only** change.

## Decision (already taken, do not ask again)

| Item | Decision |
| --- | --- |
| `Docs/` (8 files) | translated from **Italian** to **Spanish** |
| `CLAUDE.md` | stays in **English** (only its language-policy mentions change) |
| `README.md` | stays in **English** (only its language-policy mentions change) |
| Code, identifiers, comments, commits, PR texts | stay in **English** |
| Why | the owner is a native Spanish speaker and reviews `Docs/` as the product source of truth |

Work autonomously. Stop **only** at the points marked **STOP**.

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Every message, question, STOP report and the final report are in
  Spanish. Commit messages and PR texts stay in English.
- **Faithful translation, not a rewrite.** Translate meaning exactly. Do not add, remove, merge,
  reorder, summarise, "improve" or reinterpret any rule, field, example or decision. Same
  sections, same order, same lists, same tables, same number of items.
- If a sentence is ambiguous in Italian, translate it keeping the ambiguity and **list it in the
  final report**. Do not resolve it yourself.
- **You never commit, push, create or switch branches, or open PRs.** You propose; I run git.
- Touch **only** the files listed in Pass 2 and Pass 3. No code, no `pubspec.yaml`, no `.github/`.
- No Flutter commands are needed for this task.

---

## Pass 0 — Check

1. Current branch is **`docs/translate-docs-to-spanish`** and `git status` is clean.
   If the branch is `main` → **STOP** and ask me to run `git switch -c docs/translate-docs-to-spanish`.
2. `Docs/` contains exactly `00_README.md` … `07_design_and_theming.md`. If not → **STOP**.

## Pass 1 — Read

Read fully: all 8 files in `Docs/`, `CLAUDE.md`, `README.md`.
Then search the whole repo (excluding `.git/`, `build/`, `.dart_tool/`) for every place that states
the language of `Docs/`: e.g. `Italian`, `italiano`, `in italiano`, `(Italian)`. List them.

## Pass 2 — Translate `Docs/`

Translate the 8 files in place, **keeping the same file names**.

Style:
- Neutral, clear Spanish. Short sentences, technical register, no regionalisms.
- Keep Markdown structure identical: heading levels, lists, tables, code blocks, bold, links.
- Relative links between docs (e.g. `03_features.md`) keep working; link text is translated.
- **Do not translate:** table and field names (`LogEntry`, `MaintenanceType`, `MaintenanceRule`,
  `MileageReading`, `AuditLog`, `Settings`, …), file and folder names, package names, code,
  enum-like values in backticks, and the proper name of the backup approach **"Strada A"**
  (it is referenced with that name in `CLAUDE.md`). The first time "Strada A" appears, you may add
  a short Spanish gloss in parentheses.

Glossary — use these terms consistently in every file:

| Italiano | Español |
| --- | --- |
| scadenza | vencimiento |
| scadenza vicina / superata | vencimiento próximo / vencido |
| promemoria | recordatorio |
| voce (del registro) | entrada |
| storico | historial |
| storico km | historial de kilometraje |
| chilometraggio | kilometraje |
| manutenzione | mantenimiento |
| tagliando | servicio de mantenimiento |
| riparazione | reparación |
| rifornimento | repostaje |
| consumo | consumo |
| spesa | gasto |
| controllo / controllo-misura | control / control con medición |
| sostituzione | sustitución |
| revisione (obbligatoria) | inspección técnica obligatoria |
| freni per asse | frenos por eje |
| disco + pastiglie / tamburo + ganasce | disco + pastillas / tambor + zapatas |
| proprietario | propietario |
| patente / carta d'identità / permesso di soggiorno | permiso de conducir / documento de identidad / permiso de residencia |
| impostazioni | ajustes |
| tema chiaro / scuro | tema claro / oscuro |
| colore seme | color semilla |
| guardia di versione | control de versión (version guard) |
| backup / ripristino | copia de seguridad (backup) / restauración |

If a term is not in the glossary, choose one Spanish term and keep it consistent across all files.
Report the terms you chose in the final report.

Language-policy lines inside `Docs/` (at least the first lines of `00_README.md` and the
"Nota" section of `06_settings_and_i18n.md`) must now say that `Docs/` is in **Spanish**,
code in English, and the UI translated into IT / ES / EN.

## Pass 3 — Update language-policy mentions outside `Docs/`

Change **only** the statements about the language of `Docs/` found in Pass 1, from Italian to
Spanish. Expected at least:
- `CLAUDE.md`: introduction ("conceptual documentation in `Docs/` (Italian)") and the folder tree
  comment for `Docs/`.
- `README.md`: the "Project structure" tree comment, the "Documentation" section and the
  "Language policy" section.

Keep `CLAUDE.md` and `README.md` in English. Make no other edits to them, even if you notice
something else outdated: list it in the final report instead.

## Pass 4 — Self-check

- Every Italian file now reads entirely in Spanish; no leftover Italian sentences
  (search for common Italian words: ` della `, ` degli `, ` sono `, ` viene `, ` anche `, ` perché `).
- Section count and table row count per file are unchanged versus `main`
  (compare with `git diff --stat` and by reading the diff).
- All relative links resolve.

---

## Final report

In Spanish. Give me:
1. Files modified.
2. The language-policy mentions changed (file + line).
3. Terms chosen outside the glossary.
4. Ambiguous Italian sentences you translated keeping the ambiguity.
5. Anything outdated you noticed but did not change.
6. Suggested commit message, e.g. `docs: translate the conceptual documentation to Spanish`
7. Suggested PR title and a short PR description that fits `.github/pull_request_template.md`.

Do not commit or push.
