# PRD-05b — Papelera: vehículos borrados, restaurar, eliminar y limpieza a 30 días

> Corregido después por PR #18 (fix 8b: la limpieza de arranque escribe una fila `purge` también por lo que elimina por sí sola).

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-20 (22:03 UTC del 19-10-2026) |
| Paso | 5b |
| Versión | sin versión (pubspec `1.0.0+1`) |
| Esquema | v5 |
| PR | [#14](https://github.com/javymv87/Vehicle-History/pull/14) |
| Rama | `feature/trash` |
| Fuente original | [`../prompts/P05b_FEAT_trash.md`](../prompts/P05b_FEAT_trash.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Que borrar un vehículo diga qué se pierde, que el vehículo sea recuperable desde una Papelera
durante 30 días, que el usuario pueda eliminarlo definitivamente o vaciar la Papelera, y que una
limpieza al arrancar elimine del disco lo borrado hace 30 días o más [P] [PR] [H] §8.2.

## Alcance

- Columna `deleted_at` en todas las tablas con borrado lógico (esquema v5) [P] [PR].
- Diálogo de borrado de vehículo con lo que se pierde (U16) [P] [PR].
- Pantalla Papelera `/trash`: restaurar, eliminar definitivamente, vaciar (U17–U19) [P] [PR].
- Regla de borrado de propietario con vehículos en la Papelera [P] [PR].
- Limpieza física automática a 30 días al arrancar [P] [PR].

## Fuera de alcance

Exportar / importar, copia de seguridad, recordatorios, imágenes, mediciones, reglas de
mantenimiento; Papelera para entradas, lecturas o propietarios sueltos (solo Deshacer). Sin
dependencias nuevas [P] [H] §8.2.

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | `deleted_at` nulo (ISO-8601 UTC) en `owners`, `vehicles`, `log_entries`, `mileage_readings`; la migración rellena `deleted_at = updated_at` en las filas con `deleted = 1`. Se mantiene `deleted` | 2026-10-20 | Mantener `deleted`: el diseño de copia de `Docs/05` depende de él | [P] [PR] |
| D2 | Todo borrado lógico pone `deleted = 1` y `deleted_at = now`; toda restauración limpia ambos; los Deshacer no cambian | 2026-10-20 | motivo no registrado | [P] [PR] |
| D3 | La Papelera muestra solo vehículos borrados; sus entradas y lecturas van con él, ocultas, sin marcarse | 2026-10-20 | motivo no registrado | [P] |
| D4 | Restaurar desde la Papelera = el mismo `restore` del Deshacer: rechazado si la matrícula está ocupada por un vehículo vivo o el propietario ya no está vivo | 2026-10-20 | motivo no registrado | [P] |
| D5 | Eliminar definitivamente (uno o "Vaciar"): `DELETE` físico del vehículo y de todas sus entradas y lecturas, cualquiera que sea su indicador, en una transacción, hijos primero; irreversible, sin Deshacer; una fila de auditoría `purge` por vehículo, ninguna por los hijos | 2026-10-20 | Hijos primero porque las FK son `RESTRICT` | [P] [PR] |
| D6 | Limpieza a 30 días al arrancar, tras abrir y migrar, en una transacción: vehículos en la Papelera con sus hijos; entradas y lecturas borradas de vehículos vivos; propietarios borrados sin ninguna fila de vehículo que los referencie. Auditoría `purge` solo para vehículos y propietarios. Un fallo se registra, se deshace y no impide arrancar; como mucho una vez por arranque | 2026-10-20 | motivo no registrado | [P] [PR] [H] §8.2 |
| D7 | Un propietario con vehículos en la Papelera no se puede borrar (error tipado y mensaje "Tiene vehículos en la papelera: restáuralos o vacía la papelera") | 2026-10-20 | motivo no registrado | [P] [PR] [H] §8.2 |
| D8 | Las filas de auditoría de entidades eliminadas se quedan (sin FK); el registro sigue siendo solo de añadido | 2026-10-20 | motivo no registrado | [P] |
| D9 | U16: confirmación de borrado con nombre y matrícula y "Se borrarán el vehículo, sus N entradas y sus M lecturas de km. Podrás recuperarlo desde la papelera durante 30 días." (cuentas de filas vivas, plurales en ARB), luego el Deshacer de siempre | 2026-10-20 | motivo no registrado | [P] [H] §8.2 |
| D10 | U17–U18: `/trash` desde el menú de la lista de vehículos ("Papelera" con la cuenta si > 0); fila con icono, marca + modelo, matrícula, propietario, fecha de borrado, días que faltan y cuentas; Restaurar, Eliminar definitivamente (confirmación destructiva), Vaciar papelera; estado vacío; snackbar "Vehículo restaurado" | 2026-10-20 | motivo no registrado | [P] [PR] |
| D11 | U19: acciones destructivas en el color de error; Material 3, ≥ 48 dp, modo oscuro, texto grande, 360 dp | 2026-10-20 | motivo no registrado | [P] [PR] |

## Alternativas descartadas en este paso

- Papelera para entradas, lecturas y propietarios: se quedan con Deshacer [P] [H] §8.2;
  motivo no registrado.
- Borrado en cascada de los hijos de un vehículo borrado: no; se ocultan con él [P].

## Reglas de dominio introducidas

- `TrashDao` es el único código que elimina filas del disco [PR].
- Retención de 30 días (`trashRetention`) [PR] [C].
- Ampliación de la regla de borrado de propietario a los vehículos en la Papelera [P] [PR].

## Impacto en datos

- Esquema y migración: v4 → v5 añade `deleted_at` a cuatro tablas y lo rellena; `audit_log` sin
  cambios (`operation` no tiene CHECK; el código `purge` solo necesitó su conversor). Tests de
  integridad v4 → v5 con `deleted_at` comprobado fila a fila, cadenas v1/v2/v3 → v5, archivo real
  desde v4 con su copia previa [PR].
- Paquete de copia / Drive: aún no existían; el prompt pidió anotar en `Docs/05` que la copia
  llevará la Papelera dentro [P].

## Criterios de aceptación

- Unitarios: `deleted_at` puesto y limpiado; lista y cuentas de la Papelera; restaurar (ok,
  matrícula ocupada, propietario borrado); purga del vehículo y todos sus hijos y nada más, con
  su fila `purge` y conservando su auditoría; vaciar; propietario con vehículos en la Papelera;
  limpieza con reloj falso (30 días exactos frente a 29 días 23 h, hijos de vehículos vivos,
  hijos de un vehículo reciente conservados, propietario solo sin filas que lo referencien,
  fallo sin cambios, idempotente) [P].
- Widget: borrar → diálogo con cuentas → Deshacer; restaurar; eliminar con confirmación; estado
  vacío [P].
- Tests de migración y puertas de CI [P] [PR].

## Prueba en el teléfono

Plan del prompt: instalar sobre la app (actualización real v4 → v5) solo en el Xiaomi del owner,
sin borrar nunca el Fiat Punto; vehículo de usar y tirar con dos entradas y una lectura: borrar
→ cuentas → Deshacer; Papelera con sus cuentas y "Se eliminará en 30 días"; propietario
rechazado; restaurar; eliminar definitivamente; Vaciar papelera; modo oscuro, IT / EN y texto
grande [P]. Resultado: no registrado.

## Desviaciones durante la implementación

- `VehicleRepository.countContents` para las cuentas del diálogo [PR].
- Los diálogos de confirmación se desplazan con texto grande [PR].
- Nombre del servicio: `TrashCleanupService.runStartupCleanup(now)`, ejecutado por
  `databaseReadyProvider` tras la apertura [PR].

## Enlaces a Docs/

- [`../../02_data_model.md`](../../02_data_model.md) — `deleted_at` y borrado físico.
- [`../../05_sync_and_storage.md`](../../05_sync_and_storage.md) — "Papelera y limpieza".
- [`../../03_features.md`](../../03_features.md) — "Papelera".
- [`../../../CLAUDE.md`](../../../CLAUDE.md) — §2 "Soft delete", "Trash and physical delete".

## Fuentes

- [P] [`../prompts/P05b_FEAT_trash.md`](../prompts/P05b_FEAT_trash.md).
- [PR] Cuerpo del PR #14 (fusionado el 19-10-2026 22:03 UTC, commit `8693f30`, fecha de git
  2026-10-20).
- [H] §8.2 "Paso 5b".
- [C] `main:lib/data/models/trashed_vehicle.dart` (`trashRetention`),
  `main:lib/data/repositories/drift_owner_repository.dart` (`OwnerHasTrashedVehiclesException`).
- [D] `3ff7334:Docs/05_sync_and_storage.md` ("Borrado físico / limpieza": antes de este paso,
  "para la versión 1 basta con conservarlos").

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 03_features.md § Papelera — U16

Destino: PRD-05b (texto inicial) / PRD-08 (adjuntos) / PRD-13a (recordatorios) / PRD-14cde (cambio de texto en la revisión de la 0.15.0)

Original completo de la parte reescrita (ahora el texto vigente literal del ARB, sin marcas de paso):

>   va con él (desde la revisión de la 0.15.0, "Se moverán a la papelera el
>   vehículo, … Podrás recuperarlo durante 30 días."; antes): "Se
>   borrarán el vehículo, sus N entradas y sus M lecturas de km. Podrás
>   recuperarlo desde la papelera durante 30 días." (cuenta las entradas y
>   lecturas **no borradas**, con singular y plural). Desde el paso 8, si el
>   vehículo tiene adjuntos (los suyos más los de sus entradas no borradas),
>   dice "…, sus M lecturas de km y K adjuntos"; lo mismo la fila de la
>   papelera y la confirmación de eliminar definitivamente. Desde el paso 13a,
>   si tiene recordatorios, los tres textos los nombran también ("…, sus M
>   lecturas de km, K adjuntos y R recordatorios"). Al confirmar, el toast
>   con Deshacer de siempre.
