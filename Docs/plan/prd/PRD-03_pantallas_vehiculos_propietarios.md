# PRD-03 — Pantallas de vehículos y propietarios (Riverpod + `go_router`)

> Superado en parte por PRD-03b (la fila de la lista pasa a icono del tipo + marca y modelo; el nombre común va al final del formulario).

> Superado en parte por PRD-04 (el vehículo se abre en la pestaña Historial; su ficha pasa a la pestaña Ficha).

> Superado en parte por PRD-05b (el diálogo de borrado del vehículo pasa a U16, con lo que se va con él).

> Corregido después por PR #10 (un solo botón de añadir en las listas vacías; encontrado en la prueba en el teléfono del PR #9).

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-16 |
| Paso | 3 |
| Versión | sin versión (pubspec `1.0.0+1`) |
| Esquema | v1 (sin cambios) |
| PR | [#9](https://github.com/javymv87/Vehicle-History/pull/9) (merge b3582e3) |
| Rama | `feature/vehicles-owners-ui` |
| Fuente original | [`P03_FEAT_vehicles_owners_screens.md`](../prompts/P03_FEAT_vehicles_owners_screens.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Primeras pantallas usables, dentro de la hoja de ruta hacia la primera versión
usable (pasos 3–6) [P][H §8.2 "Octubre de 2026"]: listas, fichas y formularios
de vehículos y propietarios sobre la capa de datos del paso 2 [P][PR].

## Alcance

- Dependencias `flutter_riverpod` 3.4.3, `go_router` 18.0.2, `path_provider`
  2.1.6 (ahora directa; ya era transitiva por `drift_flutter`) [PR].
- Infraestructura D1–D6 (tabla) [P][PR].
- Propietarios: lista, ficha, formulario de alta / edición, borrado con confirmación + Deshacer [P][PR].
- Vehículos: lista (inicio), ficha, formulario, selector de propietario con
  "Nuevo propietario", borrado con confirmación + Deshacer [P][PR].
- 76 cadenas nuevas en los tres ARB (tipos de combustible incluidos); km y fechas con `intl` [PR].
- 154 tests [PR]. Documentación en `Docs/00`, `02`, `03`, `05`, `README.md`, `CLAUDE.md` [PR].

## Fuera de alcance

- Cambiar el km del vehículo: corresponde al kilometraje (paso 5) [P P5].
- Generación de código de Riverpod (`riverpod_generator`, `riverpod_annotation`) y otros paquetes [P].
- Subir la versión del esquema por la auditoría del Deshacer [P P10].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | La base de datos pasa a la carpeta de soporte de la aplicación (`getApplicationSupportDirectory`, `DriftNativeOptions.databaseDirectory`); las rutas de foto futuras, relativas a esa carpeta | 2026-10-16 | en iOS la carpeta de documentos es visible y se copia en iCloud; sin datos reales, era el momento barato | [P][PR] |
| D2 | Quitar de la CI la opción `--delete-conflicting-outputs`, ya no admitida | 2026-10-16 | opción no admitida | [P][PR] |
| D3 | Riverpod sin generación de código: `appDatabaseProvider`, `databaseReadyProvider` y proveedores de repositorio en `lib/data/data_providers.dart`; stream / future providers para listas y fichas, `AsyncNotifier` por formulario, controladores de borrado mantenidos vivos para el Deshacer; errores → `ActionError` → mensaje traducido | 2026-10-16 | motivo no registrado | [P][PR] |
| D4 | Rutas en `lib/app/router/`: `/vehicles`, `/vehicles/new`, `/vehicles/:id`, `/vehicles/:id/edit` y lo mismo para `/owners`; ids desde la ruta; `StatefulShellRoute` para las dos listas; id o ruta desconocidos → página "no encontrado" | 2026-10-16 | motivo no registrado | [P][PR] |
| D5 | Si abrir la base falla (`DatabaseNewerThanAppException`, migración fallida), pantalla completa traducida que explica que los datos no se tocaron | 2026-10-16 | existe la copia previa a la actualización; no debe ser un cierre de la app | [P][PR] |
| D6 | Se quita la página provisional; `StatusColors` y sus tests se quedan | 2026-10-16 | se usará más adelante | [P][PR] |
| P1 | Inicio = lista de vehículos; `NavigationBar` con Vehículos y Propietarios | 2026-10-16 | motivo no registrado | [P][G `Docs/03`] |
| P2 | Fila del vehículo: matrícula, nombre común, propietario, km actual y combustible; orden por matrícula; lista vacía con texto breve y la acción de añadir | 2026-10-16 | motivo no registrado | [P] |
| P3 | FAB de añadir en las dos listas | 2026-10-16 | "añadir siempre a mano" (`Docs/07`) | [P] |
| P4 | Formulario del vehículo: matrícula, nombre común, propietario, combustible, km actual (solo al crear), aceite, notas; selector de propietarios **más "Nuevo propietario"**, que vuelve con él elegido; sin propietarios, va directo a "Nuevo propietario" | 2026-10-16 | motivo no registrado | [P] |
| P5 | Editar vehículo sin km; la ficha muestra el km en solo lectura con una nota: se actualiza desde el cuentakilómetros (paso 5) | 2026-10-16 | motivo no registrado | [P] |
| P6 | Formulario del propietario: nombre (obligatorio), apellidos, fecha de nacimiento (selector de Material, `CalendarDate`), nacionalidad, teléfono, email, notas | 2026-10-16 | motivo no registrado | [P] |
| P7 | La ficha del propietario lista sus vehículos y abre cada uno | 2026-10-16 | motivo no registrado | [P] |
| P8 | Validación en línea y traducida: matrícula obligatoria; matrícula duplicada en su campo; km entero ≥ 0; nombre obligatorio | 2026-10-16 | motivo no registrado | [P] |
| P9 | Mensajes: snackbar breve al guardar; al borrar, snackbar con Deshacer unos segundos; errores explícitos y legibles; propietario con vehículos → mensaje, nada borrado | 2026-10-16 | reglas de mensajes de `Docs/03` | [P] |
| P10 | Deshacer = `restore(id)` en los repositorios, auditado como operación nueva `restore` (la columna `operation` es texto sin CHECK: esquema v1 y volcado sin cambios); restaurar un vehículo vuelve a comprobar propietario y matrícula | 2026-10-16 | el prompt permitía una operación nueva solo si no cambiaba el esquema | [P][PR] |
| P11 | Diálogo de confirmación antes de borrar, además del Deshacer | 2026-10-16 | un vehículo lleva consigo todo su historial | [P] |
| P12 | Tipos de combustible traducidos en los tres idiomas | 2026-10-16 | motivo no registrado | [P][PR] |

## Alternativas descartadas en este paso

- Auditar el Deshacer como `update`: era la opción si la columna `operation`
  no admitía valores nuevos sin cambio de esquema [P P10][PR].
- Navegar con `MaterialPageRoute` anónimas [P D4].

## Reglas de dominio introducidas

- Deshacer un borrado devuelve el registro y queda como restauración en la
  auditoría; si otro vehículo tomó la matrícula o el propietario se borró, el
  Deshacer se rechaza con un mensaje y no cambia nada [PR][G `Docs/03`].
- El propietario y el combustible del vehículo son obligatorios en el formulario [G `Docs/03`].

## Impacto en datos

- Esquema y migración: v1 sin cambios; nueva operación de auditoría `restore`
  sin cambio de esquema [PR]. El archivo de la base pasa a la carpeta de
  soporte de la aplicación (D1); sin migración de datos, no había datos reales [P].
- Paquete de copia / Drive: ninguno. `Docs/05` anota que base y fotos viven en
  la carpeta de soporte de la aplicación [G].

## Criterios de aceptación

- Controladores (alta, edición, borrado, Deshacer, errores traducidos) contra
  repositorios falsos; `restore` contra Drift en memoria con su fila de auditoría [P Pass 5][PR].
- Smoke test por pantalla; flujo "Nuevo propietario" de ida y vuelta;
  matrícula duplicada en el campo; propietario con vehículos no se borra; borrar + Deshacer [P][PR].
- Cada ruta construye; id y ruta desconocidos no rompen; pantalla de error de arranque [P][PR].
- 360 dp con texto al doble, claro y oscuro; objetivos táctiles ≥ 48 dp [P Pass 4][PR].
- Puertas de la CI, `build apk --debug` y simulación en árbol limpio con el control de volcados [P].

## Prueba en el teléfono

Prevista en el Pass 8 del prompt, antes del merge, en el teléfono Android del
owner (modelo no registrado en este paso): crear propietario, crear vehículo
con "Nuevo propietario", matrícula duplicada, editar, borrar + Deshacer,
propietario con vehículos, modo oscuro, idioma IT / ES / EN, texto grande [P].
Hubo prueba: en ella apareció el doble botón de añadir en las listas vacías,
corregido en el PR #10 [PR #10]. Otros resultados: no registrado.

## Desviaciones durante la implementación

- P10 resuelto con la operación `restore` (opción abierta en el prompt) [PR].
- La regla de rechazo del Deshacer (matrícula tomada o propietario borrado) no
  estaba en el prompt; la añadió el PR [PR][G].
- `path_provider` como dependencia directa para D1, permitido por el prompt [P][PR].
- Corrección posterior: PR #10, la lista vacía muestra solo su texto y el FAB es la única acción de añadir [PR #10].

## Enlaces a Docs/

- [`03_features.md`](../../03_features.md): sección "Pantallas de vehículos y propietarios" y reglas de los mensajes.
- [`02_data_model.md`](../../02_data_model.md) y [`05_sync_and_storage.md`](../../05_sync_and_storage.md): ubicación de la base y de las fotos.
- [`07_design_and_theming.md`](../../07_design_and_theming.md): acción de añadir siempre a mano.
- [`CLAUDE.md`](../../../CLAUDE.md) §4 "Riverpod conventions" y "Routing", §2 "Location" y "Startup".

## Fuentes

- [P]: [`P03_FEAT_vehicles_owners_screens.md`](../prompts/P03_FEAT_vehicles_owners_screens.md) (D1–D6, P1–P12, Pass 0–8).
- [PR]: cuerpo del [PR #9](https://github.com/javymv87/Vehicle-History/pull/9); [PR #10]: cuerpo del [PR #10](https://github.com/javymv87/Vehicle-History/pull/10).
- [G]: commit b3582e3 (diff de `Docs/03` y `Docs/05`).
- [H]: hechos del owner del 17-12-2026, §8.2 "Octubre de 2026".

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 03_features.md § Pantallas de vehículos y propietarios

Destino: PRD-03

> Primera parte usable de la app (paso 3 de la hoja de ruta).
