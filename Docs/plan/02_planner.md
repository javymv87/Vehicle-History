# Planner

Fuente única de la hoja de ruta: el orden de los próximos pasos, el
historial de entregas y las convenciones de numeración y versionado. Los
pedidos están en el [intake](01_intake.md); las decisiones de cada paso, en
su [PRD](prd/); cómo es la app hoy, en el [documento base](00_documento_base.md).

**Estado actual:** `0.15.1+21`, esquema v11, último PR #30 (10-12-2026).

## Próximos pasos

Antes de cada paso se corrige, aparte y en su propio PR `fix`, cualquier
posible defecto abierto en el intake ("primero y aparte"). A 17-12-2026 no
hay ninguno abierto.

| Orden | Paso | PRD | Versión prevista | Esquema previsto | Dependencias | Estado | Horas (est. / real) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 13b — notificaciones locales | [PRD-13b](prd/PRD-13b_notificaciones.md) | `0.16.0+22` | v11, sin cambios | 13a (recordatorios); fix 0.15.1 | PRD aprobado (Pass 0 hecho) | no registrado / — |
| 2 | 15 — mediciones con umbrales | [PRD-15](prd/PRD-15_mediciones_umbrales.md) | siguiente minor | abierto (¿migración?) | 13a (carga desde el manual) | PRD borrador | no registrado / — |
| 3 | 16 — informe PDF | [PRD-16](prd/PRD-16_informe_pdf.md) | siguiente minor | no registrado | 12 (Informes y su filtro) | PRD borrador | no registrado / — |
| — | Gráfico de consumo (opcional, sin orden) | — ([IN-30](01_intake.md#in-30)) | — | — | 12 | pendiente sin PRD | — |
| — | Selector de la copia de Drive a restaurar (opcional, sin orden) | — ([IN-50](01_intake.md#in-50)) | — | — | 9 | pendiente sin PRD | — |

Aplazado: la carga real de los recordatorios del Punto desde el manual
([IN-42](01_intake.md#in-42)), hasta que haya datos reales.

Desde el 17-12-2026 **cada paso registra sus horas** estimadas (al aprobar
el PRD) y reales (al fusionar), en esta tabla y en su PRD.

## Historial de entregas

Todos los PR fusionados en `main`. Fecha local del merge. Versión y esquema
tal como quedaron en `main` tras el PR (`pubspec.yaml` tenía la versión de
plantilla `1.0.0+1` hasta el paso 6). Horas: no registrado para todo el
pasado.

| PR | Título | Fecha | Paso / fix | Versión | Esquema | PRD / intake |
| --- | --- | --- | --- | --- | --- | --- |
| — | Commits iniciales: README, scaffold, CI, plantilla de PR | 21–25-07-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) |
| [#1](https://github.com/javymv87/Vehicle-History/pull/1) | Document contribution workflow in CLAUDE.md | 25-07-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) |
| [#2](https://github.com/javymv87/Vehicle-History/pull/2) | Add Italian conceptual documentation under Docs/ | 25-07-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) |
| [#3](https://github.com/javymv87/Vehicle-History/pull/3) | chore: align documentation with repository state and prepare CI for code generation | 26-07-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) |
| [#4](https://github.com/javymv87/Vehicle-History/pull/4) | chore: set the Android app label and record the licence decision | 26-07-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) |
| [#5](https://github.com/javymv87/Vehicle-History/pull/5) | docs: record the technical intake decisions | 26-07-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) |
| [#6](https://github.com/javymv87/Vehicle-History/pull/6) | docs: translate the conceptual documentation to Spanish | 16-10-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) · [IN-10](01_intake.md#in-10) |
| [#7](https://github.com/javymv87/Vehicle-History/pull/7) | feat: add Material 3 theme and gen_l10n skeleton | 16-10-2026 | 1 | `1.0.0+1` | — | [PRD-01](prd/PRD-01_tema_l10n.md) |
| [#8](https://github.com/javymv87/Vehicle-History/pull/8) | feat: add Drift data layer for owners and vehicles | 16-10-2026 | 2 | `1.0.0+1` | v1 | [PRD-02](prd/PRD-02_capa_datos.md) |
| [#9](https://github.com/javymv87/Vehicle-History/pull/9) | feat: add vehicles and owners screens | 16-10-2026 | 3 | `1.0.0+1` | v1 | [PRD-03](prd/PRD-03_pantallas_vehiculos_propietarios.md) |
| [#10](https://github.com/javymv87/Vehicle-History/pull/10) | fix: show a single add button on empty lists | 16-10-2026 | fix del 3 | `1.0.0+1` | v1 | [IN-15](01_intake.md#in-15) |
| [#11](https://github.com/javymv87/Vehicle-History/pull/11) | feat: add vehicle kind, make and model catalogue, year, version and country picker | 16-10-2026 | 3b | `1.0.0+1` | v2 | [PRD-03b](prd/PRD-03b_tipo_catalogo.md) |
| [#12](https://github.com/javymv87/Vehicle-History/pull/12) | feat: add basic log entries with history, filters and undo | 19-10-2026 | 4 | `1.0.0+1` | v3 | [PRD-04](prd/PRD-04_entradas.md) |
| [#13](https://github.com/javymv87/Vehicle-History/pull/13) | feat: add odometer readings with history, undo and update from entries | 19-10-2026 | 5 | `1.0.0+1` | v4 | [PRD-05](prd/PRD-05_kilometraje.md) |
| [#14](https://github.com/javymv87/Vehicle-History/pull/14) | feat: add trash for deleted vehicles with restore, purge and 30-day cleanup | 20-10-2026 | 5b | `1.0.0+1` | v5 | [PRD-05b](prd/PRD-05b_papelera.md) |
| [#15](https://github.com/javymv87/Vehicle-History/pull/15) | feat: add backup package export and import, settings table and fixed signing key | 20-10-2026 | 6 | `0.6.0+6` | v6 | [PRD-06](prd/PRD-06_paquete_copia.md) |
| [#16](https://github.com/javymv87/Vehicle-History/pull/16) | feat: add settings screen with in-app language and theme | 21-10-2026 | 7 | `0.7.0+7` | v6 | [PRD-07](prd/PRD-07_ajustes.md) |
| [#17](https://github.com/javymv87/Vehicle-History/pull/17) | feat: add attachments for entries, vehicles and owners with streamed backup | 22-10-2026 | 8 | `0.8.0+8` | v7 | [PRD-08](prd/PRD-08_adjuntos.md) |
| [#18](https://github.com/javymv87/Vehicle-History/pull/18) | fix: make last_modified_at reflect attachments and physical deletions | 22-10-2026 | fix 8b | `0.8.1+9` | v7 | [IN-23](01_intake.md#in-23) |
| [#19](https://github.com/javymv87/Vehicle-History/pull/19) | feat: add Google Drive backup with startup version guard | 26-10-2026 | 9 | `0.9.0+10` | v7 | [PRD-09](prd/PRD-09_drive.md) |
| [#20](https://github.com/javymv87/Vehicle-History/pull/20) | feat: add manual Google account linking for Drive backup (OAuth + PKCE) | 27-10-2026 | 9b | `0.9.1+11` | v7 | [PRD-09b](prd/PRD-09b_drive_manual.md) |
| [#21](https://github.com/javymv87/Vehicle-History/pull/21) | feat: add archived vehicles with final odometer reading and read-only mode | 27-10-2026 | 10 | `0.10.0+12` | v8 | [PRD-10](prd/PRD-10_archivo.md) |
| [#22](https://github.com/javymv87/Vehicle-History/pull/22) | feat: add units of measurement with SI storage and a single formatter | 29-10-2026 | 11 | `0.11.0+13` | v9 | [PRD-11](prd/PRD-11_unidades.md) |
| [#23](https://github.com/javymv87/Vehicle-History/pull/23) | feat: add fuel consumption, refuel fields (schema v10) and per-vehicle Reports | 02-11-2026 | 12 | `0.12.0+14` | v10 | [PRD-12](prd/PRD-12_consumo.md) |
| [#24](https://github.com/javymv87/Vehicle-History/pull/24) | feat: add in-app reminders (schema v11) | 03-11-2026 | 13a | `0.13.0+15` | v11 | [PRD-13a](prd/PRD-13a_recordatorios.md) |
| [#25](https://github.com/javymv87/Vehicle-History/pull/25) | fix(ui): rework the reminder screens (0.13.1) | 04-11-2026 | fix del 13a (rediseño) | `0.13.1+16` | v11 | [IN-34](01_intake.md#in-34) |
| [#26](https://github.com/javymv87/Vehicle-History/pull/26) | refactor(ui): extract shared archetype widgets | 04-11-2026 | 14a | `0.13.2+17` | v11 | [PRD-14a](prd/PRD-14a_widgets_compartidos.md) |
| [#27](https://github.com/javymv87/Vehicle-History/pull/27) | refactor(ui): build the detail screens on the detail archetype (0.14.0) | 09-11-2026 | 14b | `0.14.0+18` | v11 | [PRD-14b](prd/PRD-14b_detalle.md) |
| [#28](https://github.com/javymv87/Vehicle-History/pull/28) | fix(ui): hide "Add attachment" on an archived vehicle's entry (0.14.1) | 10-11-2026 | fix del 10 | `0.14.1+19` | v11 | [IN-39](01_intake.md#in-39) |
| [#29](https://github.com/javymv87/Vehicle-History/pull/29) | refactor(ui): apply the form, list and dialog archetypes | 01-12-2026 | 14c + 14d + 14e | `0.15.0+20` | v11 | [PRD-14cde](prd/PRD-14cde_formularios_listas_dialogos.md) |
| [#30](https://github.com/javymv87/Vehicle-History/pull/30) | fix(reminders): drop the snooze when an override removes the time axis (0.15.1) | 10-12-2026 | fix del 13a | `0.15.1+21` | v11 | [IN-44](01_intake.md#in-44) |

Este cambio de documentación (estructura de planificación, [IN-46](01_intake.md#in-46))
no cambia la app, la versión ni el esquema.

## Convenciones

### Numeración de pasos y fixes

- Los pasos se numeran en el orden en que se planificaron: 1, 2, 3…; un
  paso intermedio añadido después lleva letra (3b, 5b, 9b, 13a / 13b).
  Un paso partido en varias entregas lleva una letra por entrega (14a,
  14b, 14c–14e). El número 14 se usó para los arquetipos de UI; por eso
  las mediciones son el 15 y el PDF el 16.
- La fundación (diseño conceptual, CI, ruleset, intake técnico,
  traducción de `Docs/`) es el paso 00.
- Un fix no tiene número de paso: se nombra por su versión (fix 0.15.1);
  los primeros se nombraron por su paso (fix 8b).

### Versionado

- `pubspec.yaml` `version: X.Y.Z+B` y la constante `appVersion` iguales
  (un test lo comprueba); el build `B` sube con cada entrega.
- Cada paso fusionado: +1 en la minor (paso 6 = `0.6.0+6`). Cada fix o
  revisión entre pasos: +1 en la patch. Excepciones históricas: el 9b
  (`0.9.1+11`) y el 14a (`0.13.2+17`) se publicaron como patch; desde el
  8b el build ya no coincide con la minor.
- Detalle y lista completa: [`CLAUDE.md`](../../CLAUDE.md) §2, "Releases".

### Ramas, commits y PR

`<tipo>/<descripcion-kebab>` desde `main` actualizado, Conventional
Commits en inglés sin atribución, PR con la plantilla, CI
`analyze-and-test` verde, squash merge y borrado de la rama:
[`CLAUDE.md`](../../CLAUDE.md) §3 regla 6 y §10. Sin rama `develop` ni
sprints ([IN-45](01_intake.md#in-45)).

### Cuándo nace un PRD y regla de congelado

- Un PRD nace cuando su pedido pasa a ser el siguiente paso o cuando tiene
  decisiones cerradas (estado `borrador`); pasa a `aprobado` cuando no le
  quedan preguntas abiertas y a `fusionado` con el merge de su PR.
- Un PRD fusionado queda congelado: solo admite al principio las líneas
  `> Superado en parte por PRD-YY (…)` y `> Corregido después por PR #NN (…)`.
  Ver el [documento base](00_documento_base.md#flujo-intake--prd--prompt--pr).

## Anexo — texto mudado desde Docs/ (17-12-2026)
