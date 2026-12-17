# PRD-02 — Capa de datos Drift: propietarios, vehículos y auditoría

> Superado en parte por PRD-03 (la base de datos pasa de la carpeta de documentos a la de soporte de la aplicación).

> Superado en parte por PRD-03b (la nacionalidad pasa de texto libre a código ISO alfa-2 o texto escrito).

> Superado en parte por PRD-05b (un propietario con vehículos en la papelera tampoco se puede borrar).

> Superado en parte por PRD-11 (`current_odometer_km` pasa de INTEGER a REAL).

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-16 |
| Paso | 2 |
| Versión | sin versión (pubspec `1.0.0+1`) |
| Esquema | v1 (nuevo) |
| PR | [#8](https://github.com/javymv87/Vehicle-History/pull/8) (merge 20eb83e) |
| Rama | `feature/drift-vehicles-owners` |
| Fuente original | [`P02_FEAT_drift_owners_vehicles.md`](../prompts/P02_FEAT_drift_owners_vehicles.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Segundo paso del orden acordado: la base de datos local con `owners`,
`vehicles` y `audit_log`, migraciones desde la v1, modelos de dominio y
repositorios en Dart puro con tests, sin UI [P][PR].

## Alcance

- Dependencias `drift` ^2.35.1, `drift_flutter` ^0.3.1, `uuid` ^4.6.0; dev
  `drift_dev` ^2.35.1, `build_runner` ^2.15.1 (la más nueva cuyo analyzer
  acepta el `meta` fijado por Flutter 3.44.8) [PR].
- `build.yaml` con fechas como texto y la configuración de `make-migrations` [PR].
- Esquema v1: columnas técnicas por mixin, borrado lógico, claves foráneas en
  `beforeOpen` (`ON DELETE RESTRICT`), CHECK, índice único parcial de
  matrículas vivas, conversores `CalendarDate` y enums a texto; volcado en `drift_schemas/` [PR].
- DAOs que aceptan y devuelven modelos inmutables; los tipos de Drift no salen de `lib/data/db/` [PR].
- `OwnerRepository`, `VehicleRepository`, `AuditLogRepository`: reloj UTC
  inyectado, errores tipados, cada escritura auditada en la misma transacción [PR].
- 76 tests [PR]. Documentación en `CLAUDE.md`, `Docs/02`, `Docs/05` y los dos README [PR].

## Fuera de alcance

Riverpod (ni siquiera `appDatabaseProvider`), `go_router`, cualquier UI,
`OwnerDocument`, `LogEntry`, `MileageReading`, `Settings`, copia de seguridad,
imágenes y cifrado [P].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Tablas v1: `owners`, `vehicles` **y** `audit_log` | 2026-10-16 | `CLAUDE.md` §5 exige auditar cada alta, cambio y baja; no se añade después | [P][PR] |
| D2 | Las clases generadas por Drift no salen de `lib/data/db/`; los repositorios devuelven modelos inmutables de `lib/data/models/`, sin generación de código | 2026-10-16 | motivo no registrado | [P][D] |
| D3 | Repositorios en Dart puro: interfaz + implementación Drift con DAO y reloj por constructor | 2026-10-16 | motivo no registrado | [P] |
| D4 | Reloj `DateTime Function()` en UTC, por defecto `DateTime.now().toUtc()` | 2026-10-16 | los tests controlan los timestamps | [P] |
| D5 | UUID v4 generado en el dispositivo, clave primaria `TEXT` (paquete `uuid`) | 2026-10-16 | motivo no registrado | [P] |
| D6 | `store_date_time_values_as_text: true` desde la v1 | 2026-10-16 | cambiarlo después es una migración de datos | [P][D] |
| D7 | Fechas de calendario como `CalendarDate` en texto `yyyy-MM-dd`; nunca `DateTime` ni zona | 2026-10-16 | `CLAUDE.md` §11 | [P] |
| D8 | Borrado lógico `deleted`; toda lectura filtra los borrados salvo que el nombre del método diga otra cosa | 2026-10-16 | motivo no registrado | [P][D] |
| D9 | `PRAGMA foreign_keys = ON` en `beforeOpen`; `vehicles.owner_id` → `owners.id` `ON DELETE RESTRICT` | 2026-10-16 | SQLite las deja desactivadas | [P][D] |
| D10 | `schemaVersion = 1` con `make-migrations` y volcado commiteado | 2026-10-16 | migraciones obligatorias desde la v1 (PRD-00) | [P] |
| D11 | Sin SQLCipher en v1; cifrar el **archivo de copia** se evalúa en el paso de la copia | 2026-10-16 | la base vive en el sandbox con el cifrado por archivo de Android; los datos del propietario solo salen por la copia en Drive | [P][D] |
| D12 | `*.g.dart` ignorados y regenerados por la CI | 2026-10-16 | motivo no registrado | [P] |
| D13 | Matrícula obligatoria, sin espacios y en mayúsculas, única entre los vehículos no borrados (índice parcial `WHERE deleted = 0`) | 2026-10-16 | que la matrícula de un vehículo borrado se pueda reutilizar | [P][C] |
| D14 | Nombre común opcional; propietario obligatorio (exactamente uno) | 2026-10-16 | motivo no registrado | [P] |
| D15 | `current_odometer_km` obligatorio al crear, entero, `CHECK >= 0`; no editable con `update` del vehículo | 2026-10-16 | cambiarlo corresponde a la futura función de kilometraje (`MileageReading`) | [P][PR] |
| D16 | Combustible obligatorio: `petrol`, `diesel`, `petrolLpg`, `petrolCng`, `hybrid`, `pluginHybrid`, `electric`, `other` | 2026-10-16 | los bifuel GLP / GNC son comunes en Italia | [P][C] |
| D17 | Aceite recomendado y notas del fabricante: texto libre opcional | 2026-10-16 | motivo no registrado | [P] |
| D18 | Foto: `photo_path` opcional, relativa a la carpeta de documentos de la app; elegir y mostrar imágenes queda fuera | 2026-10-16 | motivo no registrado | [P][G] |
| D19 | Propietario: nombre obligatorio; apellidos, fecha de nacimiento, nacionalidad (texto libre), teléfono, email y notas opcionales; email y teléfono tal como se escriben, sin validar | 2026-10-16 | motivo no registrado | [P] |
| D20 | Borrar un propietario con vehículos no borrados se rechaza con un error tipado y no escribe nada | 2026-10-16 | motivo no registrado | [P][PR][C] |
| D21 | CHECK en `customConstraints` de la tabla, no con `Column.check` | 2026-10-16 | el getter autorreferente dispara el lint `recursive_getters` | [G] |
| D22 | Seguridad en las actualizaciones (`runSafeUpgrade`): base más nueva rechazada, copia `VACUUM INTO` antes de actualizar (se guarda la última), pasos + `foreign_key_check` + `user_version` en una transacción | 2026-10-16 | una versión nueva nunca debe perder ni corromper datos de una anterior | [PR][G] |

## Alternativas descartadas en este paso

- SQLCipher para la base local (D11) [P].
- `freezed` u otra generación de código para los modelos [P].
- Migraciones destructivas (borrar y recrear, `deleteEverything`, reinicio ante discrepancia) [G `CLAUDE.md`].

## Reglas de dominio introducidas

D13–D20; auditoría solo de añadir, con una fila por alta, cambio y baja en la
misma transacción [G `Docs/02`]; `update` y `delete` sobre un id inexistente o
ya borrado → `EntityNotFoundException` [P].

## Impacto en datos

- Esquema y migración: v1 nueva (`owners`, `vehicles`, `audit_log`), volcado
  `drift_schemas/vehicle_history/drift_schema_v1.json`; plantilla del test de
  integridad de datos preparada para la v2 [PR][G].
- Paquete de copia / Drive: ninguno. `Docs/05` anota que, mientras no exista
  Drive, habrá exportar / importar con "una copia manda": importar sustituye
  tras confirmar; versión anterior se migra, más reciente se rechaza [G].

## Criterios de aceptación

- Crear / leer / actualizar / borrar lógicamente y `watch` emite; los borrados no aparecen [P Pass 6].
- Una fila de auditoría por escritura, en la misma transacción: una escritura fallida no deja fila [P].
- Matrícula normalizada; duplicada entre vivos rechazada; reutilizable tras borrar [P].
- Propietario con vehículos no se borra; claves foráneas realmente activas; km negativo rechazado [P].
- `CalendarDate` ida y vuelta; timestamps vuelven en UTC; base nueva igual al volcado v1 [P].
- Puertas de la CI, `build apk --debug` y simulación en árbol limpio (sin
  `*.g.dart`: `pub get` → `build_runner` → analyze → test) [P]; 76 tests en verde [PR].

## Prueba en el teléfono

No hubo: el PR declara "No visible UI change", y la regla de `CLAUDE.md`
(introducida en este mismo PR) exige la prueba solo en pasos con UI visible [PR][G].

## Desviaciones durante la implementación

Entregado por el PR sin constar en el prompt (motivo no registrado):

- Seguridad en las actualizaciones (D22) y su sección en `CLAUDE.md` [PR][G].
- Paso de la CI que relanza `make-migrations` y falla si el volcado no está
  commiteado; el prompt decía "Do not edit `ci.yml`" [P][PR][G].
- `CLAUDE.md` regla 6 pasa a "ciclo completo" (commit, push, PR, CI,
  squash merge, borrar rama; nunca a `main`, nunca force-push, nunca saltarse
  el ruleset) y §10 describe ese ciclo; el prompt decía "Do not push" [P][G].
- `CLAUDE.md` §9: sesión de prueba en el teléfono antes del merge en todo paso
  con UI, datos de prueba hasta el paso 6; nota de `versionCode` creciente y
  clave de firma fija en el paso 6 [G].
- Hoja de ruta en los dos README y la nota de exportar / importar en `Docs/05` [PR][G].

## Enlaces a Docs/

- [`02_data_model.md`](../../02_data_model.md): Owner, Vehicle, AuditLog.
- [`05_sync_and_storage.md`](../../05_sync_and_storage.md): exportar / importar.
- [`CLAUDE.md`](../../../CLAUDE.md) §2 "Drift and schema migrations" y "Upgrade safety", §3 regla 6, §4 "Data layer", §9, §10, §11.

## Fuentes

- [P]: [`P02_FEAT_drift_owners_vehicles.md`](../prompts/P02_FEAT_drift_owners_vehicles.md) (tablas de decisiones técnicas y de producto, Pass 0–8).
- [PR]: cuerpo del [PR #8](https://github.com/javymv87/Vehicle-History/pull/8).
- [G]: commit 20eb83e (diff de `CLAUDE.md`, `Docs/02`, `Docs/05`, `ci.yml`, `app_database.dart`).
- [C]: `lib/data/db/vehicles_table.dart`, `lib/data/db/converters.dart`, `lib/data/repositories/drift_owner_repository.dart` en `main`.
- [D]: `CLAUDE.md` en `main`, §2 y §11.
