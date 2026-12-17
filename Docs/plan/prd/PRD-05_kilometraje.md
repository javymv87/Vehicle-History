# PRD-05 — Historial de kilometraje (`MileageReading`)

> Superado en parte por PRD-11 (`mileage_readings.km` pasa a REAL).

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-19 |
| Paso | 5 |
| Versión | sin versión (pubspec `1.0.0+1`) |
| Esquema | v4 |
| PR | [#13](https://github.com/javymv87/Vehicle-History/pull/13) |
| Rama | `feature/mileage-readings` |
| Fuente original | [`../prompts/P05_FEAT_mileage.md`](../prompts/P05_FEAT_mileage.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Dar a cada vehículo un historial del odómetro independiente de los km de las entradas, que solo
cambia por acción explícita del usuario [P] [PR] [H] §8.2. Además, tres reglas pequeñas en el
formulario de entradas sobre fechas y km [P].

## Alcance

- Tabla `mileage_readings` (esquema v4) con una lectura inicial por vehículo [P] [PR].
- `MileageReading`, DAO y `MileageReadingRepository` (`watchByVehicle`, `getByVehicle`,
  `getLast`, `create`, `updateInitial`, `deleteLast`, `restore`) [PR].
- Pestaña Kilometraje, formulario "Actualizar km", borrar la última con Deshacer, corregir la
  única [P] [PR].
- Reglas E1–E3 del formulario de entradas [P] [PR].
- `.gitattributes` (G1) [P] [PR].

## Fuera de alcance

Papelera (paso 5b), gráfico km/tiempo, exportar / importar, recordatorios, imágenes,
mediciones, campos de repostaje, reglas de mantenimiento. Sin dependencias nuevas [P].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Historial del odómetro independiente de los km de las entradas; `log_entries.km` nunca escribe una lectura por sí solo, el único puente es la oferta explícita (E3) | 2026-10-19 | El aislamiento evita errores no corregibles | [P] [H] §8.2 [D] §5 |
| D2 | Tabla `mileage_readings`: columnas técnicas, `vehicle_id` (FK `RESTRICT`), `reading_date` (`CalendarDate`), `km` (`CHECK km >= 0`), sin nota; índice `(vehicle_id, reading_date)` | 2026-10-19 | motivo no registrado | [P] [PR] |
| D3 | Última lectura = la viva con mayor `(reading_date, created_at)` | 2026-10-19 | motivo no registrado | [P] |
| D4 | Lectura inicial siempre presente (la más antigua, sin columna indicador): la migración inserta una por vehículo, también los borrados; crear un vehículo inserta la suya en la misma transacción | 2026-10-19 | Incluir los borrados para que una restauración futura sea coherente | [P] [PR] [H] §8.2 |
| D5 | `vehicles.current_odometer_km` se queda como caché, siempre igual a la última lectura viva; cada escritura de lectura lo actualiza en la misma transacción | 2026-10-19 | motivo no registrado | [P] [PR] |
| D6 | Nueva lectura: fecha ≤ hoy y ≥ la de la última; km ≥ el de la última (igual permitido); rechazos tipados en el repositorio | 2026-10-19 | motivo no registrado | [P] [PR] [H] §8.2 |
| D7 | Salto > 50.000 km: el repositorio lo acepta y el formulario pide confirmación, sin bloquear | 2026-10-19 | motivo no registrado | [P] [H] §8.2 [C] |
| D8 | Solo se borra la última lectura, nunca la inicial; Deshacer solo si volvería a ser la última y el vehículo está vivo | 2026-10-19 | motivo no registrado | [P] [PR] [H] §8.2 |
| D9 | Corregir (km y fecha) solo mientras la inicial sea la única lectura | 2026-10-19 | motivo no registrado | [P] [H] §8.2 |
| D10 | Auditoría con `entity_type` = `mileageReading` (create / update / delete / restore); lecturas de un vehículo borrado ocultas, sin cascada | 2026-10-19 | motivo no registrado | [P] [PR] |
| D11 | E1: fecha futura solo para `legalDue`, `expense` y `note`, en formulario y repositorio; filas existentes sin tocar | 2026-10-19 | motivo no registrado | [P] [PR] [H] §8.2 |
| D12 | E2: entrada con fecha pasada y km superiores → diálogo de confirmación, nunca bloqueo | 2026-10-19 | El odómetro nunca retrocede: casi seguro es una errata | [P] [H] §8.2 |
| D13 | E3: tras guardar una entrada (alta o edición) con km > odómetro, fecha ≤ hoy y ≥ última lectura → snackbar de unos 8 s "¿Actualizar el cuentakilómetros…?"; la lectura se crea solo si el usuario toca "Actualizar" | 2026-10-19 | motivo no registrado | [P] [PR] [H] §8.2 |
| D14 | U11–U15: pestañas Historial / Kilometraje / Ficha; lista con diferencia respecto a la anterior y "Lectura inicial"; FAB "Actualizar km" en Kilometraje; hoja de acciones por fila (Borrar / Corregir); parámetro `?tab=mileage` | 2026-10-19 | motivo no registrado | [P] [PR] |
| D15 | G1: `.gitattributes` con `* text=auto eol=lf`, CRLF para scripts de Windows y binarios marcados | 2026-10-19 | Ruido CRLF entre los dos PC | [P] [H] §8.2 |

## Alternativas descartadas en este paso

no registrado

## Reglas de dominio introducidas

- Serie del odómetro solo por acción explícita; nunca alimentada por las entradas [D] §5.
- Lectura inicial obligatoria e invariante de la caché `current_odometer_km` [PR].
- Borrado solo de la última lectura, en orden cronológico inverso [P] [D] §5.
- Fecha futura de entradas limitada por tipo (`LogEntryType.allowsFutureDate`) [C].

## Impacto en datos

- Esquema y migración: v3 → v4 crea la tabla e inserta una lectura inicial por fila de vehículo
  (borrados incluidos): km = `current_odometer_km`, día = día local de `created_at`; sin fila de
  auditoría. Tests de integridad v3 → v4, cadenas v1 → v4 y v2 → v4, archivo real desde v3 con su
  copia previa [PR].
- Paquete de copia / Drive: no aplica (aún no existían).

## Criterios de aceptación

- Unitarios: lectura inicial al crear vehículo; invariante de la caché tras cada escritura;
  reglas de fecha y km; salto grande aceptado por el repositorio; borrar última / no última /
  inicial; restaurar ok o rechazado; `updateInitial` con una o dos lecturas; auditoría; lecturas
  de vehículo borrado ocultas; E1 por tipo; E3 como función pura [P].
- Widget: actualizar km → fila y cabecera; borrar + Deshacer; entrada con más km → snackbar →
  lectura creada; mantenimiento con fecha futura rechazado [P].
- Tests de migración y puertas de CI [P] [PR].

## Prueba en el teléfono

Plan del prompt: instalar sobre la app (actualización real v3 → v4) solo en el Xiaomi del owner;
comprobar que el Fiat Punto muestra una "Lectura inicial" con su km, actualizar km (normal,
menor, +60.000, fecha anterior), borrar + Deshacer, la oferta desde una entrada, E2 y E1, modo
oscuro, IT / EN y texto grande [P]. Resultado: no registrado.

## Desviaciones durante la implementación

- E2: el aviso salta cuando la entrada tiene más km que la primera lectura de un día posterior
  (detecta también lecturas intermedias), no solo cuando supera `current_odometer_km` con fecha
  anterior a la última lectura [PR] [C].
- E3: al tocar "Actualizar" la página del vehículo cambia a la pestaña Kilometraje [PR].
- Día de la lectura inicial migrada = día **local** de `created_at` [PR].
- `getByVehicle` añadido al repositorio [PR].
- `git add --renormalize .` no cambió ningún archivo [PR].

## Enlaces a Docs/

- [`../../02_data_model.md`](../../02_data_model.md) — `MileageReading`.
- [`../../04_maintenance_logic.md`](../../04_maintenance_logic.md) — "Kilometraje".
- [`../../03_features.md`](../../03_features.md) — "Kilometraje", "Historial de entradas".
- [`../../../CLAUDE.md`](../../../CLAUDE.md) — §2 "Odometer readings", §4 "Routing", §5
  "Odometer history".

## Fuentes

- [P] [`../prompts/P05_FEAT_mileage.md`](../prompts/P05_FEAT_mileage.md).
- [PR] Cuerpo del PR #13 (fusionado el 19-10-2026, commit `3ff7334`).
- [H] §8.2 "Paso 5" y, para E1–E3, "Paso 4" (§8.2 las sitúa en el paso 4; el código y el prompt
  las sitúan aquí).
- [C] `3ff7334:lib/data/models/odometer_checks.dart`, `…/log_entry_type.dart`;
  `main:lib/data/models/odometer_checks.dart` (`bigOdometerJumpKm = 50000`).
- [D] `CLAUDE.md` en `main`, §2 y §5.

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 03_features.md § Historial de entradas — E1

Destino: PRD-05

> Las entradas que ya existían no se tocan.

### 03_features.md § Kilometraje — U11

Destino: PRD-05 (y menciones en PRD-08, PRD-12, PRD-13a)

Original (ahora: "son seis: **Historial** (la que se ve al abrir), **Recordatorios**, **Kilometraje**, **Informes**, **Documentos** (U25) y **Ficha**. La cabecera compacta muestra el km actual."):

> - **U11 — Pestañas** de la página del vehículo: en el paso 5 eran tres
>   (**Historial**, la que se ve al abrir, **Kilometraje** y **Ficha**); el paso
>   8 añadió **Documentos** (U25), el paso 12 **Informes** y el paso 13a
>   **Recordatorios**. Hoy son seis: Historial, Recordatorios, Kilometraje,
>   Informes, Documentos y Ficha. La cabecera compacta sigue mostrando el km
>   actual.

### 04_maintenance_logic.md § Kilometraje › Cómo funciona hoy (paso 5)

Destino: PRD-05 (migración v3 → v4, `AppDatabase.insertInitialReadings`)

Paréntesis quitado de la viñeta "Lectura inicial":

> (los vehículos anteriores al
> paso 5 la recibieron en la migración)
