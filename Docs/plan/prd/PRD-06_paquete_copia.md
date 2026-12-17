# PRD-06 — Paquete de copia: exportar / importar, tabla `settings` y clave de firma fija

> Superado en parte por PRD-07 (F1: `last_export_at` se escribe antes de la copia y se repone si el paquete no se guarda; F2: `archive` fijado a 4.3.0 y regla de las dos semanas).

> Superado en parte por PRD-08 (el paquete se guarda por el canal nativo y se escribe en streaming, no con `file_picker` en memoria).

> Corregido después por PR #18 (fix 8b: `last_modified_at` cuenta también adjuntos y filas `purge`).

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-20 |
| Paso | 6 |
| Versión | `0.6.0+6` |
| Esquema | v6 |
| PR | [#15](https://github.com/javymv87/Vehicle-History/pull/15) |
| Rama | `feature/backup-package-and-signing` |
| Fuente original | [`../prompts/P06_FEAT_backup_package.md`](../prompts/P06_FEAT_backup_package.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Último paso del camino a la versión usable ([H] §8.2 "Octubre de 2026"): exportar todos los datos
como un paquete y volver a importarlo con red de seguridad, crear la tabla `settings`, la
pantalla Copia de seguridad y firmar debug y release con una clave fija para que cada build se
instale encima de la anterior [P] [PR].

## Alcance

- Formato del paquete, exportación, importación con red de seguridad [P] [PR].
- Tabla `settings` (esquema v6) y `SettingsRepository` [P] [PR].
- Pantalla "Copia de seguridad" `/backup` (U20) [P] [PR].
- Firma de Gradle con clave fija para debug y release; cambio de firma único en el teléfono;
  versión `0.6.0+6` [P] [PR].
- Dos dependencias nuevas: `file_picker` y `archive` [P] [PR] [H] §8.2.

## Fuera de alcance

Ajuste de idioma (paso 7), adjuntos (paso 8), Drive (paso 9), los metadatos de versión de la
"Strada A" (llegan con Drive) [P].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Paquete `.zip` `vehicle-history-YYYYMMDD-HHmm.zip` (hora local) con `manifest.json`, `vehicle_history.sqlite` y `attachments/` vacío | 2026-10-20 | `attachments/` vacío para que el paso 8 lo llene sin cambiar el formato | [P] [PR] [H] §8.2 |
| D2 | `manifest.json`: `format_version` 1, `schema_version`, `app_version`, `exported_at` (UTC), `counts` de filas vivas de las cuatro tablas, `last_modified_at` (máximo `updated_at` de las cuatro, o `null`) | 2026-10-20 | motivo no registrado | [P] [PR] |
| D3 | Copia de la base con `VACUUM INTO` a un temporal que se borra también si falla; la copia lleva todo, Papelera y auditoría incluidas | 2026-10-20 | Copia coherente sea cual sea el estado del WAL | [P] [PR] |
| D4 | Exportar: construir el paquete → diálogo "guardar como" de `file_picker` (SAF, bytes) → el usuario elige el destino; cancelar no es un error; tras el éxito, snackbar y `last_export_at` en `settings` | 2026-10-20 | motivo no registrado | [P] [PR] |
| D5 | Validación antes de tocar nada: zip válido, manifest con `format_version` 1, base con cabecera SQLite, `PRAGMA integrity_check` en una copia temporal, tablas esperadas; esquema más nuevo → rechazado, más viejo → migrado por `runSafeUpgrade` | 2026-10-20 | motivo no registrado | [P] [PR] [H] §8.2 |
| D6 | Confirmación destructiva con los datos del manifest: "Importar sustituye todos los datos actuales" | 2026-10-20 | motivo no registrado | [P] [PR] |
| D7 | Sustitución: copia `vehicle_history.pre_import.sqlite`, cerrar, poner el archivo importado (borrando `-wal` / `-shm`), reabrir con migración y limpieza de arranque; cualquier fallo → se repone `pre_import` y "tus datos no han cambiado" | 2026-10-20 | motivo no registrado | [P] [PR] [H] §8.2 |
| D8 | Tras importar: providers de la base invalidados, navegación a la lista de vehículos, snackbar; fila de auditoría `import` con entidad `database` escrita en la base importada | 2026-10-20 | motivo no registrado | [P] [PR] [C] |
| D9 | Tabla `settings`: `key` (PK), `value` (nulo), `updated_at` (UTC); sin `deleted` ni auditoría; primera clave `last_export_at`; repositorio con `read` / `write` / `watch` | 2026-10-20 | motivo no registrado | [P] [PR] [H] §8.2 |
| D10 | U20: página `/backup` desde el menú, con "Última exportación" (o "Nunca"), explicación del contenido, Exportar, Importar e indicador de progreso | 2026-10-20 | motivo no registrado | [P] [PR] |
| D11 | Clave generada por el owner, guardada fuera del repo (`C:\Keys\vehicle-history-release.jks`), referenciada por `android/key.properties`; ambos ignorados por git; la IA nunca lee, imprime ni pide sus contraseñas | 2026-10-20 | motivo no registrado | [P] [D] |
| D12 | Gradle firma debug y release con `key.properties` si existe; si no (CI, otro PC), firma debug por defecto y el build sigue funcionando; sin ofuscación | 2026-10-20 | Una sola app en el teléfono: cada build, debug o release, se instala encima ("trátalas como la misma"); otra firma obliga a desinstalar, lo que borra los datos | [P] [H] §8.2 [D] |
| D13 | Cambio de firma una sola vez en el teléfono, usando exportar / importar como prueba de punta a punta (solo datos de prueba) | 2026-10-20 | La app instalada estaba firmada con la clave debug por defecto | [P] [H] §8.2 |
| D14 | Versión `0.6.0+6`; convención: cada paso fusionado sube la minor y el número de build | 2026-10-20 | motivo no registrado | [P] [PR] [H] §8.2 |
| D15 | `file_picker` y `archive`, última estable con `^` | 2026-10-20 | `archive` para leer y escribir el zip en Dart puro, testable sin dispositivo; `file_picker` para los diálogos del sistema sin permiso de almacenamiento | [P] [D] §2 |

## Alternativas descartadas en este paso

no registrado

## Reglas de dominio introducidas

- Importar sustituye todo; nunca fusiona [P] [D] §5 "Backup and sync".
- Esquema más nuevo rechazado, más viejo migrado; todo rechazo antes de tocar nada [P] [PR].
- Red de seguridad `pre_import` con reposición automática si falla [PR].

## Impacto en datos

- Esquema y migración: v5 → v6 solo crea `settings`. Test de integridad con filas v5 realistas,
  cadenas v1…v5 → v6 y actualización real de un archivo v5 con su copia previa [P] [PR].
- Paquete de copia / Drive: nace el paquete `format_version` 1. Drive aún no existe [PR].

## Criterios de aceptación

- Unitarios: ida y vuelta del manifest; paquete construido desde una base real con sus tres
  entradas y copia legible; rechazos (no zip, sin manifest, formato erróneo, sin base, base
  corrupta, esquema nuevo); esquema viejo aceptado y migrado; fallo tras sustituir repone
  `pre_import`; `last_export_at`; fila `import`; limpieza tras importar [P].
- Widget: estados de la página, cancelar exportación, confirmación de importación, mensaje de
  rechazo [P].
- Tests de migración y puertas de CI; la CI compila sin clave [P] [PR].

## Prueba en el teléfono

Plan del prompt, solo en el Xiaomi del owner [P]: parte A (actualización v5 → v6 con la firma
antigua: datos intactos, exportar a Descargas, importar el mismo archivo, importar un paquete
v4 antiguo y volver, rechazar un zip ajeno, modo oscuro, IT / EN, texto grande); parte B (cambio
de firma: exportar, STOP para el OK del owner antes de desinstalar, instalar con la clave nueva,
importar y verificar la firma instalada). [H] §8.2 registra el cambio de firma una sola vez.
Resultado de cada comprobación: no registrado.

## Desviaciones durante la implementación

- La copia `pre_import` se hace con `VACUUM INTO` antes de cerrar, no copiando el archivo tras
  cerrar [PR] [C].
- `app_version` sale de la constante `appVersion` (`lib/shared/constants/app_version.dart`),
  igualada a `pubspec.yaml` por un test, en lugar de leerse de `pubspec` (evita otro plugin) [C].
- La validación comprueba además que el esquema declarado coincide con el de la base [PR].
- `AppDatabase.close` idempotente; la reapertura invalida `appDatabaseProvider` [PR].
- Versiones añadidas: `file_picker ^13.1.0`, `archive ^4.5.2` [PR].

## Enlaces a Docs/

- [`../../05_sync_and_storage.md`](../../05_sync_and_storage.md) — "Exportar / importar: el
  paquete de copia".
- [`../../06_settings_and_i18n.md`](../../06_settings_and_i18n.md) — "Tabla de ajustes
  (`settings`)".
- [`../../03_features.md`](../../03_features.md) — "Copia de seguridad".
- [`../../../CLAUDE.md`](../../../CLAUDE.md) — §2 "Backup package", "Import safety net",
  "Closing and reopening at runtime", "Signing (Android)", "Releases".

## Fuentes

- [P] [`../prompts/P06_FEAT_backup_package.md`](../prompts/P06_FEAT_backup_package.md).
- [PR] Cuerpo del PR #15 (fusionado el 20-10-2026, commit `edecf9e`).
- [H] §8.2 "Paso 6".
- [C] `edecf9e:lib/data/backup/backup_service.dart`, `…/shared/constants/app_version.dart`,
  `…/features/backup/pages/backup_page.dart`, `…/pubspec.yaml`.
- [D] `CLAUDE.md` en `main`, §2 y §5.

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 05_sync_and_storage.md § Exportar / importar: el paquete de copia

Destino: PRD-06 / PRD-09

> Sirve antes de que exista la
> copia en Google Drive y seguirá sirviendo después, como copia manual.
