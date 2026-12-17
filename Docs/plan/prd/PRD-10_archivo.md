# PRD-10 — Vehículos archivados (vendido, desguazado, robado…)

> Superado en parte por PRD-11 (`archived_km` pasa a REAL).

> Corregido después por PR #28 (0.14.1+19: el detalle de una entrada de un vehículo archivado ocultaba mal "Añadir adjunto"; encontrado en la revisión del paso 14b).

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-27 |
| Paso | 10 |
| Versión | `0.10.0+12` |
| Esquema | v8 |
| PR | [#21](https://github.com/javymv87/Vehicle-History/pull/21) |
| Rama | `feature/vehicle-archive` |
| Fuente original | [`../prompts/P10_FEAT_archive.md`](../prompts/P10_FEAT_archive.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Archivar un vehículo que ya no es del usuario o ya no se usa, conservando todo su historial
(entradas, lecturas, adjuntos, estado de papelera) y sacándolo de la lista principal, como los
"chats archivados" de una app de mensajería [P] [H] §8.2. El archivo no es la Papelera: la
Papelera es un error y se purga; el archivo es un final, se conserva para siempre y es de solo
lectura hasta reactivar [P].
Cambio de hoja de ruta: este paso pasa a ser el 10 y los recordatorios se mueven al 11, porque
deben construirse sabiendo que existen vehículos archivados [P] [PR].

## Alcance

- Cuatro columnas nuevas en `vehicles` (esquema v8) [P] [PR].
- `VehicleRepository.archive` / `reactivate`, consultas de activos y archivados,
  `VehiclesDao.isActive` como único filtro de "actuales" [P] [PR].
- Guarda de solo lectura en los repositorios de entradas, lecturas y adjuntos [PR].
- Fila "Archivados (n)", lista de archivados, banner, diálogo de archivo, menú de desbordamiento,
  sección plegable en el propietario y modo solo lectura en todas las pantallas del vehículo [P] [PR].
- Operaciones de auditoría `archive` / `reactivate` [PR].

## Fuera de alcance

- Recordatorios (paso siguiente); aquí solo se deja el filtro de activos listo para reutilizar [P].
- Dependencias nuevas [P].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Columnas en `vehicles`: `archived_at`, `archive_reason`, `archive_note`, `archived_km` (entero opcional, ≥ 0), todas `NULL` mientras está activo; la migración solo las añade | 2026-10-27 | motivo no registrado | [P] [PR] [D] |
| D2 | `archived_at` es una fecha de calendario (`yyyy-MM-dd`), no un instante (el prompt decía "ISO date-time") | 2026-10-27 | Como la de las lecturas: el día que se eligió, nunca un instante | [PR] [D] |
| D3 | Motivos de lista cerrada, nunca texto libre: `none`, `sold`, `scrapped`, `stolen`, `destroyed`, `given_away`, `lease_ended`, `other` ("otro" + nota es la salida) | 2026-10-27 | motivo no registrado | [P] [H] §8.2 [C] |
| D4 | Diálogo de archivo desde la ficha: motivo (obligatorio, `none` por defecto), fecha (obligatoria, hoy por defecto, nunca futura), km finales (opcional, prerrellenado con la última lectura), nota (opcional); sin atajo que se salte el diálogo | 2026-10-27 | motivo no registrado | [P] [C] |
| D5 | Los km finales son una lectura del cuentakilómetros con la fecha de archivo, por el mismo camino y reglas que "Actualizar km" (`MileageReadingRepository.create` dentro de la transacción): si la lectura se rechaza, no se archiva nada; igual a la última también vale; sin km, no hay lectura. `archived_km` guarda el mismo valor como resumen | 2026-10-27 | motivo no registrado | [P] [PR] [H] §8.2 |
| D6 | Archivado = solo lectura estricta: todo visible, ninguna acción de añadir / editar / borrar sobre el vehículo, sus entradas, lecturas o adjuntos; solo Reactivar y Mover a la Papelera. Se aplica en los repositorios (`VehicleArchivedException`), no solo en la interfaz | 2026-10-27 | motivo no registrado | [P] [PR] [H] §8.2 |
| D7 | La guarda no afecta a la purga de la Papelera, la limpieza al arrancar, la importación ni la propia transacción de archivo | 2026-10-27 | motivo no registrado | [PR] |
| D8 | Reactivar: siempre permitido, sin confirmación; vacía las cuatro columnas y no toca ninguna lectura, tampoco la creada al archivar | 2026-10-27 | motivo no registrado | [P] [PR] |
| D9 | Activo = vivo y no archivado, un único filtro (`VehiclesDao.isActive`) para todo lo "actual" (lista principal, selecciones por defecto y, en el paso de recordatorios, los recordatorios) | 2026-10-27 | Que el paso de recordatorios pueda reutilizarlo | [P] [PR] [H] §8.2 |
| D10 | Archivo y Papelera independientes: un archivado puede ir a la Papelera; allí no sale en Archivados; al restaurarlo vuelve a Archivados si tenía `archived_at`, a la lista principal si no | 2026-10-27 | motivo no registrado | [P] [PR] [H] §8.2 |
| D11 | Lista principal solo con activos y, si hay archivados fuera de la Papelera, una fila discreta "Archivados (n)" al final; lista de archivados con la misma tarjeta más chip de motivo + mes/año y km finales | 2026-10-27 | Estilo "chats archivados" | [P] [PR] [H] §8.2 |
| D12 | Ficha archivada: banner gris fijo bajo la barra con icono, fecha, motivo, km y nota, y botón Reactivar; las acciones de añadir / editar se ocultan, no se desactivan. Ficha activa: "Archivar" en el menú de desbordamiento | 2026-10-27 | motivo no registrado | [P] [PR] |
| D13 | Copia, Drive e importación llevan las columnas como cualquier otra del vehículo; una copia v7 importa con todos los vehículos activos | 2026-10-27 | motivo no registrado | [P] [PR] |

## Alternativas descartadas en este paso

- `archived_at` como fecha-hora ISO (lo que fijaba el prompt) [P] [PR].
- Motivo como texto libre [P].

## Reglas de dominio introducidas

- Archivo ≠ Papelera; estados independientes [P] [D].
- Archivado = solo lectura estricta, impuesta en los repositorios [PR].
- Los km finales de un archivo son una lectura del cuentakilómetros con sus reglas [P] [PR].
- Los archivados quedan fuera de todo lo "actual" mediante `VehiclesDao.isActive`; no generan
  recordatorios [P] [H] §8.2.

## Impacto en datos

- Esquema y migración: v7 → v8 solo añade las cuatro columnas anulables. Tests de integridad
  de datos, de migración y de ida y vuelta de la copia [PR].
- Paquete de copia / Drive: sin trato especial; una copia v7 importa con todos los vehículos
  activos [P] [PR].

## Criterios de aceptación

- Migración v7 → v8; ida y vuelta de exportación / importación con las cuatro columnas; una
  exportación v7 importa con nulos [P].
- `archive` guarda el resumen e inserta la lectura cuando hay km; rechaza km por debajo de la
  última con el error de las lecturas y no escribe nada; sin km no hay lectura; `reactivate`
  vacía las columnas y conserva las lecturas [P].
- Listas: activos sin archivados, archivados sin los de la Papelera, restaurar devuelve a la lista
  correcta; tests de widget del banner sin acciones y de la fila "Archivados" solo con n > 0 [P].
- Tests de que la guarda no toca purga, limpieza, importación ni la transacción de archivo [PR].
- `flutter analyze` limpio, `dart format`, `flutter test` en verde [PR].

## Prueba en el teléfono

Guion previsto de siete puntos (archivar con km prerrellenado y nota, ficha archivada sin
acciones, reactivar, archivo con km menor rechazado, la lectura sigue tras reactivar, Papelera y
restaurar, exportar / importar o Drive) [P]. Registrado: en el Xiaomi del owner, archivar con la
lectura final, reactivar, archivo con km menor rechazado, Papelera y restauración comprobados en
la base de datos [PR]. Los demás puntos del guion: no registrado.

## Desviaciones durante la implementación

- `archived_at` como fecha de calendario en lugar de fecha-hora (D2) [P] [PR].
- Añadido: sección plegable de archivados en la ficha del propietario [PR] [D].
- La guarda de solo lectura se implementa en los repositorios, con tests de las operaciones que
  deben quedar fuera (D6, D7) [PR].

## Enlaces a Docs/

- [`../../02_data_model.md`](../../02_data_model.md), sección "Archivo de vehículos".
- [`../../03_features.md`](../../03_features.md), lista de archivados, ficha archivada y diálogo.
- [`../../../CLAUDE.md`](../../../CLAUDE.md), §2 "Archived vehicles (v8)" y §5 "Archived vehicles".

## Fuentes

- [P] [`../prompts/P10_FEAT_archive.md`](../prompts/P10_FEAT_archive.md).
- [PR] [#21](https://github.com/javymv87/Vehicle-History/pull/21), fusionado el 2026-10-27,
  commit `d472ccc`.
- [D] `Docs/02_data_model.md` en `d472ccc`, "Archivo de vehículos (esquema v8)".
- [H] §8.2 "Paso 10" de
  [`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md).
- [C] `lib/data/models/archive_reason.dart`, `lib/data/db/converters.dart`,
  `lib/features/vehicles/widgets/archive_dialog.dart`.
- Fix posterior: PR [#28](https://github.com/javymv87/Vehicle-History/pull/28).
