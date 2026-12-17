# PRD-08 — Adjuntos para entradas, vehículos y propietarios, con copia en streaming

> Corregido después por PR #18 (fix 8b, 0.8.1+9: last_modified_at también refleja adjuntos y borrados físicos).

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-22 |
| Paso | 8 |
| Versión | `0.8.0+8` |
| Esquema | v7 |
| PR | [#17](https://github.com/javymv87/Vehicle-History/pull/17) |
| Rama | `claude/attachments-streamed-backup-oxjnys` |
| Fuente original | [`../prompts/P08_FEAT_attachments.md`](../prompts/P08_FEAT_attachments.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Antes del Drive, Javier quiso fotos y adjuntos ([H] §8.2 "Octubre de 2026"). El paso añade
adjuntos (fotos, PDF, otros archivos) a entradas, vehículos y propietarios, y un paquete de
copia que lleva todos los archivos, exportado e importado en streaming a través de un canal
nativo "guardar como" [P] [PR].

## Alcance

- Tabla `attachments` (esquema v7) que sustituye a `EntryImage` en `Docs/02` [P] [PR].
- Archivos en `<appSupportDir>/attachments/`, staging del formulario, borrado físico,
  barrido de huérfanos al arrancar, recuentos de la Papelera [P] [PR].
- Canal Kotlin `vehicle_history/files` (`saveFile`, `freeBytes`) envuelto por `NativeFiles` [PR].
- Paquete con `attachments/`, exportación en streaming, importación con red de seguridad
  ampliada al directorio de adjuntos [P] [PR].
- Pantallas U22–U28 y, tras la prueba en el teléfono, U29 (selección múltiple) [P] [PR].
- Dependencias `image_picker` y `open_filex` [P] [PR].

## Fuera de alcance

- Cualquier otra dependencia: ni `share_plus`, ni librerías de imagen, miniaturas o permisos [P].
- iOS: el canal nativo es solo Android [P] [H] §8.2.
- Copia en Google Drive (paso 9) [P].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Una sola tabla `attachments` para entradas, vehículos y propietarios, polimórfica (`entity_type` `logEntry` / `vehicle` / `owner`, `entity_id`), sin FK: el repositorio comprueba que el destino existe y está vivo. Columnas `kind` (`image` / `pdf` / `other`), `file_name`, `mime_type`, `relative_path`, `size_bytes` (`CHECK >= 0`), `caption`, `sort_order`; índice `(entity_type, entity_id)` | 2026-10-22 | motivo no registrado | [P] [PR] [H] §8.2 |
| D2 | Una fila ↔ un archivo `attachments/<id>.<ext>` bajo el directorio de soporte de la app, nunca en la galería ni en almacenamiento público | 2026-10-22 | motivo no registrado | [P] [C] |
| D3 | Máximo 25 MB por archivo; fotos de cámara y galería reducidas a 2000 × 2000 px con calidad 85; archivos de `file_picker` guardados tal cual | 2026-10-22 | motivo no registrado | [P] [PR] [C] |
| D4 | Auditoría con `entity_type` `attachment`: create / update (pie, orden) / delete / restore | 2026-10-22 | motivo no registrado | [P] [PR] |
| D5 | Adjuntos de un vehículo en la Papelera (los suyos y los de sus entradas), o de una entrada o propietario borrados, se quedan como están y se ocultan con su padre | 2026-10-22 | motivo no registrado | [P] |
| D6 | El archivo físico solo se borra en la limpieza de 30 días, en la purga del vehículo / Vaciar papelera y en el barrido de huérfanos al arrancar; una fila cuyo archivo falta se conserva y se muestra como "Archivo no encontrado" | 2026-10-22 | motivo no registrado | [P] [PR] [H] §8.2 |
| D7 | Staging del formulario en `attachments_tmp/<sesión>/`; al guardar, archivos movidos y filas insertadas con la entrada en una transacción (si falla, se quitan los movidos); al cancelar o al arrancar, `attachments_tmp/` se vacía | 2026-10-22 | motivo no registrado | [P] [PR] |
| D8 | Añadir desde una hoja inferior Cámara / Galería / Archivo; selector de fotos de Android 13+ sin permiso de almacenamiento, `CAMERA` en el manifest | 2026-10-22 | motivo no registrado | [P] [PR] |
| D9 | Imágenes en visor a pantalla completa (zoom, deslizar, pie editable, "Guardar en…", Eliminar); miniaturas con `Image.file` + `cacheWidth`, sin archivos de miniatura; PDF y otros se abren con la app del teléfono (`open_filex`) | 2026-10-22 | motivo no registrado | [P] [PR] |
| D10 | Pestaña Documentos del vehículo después de Kilometraje (Historial, Kilometraje, Documentos, Ficha), FAB "Añadir documento"; sección Documentos en el propietario | 2026-10-22 | motivo no registrado | [P] [PR] [C] |
| D11 | El paquete lleva en `attachments/` el archivo de **todas** las filas, vivas o borradas; `format_version` sigue en 1; el manifest gana `counts.attachments` y `attachments_bytes`; un paquete del paso 6 sigue importándose | 2026-10-22 | La Papelera viaja con el paquete | [P] [PR] |
| D12 | Exportación en streaming: zip escrito a un archivo temporal con el codificador de archivo de `archive`, guardado por el canal nativo (`ACTION_CREATE_DOCUMENT`, copia en bloques de 64 KB) y borrado después; sin `share_plus` y sin cargar el zip en memoria; `file_picker.saveFile` deja de usarse | 2026-10-22 | motivo no registrado | [P] [PR] [H] §8.2 |
| D13 | Importación: archivos que faltan tolerados y avisados ("faltan K archivos"), comprobación de espacio libre; `pre_import` guarda la base de datos **y** el `attachments/` anterior; cualquier fallo restaura los dos; tras un éxito se borra el material `pre_import` de la importación previa | 2026-10-22 | motivo no registrado | [P] [PR] |
| D14 | `image_picker` 1.2.4 (publicada el 2026-10-06) y `open_filex` fijada en 4.7.0 (la 5.0.0 tenía menos de dos semanas); el manifest quita los permisos `READ_MEDIA_*` / `READ_EXTERNAL_STORAGE` que añade `open_filex` | 2026-10-22 | Regla de las dos semanas | [PR] |

## Alternativas descartadas en este paso

- `share_plus` y librerías de imagen, miniaturas o permisos [P] [H] §8.2.
- Exportar con `file_picker.saveFile` y el paquete en memoria (camino del paso 6) [P].
- `open_filex` 5.0.0, por la regla de las dos semanas [PR].

## Reglas de dominio introducidas

- El destino de un adjunto tiene que existir y estar vivo [P].
- El archivo de un adjunto borrado solo desaparece en los tres caminos de D6 [P] [PR].
- El recuento de la Papelera y del diálogo de borrar vehículo suma los adjuntos vivos del
  vehículo y de sus entradas ("y K adjuntos") [P] [PR].

## Impacto en datos

- Esquema y migración: v6 → v7 solo crea la tabla y su índice. Volcado v7, helpers generados y
  tests de integridad con filas v6 (también `settings`), cadenas v1…v6 → v7 y actualización real
  de un archivo v6 con su copia `pre_v6` [P] [PR].
- Paquete de copia / Drive: paquete con `attachments/` completo y campos nuevos del manifest
  (D11); importación con red de seguridad ampliada (D13). Drive aún no existía.

## Criterios de aceptación

- Tests unitarios de repositorio, staging, limpieza, recuentos de Papelera y copia (paquete con
  todos los archivos, importación de un paquete del paso 6, archivo que falta tolerado, fallo que
  restaura base de datos y directorio), y que la exportación no carga el paquete en memoria [P].
- Tests de widget mínimos (formulario, detalle, clip con recuento, pestaña Documentos, pie del
  visor, recuentos de la página de copia) [P].
- `flutter analyze` limpio, `dart format`, 529 tests en verde con simulación de clon limpio y la
  guarda de `make-migrations`; el Kotlin compila con `flutter build apk --debug` [PR].

## Prueba en el teléfono

Prevista en el Xiaomi `22101316G` del owner, instalando encima, con un guion de nueve puntos
(actualización v6 → v7, cámara y galería, staging cancelado, Documentos, visor, exportar a
Descargas y a Drive, importar paquete del paso 6, purga con recuento de archivos por `adb
run-as`, modo oscuro, idiomas y texto grande) [P]. El PR lista lo cambiado tras la prueba
(ver Desviaciones); el resultado punto por punto: no registrado.

## Desviaciones durante la implementación

- Añadido tras la prueba en el teléfono: selección múltiple (U29) en el detalle de entrada, la
  pestaña Documentos y el propietario (pulsación larga; seleccionar todo, compartir, guardar en
  — diálogo para uno, carpeta para varios — y borrar con un solo Deshacer); Compartir también en
  el visor y en el menú de la fila [PR].
- Canal nativo ampliado con `saveFilesToFolder` (`ACTION_OPEN_DOCUMENT_TREE`) y `shareFiles`
  (copias en `cache/share/` servidas por `ShareFileProvider`), además de `freeBytes` [PR].
- Arreglos encontrados en el teléfono: las fotos se llamaban como el plugin
  (`scaled_<uuid>….jpg`) y pasan a `IMG_yyyyMMdd_HHmmss.jpg`; las copias del selector quedaban en
  la caché (~10 MB) y ahora se borran al pasar a staging, y la caché se vacía al arrancar [PR].
- Rama `claude/attachments-streamed-backup-oxjnys` en lugar de `feature/attachments` [P] [PR].

## Enlaces a Docs/

- [`../../02_data_model.md`](../../02_data_model.md), sección "Attachment".
- [`../../03_features.md`](../../03_features.md), pantallas U22–U29.
- [`../../05_sync_and_storage.md`](../../05_sync_and_storage.md), paquete de copia e importación.
- [`../../../CLAUDE.md`](../../../CLAUDE.md), §2 (dependencias del paso 8, canal nativo,
  "Attachments (v7)", "Backup package").

## Fuentes

- [P] [`../prompts/P08_FEAT_attachments.md`](../prompts/P08_FEAT_attachments.md).
- [PR] [#17](https://github.com/javymv87/Vehicle-History/pull/17), fusionado el 2026-10-22,
  commit `6c5c409`.
- [H] §8.2 "Octubre de 2026" y "Paso 8" de
  [`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md).
- [C] `lib/data/models/attachment.dart`, `lib/data/attachments/attachment_picker.dart`,
  `lib/features/vehicles/controllers/vehicle_tab_controller.dart` en `6c5c409`.
- Fix posterior: [`../prompts/FIX_0.8.1_last_modified_at.md`](../prompts/FIX_0.8.1_last_modified_at.md),
  PR [#18](https://github.com/javymv87/Vehicle-History/pull/18).

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 03_features.md § Adjuntos — U25

Destino: PRD-08 / PRD-12

Original (ahora: "pestaña **Documentos**, entre Informes y Ficha (`?tab=documents`; orden de las pestañas en U11)."):

> - **U25 — Página del vehículo:** pestaña nueva **Documentos** después de
>   Kilometraje (Historial, Kilometraje, Documentos, Ficha; `?tab=documents`;
>   desde el paso 12, Informes va entre Kilometraje y Documentos).

### 05_sync_and_storage.md § Exportar / importar: el paquete de copia › Formato del paquete (carpeta `attachments/`)

Destino: PRD-08

Texto original (ahora: "Un paquete con `attachments/` vacía también se importa."):

> El formato sigue siendo el 1:
>   un paquete del paso 6 (con `attachments/` vacía) se sigue importando.

### 05_sync_and_storage.md § Exportar / importar: el paquete de copia › Formato del paquete (`last_modified_at` y compatibilidad)

Destino: PRD-08 (fix 8b, 0.8.1: el sello pasa a incluir adjuntos y filas `purge`); PRD-08 y PRD-13a (recuentos opcionales); PRD-09 (control de versión)

Texto original (ahora: "Es la base del control de versión. Si faltan `counts.attachments` y `attachments_bytes`, se leen como 0; si falta `counts.reminders`, se lee como 0. Un paquete de esquema 11 debe tener las tablas `reminders` y `reminder_changes`."):

> Es la base del control de versión del paso 9; un paquete
>   anterior a la 0.8.1 lleva el valor antiguo, solo de las cuatro tablas
>   principales, y se sigue leyendo igual. En un paquete anterior al
>   paso 8 faltan `counts.attachments` y `attachments_bytes`: se leen como 0;
>   en uno anterior al paso 13a falta `counts.reminders`: se lee como 0. El
>   formato sigue siendo el 1, y un paquete de esquema 11 debe tener las tablas
>   `reminders` y `reminder_changes`.
