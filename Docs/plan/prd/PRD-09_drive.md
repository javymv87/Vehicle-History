# PRD-09 — Copia en Google Drive con control de versión ("Strada A")

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-26 |
| Paso | 9 |
| Versión | `0.9.0+10` |
| Esquema | v7 sin cambios |
| PR | [#19](https://github.com/javymv87/Vehicle-History/pull/19) |
| Rama | `feature/drive-backup` |
| Fuente original | [`../prompts/P09_FEAT_drive.md`](../prompts/P09_FEAT_drive.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Añadir, junto a la exportación / importación manual de los pasos 6–8, una copia del paquete
entero (base de datos + adjuntos) en el Google Drive del usuario, con el control de versión
"Strada A": una copia gana, nunca se fusiona, nunca se baja nada solo, y la única acción
automática es una subida al arrancar cuando solo cambió este teléfono o no hay copia [P] [PR].
"Una copia gana", no es sincronización entre teléfonos [H] §8.2.

## Alcance

- Vinculación de la cuenta del teléfono (modalidad 1, `google_sign_in` 7), Cambiar de cuenta y
  Desvincular [PR].
- Cliente de Drive (`googleapis`), subida reanudable y descarga en streaming, conservación de
  copias [PR].
- Guarda pura `evaluateSync` con ocho estados y último punto en común en `settings` [PR] [C].
- Subida automática al arrancar, ajuste de datos móviles, canal nativo
  `vehicle_history/network` [PR].
- Sección Google Drive en la página Copia de seguridad y banner en la pantalla principal [PR].
- Ámbitos de los ajustes en la importación (`SettingScope`) y `BackupLock` [PR].

## Fuera de alcance

- Modalidad 2 (cuenta manual con AppAuth + PKCE): aplazada al paso 9b [PR].
- Cambio de esquema: no se aprobó ninguno [P] [PR].
- Cifrado del paquete en la nube (D8) y tareas en segundo plano (D6) [D].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Conviven las dos vías: exportación / importación manual sin cambios y copia automática en Drive; respaldo de todo el paquete, una copia gana, sin fusión | 2026-10-26 | Son para usos distintos | [P] [PR] [H] §8.2 |
| D2 | Sin contador de versión ni cambio de esquema. La copia lleva en `appProperties` `upload_id`, `last_modified_at`, `schema_version`, `app_version`, `device_id` y los recuentos; el último punto en común va en las claves `drive_sync_*` de `settings` y solo se escribe tras una subida confirmada por Drive o una restauración con éxito | 2026-10-26 | motivo no registrado | [PR] [C] |
| D3 | Ámbito `drive.file` con carpeta visible "Vehicle History"; las copias se localizan por `appProperties` (rol `backup`), nunca por el nombre de carpeta o archivo | 2026-10-26 | `drive.file` es no sensible; la carpeta visible permite descargar a mano; mover o renombrar la carpeta no hace creer que no hay copia | [PR] [H] §8.2 [D] |
| D4 | Drive conserva las 3 últimas copias (las más antiguas se borran tras cada subida); sin pantalla de historial: una copia anterior se baja a mano de la carpeta y se importa | 2026-10-26 | motivo no registrado | [PR] [D] [C] |
| D5 | Estados de la guarda: sin cuenta, al día, solo local cambiado, sin copia en la nube, nube cambiada, ambos han cambiado, sin punto común, copia más nueva. Mismos sellos no vacíos y mismos recuentos = al día, y se anota como punto en común | 2026-10-26 | motivo no registrado | [PR] [D] |
| D6 | Única acción automática: una vez por arranque, tras abrir la base de datos, subir solo en `localChanged` / `noCloudCopy`, releyendo los metadatos justo antes. Sin reintentos, sin subida al pasar a segundo plano, sin WorkManager: un fallo queda en la línea de estado hasta el siguiente arranque. Tras vincular una cuenta sin copia, la primera sube al momento | 2026-10-26 | motivo no registrado | [PR] [D] [C] |
| D7 | Datos móviles desactivados por defecto para la copia automática ("Usar datos móviles"); en red de pago la subida espera; Subir y Restaurar a mano funcionan siempre | 2026-10-26 | motivo no registrado | [PR] [H] §8.2 [D] |
| D8 | Sin cifrado propio del paquete; la protección es la de la cuenta de Google | 2026-10-26 | Una contraseña olvidada sería una copia perdida; decisión consciente sabiendo que habrá fotos de documentos, revisable | [D] [H] §8.2 |
| D9 | Modalidad 1 sin ningún token guardado: se piden bajo demanda por el email guardado; `DriveHttpClient` renueva y reenvía ante un 401, también un trozo de subida reanudable; los tokens nunca van al log | 2026-10-26 | motivo no registrado | [PR] |
| D10 | Nunca un diálogo al arrancar: línea de estado en Copia de seguridad; banner en la pantalla principal para "copia más reciente en Drive" y "ambos han cambiado"; snackbar una vez para los demás estados que piden algo | 2026-10-26 | Dos teléfonos pueden compartir la misma copia y hay que restaurar antes de editar | [PR] [D] |
| D11 | Subir a Drive avisa con las fechas de los dos lados cuando se perderían datos de la nube; Restaurar desde Drive baja la copia más reciente y pasa por la confirmación y la red `pre_import` del paso 8 | 2026-10-26 | motivo no registrado | [PR] |
| D12 | Cambiar de cuenta avisa de que la copia anterior se queda en la cuenta antigua; Cambiar de cuenta y Desvincular borran el último punto en común | 2026-10-26 | motivo no registrado | [P] [PR] |
| D13 | Toda importación conserva las claves Drive del teléfono y borra el punto en común; la confirmación de la importación manual avisa de que la copia automática se pausa | 2026-10-26 | Lo que describe el vínculo de este teléfono no debe llegar de otro | [PR] [D] |
| D14 | `BackupService.buildDrivePackage` no toca `last_export_at`; `BackupLock` deja una sola operación de copia a la vez | 2026-10-26 | motivo no registrado | [PR] |
| D15 | Dependencias: `googleapis` 17.0.0, `google_sign_in` 7.2.0, `google_sign_in_android` 7.2.17 y `google_sign_in_ios` 6.3.6 fijadas, `google_sign_in_platform_interface` 3.1.0, `http` 1.6.0; manifest con `INTERNET` (faltaba en release) y `ACCESS_NETWORK_STATE` | 2026-10-26 | Regla de las dos semanas | [PR] |
| D16 | App de Google Cloud publicada "En producción", con páginas en `javymv87.github.io` | 2026-10-26 | motivo no registrado | [H] §8.2 |

## Alternativas descartadas en este paso

- Contador de versión que crece en 1 con cada cambio (lo que decía `Docs/05`) [P] [PR].
- `drive.appdata` (carpeta oculta de la app) frente a `drive.file` [P] [PR].
- Historial de "5 días": decidido al principio, no se implementó [H] §8.2.
- Cifrado con contraseña del paquete [P] [D].
- Subida con espera tras el último cambio o al pasar a segundo plano, reintentos y WorkManager [P] [D].
- Diálogos al arrancar para nube cambiada, divergencia, sin punto común y copia más nueva [P] [PR].

## Reglas de dominio introducidas

- Nunca se descarga nada automáticamente y nunca hay fusión; la divergencia siempre la decide el
  usuario [P] [PR] [H] §8.2.
- Con una copia de esquema más nuevo no se ofrece descarga ni hay subida automática [P] [D].
- Ámbitos de ajuste: `shared` viene del paquete, `device` conserva el valor del teléfono,
  `syncPoint` se borra en toda importación [PR] [D].

## Impacto en datos

- Esquema y migración: sin cambios (v7) [PR].
- Paquete de copia / Drive: el paquete de Drive es el del paso 8, con las propiedades de D2 en
  sus metadatos; claves `drive_…` nuevas en `settings` (cuenta, identificador del teléfono,
  datos móviles, punto en común) [PR] [C].

## Criterios de aceptación

- Tests unitarios de la guarda en todos sus casos, de la subida automática solo en los casos
  permitidos y respetando datos móviles, de la orquestación con fakes (punto en común solo tras
  éxito, descarga siempre por la red de importación, tokens nunca en el log) y de cambio de cuenta
  / desvincular [P].
- `flutter analyze` limpio, `dart format`, `flutter test` en verde [PR].

## Prueba en el teléfono

Prevista en el Xiaomi `22101316G` del owner, con un emulador Android en el PC permitido como
segundo dispositivo, y un guion de 13 puntos (actualización desde 0.8.1, vincular sin tokens en
archivos, primera subida, al día, subida automática, sin punto común, nube cambiada, divergencia,
sin conexión, cambio de cuenta, modo oscuro, idiomas y texto grande) [P]. El cuerpo del PR se
escribió con la prueba pendiente; el resultado: no registrado.

## Desviaciones durante la implementación

- Sin diálogos al arrancar: el prompt los pedía para `cloudChanged`, `diverged`, `noCommonPoint`
  y `cloudTooNew`; se entregó línea de estado, banner en la pantalla principal y snackbar [P] [PR].
- Sin reintentos tras un fallo (el prompt pedía reintentar más tarde) [P] [PR].
- Sin restaurar una copia anterior desde la app: Restaurar baja siempre la más reciente [P] [PR].
- Subida automática solo al arrancar; de las opciones del Pass 1 (arranque, espera tras el
  último cambio, segundo plano, WorkManager) quedó solo el arranque [P] [PR].
- Modalidad 2 aplazada al paso 9b (opción prevista en el prompt) [P] [PR].
- Añadido: banner en la pantalla principal (`DriveBanner` en `HomeShell`) [PR] [D].

## Enlaces a Docs/

- [`../../05_sync_and_storage.md`](../../05_sync_and_storage.md), guarda, subida automática,
  operaciones manuales, ámbito y carpeta, ajustes e importación.
- [`../../03_features.md`](../../03_features.md), página Copia de seguridad.
- [`../../06_settings_and_i18n.md`](../../06_settings_and_i18n.md), claves `drive_…`.
- [`../../../CLAUDE.md`](../../../CLAUDE.md), §2 "Google Drive copy (step 9)" y §5 "Backup and sync".

## Fuentes

- [P] [`../prompts/P09_FEAT_drive.md`](../prompts/P09_FEAT_drive.md).
- [PR] [#19](https://github.com/javymv87/Vehicle-History/pull/19), fusionado el 2026-10-26,
  commit `6e2ac6d`.
- [D] `Docs/05_sync_and_storage.md` en `6e2ac6d` (estados, "Dónde se ve", subida al arrancar,
  historial, cifrado).
- [H] §8.2 "Paso 9" de
  [`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md).
- [C] `lib/data/drive/drive_config.dart` (`driveKeptCopies = 3`),
  `lib/data/drive/drive_auto_backup.dart`, `lib/data/models/setting_key.dart`.

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 05_sync_and_storage.md § Versión: sello local, propiedades de la copia y último punto en común

Destino: PRD-09

Final de frase quitado (ahora: "No hay un contador de versiones."); registra que el control de versión del paso 9 no cambió el esquema:

> ni cambio de esquema.
