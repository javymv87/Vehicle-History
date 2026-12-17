# PRD-04 — Entradas base: historial, formulario, filtros y Deshacer

> Superado en parte por PRD-05 (fecha futura solo para algunos tipos, avisos E2 y E3, tres pestañas).

> Superado en parte por PRD-11 (`log_entries.km` pasa a REAL).

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-19 |
| Paso | 4 |
| Versión | sin versión (pubspec `1.0.0+1`) |
| Esquema | v3 |
| PR | [#12](https://github.com/javymv87/Vehicle-History/pull/12) |
| Rama | `feature/log-entries` |
| Fuente original | [`../prompts/P04_FEAT_entries.md`](../prompts/P04_FEAT_entries.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Primer paso del camino hacia una versión usable (pasos 4 → 5 → 6, [H] §8.2 "Octubre de 2026"):
poder registrar el historial de cada vehículo. Tabla `log_entries` (esquema v3), repositorio,
historial por vehículo, detalle de entrada, alta / edición / borrado con Deshacer y filtros por
fechas, tipos y texto [P].

## Alcance

- Tabla `log_entries` con migración v2 → v3 no destructiva y test de integridad de datos [P] [PR].
- Modelo `LogEntry`, enum `LogEntryType`, filtro `LogEntryFilter`, DAO y `LogEntryRepository`
  (interfaz + Drift) con auditoría en cada escritura [P] [PR].
- Página del vehículo con pestañas Historial (por defecto) y Ficha, cabecera compacta y FAB
  "Nueva entrada" [P] [PR].
- Formulario rápido, detalle, edición, borrado con confirmación + Deshacer, hoja de filtros con
  chips activos y "Quitar filtros" [P] [PR].
- Rutas `/vehicles/:id/entries/new`, `…/entries/:entryId`, `…/:entryId/edit` [P] [PR].
- Regla de seguridad del teléfono en `CLAUDE.md` §9 (solo el Xiaomi del owner) [P] [PR].

## Fuera de alcance

Recordatorios y notificaciones, imágenes (`EntryImage`), mediciones (`Measurement`), campos
extra de repostaje (litros, precio/litro), líneas de gasto, `MileageReading`, reglas de
mantenimiento. Sin dependencias nuevas [P].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Una sola tabla `log_entries`: columnas técnicas, `vehicle_id` (FK `ON DELETE RESTRICT`), `entry_date` (`CalendarDate` `yyyy-MM-dd`), `km` (int nulo, `CHECK km >= 0`), `type`, `description`, `cost_cents` (int nulo, `CHECK cost_cents >= 0`); índices `(vehicle_id, entry_date)` y `(vehicle_id, type)` | 2026-10-19 | motivo no registrado | [P] [PR] |
| D2 | Sin columnas de recordatorio todavía; llegan con su propia migración en el paso de recordatorios | 2026-10-19 | Guardar un recordatorio que nunca avisa confundiría | [P] |
| D3 | Ocho tipos: `maintenance`, `repair`, `legalDue`, `refuel`, `expense`, `measuredCheck`, `genericCheck`, `note` | 2026-10-19 | Son los 8 tipos de `Docs/02` | [P] |
| D4 | `measuredCheck` existe en el enum pero el formulario y los filtros no lo ofrecen hasta el paso de mediciones | 2026-10-19 | Sería una comprobación sin su medición | [P] [C] |
| D5 | Km obligatorio para `maintenance`, `repair`, `refuel`, `genericCheck`; opcional para `legalDue`, `expense`, `note`; regla aplicada también en el repositorio. Los km de la entrada nunca alimentan `MileageReading` | 2026-10-19 | Obligatorio donde el km forma parte de lo ocurrido (trabajo, repostaje, comprobación) | [P] [PR] [C] |
| D6 | Se pueden registrar entradas con fecha pasada | 2026-10-19 | Mantenimientos olvidados | [H] §8.2 |
| D7 | Entradas auditadas como propietarios y vehículos (create / update / delete / restore); `audit_log` se recrea solo si un CHECK lo exigiera | 2026-10-19 | motivo no registrado | [P] |
| D8 | Vehículo borrado: sus entradas se quedan tal cual, ocultas, y vuelven al restaurarlo; sin cascada. Deshacer una entrada se rechaza si su vehículo se ha borrado | 2026-10-19 | motivo no registrado | [P] [PR] |
| D9 | U1: abrir un vehículo muestra primero su historial (pestañas Historial y Ficha); cabecera con icono, marca + modelo, matrícula y km actual | 2026-10-19 | motivo no registrado | [P] |
| D10 | U2–U4: FAB del vehículo = "Nueva entrada"; formulario rápido (tipo con chips, fecha = hoy, km, coste, descripción); chip "Usar km actual" de un toque, nunca relleno en silencio | 2026-10-19 | Principio de pocos toques de `Docs/01` | [P] |
| D11 | U5: coste en euros con separador decimal del idioma, máximo 2 decimales, guardado en céntimos y mostrado con `intl` | 2026-10-19 | motivo no registrado | [P] |
| D12 | U6: fila con icono + tipo, fecha, km, primera línea de la descripción y coste; más recientes primero (`entry_date` desc, luego `created_at` desc), agrupadas por mes | 2026-10-19 | motivo no registrado | [P] |
| D13 | U8: filtros en hoja inferior (rango de fechas, varios tipos, texto), combinados con AND, chips activos removibles y "Quitar filtros"; texto sin mayúsculas ni acentos, subcadena, sobre la descripción | 2026-10-19 | motivo no registrado | [P] |
| D14 | U7, U9, U10: detalle con editar y borrar (confirmación + Deshacer); historial vacío con texto corto + FAB; validación de tipo, fecha, km y coste | 2026-10-19 | motivo no registrado | [P] |

## Alternativas descartadas en este paso

- Una tabla por tipo de entrada: descartada por la regla de `CLAUDE.md` §5 ("One unified entry
  model") [D].
- Recrear `audit_log`: no hizo falta, `entity_type` no tiene CHECK [PR].

## Reglas de dominio introducidas

- Km obligatorio por tipo (`LogEntryType.requiresKm`), en formulario y repositorio [PR] [C].
- Las entradas de un vehículo borrado no se ven y no se tocan; restaurar una entrada exige
  vehículo vivo [PR].
- El dinero se guarda en céntimos enteros; el parser no acepta separador de miles [C].

## Impacto en datos

- Esquema y migración: v2 → v3 solo crea `log_entries` y sus índices; `audit_log` no se recrea,
  el código nuevo `logEntry` solo necesitó su conversor. Tests de integridad v2 → v3, v1 → v2 y
  la cadena v1 → v3; actualizaciones de archivo real desde v1 y v2 conservan la copia `pre_v<n>`
  [PR].
- Paquete de copia / Drive: no aplica (aún no existían).

## Criterios de aceptación

- Unitarios: CRUD y filtros del repositorio (cada filtro solo y combinados, acentos, rango de
  fechas inclusivo, varios tipos), km obligatorio por tipo, conversión a céntimos (`12,5` → 1250,
  `12.50` en EN, rechazo de 3 decimales y negativos), orden, filas de auditoría, restauración
  rechazada con vehículo borrado, entradas ocultas y restauradas con su vehículo [P] [PR].
- Widget: alta rápida, filtros → chips → "Quitar filtros", borrar + Deshacer, editar [P] [PR];
  además validación y diseño a 360 dp con texto 2x en claro y oscuro [PR].
- Tests de migración y puertas de calidad de CI [P] [PR].

## Prueba en el teléfono

Plan del prompt: instalar sobre la app sin desinstalar (actualización real v2 → v3), solo en el
Xiaomi del owner; comprobar datos intactos, alta de varios tipos con "Usar km actual", un
`legalDue` sin km, coste con coma, agrupación por mes, editar, borrar + Deshacer, filtros, modo
oscuro, idioma IT / EN y texto grande [P]. Resultado: no registrado.

## Desviaciones durante la implementación

- Carpeta `lib/features/entries/{pages,widgets,controllers}` en lugar de
  `lib/features/log_entries/{ui,…}` que pedía el prompt [G].
- El parser de importes acepta tanto `,` como `.` (algunos teclados solo muestran uno) y tope
  `maxCostCents` (999.999.999,99 €) [C].
- La búsqueda de texto se hace en Dart (`LogEntryFilter.matchesText` / `foldForSearch`) y la de
  fechas y tipos en SQL [D].
- El selector de fecha admitía cualquier fecha (1900–2100) en este paso; la restricción de fecha
  futura por tipo llegó en el paso 5 (ver Fuentes) [C].

## Enlaces a Docs/

- [`../../02_data_model.md`](../../02_data_model.md) — `LogEntry`.
- [`../../03_features.md`](../../03_features.md) — "Historial de entradas", "Filtros y búsqueda".
- [`../../../CLAUDE.md`](../../../CLAUDE.md) — §2 "History entries", §4 "Routing", §9 seguridad
  del teléfono, §11 "Money".

## Fuentes

- [P] [`../prompts/P04_FEAT_entries.md`](../prompts/P04_FEAT_entries.md).
- [PR] Cuerpo del PR #12 (fusionado el 19-10-2026, commit `4efc04c`).
- [G] `git show --stat 4efc04c`.
- [C] `4efc04c:lib/shared/utils/money.dart`, `…/log_entry_form_page.dart` (selector de fecha);
  `main:lib/data/models/log_entry_type.dart`.
- [H] §8.2 "Paso 4". Nota: §8.2 atribuye también a este paso la fecha futura solo para
  vencimiento legal, gasto y nota, la oferta de actualizar el odómetro y el aviso por fecha
  pasada con más km; el código de `4efc04c` no las tiene y el prompt del paso 5 las presenta como
  "changes to step 4": se registran en [PRD-05](PRD-05_kilometraje.md).
- [D] `CLAUDE.md` en `main`, §2 y §5.

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 03_features.md § Historial de entradas — U1

Destino: PRD-04 (pestañas iniciales) / PRD-05 (Kilometraje)

Original (ahora: "La primera pestaña de la página del vehículo, la que se ve al abrir, es **Historial**; **Ficha** tiene los datos del vehículo (todas las pestañas en U11)."):

> La página del vehículo
> tenía dos pestañas: **Historial** (la primera, la que se ve al abrir) y
> **Ficha** (los datos del vehículo); desde el paso 5 tiene también
> **Kilometraje** (ver U11).
