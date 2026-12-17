# Planner

Fuente única de la hoja de ruta: el orden de los próximos pasos, el
historial de entregas y las convenciones de numeración y versionado. Los
pedidos están en el [intake](01_intake.md); las decisiones de cada paso, en
su [PRD](prd/); cómo es la app hoy, en el [documento base](00_documento_base.md).

**Estado actual:** `0.15.1+21`, esquema v11, último PR #30 (10-12-2026).

## Próximos pasos

Antes de cada paso se corrige, aparte y en su propio PR `fix`, cualquier
posible defecto abierto en el intake ("primero y aparte"). A 17-12-2026 no
hay ninguno abierto.

| Orden | Paso | PRD | Versión prevista | Esquema previsto | Dependencias | Estado | Horas (est. / real) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 13b — notificaciones locales | [PRD-13b](prd/PRD-13b_notificaciones.md) | `0.16.0+22` | v11, sin cambios | 13a (recordatorios); fix 0.15.1 | PRD aprobado (Pass 0 hecho) | no registrado / — |
| 2 | 15 — mediciones con umbrales | [PRD-15](prd/PRD-15_mediciones_umbrales.md) | no registrado | abierto (¿migración?) | 13a (carga desde el manual) | PRD borrador | no registrado / — |
| 3 | 16 — informe PDF | [PRD-16](prd/PRD-16_informe_pdf.md) | no registrado | no registrado | 12 (Informes y su filtro) | PRD borrador | no registrado / — |
| — | Gráfico de consumo (opcional, sin orden) | — ([IN-30](01_intake.md#in-30)) | — | — | 12 | pendiente sin PRD | — |
| — | Selector de la copia de Drive a restaurar (opcional, sin orden) | — ([IN-50](01_intake.md#in-50)) | — | — | 9 | pendiente sin PRD | — |

Aplazado: la carga real de los recordatorios del Punto desde el manual
([IN-42](01_intake.md#in-42)), hasta que haya datos reales.

Desde el 17-12-2026 **cada paso registra sus horas** estimadas (al aprobar
el PRD) y reales (al fusionar), en esta tabla y en su PRD.

## Historial de entregas

Todos los PR fusionados en `main`. Fecha local del merge. Versión y esquema
tal como quedaron en `main` tras el PR (`pubspec.yaml` tenía la versión de
plantilla `1.0.0+1` hasta el paso 6). Horas: no registrado para todo el
pasado.

| PR | Título | Fecha | Paso / fix | Versión | Esquema | PRD / intake |
| --- | --- | --- | --- | --- | --- | --- |
| — | Commits iniciales: README, scaffold, CI, plantilla de PR | 21–25-07-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) |
| [#1](https://github.com/javymv87/Vehicle-History/pull/1) | Document contribution workflow in CLAUDE.md | 25-07-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) |
| [#2](https://github.com/javymv87/Vehicle-History/pull/2) | Add Italian conceptual documentation under Docs/ | 25-07-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) |
| [#3](https://github.com/javymv87/Vehicle-History/pull/3) | chore: align documentation with repository state and prepare CI for code generation | 26-07-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) |
| [#4](https://github.com/javymv87/Vehicle-History/pull/4) | chore: set the Android app label and record the licence decision | 26-07-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) |
| [#5](https://github.com/javymv87/Vehicle-History/pull/5) | docs: record the technical intake decisions | 26-07-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) |
| [#6](https://github.com/javymv87/Vehicle-History/pull/6) | docs: translate the conceptual documentation to Spanish | 16-10-2026 | Fundación | `1.0.0+1` | — | [PRD-00](prd/PRD-00_fundacion.md) · [IN-10](01_intake.md#in-10) |
| [#7](https://github.com/javymv87/Vehicle-History/pull/7) | feat: add Material 3 theme and gen_l10n skeleton | 16-10-2026 | 1 | `1.0.0+1` | — | [PRD-01](prd/PRD-01_tema_l10n.md) |
| [#8](https://github.com/javymv87/Vehicle-History/pull/8) | feat: add Drift data layer for owners and vehicles | 16-10-2026 | 2 | `1.0.0+1` | v1 | [PRD-02](prd/PRD-02_capa_datos.md) |
| [#9](https://github.com/javymv87/Vehicle-History/pull/9) | feat: add vehicles and owners screens | 16-10-2026 | 3 | `1.0.0+1` | v1 | [PRD-03](prd/PRD-03_pantallas_vehiculos_propietarios.md) |
| [#10](https://github.com/javymv87/Vehicle-History/pull/10) | fix: show a single add button on empty lists | 16-10-2026 | fix del 3 | `1.0.0+1` | v1 | [IN-15](01_intake.md#in-15) |
| [#11](https://github.com/javymv87/Vehicle-History/pull/11) | feat: add vehicle kind, make and model catalogue, year, version and country picker | 16-10-2026 | 3b | `1.0.0+1` | v2 | [PRD-03b](prd/PRD-03b_tipo_catalogo.md) |
| [#12](https://github.com/javymv87/Vehicle-History/pull/12) | feat: add basic log entries with history, filters and undo | 19-10-2026 | 4 | `1.0.0+1` | v3 | [PRD-04](prd/PRD-04_entradas.md) |
| [#13](https://github.com/javymv87/Vehicle-History/pull/13) | feat: add odometer readings with history, undo and update from entries | 19-10-2026 | 5 | `1.0.0+1` | v4 | [PRD-05](prd/PRD-05_kilometraje.md) |
| [#14](https://github.com/javymv87/Vehicle-History/pull/14) | feat: add trash for deleted vehicles with restore, purge and 30-day cleanup | 20-10-2026 | 5b | `1.0.0+1` | v5 | [PRD-05b](prd/PRD-05b_papelera.md) |
| [#15](https://github.com/javymv87/Vehicle-History/pull/15) | feat: add backup package export and import, settings table and fixed signing key | 20-10-2026 | 6 | `0.6.0+6` | v6 | [PRD-06](prd/PRD-06_paquete_copia.md) |
| [#16](https://github.com/javymv87/Vehicle-History/pull/16) | feat: add settings screen with in-app language and theme | 21-10-2026 | 7 | `0.7.0+7` | v6 | [PRD-07](prd/PRD-07_ajustes.md) |
| [#17](https://github.com/javymv87/Vehicle-History/pull/17) | feat: add attachments for entries, vehicles and owners with streamed backup | 22-10-2026 | 8 | `0.8.0+8` | v7 | [PRD-08](prd/PRD-08_adjuntos.md) |
| [#18](https://github.com/javymv87/Vehicle-History/pull/18) | fix: make last_modified_at reflect attachments and physical deletions | 22-10-2026 | fix 8b | `0.8.1+9` | v7 | [IN-23](01_intake.md#in-23) |
| [#19](https://github.com/javymv87/Vehicle-History/pull/19) | feat: add Google Drive backup with startup version guard | 26-10-2026 | 9 | `0.9.0+10` | v7 | [PRD-09](prd/PRD-09_drive.md) |
| [#20](https://github.com/javymv87/Vehicle-History/pull/20) | feat: add manual Google account linking for Drive backup (OAuth + PKCE) | 27-10-2026 | 9b | `0.9.1+11` | v7 | [PRD-09b](prd/PRD-09b_drive_manual.md) |
| [#21](https://github.com/javymv87/Vehicle-History/pull/21) | feat: add archived vehicles with final odometer reading and read-only mode | 27-10-2026 | 10 | `0.10.0+12` | v8 | [PRD-10](prd/PRD-10_archivo.md) |
| [#22](https://github.com/javymv87/Vehicle-History/pull/22) | feat: add units of measurement with SI storage and a single formatter | 29-10-2026 | 11 | `0.11.0+13` | v9 | [PRD-11](prd/PRD-11_unidades.md) |
| [#23](https://github.com/javymv87/Vehicle-History/pull/23) | feat: add fuel consumption, refuel fields (schema v10) and per-vehicle Reports | 02-11-2026 | 12 | `0.12.0+14` | v10 | [PRD-12](prd/PRD-12_consumo.md) |
| [#24](https://github.com/javymv87/Vehicle-History/pull/24) | feat: add in-app reminders (schema v11) | 03-11-2026 | 13a | `0.13.0+15` | v11 | [PRD-13a](prd/PRD-13a_recordatorios.md) |
| [#25](https://github.com/javymv87/Vehicle-History/pull/25) | fix(ui): rework the reminder screens (0.13.1) | 04-11-2026 | fix del 13a (rediseño) | `0.13.1+16` | v11 | [IN-34](01_intake.md#in-34) |
| [#26](https://github.com/javymv87/Vehicle-History/pull/26) | refactor(ui): extract shared archetype widgets | 04-11-2026 | 14a | `0.13.2+17` | v11 | [PRD-14a](prd/PRD-14a_widgets_compartidos.md) |
| [#27](https://github.com/javymv87/Vehicle-History/pull/27) | refactor(ui): build the detail screens on the detail archetype (0.14.0) | 09-11-2026 | 14b | `0.14.0+18` | v11 | [PRD-14b](prd/PRD-14b_detalle.md) |
| [#28](https://github.com/javymv87/Vehicle-History/pull/28) | fix(ui): hide "Add attachment" on an archived vehicle's entry (0.14.1) | 10-11-2026 | fix del 10 | `0.14.1+19` | v11 | [IN-39](01_intake.md#in-39) |
| [#29](https://github.com/javymv87/Vehicle-History/pull/29) | refactor(ui): apply the form, list and dialog archetypes | 01-12-2026 | 14c + 14d + 14e | `0.15.0+20` | v11 | [PRD-14cde](prd/PRD-14cde_formularios_listas_dialogos.md) |
| [#30](https://github.com/javymv87/Vehicle-History/pull/30) | fix(reminders): drop the snooze when an override removes the time axis (0.15.1) | 10-12-2026 | fix del 13a | `0.15.1+21` | v11 | [IN-44](01_intake.md#in-44) |
| [#31](https://github.com/javymv87/Vehicle-History/pull/31) | docs: adopt base document, intake, PRDs and planner | 17-12-2026 | documentación | sin cambio | v11 | [IN-46](01_intake.md#in-46) |
| [#PRNUM](https://github.com/javymv87/Vehicle-History/pull/PRNUM) | docs: slim CLAUDE.md into path-scoped rules | 17-12-2026 | documentación (chore) | sin cambio | v11 | [IN-53](01_intake.md#in-53) |

El PR #31 (estructura de planificación, [IN-46](01_intake.md#in-46)) y el
PR #PRNUM (`CLAUDE.md` adelgazado, [IN-53](01_intake.md#in-53)) son solo
documentación: no cambian la app, la versión ni el esquema.

## Convenciones

### Numeración de pasos y fixes

- Los pasos se numeran en el orden en que se planificaron: 1, 2, 3…; un
  paso intermedio añadido después lleva letra (3b, 5b, 9b, 13a / 13b).
  Un paso partido en varias entregas lleva una letra por entrega (14a,
  14b, 14c–14e). El número 14 se usó para los arquetipos de UI; por eso
  las mediciones son el 15 y el PDF el 16.
- La fundación (diseño conceptual, CI, ruleset, intake técnico,
  traducción de `Docs/`) es el paso 00.
- Un fix no tiene número de paso: se nombra por su versión (fix 0.15.1);
  los primeros se nombraron por su paso (fix 8b).

### Versionado

- `pubspec.yaml` `version: X.Y.Z+B` y la constante `appVersion` iguales
  (un test lo comprueba); el build `B` sube con cada entrega.
- Cada paso fusionado: +1 en la minor (paso 6 = `0.6.0+6`). Cada fix o
  revisión entre pasos: +1 en la patch. Excepciones históricas: el 9b
  (`0.9.1+11`) y el 14a (`0.13.2+17`) se publicaron como patch; desde el
  8b el build ya no coincide con la minor.
- Regla: [`CLAUDE.md`](../../CLAUDE.md) §2, "Releases"; lista completa: el
  [historial de entregas](#historial-de-entregas).

### Ramas, commits y PR

`<tipo>/<descripcion-kebab>` desde `main` actualizado, Conventional
Commits en inglés sin atribución, PR con la plantilla, CI
`analyze-and-test` verde, squash merge y borrado de la rama:
[`CLAUDE.md`](../../CLAUDE.md) §3 regla 6 y §10. Sin rama `develop` ni
sprints ([IN-45](01_intake.md#in-45)).

### Cuándo nace un PRD y regla de congelado

- Un PRD nace cuando su pedido pasa a ser el siguiente paso o cuando tiene
  decisiones cerradas (estado `borrador`); pasa a `aprobado` cuando no le
  quedan preguntas abiertas y a `fusionado` con el merge de su PR.
- Un PRD fusionado queda congelado: solo admite al principio las líneas
  `> Superado en parte por PRD-YY (…)` y `> Corregido después por PR #NN (…)`.
  Ver el [documento base](00_documento_base.md#flujo-intake--prd--prompt--pr).

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 02_data_model.md § Tablas › AuditLog (historial de operaciones)

Destino: planner

Original:

> Registro ligero de todas las operaciones realizadas sobre las entradas,
> consultable y útil también en el futuro. Existe **desde la primera versión
> del esquema**: cada creación, modificación, borrado y restauración (deshacer
> un borrado) de un Owner, un Vehicle, una LogEntry, una MileageReading, un
> Attachment (desde la v7) o un Reminder (desde la v11)
> añade su fila en la misma transacción. El tipo de entidad y la operación son
> texto sin restricción CHECK, así que añadir las entradas del historial
> (`logEntry`, en la v3), las lecturas del cuentakilómetros (`mileageReading`,
> en la v4), la operación de borrado físico (`purge`, en la v5), la importación
> de un paquete (operación `import` sobre la entidad `database`, en la v6), el
> archivo (`archive` y `reactivate`, en la v8) y los recordatorios (entidad
> `reminder`, en la v11) no ha requerido tocar esta tabla. Es solo de añadir: sus filas no se modifican ni se borran, tampoco
> cuando la entidad a la que apuntan se borra físicamente.

Ahora: "…Cada creación, modificación, borrado y restauración (deshacer un borrado) de un Owner, un Vehicle, una LogEntry, una MileageReading, un Attachment o un Reminder añade su fila en la misma transacción. El tipo de entidad y la operación son texto sin restricción CHECK, así que un código nuevo no requiere tocar esta tabla. Es solo de añadir: …". Los códigos actuales siguen en la lista "Operación" de la misma sección.

### 04_maintenance_logic.md § (introducción, párrafo "Qué está implementado")

Destino: planner (estado por pasos: 5, 10, 12, 13a; lo previsto → intake: pendiente / PRD-15)

> **Qué está implementado.** Los repostajes y su consumo (paso 12), el
> historial de kilometraje (pasos 5 y 10) y, desde el paso 13a, los criterios
> por vehículo como **recordatorios** (`08_recordatorios.md`), con un catálogo
> de tipos fijo y los frenos como tipos separados por componente y eje. El
> catálogo modificable, la regla del componente contenedor de los frenos, el
> control frente a sustitución y los controles con medición son **diseño
> previsto, no implementado todavía** (paso 14 o posterior).

### 05_sync_and_storage.md § Nota administrativa (Google Cloud Console)

Destino: planner

Final de frase quitado (ahora: "Es un paso administrativo, no de código."):

> , pero hay que planificarlo.

### 00_README.md § Resumen en una frase, Estado y hoja de ruta

Destino: planner (el índice pasó a `00_documento_base.md`; el estado y la hoja de ruta, a este planner y a los PRD). `Docs/00_README.md` quedó como un enlace de una línea a la portada.

> ## Resumen en una frase
>
> App móvil monousuario (Flutter, primero Android, iOS posible más adelante) para
> llevar el historial completo de uno o varios vehículos — mantenimientos,
> repostajes, gastos, controles, vencimientos y documentos — sin conexión, con
> copia de seguridad en Google Drive (manual, más una subida automática al
> arrancar cuando solo ha cambiado el teléfono), informes por vehículo y, más
> adelante, informes exportables a PDF.
>
> ## Estado
>
> Concepto completo y proyecto Flutter configurado: la estructura de carpetas, las
> reglas de lint, la CI y esta documentación ya están en el repositorio. El tema
> Material 3 (semilla única, claro/oscuro, colores de estado) y el esqueleto de
> localización con `gen_l10n` (IT / ES / EN) ya están hechos, igual que la capa
> de datos Drift para propietarios y vehículos (con el historial de operaciones,
> migraciones de esquema desde la v1 y repositorios) y las pantallas de
> vehículos y propietarios (Riverpod + `go_router`: listas, fichas,
> formularios, borrar con confirmación y Deshacer). El paso 3b añadió el tipo
> de vehículo (coche, furgoneta, moto, ciclomotor), el catálogo de marcas y
> modelos, el año, la versión y el selector de nacionalidad, con la primera
> migración real del esquema (v1 → v2). El paso 4 añadió el historial de
> cada vehículo (esquema v3): el vehículo se abre en su historial, con
> creación rápida de entradas, agrupación por mes, detalle, edición, borrado
> con Deshacer y filtros por fechas, tipo y texto. El paso 5 añadió el
> cuentakilómetros (esquema v4): pestaña Kilometraje con las lecturas, lectura
> inicial por vehículo, "Actualizar km", borrar la última con Deshacer, la
> oferta de actualizar desde las entradas y las fechas futuras según el tipo.
> El paso 5b añadió la papelera (esquema v5): `deleted_at` en las tablas, el
> diálogo de borrado con lo que se va con el vehículo, la pantalla Papelera
> (restaurar, eliminar definitivamente, vaciar) y la limpieza automática a los
> 30 días al arrancar. El paso 6 añadió el paquete de copia (exportar e
> importar todos los datos como un `.zip`, con validación, rechazo de los
> esquemas más recientes, migración de los anteriores y una copia de seguridad
> que se restaura si la importación falla), la tabla `settings` (esquema v6),
> la pantalla Copia de seguridad y una clave fija de firma para debug y
> release. El paso 7 añadió la pantalla Ajustes: idioma (Sistema, Italiano,
> Español, English) y tema (Sistema, Claro, Oscuro), que se aplican al
> momento y viajan dentro del paquete de copia. El paso 8 añadió los
> adjuntos (esquema v7): fotos y documentos de las entradas, los vehículos
> (pestaña Documentos) y los propietarios, desde la cámara, la galería o un
> archivo, con visor, "Guardar en…" y su borrado físico con la papelera; el
> paquete de copia lleva ahora todos los archivos, se exporta en streaming
> con un "guardar como" nativo y la importación restaura también la carpeta
> de adjuntos si algo falla. El paso 9 añadió la copia en Google Drive:
> vincular la cuenta del teléfono, Subir a Drive y Restaurar desde Drive (por
> la misma importación con su red de seguridad), las 3 últimas copias en una
> carpeta visible, el control de versión con su línea de estado (y un banner
> en la pantalla principal cuando otro teléfono subió una copia más reciente)
> y una única acción automática: subir al arrancar cuando solo ha cambiado
> este teléfono. El paso 9b añadió la segunda forma de vincular la cuenta:
> iniciar sesión en el navegador (OAuth + PKCE) con una cuenta que no se
> añade al teléfono. El refresh token se guarda solo en el almacén seguro, y
> al desvincular se revoca en Google. El paso 10 añadió el archivo de
> vehículos (esquema v8): archivar un vehículo vendido, desguazado, robado…
> con motivo, fecha, km finales (que se guardan como una lectura normal del
> cuentakilómetros) y nota; sale de la lista principal a una fila
> "Archivados (n)", se ve entero en solo lectura con un banner y se reactiva
> cuando se quiera; independiente de la papelera. El paso 11 añadió las
> unidades de medida (esquema v9): en Ajustes, un preajuste Internacional /
> Imperial y las cinco magnitudes (distancia, volumen, temperatura, presión,
> consumo) una a una; todo lo que muestra o pide una distancia se escribe y
> se lee en la unidad elegida, mientras la base de datos guarda siempre km (y
> litros, °C, bar) sin conocer unidades, con las columnas de distancia en
> `REAL` para que 100 mi vuelvan a ser 100 mi. El paso 12 añadió el consumo
> de combustible (esquema v10): los repostajes tienen cantidad (litros, o kg con
> GNC), depósito lleno, "me salté uno" y carburante (con elección en los
> bifuel), con el triángulo importe / cantidad / precio en el formulario; el
> consumo se calcula, sin guardarse, por la cadena de llenos con los km del
> cuentakilómetros de cada repostaje, y se ve al guardar, en el detalle y en la
> nueva pestaña **Informes** de cada vehículo (consumo con su línea de
> cobertura, gasto en carburante y distancia frente al tiempo, con un filtro
> por fechas o por cuentakilómetros); la pestaña Kilometraje enseña también los
> días entre lecturas. El paso 13a añadió los recordatorios dentro de la app
> (esquema v11, doc 08): un destino Recordatorios en la pantalla principal con
> un distintivo de vencidos y próximos, una pestaña Recordatorios en cada
> vehículo, el criterio de referencia (el del manual) y el aplicado (cuando el
> usuario se aparta de él, con un motivo, sin perder nunca la referencia),
> posponer con motivo, un historial de cambios por recordatorio, el estado
> calculado en cada lectura (vence el primero de los dos, km o tiempo), el
> cierre con una entrada (el campo "Cierra el recordatorio" o "Marcar hecho")
> y el aviso anticipado en Ajustes; los vehículos archivados quedan fuera. Los
> recordatorios se cargan desde el manual con un procedimiento documentado que
> escribe en un paquete exportado. La versión 0.13.1 rehízo esas pantallas
> (doc 08, "Pantallas"; doc 07, "Una tarjeta por pregunta"): Inicio es ahora
> una agenda de lo vencido y lo próximo, el detalle se ordena en tarjetas (el
> estado teñido arriba) y los textos siguen unas reglas comunes (años en vez
> de múltiplos de 12 meses, "faltan / hace"). La 0.13.2 sacó las piezas de
> esas pantallas a widgets compartidos (doc 07, "Arquetipos": tarjeta,
> tarjeta de estado, fila, lista por secciones, diálogo, sección de
> formulario) sin cambiar nada a la vista, para que las demás pantallas se
> rehagan sobre ellos. La 0.14.0 (paso 14b) rehízo sobre ellos las tres
> pantallas de detalle, la Ficha del vehículo, el detalle de una entrada y la
> ficha del propietario, con una tarjeta por pregunta y lo mismo que antes a la
> vista (doc 03, "Pantallas de detalle"). La 0.15.0 (pasos 14c, 14d y 14e)
> aplicó los otros tres arquetipos al resto de la app: los formularios en
> tarjetas, las listas con la misma fila y las confirmaciones con el verbo
> como título y botón (doc 03, "Formularios, listas y diálogos"), sin cambiar
> lo que hace ninguna pantalla. La 0.15.1 corrigió un fallo del 13a: un
> recordatorio pospuesto por fecha (o por km) conservaba el aplazamiento
> cuando un criterio personalizado, una edición o la restauración de la
> referencia quitaban ese eje; ahora se anula, con un aviso antes de guardar
> y una línea en su historial (doc 08, "Aplazamiento sin su eje"). Lo
> siguiente son las notificaciones locales (13b).
>
> Hoja de ruta hasta la primera versión usable:
>
> | Paso | Contenido |
> | --- | --- |
> | 3 | ~~Pantallas de vehículos **y propietarios** (Riverpod + `go_router`) — un vehículo requiere un propietario~~ — hecho |
> | 3b | ~~Tipo de vehículo, catálogo de marcas / modelos, año, versión, selector de nacionalidad (esquema v2)~~ — hecho |
> | 4 | ~~Entradas básicas del historial: fecha, km, tipo, coste, notas; lista, filtros, deshacer al borrar (esquema v3)~~ — hecho |
> | 5 | ~~Cuentakilómetros: actualizar el km actual + historial `MileageReading` con sus reglas (esquema v4)~~ — hecho |
> | 5b | ~~Papelera: vehículos borrados, restaurar, borrado definitivo, limpieza a los 30 días (esquema v5)~~ — hecho |
> | 6 | ~~Exportar / importar como paquete, tabla `settings` (esquema v6), clave fija de firma para debug y release~~ — hecho |
> | 7 | ~~Pantalla de ajustes: idioma y tema dentro de la app~~ — hecho |
> | 8 | ~~Adjuntos (entradas, vehículos, propietarios), paquete de copia con los archivos (esquema v7)~~ — hecho |
> | 9 | ~~Copia de seguridad en Google Drive con control de versión al arrancar~~ — hecho |
> | 9b | ~~Vincular una cuenta manualmente (navegador, OAuth + PKCE, token en el almacén seguro)~~ — hecho |
> | 10 | ~~Archivo de vehículos: motivo, fecha, km finales como lectura, solo lectura, reactivar (esquema v8)~~ — hecho |
> | 11 | ~~Unidades de medida: ajuste, almacenamiento en SI, un único formateador (esquema v9)~~ — hecho |
> | 12 | ~~Consumo de combustible (cadena de llenos), campos del repostaje (esquema v10) e Informes por vehículo~~ — hecho |
> | 13a | ~~Recordatorios dentro de la app (tabla, lista, estados, marcar como hecho; excluyendo los vehículos archivados; esquema v11)~~ — hecho |
> | 13b | Notificaciones locales (`flutter_local_notifications`, enlaces profundos) |
>
> Después (14+), en el orden que se decida usando la app: mediciones, catálogo
> de mantenimiento, documentos, informes PDF (sobre los Informes del paso 12).
>
> Por qué importa la clave de firma: cada PC tiene su propia clave de debug, así
> que instalar desde otro PC obliga a desinstalar la app, y eso borra los datos.

### Marcas de paso quitadas de Docs/

Marcas sin contenido propio ("(esquema v8)", "desde el paso 11"…) que registraban en qué paso llegó algo. El paso de cada cosa está también en su PRD.

| doc | texto quitado | hecho que registra | paso |
| --- | --- | --- | --- |
|---|---|---|---|
| 01_concept_overview.md | "desde el paso 13a, " (punto 5) | los recordatorios por vehículo llegaron con el paso 13a | 13a |
| 01_concept_overview.md | "desde el paso 12, " (punto 6) | los Informes por vehículo llegaron con el paso 12 | 12 |
|---|---|---|---|
| 02_data_model.md | "estarán en inglés" → "están"; "el nombre en inglés sugerido" → "su nombre en inglés" | el documento se escribió antes del código | Fundación |
| 02_data_model.md | "Existe desde el esquema v5 en `owners`, `vehicles`, `log_entries` y `mileage_readings`, y en `attachments` (v7) y `reminders` (v11) desde que existen esas tablas" → "Existe en `owners`, `vehicles`, `log_entries`, `mileage_readings`, `attachments` y `reminders`" | `deleted_at` llegó en v5; attachments en v7, reminders en v11 | 5b, 8, 13a |
| 02_data_model.md | "(esquema v5)" en el título "Borrado lógico, papelera y borrado físico" | papelera y borrado físico desde v5 | 5b |
| 02_data_model.md | ", como antes" (papelera: las entradas no se ven) | antes de la papelera ya se ocultaban así | 5b |
| 02_data_model.md | "desde la 0.8.1, … (y desde la v11 cada recordatorio)" en las filas `purge` | `purge` por entrada/lectura/adjunto suelto desde 0.8.1; por recordatorio desde v11 | 8b, 13a |
| 02_data_model.md | "(desde el esquema v7)" en "Adjuntos" | adjuntos desde v7 | 8 |
| 02_data_model.md | "(esquema v8)" en el título "Archivo de vehículos" | archivo desde v8 | 10 |
| 02_data_model.md | "`REAL` desde la v9" (`archived_km`) | distancias REAL desde v9 | 11 |
| 02_data_model.md | "todavía no se elige; … ya se pueden adjuntar" → "no se elige; … se adjuntan" (Owner) | foto de perfil pendiente; documentos como adjuntos desde el paso 8 | 8 |
| 02_data_model.md | "(desde el esquema v5)" (propietario con vehículos en la papelera) | regla nacida con la papelera | 5b |
| 02_data_model.md | ", Measurement" en "tablas vinculadas (Attachment, Measurement)" | Measurement prevista como tabla vinculada | 15 |
| 02_data_model.md | "previstos" en "Tipos de entrada previstos:" | lista escrita antes de implementar | 4 |
| 02_data_model.md | "desde el esquema v10" y "(esquema v10)" en la referencia "Repostaje (esquema v10)" (lista de tipos) | campos del repostaje desde v10 | 12 |
| 02_data_model.md | "(campos extra en Measurement)" en "Control con medición" | Measurement prevista | 15 |
| 02_data_model.md | "**Lo que existe hoy (esquema v10, sin cambios en la v11).**" → "**En la base de datos.**"; "(desde el esquema v3)" | `log_entries` desde v3, sin cambios en v11 | 4, 12, 13a |
| 02_data_model.md | "`REAL` desde la v9" (`log_entries.km`) | distancias REAL desde v9 | 11 |
| 02_data_model.md | "(esquema v10)" en el título "Repostaje" | campos del repostaje desde v10 | 12 |
| 02_data_model.md | "— esquema v7" en el título "Attachment (adjunto)" | adjuntos desde v7 | 8 |
| 02_data_model.md | "Sustituye a la antigua `EntryImage`." | `attachments` sustituyó a la `EntryImage` prevista | 8 |
| 02_data_model.md | "Implementado en el paso 13a como `reminders` (esquema v11)" → "Se guarda como `reminders`" (MaintenanceRule) | criterio por vehículo implementado en 13a | 13a |
| 02_data_model.md | "En el paso 13a" (frenos, tipos por componente y eje) | modelado de frenos de 13a | 13a |
| 02_data_model.md | "— esquema v11" en el título "Reminder (recordatorio)" | recordatorios desde v11 | 13a |
| 02_data_model.md | "**Lo que existe hoy (desde el esquema v4).**" → "**En la base de datos.**" (MileageReading) | `mileage_readings` desde v4 | 5 |
| 02_data_model.md | "Desde el esquema v6" (Settings) | tabla `settings` desde v6 | 6 |
| 02_data_model.md | "(desde el paso 11)" (unidades en Settings) | unidades desde el paso 11 | 11 |
| 02_data_model.md | "(desde el paso 13a)" (aviso de recordatorios en Settings) | aviso anticipado desde 13a | 13a |
| 02_data_model.md | "la antigua" en "(el criterio por vehículo, la antigua MaintenanceRule)" | MaintenanceRule es el nombre de diseño previo | 13a |
|---|---|---|---|
| 03_features.md | "(desde el paso 13a, con su distintivo; …)" → "(con su distintivo; …)" | destino Recordatorios de la barra inferior | 13a |
| 03_features.md | "(creado antes de existir esos campos)" (fila de la lista de vehículos) | marca y modelo llegaron después de los primeros vehículos | 3b |
| 03_features.md | "Desde 0.15.0" (lista de vehículos, arquetipo de lista) | arquetipo de lista | 14cde |
| 03_features.md | "desde 0.15.0," (formulario del vehículo) | formulario en tarjetas | 14cde |
| 03_features.md | "creado antes de existir marca y modelo" → "sin marca ni modelo" (editar un vehículo) | marca y modelo llegaron después | 3b |
| 03_features.md | "desde 0.15.0," (formulario del propietario) | formulario en tarjetas | 14cde |
| 03_features.md | "(paso 14b)" en el título "Pantallas de detalle" | pantallas de detalle sobre el arquetipo | 14b |
| 03_features.md | "(pasos 14c, 14d y 14e)" en el título "Formularios, listas y diálogos" | arquetipos de formulario, lista y diálogo | 14cde |
| 03_features.md | "Guardar sigue en la barra superior" → "está" | Guardar no cambió de sitio con las tarjetas | 14cde |
| 03_features.md | "conservan su forma" → "tienen su propia forma" (dos veces: listas no de registros; diálogos que no son confirmaciones) | no se pasaron al arquetipo | 14cde |
| 03_features.md | "(revisión de la 0.15.0)" tras "Reglas" de los diálogos | reglas de diálogos fijadas en la revisión | 14cde |
| 03_features.md | "desde el paso 13a," (icono del recordatorio cerrado en la fila del historial) | icono de entrada que cerró un recordatorio | 13a |
| 03_features.md | "Lo que hace hoy la app (paso 4 de la hoja de ruta):" → "Lo que hace la app:" | historial de entradas | 4 |
| 03_features.md | "(desde el paso 12, …)" (U3, campos del repostaje) | campos del repostaje en el formulario | 12 |
| 03_features.md | "Desde 0.15.0" (U3, tarjetas del formulario de entradas) | formulario de entradas en tarjetas | 14cde |
| 03_features.md | "Desde 0.14.0" (U7, arquetipo de detalle) | detalle de entrada sobre el arquetipo | 14b |
| 03_features.md | "Reglas añadidas al formulario de entradas en el paso 5:" → "Reglas del formulario de entradas:" | E1–E3 | 5 |
| 03_features.md | "(paso 12 de la hoja de ruta)" (Repostajes) | repostajes y consumo | 12 |
| 03_features.md | "(paso 5 de la hoja de ruta)" (Kilometraje) | kilometraje | 5 |
| 03_features.md | "; desde el paso 12" (U12, diferencia con días) | "+1.250 km en 12 días" en las filas de lecturas | 12 |
| 03_features.md | "sigue \"Nueva entrada\"" → "es" (U13) | FAB de Historial y Ficha | 5 |
| 03_features.md | "futuros" en "los futuros enlaces directos" (U15) | enlaces de las notificaciones que vendrán | 13b |
| 03_features.md | "(paso 5b de la hoja de ruta)" (Papelera) | papelera | 5b |
| 03_features.md | "(paso 6 de la hoja de ruta)" (Copia de seguridad) | paquete de copia | 6 |
| 03_features.md | "(paso 9, …)" (sección Google Drive) | Drive modo 1 | 9 |
| 03_features.md | "(paso 9b)" (dos acciones de vincular) | Drive modo 2 | 9b |
| 03_features.md | "desde el paso 11" (sección Unidades de Ajustes) | unidades | 11 |
| 03_features.md | "desde el paso 13a" (sección Recordatorios de Ajustes) | aviso anticipado global | 13a |
| 03_features.md | "(paso 12)" en el título "Informes de la ficha del vehículo" | pestaña Informes | 12 |
| 03_features.md | "(paso 10 de la hoja de ruta)" (Archivo) | archivo de vehículos | 10 |
| 03_features.md | "(desde 0.14.1)" (el + de adjuntos oculto en un archivado) | fix del + de adjuntos | 14b (fix 0.14.1, PR #28) |
| 03_features.md | "(paso 8 de la hoja de ruta)" (Adjuntos) | adjuntos | 8 |
| 03_features.md | "y notificaciones" en el título "Recordatorios y notificaciones" → "Recordatorios" | las notificaciones no están implementadas | 13b |
| 04 | "Implementado en el paso 13a como" → "Implementado como" (§ Criterio configurado por vehículo) | los criterios por vehículo llegaron como recordatorios | 13a |
| 04 | "Desde el paso 13a el estado…" → "El estado…" (§ Cómo saltan los vencimientos) | el estado calculado en cada lectura llegó con los recordatorios | 13a |
| 04 | "Desde el paso 13a, cada componente…" → "Cada componente…" (§ Frenos) | frenos como tipos separados por componente y eje | 13a |
| 04 | "Desde el paso 12 (esquema v10)." (§ Repostajes y consumos) | repostajes con cantidad / consumo | 12 (v10) |
| 04 | "hoy (paso 5)" en el título "Cómo funciona hoy (paso 5)" → "Cómo funciona" | reglas del historial de kilometraje | 5 |
| 04 | "implementado; " e "implementado, " (×2) en § Especificaciones de fábrica | tipo de combustible, aceite recomendado y notas del fabricante ya implementados | sin comprobar (campos de la ficha del vehículo; el uso del combustible para los carburantes es del 12) |
| 04 | "desde el paso 13a" en § Especificaciones de fábrica (intervalos aconsejados) | intervalos cargados como recordatorios desde el manual | 13a |
| 05 | "Desde el paso 8" (§ Dos planos distintos, adjuntos en `attachments/`) | adjuntos en su subcarpeta | 8 (v7) |
| 05 | "Desde el paso 9" (§ Dos planos distintos, conviven exportación manual y Drive) | copia en Drive | 9 |
| 05 | "Implementada en el paso 9b." (§ Modalidad 2) | modalidad 2 AppAuth | 9b |
| 05 | ", como las vinculaciones de la 0.9.0" (ajuste `drive_auth_mode`, sin fila = `system`) | las vinculaciones de la 0.9.0 no tienen fila `drive_auth_mode` | 9 / 9b |
| 05 | "desde el paso 13a," (§ Versión…, recuento de recordatorios en las propiedades de Drive) | recuento `reminders` en las propiedades | 13a |
| 05 | "del paso 8" en "Como la exportación del paso 8" → "Como en la exportación" (§ Subida y descarga en streaming) | exportación en streaming | 8 |
| 05 | "y desde el paso 13a" (§ Formato del paquete, `counts.reminders`) | recuento `reminders` en el manifiesto | 13a |
| 05 | "todavía" en "en iOS no existe todavía" (§ "Guardar como" nativo) | el canal nativo es solo Android | 6 / 8 |
| 05 | "Desde el esquema v5 (paso 5b)." (§ Papelera y limpieza) | papelera y limpieza | 5b (v5) |
| 05 | "(esquema v8)" (§ Papelera y limpieza, viñeta Vehículos archivados) | archivo de vehículos | 10 (v8) |
| 06 § Pantalla de Ajustes | "(desde el paso 13a)" tras **Recordatorios** | La sección Recordatorios de Ajustes (aviso anticipado general) llegó con los recordatorios | 13a (PRD-13a) |
| 06 § Tabla de ajustes | "(esquema v6)" tras "en la tabla `settings`" | La tabla `settings` se creó en el esquema v6 | 6 (PRD-06) |
| 06 § Unidades de medida | "Desde el paso 11" al principio de la sección | El usuario elige las unidades desde el paso 11 | 11 (PRD-11) |
| 06 § Unidades de medida | "desde el esquema v9" tras "las columnas de distancia son `REAL`" | Las cuatro columnas de distancia pasaron a `REAL` en el esquema v9 | 11 (PRD-11) |
| 07 § introducción | "antes del código," en "fija las decisiones de aspecto y de interacción de la app, antes del código, de forma coherente…" | El documento de diseño se escribió antes de la primera línea de código (hoy manda el código, ver "Reglas" de Arquetipos) | Fundación (PRD-00) |
| 07 § Color | "inicial" en "valor inicial `#1F4E8C`" | `#1F4E8C` fue la semilla elegida al diseñar; sigue siendo la del código (`lib/app/theme/app_theme.dart:14`) | Fundación / 1 (PRD-00, PRD-01) |
| 07 § Color con significado, no decorativo | "Primer uso:" → "Ejemplo:" ("… la tarjeta de estado del detalle de un recordatorio") | La tarjeta teñida de estado nació en el detalle de un recordatorio | 13a, 0.13.1 (PRD-13a) |
| 07 § Arquetipos, Detalle | "versión 0.14.0, " en "Ejemplos (versión 0.14.0, doc 03 \"Pantallas de detalle\")" | Ficha del vehículo, detalle de entrada y propietario pasaron al arquetipo de detalle en la 0.14.0 | 14b (PRD-14b) |
| 07 § Arquetipos, Diálogo | "desde la 0.15.1: " en "(desde la 0.15.1: una línea ámbar, …)" | El aviso ámbar de `ActionDialog(warning:)` llegó con el fix del aplazamiento sin eje | 13a fix 0.15.1 (PRD-13a) |
| 07 § Arquetipos, Reglas | "Desde la 0.15.0 no queda ningún formulario…" → "No hay ningún formulario…" | Desde la 0.15.0 todos los formularios, listas y confirmaciones usan los arquetipos | 14c–14e (PRD-14cde) |
| 08 § introducción | "Desde el paso 13a (esquema v11)." | Los recordatorios llegaron en el paso 13a con el esquema v11 | 13a (PRD-13a) |
| 08 § Tablas | "(esquema v11)" en el título "## Tablas (esquema v11)" | `reminders` y `reminder_changes` se crearon en el esquema v11 | 13a (PRD-13a) |
| 08 § Reglas, Aplazamiento sin su eje | "(desde la 0.15.1)" tras el título del punto | La regla del aplazamiento sin su eje llegó en la 0.15.1 | 13a fix 0.15.1 (PRD-13a) |
| 08 § Reglas, Aplazamiento sin su eje | "nuevos (esquema v11)" → "propios" en "sin columnas ni códigos …" | El fix 0.15.1 no añadió columnas ni códigos: el esquema siguió en v11 | 13a fix 0.15.1 (PRD-13a) |
| 08 § Reglas, Aplazamiento sin su eje | "la 0.15.0 o anterior" → "una versión anterior" | Hasta la 0.15.0 un override podía dejar un aplazamiento sin su eje | 13a fix 0.15.1 (PRD-13a) |
| 08 § Pantallas | "Revisadas en la versión 0.13.1 con" → "Siguen" | Las pantallas de recordatorios se rehicieron en la 0.13.1 con "una tarjeta por pregunta" | 13a, 0.13.1 (PRD-13a) |
| 08 § Pantallas, Diálogos | "(desde 0.15.0)" | Restaurar referencia y Eliminar usan `ActionDialog` desde la 0.15.0 | 14c–14e (PRD-14cde) |
| 08 § Pantallas, Detalle de la entrada | "(desde 0.14.0)" | El "Cerró: …" en la cabecera del detalle de entrada llegó con el arquetipo de detalle | 14b (PRD-14b) |
