# Plantilla — prompt de Claude Code para un paso

<!--
Estructura real de los prompts del proyecto (ver los archivados en `../prompts/`,
p. ej. P12_FEAT_fuel.md, P13a_FEAT_reminders.md, P13b_FEAT_local_notifications.md).

Reglas de uso:
- Un paso = un PRD = un prompt = un PR. El prompt nace del PRD aprobado y no
  decide nada que el PRD no haya decidido.
- El prompt se escribe en inglés (como el código); Claude Code habla con el
  owner en español.
- Al lanzar el paso, el prompt se guarda TAL CUAL en
  `Docs/plan/prompts/P<paso>_<TIPO>_<slug>.md` (TIPO = FEAT, UI, REFACTOR,
  FIX, CHORE, DOCS) y se enlaza desde su PRD ("Fuente original"). Si el
  prompt se reenvía modificado, el archivo se sustituye por la versión
  nueva (la buena es siempre la más reciente).
- Un fix no tiene PRD: su prompt se archiva como `FIX_<versión>_<slug>.md`
  y se enlaza desde su entrada del intake.
- Antes de commitear el prompt: nada de contraseñas, tokens, client secret,
  correos, teléfonos ni seriales de dispositivos (`<redactado>`,
  `<correo>`, `<teléfono>`, `<serial>`).
-->

```text
<TYPE> PROMPT <step> — <short title> (`<version>`, schema <vN | unchanged>)

Talk to me in Spanish. Code, identifiers, comments and commit messages in
English. Commits without any Claude signature or attribution.

Context
- Where `main` is (last PR, commit, version, schema).
- PRD: Docs/plan/prd/PRD-<step>_<slug>.md (approved). Read it, CLAUDE.md and
  the Docs/ chapters it links before touching anything. Where this prompt
  and the code disagree, the code wins: report every deviation.
- Version `<0.N.0+B>`, branch `<type>/<kebab-description>`, schema.

Locked decisions (do not reopen)
1. <one numbered decision per line, copied from the PRD>
2. ...

Dependencies
- Any new package: named here, two-week rule (CLAUDE.md §2), exact pin when
  needed. None beyond these without asking at Pass 0.

Passes (local commit at the end of each pass; no push until I say "PR")

Pass 0 — Plan (STOP)
- Read docs and code; report where each decision lands, exact versions,
  every mismatch between this prompt and the code, with a proposal.
- STOP and wait for my approval.

Pass 1..N — Implementation
- One pass per layer (domain / data, platform, UI), each with its tests
  (CLAUDE.md §8: repositories and domain always, migrations always,
  widgets sparingly). Local commit per pass.

Pass N+1 — Docs and coherence
- Update the Docs/ chapters so they describe the app as it now is (no step
  history in Docs/), CLAUDE.md or .claude/rules/ where a technical
  convention changed, README only if the public description changed. Report every
  inconsistency found and fixed.

Pass N+2 — Phone (STOP before PR)
- CLAUDE.md §9 phone safety: `adb devices -l`, model check, install over
  the app, never uninstall. Checklist of what to verify on the phone,
  screenshots light / dark when there is visible UI.
- Review page `review/<step>.html` (git-ignored), numbered before / after,
  when the step changes screens.
- Clean the test data you created and your temporary files.
- STOP. Final report in Spanish:
  * what was done per pass, numbered decisions and deviations;
  * what could not be verified;
  * "Qué mirar tú": three-minute checklist, screenshots to compare.

When I answer "PR": push, open the PR (template), wait for
`analyze-and-test` green, squash-merge, delete the branch, back to `main`
(CLAUDE.md §10).

Never
- <the step's hard limits: no schema change, no new dependency, no AI in
  the app, no hard-coded strings, no colour without icon and text, ...>
```

<!--
Después del merge: el PRD pasa a `fusionado` (congelado), su entrada del
intake a `hecho` y el planner registra el PR, la versión, el esquema y las
horas reales.
-->
