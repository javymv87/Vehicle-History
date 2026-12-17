# PRD-13a — Recordatorios dentro de la app

> Corregido después por PR #25 (0.13.1+16: rediseño de las pantallas de recordatorios tras la revisión en el teléfono; prompt ../prompts/FIX_0.13.1_reminders_screens.md).

> Corregido después por PR #30 (0.15.1+21: un aplazamiento sin su eje se ignora y se anula al guardar; prompt ../prompts/FIX_0.15.1_snooze_without_axis.md).

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-11-03 |
| Paso | 13a |
| Versión | `0.13.0+15` |
| Esquema | v11 |
| PR | [#24](https://github.com/javymv87/Vehicle-History/pull/24) |
| Rama | `feature/reminders` |
| Fuente original | [`../prompts/P13a_FEAT_reminders.md`](../prompts/P13a_FEAT_reminders.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Implementar el criterio de mantenimiento o legal por vehículo del que el owner
quiere ser avisado (lo que `Docs/02` y `Docs/04` describían como
`MaintenanceRule` más los vencimientos de fecha única), con estado calculado
en cada lectura, y dejar en el repositorio el procedimiento para cargar los
recordatorios desde el manual del fabricante sin IA dentro de la app [P §0, §7].

## Alcance

- Esquema v11: tablas `reminders` y `reminder_changes` (historial de solo
  añadir), CHECKs de tabla e índice único parcial `reminders_one_per_kind`
  [P §1][PR].
- Catálogo fijo `ReminderKind`: 85 tipos en 12 grupos [P §2][PR].
- Estado puro `evaluateReminder` y ajustes `reminder_lead_days` /
  `reminder_lead_km` [P §3–4][PR].
- Repositorio con crear / editar, personalizar y restaurar criterio, posponer,
  cerrar con una entrada, marcar hecho, borrar y restaurar; `ReminderCloser`
  compartido por entradas y "Marcar hecho" [P §5][PR].
- UI: destino Recordatorios en Inicio con distintivo, pestaña en el vehículo,
  formulario, detalle con historial, campo "Cierra el recordatorio" en las
  entradas, icono en el historial, sección en Ajustes [P §6][PR].
- Papelera, archivo, sello `last_modified_at`, `counts.reminders` en el
  manifiesto y en Drive, vista previa de la importación [P §1.4][PR].
- `Docs/08_recordatorios.md`, `tool/reminders/insert_reminder.sql`, comando
  `/load-reminders` y su test [P §7][PR].

## Fuera de alcance

- Paso 13b: notificaciones locales, `flutter_local_notifications`, enlaces
  profundos desde notificación [P].
- Catálogo editable `MaintenanceType` (lista fija por ahora) [P §0].
- Recordatorios de documentos del propietario (`vehicle_id` NOT NULL) [P §2].
- Regla de frenos "contenedor solo si existe la pieza de desgaste" (anotada
  como pendiente) [P §2].
- La carga real desde el manual del Punto: sesión aparte tras el merge [P Pass 6].

## Decisiones

Fecha = día del merge; las decisiones del prompt son anteriores, en fecha no
registrada.

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Sin IA dentro de la app ni función de importación: la IA lee el manual fuera, en el proyecto, y escribe en el paquete exportado | 2026-11-03 | Que el know-how quede en el proyecto | [P §7][H §8.2] |
| D2 | Tipo de lista cerrada (85 `ReminderKind`) + título libre; aplicabilidad solo como filtro del selector | 2026-11-03 | motivo no registrado | [P §2][H §8.2] |
| D3 | Km y/o meses ("gana el primero") o una fecha única; nunca los dos modos | 2026-11-03 | motivo no registrado | [P §1.1][H §8.2] |
| D4 | Ancla obligatoria en los periódicos; en la carga, la IA la pide a Javier y no la inventa | 2026-11-03 | motivo no registrado | [P §1.1, §7][H §8.2] |
| D5 | Dos capas: referencia (`ref_*`) y aplicado tras `override_active`, con motivo obligatorio y sin perder la referencia | 2026-11-03 | Idea de Javier; motivo no registrado | [P §0][H §8.2] |
| D6 | Aviso anticipado global (30 días, 1000 km, claves compartidas) + aviso propio por recordatorio | 2026-11-03 | motivo no registrado | [P §4][C] |
| D7 | Un recurrente avanza solo con una entrada (campo "Cierra el recordatorio" o "Marcar hecho", que crea la entrada); el ancla es una copia | 2026-11-03 | CLAUDE.md "keep it manual" (sin oferta tras guardar) | [P §5–6][H §8.2] |
| D8 | Estado nunca guardado, siempre calculado | 2026-11-03 | motivo no registrado | [P §3][H §8.2] |
| D9 | Aplazamiento de una sola ocurrencia, con motivo obligatorio | 2026-11-03 | motivo no registrado | [P §5][H §8.2] |
| D10 | Historial de cambios `reminder_changes` con el estado después de cada cambio | 2026-11-03 | Que el owner vea por qué se tomó cada decisión | [P §0, §1.2] |
| D11 | Tipo y modalidad bloqueados tras el primer cierre (`ReminderRule.alreadyClosed`) | 2026-11-03 | Antes el historial podía quedar incoherente | [H §8.2][PR] |
| D12 | Un solo recordatorio vivo y abierto por tipo y vehículo (salvo `other` / `other_document`), comprobado por el repositorio y por el índice | 2026-11-03 | Regla de `Docs/04`: un tipo asignado no vuelve a aparecer | [P §1.1] |
| D13 | Los vehículos archivados: recordatorios de solo lectura y fuera de Inicio y del distintivo | 2026-11-03 | `Docs/02` "Archivo de vehículos" | [P §1.4] |
| D14 | Herramienta SQL del procedimiento: `py -3` con `sqlite3` | 2026-11-03 | motivo no registrado | [D `08` "Carga desde el manual"] |

## Alternativas descartadas en este paso

- IA dentro de la app e importación de recordatorios (3 de noviembre de 2026)
  [H §8.3].
- Campos de recordatorio en `log_entries` (previstos en `Docs/02`): sustituidos
  por la tabla propia [P §0].
- Catálogo editable `MaintenanceType`: lista fija ahora; más tarde se da por
  cubierto por `ReminderKind` + "Otro" [P §0][H §8.3].

## Reglas de dominio introducidas

- Vencido si la fecha pasó o el odómetro llegó al km; próximo dentro del
  aviso; al día si no; cada eje decide solo; meses con día ajustado al último
  del mes [P §3][D `08` "El estado"].
- "Menos exigente que la referencia" se avisa con un icono, nunca se impide [P §3].
- Cerrar: entrada viva del mismo vehículo, fechada hoy o antes, de un tipo de
  `closingEntryTypes`; km obligatorio si hay intervalo de km; deja el
  override y borra el aplazamiento; un único queda completado [P §5].
- Posponer: cada valor posterior al vencimiento aplicado de su eje [P §5][D].
- Borrar es lógico con Deshacer; purga a los 30 días con fila `purge`;
  `purgeVehicle` borra antes cambios y recordatorios [P §1.4].
- La carga desde el manual sigue el runbook de `Docs/08`, con STOP antes de
  escribir y sin tocar `applied_*`, aplazamientos ni recordatorios existentes
  [P §7].

## Impacto en datos

- Esquema y migración: v10 → v11 solo crea las dos tablas y sus índices, sin
  auditoría; volcado, pasos y test de integridad. Nuevo
  `AuditEntityType.reminder`, sin cambio de esquema [P §1][PR].
- Paquete de copia / Drive: `counts.reminders` (vivos, no completados, de
  vehículos vivos; 0 si falta) en manifiesto y propiedades de Drive;
  `format_version` sigue en 1; `requiredTablesAt(11)`; el sello incluye
  `reminders.updated_at` [P §1.4][PR].

## Criterios de aceptación

La lista "Acceptance checklist" del prompt: esquema y migración sin pérdida;
estado puro y probado; override con referencia visible e historial; avance
solo por entrada; archivo, papelera y limpieza; sello, conteos y vista
previa; ajustes; tres idiomas; `Docs/08`, SQL, comando y test del runbook;
prueba del owner y CI verde [P].

## Prueba en el teléfono

Hecha en el teléfono del owner: el PR y §8.2 citan un hallazgo de la prueba
(D11). El guion previsto es el de la Pass 5 del prompt; qué puntos se
ejecutaron: no registrado [P][PR][H §8.2].

## Desviaciones durante la implementación

- Tipo y modalidad fijos tras el primer cierre, hallado en la prueba (D11) [PR].
- Personalizar criterio que añade el eje de km a un recordatorio sin ancla de
  km pide los km de la última vez, obligatorios y sin valor por defecto [D `08`].
- Cerrar rechaza una entrada anterior al ancla (fecha o km); el km es
  obligatorio con intervalo de km de referencia o aplicado [D `08`].
- No se puede pasar a fecha única con override activo; restaurar referencia
  pide confirmación; las acciones sin efecto se rechazan; los completados son
  de solo lectura [D `08`].
- Inicio sin botón de añadir: el texto vacío remite a la pestaña del vehículo [D `08`].

## Enlaces a Docs/

- [`../../08_recordatorios.md`](../../08_recordatorios.md) (fuente de verdad del paso).
- [`../../04_maintenance_logic.md`](../../04_maintenance_logic.md), "Criterio configurado por vehículo".
- [`../../05_sync_and_storage.md`](../../05_sync_and_storage.md) y [`../../06_settings_and_i18n.md`](../../06_settings_and_i18n.md).
- [`../../../CLAUDE.md`](../../../CLAUDE.md), §2 "Reminders" y §5 "Reminders".

## Fuentes

- [P] [`../prompts/P13a_FEAT_reminders.md`](../prompts/P13a_FEAT_reminders.md).
- [PR] Cuerpo del PR #24 (merge `8dc38b5`, 2026-11-03).
- [H] §8.2 (paso 13a) y §8.3 de
  [`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md).
- [D] `Docs/08_recordatorios.md` en el commit `8dc38b5`.
- [C] `lib/data/models/reminder_status.dart`, `reminder_kind.dart`, `lib/data/db/reminders_table.dart`.

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 02_data_model.md § Tablas › LogEntry › Recordatorios

Destino: PRD-13a

Original:

> - **Recordatorios:** los campos de recordatorio que se habían previsto en la
>   entrada se sustituyeron, en el paso 13a, por la tabla `reminders` (doc 08):
>   `log_entries` no tiene ningún campo de recordatorio. Al guardar una entrada
>   se puede elegir el recordatorio que cierra; el recordatorio guarda una
>   copia de su fecha y sus km como ancla y el id de la entrada
>   (`last_entry_id`, informativo).

Ahora: "**Recordatorios:** `log_entries` no tiene ningún campo de recordatorio; están en la tabla `reminders` (doc 08). Al guardar una entrada…" (resto igual).

### 03_features.md § Recordatorios y notificaciones (introducción)

Destino: PRD-13a / PRD-13b

> Los recordatorios dentro de la app están hechos (paso 13a); las
> notificaciones del teléfono son el paso 13b.

### 07_design_and_theming.md § Una tarjeta por pregunta

Destino: PRD-13a (rediseño de pantallas 0.13.1)

> Primer uso: el detalle y el
> formulario de los recordatorios (versión 0.13.1).

(Era la última frase del párrafo, tras "lo secundario (como un historial) va plegado.". Hoy la regla se aplica en toda la app: ficha del vehículo, detalle de entrada, propietario.)

### 08_recordatorios.md § Tablas (esquema v11)

Destino: PRD-13a

> La migración v10 → v11 solo **crea** las dos tablas y sus índices: no toca
> nada más ni escribe en el historial de operaciones.

(Era el único párrafo bajo el título, antes de "### `reminders`". El título queda como "## Tablas".)
