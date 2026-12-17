PROMPT PARA CLAUDE CODE — Adelgazar `CLAUDE.md` sin perder ninguna regla
Repositorio: `C:\Code\Vehicle-History`. Parte de `main` actualizado (`git pull`; debe estar en `1c753e0` o posterior).
Trabajas en autonomía y sin STOP. Es una tarea solo de instrucciones y documentación: no tocas `lib/`, `test/`, `android/`, `ios/`, `tool/`, `pubspec.yaml`, la versión, el esquema ni la CI. Háblame en español; commits y contenido de `CLAUDE.md` y de las reglas en inglés.
1. Problema y objetivo
`CLAUDE.md` tiene 1.228 líneas y se carga entero en todas las sesiones de Claude Code. Solo la §2 (Tech stack) ocupa 644, y su apartado "Drift and schema migrations" unas 450. Eso cuesta contexto en cada sesión y diluye las reglas importantes.
Objetivo: `CLAUDE.md` en unas 300 líneas como máximo, con cero reglas perdidas y ningún cambio de significado. Es una mudanza, no una reescritura: puedes acortar redacción repetida, pero toda regla sigue existiendo, con la misma fuerza (must, never…), en el destino que le corresponda.
2. Destinos (criterio de reparto)
Cada frase del `CLAUDE.md` actual acaba en uno de estos destinos:

1. Se queda en `CLAUDE.md`: lo que hace falta en cualquier sesión, toque los archivos que toque. Por ejemplo: identidad del proyecto; stack en forma de lista corta; reglas no negociables (§3); working method (§9); contribution workflow (§10); quality gates (§8); convenciones de tipos de datos en su forma esencial (§11); planning (§12); la lista de invariantes de dominio (§5) en una línea cada uno, con enlace a la sección de `Docs/` que los desarrolla; y un índice de los archivos de `.claude/rules/` con una línea de qué cubre cada uno.
2. `.claude/rules/<tema>.md` con ámbito por rutas: reglas técnicas que solo importan cuando se tocan ciertos archivos. Candidatos (ajústalos a las carpetas reales del repo):
   * Drift, migraciones, upgrade safety, datos de referencia → `lib/data/**`, `drift_schemas/**`, `test/drift/**`, `build.yaml`.
   * Canal nativo, manifiesto, Gradle, firma → `android/**`.
   * Arquetipos de UI, tema, colores de estado y de acción → páginas y widgets (`lib/**/pages/**`, `lib/**/widgets/**`, `lib/shared/**`).
   * Riverpod, capas, `controllers/`, routing → `lib/**`.
   * Localización y ARB → `lib/l10n/**` (o donde estén los ARB).
   * Backup, paquete, Drive → los archivos de esas features. Un tema por archivo, sin solapamientos. Si una regla vale para dos ámbitos, va en el archivo más general y no se duplica.
3. Ya está en `Docs/` (documento base): si la regla de `CLAUDE.md` repite lo que dice `Docs/`, se sustituye por un enlace. Antes compruebas que `Docs/` dice lo mismo; si no coincide con el código, gana el código y corriges `Docs/` (como en el PR #31).
4. Es historia (p. ej. "v2 añadió…, v3 añadió…", "desde el paso N"): sale de `CLAUDE.md`. Compruebas que está en `Docs/02` o en el PRD correspondiente; si no está, la añades al anexo "Texto mudado" del PRD que toca (los PRD congelados admiten ese anexo, como hizo el PR #31).

3. Formato de las reglas con ámbito

* El formato del frontmatter de rutas tiene errores conocidos según la versión de Claude Code (algunos formatos se ignoran sin avisar). Mira la versión instalada (`claude --version`) y la documentación oficial (`https://code.claude.com/docs/en/memory`), y usa el formato que esa versión carga de verdad. Si no puedes confirmarlo, usa el formato documentado y avísalo en el informe.
* Al principio de cada archivo de reglas, una línea en inglés que diga qué cubre y de qué sección del antiguo `CLAUDE.md` viene.

4. Verificación de que no se pierde nada

* Antes de borrar nada, guarda el `CLAUDE.md` original fuera del repo (p. ej. `%TEMP%\CLAUDE.original.md`).
* Escribe un script (fuera del repo o en `%TEMP%`) que compruebe que cada regla del original está en algún destino. Lo hace normalizando espacios y comparando por frase o viñeta, y al final lista las que no aparecen literalmente. Cada una de esas la revisas a mano: si se reformuló, anotas dónde quedó; si falta, la restituyes.
* `flutter analyze` y `flutter test` no deben cambiar (no se toca código, pero se ejecutan igual como control).

5. Registro en la estructura de planificación

* Entrada nueva en `Docs/plan/01_intake.md`: `IN-53 — Adelgazar CLAUDE.md` (fecha 17-12-2026, estado `hecho` al fusionar, enlace al PR y al prompt). Es un chore: no lleva PRD.
* Archiva este prompt en `Docs/plan/prompts/CHORE_2026-12-17_slim_claude_md.md`.
* Fila del PR en el historial de `Docs/plan/02_planner.md` (solo documentación, versión y esquema sin cambios).
* Revisa que ningún enlace a secciones de `CLAUDE.md` (desde `Docs/`, `Docs/plan/`, `README.md` o `.claude/commands/`) quede roto por la renumeración; corrígelos.

6. Git

* Rama `docs/slim-claude-md` desde `main`. Commits en inglés (Conventional Commits), sin `Co-Authored-By` ni "Generated with Claude Code".
* Push, PR hacia `main`, espera la CI. Excepción declarada por Javier: el PR no cambia la app, así que no hay prueba en el teléfono; con la CI verde haces squash merge (`docs: slim CLAUDE.md into path-scoped rules`) y borras la rama. Si la CI falla, te detienes y me dices por qué.

7. Informe final (en español)

1. PR y commit de merge.
2. Líneas de `CLAUDE.md`: antes → después.
3. Archivos de `.claude/rules/` creados, con su ámbito de rutas y el formato de frontmatter usado (y si confirmaste que esa versión lo carga).
4. Tabla de mudanza: sección original → destino (queda / regla X / `Docs/` / PRD).
5. Resultado del script: reglas sin coincidencia literal y dónde quedó cada una.
6. Discrepancias `Docs/` ↔ código corregidas, si las hubo.
7. Qué mirar tú (1 minuto): abrir una sesión nueva de Claude Code en el repo, ejecutar `/memory` y comprobar que aparecen `CLAUDE.md` y los archivos de `.claude/rules/`; y cómo comprobar que una regla con ámbito se carga al abrir un archivo de su ruta.
