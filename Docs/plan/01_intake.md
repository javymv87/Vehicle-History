# Intake — registro de pedidos

Todo pedido del owner entra aquí como una entrada `IN-NN`, en orden
cronológico, antes de tener PRD. El número no se reutiliza ni se renumera.

**Cómo se agrega una entrada.** Copiar el bloque de la
[plantilla](plantillas/intake_entrada.md) al final del registro con el
siguiente número libre, rellenar fecha (o "sin fecha"), pedido en una o dos
líneas, estado y enlace. Al cambiar de estado se actualiza la misma entrada.

**Estados.** `hecho` · `PRD aprobado` · `PRD borrador` · `pendiente sin PRD`
· `aplazado` · `descartado`.

**Fixes.** Un fix no tiene PRD propio: es una entrada enlazada a su PR y al
PRD del paso que corrige, y ese PRD recibe la línea
`> Corregido después por PR #NN (motivo)`.

**Lo previsto en el diseño conceptual.** Las entradas con fecha 25-07-2026
y "previsto en el diseño conceptual" son funcionalidades que la
documentación de la fundación daba como futuras sin que llegaran a un
paso; su texto original, que salió de `Docs/` el 17-12-2026, está en el
[anexo](#anexo--texto-mudado-desde-docs-17-12-2026).

El orden de los próximos pasos está en el [planner](02_planner.md).

## Registro

<a id="in-01"></a>
### IN-01 — Diseño conceptual completo antes del código

- **Fecha:** 25-07-2026
- **Pedido:** tener un documento general con todas las características antes de la primera línea de código; CI obligatoria y `main` protegido.
- **Estado:** hecho
- **Enlace:** [PRD-00](prd/PRD-00_fundacion.md) · PR #1–#5

<a id="in-02"></a>
### IN-02 — Foto de perfil del vehículo y del propietario

- **Fecha:** 25-07-2026 (previsto en el diseño conceptual)
- **Pedido:** elegir una foto de perfil para cada vehículo y propietario.
- **Estado:** pendiente sin PRD
- **Enlace:** [anexo](#anexo--texto-mudado-desde-docs-17-12-2026) (textos de `Docs/01`, `03` y `07`)

<a id="in-03"></a>
### IN-03 — Documentos del vehículo con datos propios y vencimiento

- **Fecha:** 25-07-2026 (previsto en el diseño conceptual)
- **Pedido:** documentos del vehículo (permiso de circulación, seguro en vigor…) con tipo y vencimiento opcional para los recordatorios (`Document`). Hoy son adjuntos sin datos propios.
- **Estado:** pendiente sin PRD
- **Enlace:** [anexo](#anexo--texto-mudado-desde-docs-17-12-2026) (textos de `Docs/02` y `03`)
- **Notas:** a diferencia de `OwnerDocument` ([IN-47](#in-47)), no consta una decisión de descarte.

<a id="in-04"></a>
### IN-04 — Partidas de gasto dentro de un mantenimiento

- **Fecha:** 25-07-2026 (previsto en el diseño conceptual)
- **Pedido:** enumerar dentro de una entrada de mantenimiento las partidas de gasto (piezas, mano de obra) cuya suma da el coste.
- **Estado:** pendiente sin PRD
- **Enlace:** [anexo](#anexo--texto-mudado-desde-docs-17-12-2026) (texto de `Docs/03` y `02`)

<a id="in-05"></a>
### IN-05 — Control frente a sustitución

- **Fecha:** 25-07-2026 (previsto en el diseño conceptual)
- **Pedido:** distinguir al registrar un mantenimiento la sustitución (pone a cero el contador) del control (no pone nada a cero; con medición o genérico).
- **Estado:** pendiente sin PRD
- **Enlace:** [anexo](#anexo--texto-mudado-desde-docs-17-12-2026) (texto de `Docs/04`) · relacionado con [PRD-15](prd/PRD-15_mediciones_umbrales.md), pregunta 9

<a id="in-06"></a>
### IN-06 — Regla del componente contenedor de los frenos

- **Fecha:** 25-07-2026 (previsto en el diseño conceptual)
- **Pedido:** el disco / tambor solo existe si existe la pastilla / zapata que se desgasta.
- **Estado:** pendiente sin PRD
- **Enlace:** [anexo](#anexo--texto-mudado-desde-docs-17-12-2026) (textos de `Docs/02`, `04` y `08`)
- **Notas:** iba a llegar "con el paso del catálogo", y el catálogo editable está descartado ([IN-33](#in-33)); no consta decisión sobre la regla en sí. Hoy los frenos son tipos de `ReminderKind` separados por componente y eje.

<a id="in-07"></a>
### IN-07 — Otras preferencias en Ajustes (formato de fecha…)

- **Fecha:** 25-07-2026 (previsto en el diseño conceptual)
- **Pedido:** "posibles preferencias futuras (formato de fecha, etc.)" en la pantalla de Ajustes.
- **Estado:** pendiente sin PRD
- **Enlace:** [anexo](#anexo--texto-mudado-desde-docs-17-12-2026) (texto de `Docs/06`)

<a id="in-08"></a>
### IN-08 — Sincronización con fusión por entrada

- **Fecha:** 25-07-2026 (previsto en el diseño conceptual)
- **Pedido:** el modelo de datos queda preparado (UUID, `updated_at`, borrado lógico) para una posible sincronización con fusión por entrada, sin implementarla.
- **Estado:** aplazado
- **Enlace:** [anexo](#anexo--texto-mudado-desde-docs-17-12-2026) (texto de `Docs/05`)
- **Notas:** `Docs/05` lo daba como "sin implementarla ahora"; `CLAUDE.md` §5 dice "No automatic merging, ever" y el paso 9 decidió "una copia gana" ([PRD-09](prd/PRD-09_drive.md)). No consta una decisión que lo descarte.

<a id="in-09"></a>
### IN-09 — Login por WebView

- **Fecha:** julio de 2026 (diseño inicial)
- **Pedido:** iniciar sesión en Google dentro de un WebView.
- **Estado:** descartado
- **Enlace:** [PRD-09b](prd/PRD-09b_drive_manual.md)
- **Notas:** la vinculación manual usa el navegador del sistema / Custom Tab, nunca un WebView.

<a id="in-10"></a>
### IN-10 — Traducir `Docs/` al español

- **Fecha:** 16-10-2026
- **Pedido:** `Docs/` en español, porque el owner es hispanohablante (`CLAUDE.md` y `README.md` siguen en inglés).
- **Estado:** hecho
- **Enlace:** [PRD-00](prd/PRD-00_fundacion.md) · [PR #6](https://github.com/javymv87/Vehicle-History/pull/6) · [prompt](prompts/P00_DOCS_translate_docs_es.md)

<a id="in-11"></a>
### IN-11 — Llegar pronto a una versión usable

- **Fecha:** octubre de 2026
- **Pedido:** orden de los pasos 3–6 (pantallas de vehículos y propietarios → entradas base → kilometraje → export/import con clave de firma fija); antes del Drive, idioma cambiable, fotos y adjuntos.
- **Estado:** hecho
- **Enlace:** [planner](02_planner.md#historial-de-entregas) (pasos 3–8)

<a id="in-12"></a>
### IN-12 — Paso 1: tema Material 3 y `gen_l10n`

- **Fecha:** 16-10-2026
- **Pedido:** tema M3 con un color semilla y esqueleto de localización IT / ES / EN.
- **Estado:** hecho
- **Enlace:** [PRD-01](prd/PRD-01_tema_l10n.md) · [PR #7](https://github.com/javymv87/Vehicle-History/pull/7)

<a id="in-13"></a>
### IN-13 — Paso 2: capa de datos Drift

- **Fecha:** 16-10-2026
- **Pedido:** propietarios, vehículos e historial de operaciones con migraciones desde la v1.
- **Estado:** hecho
- **Enlace:** [PRD-02](prd/PRD-02_capa_datos.md) · [PR #8](https://github.com/javymv87/Vehicle-History/pull/8)

<a id="in-14"></a>
### IN-14 — Paso 3: pantallas de vehículos y propietarios

- **Fecha:** 16-10-2026
- **Pedido:** listas, fichas, formularios y borrar con Deshacer.
- **Estado:** hecho
- **Enlace:** [PRD-03](prd/PRD-03_pantallas_vehiculos_propietarios.md) · [PR #9](https://github.com/javymv87/Vehicle-History/pull/9)

<a id="in-15"></a>
### IN-15 — Fix: un solo botón de añadir en las listas vacías

- **Fecha:** 16-10-2026
- **Pedido:** con la lista vacía se veían dos botones de añadir; encontrado en la prueba en el teléfono del PR #9.
- **Estado:** hecho
- **Enlace:** [PR #10](https://github.com/javymv87/Vehicle-History/pull/10) · corrige [PRD-03](prd/PRD-03_pantallas_vehiculos_propietarios.md) · sin prompt original

<a id="in-16"></a>
### IN-16 — Paso 3b: tipo de vehículo, catálogo, año, versión, nacionalidad

- **Fecha:** 16-10-2026
- **Pedido:** coche / furgoneta / moto / ciclomotor, catálogo de marcas y modelos, selector de nacionalidad.
- **Estado:** hecho
- **Enlace:** [PRD-03b](prd/PRD-03b_tipo_catalogo.md) · [PR #11](https://github.com/javymv87/Vehicle-History/pull/11)

<a id="in-17"></a>
### IN-17 — Paso 4: entradas base del historial

- **Fecha:** 19-10-2026
- **Pedido:** entradas con fecha, km, tipo, coste y notas; lista, filtros y Deshacer.
- **Estado:** hecho
- **Enlace:** [PRD-04](prd/PRD-04_entradas.md) · [PR #12](https://github.com/javymv87/Vehicle-History/pull/12)

<a id="in-18"></a>
### IN-18 — Paso 5: kilometraje

- **Fecha:** 19-10-2026
- **Pedido:** historial del cuentakilómetros independiente de las entradas.
- **Estado:** hecho
- **Enlace:** [PRD-05](prd/PRD-05_kilometraje.md) · [PR #13](https://github.com/javymv87/Vehicle-History/pull/13)

<a id="in-19"></a>
### IN-19 — Paso 5b: papelera

- **Fecha:** 20-10-2026
- **Pedido:** vehículos borrados recuperables, borrado definitivo y limpieza a los 30 días.
- **Estado:** hecho
- **Enlace:** [PRD-05b](prd/PRD-05b_papelera.md) · [PR #14](https://github.com/javymv87/Vehicle-History/pull/14)

<a id="in-20"></a>
### IN-20 — Paso 6: exportar / importar y clave de firma fija

- **Fecha:** 20-10-2026
- **Pedido:** paquete de copia con red de seguridad, tabla `settings`, una sola app en el teléfono con la misma firma.
- **Estado:** hecho
- **Enlace:** [PRD-06](prd/PRD-06_paquete_copia.md) · [PR #15](https://github.com/javymv87/Vehicle-History/pull/15)

<a id="in-21"></a>
### IN-21 — Paso 7: idioma y tema en la app

- **Fecha:** 21-10-2026
- **Pedido:** pantalla de Ajustes con idioma y tema.
- **Estado:** hecho
- **Enlace:** [PRD-07](prd/PRD-07_ajustes.md) · [PR #16](https://github.com/javymv87/Vehicle-History/pull/16)

<a id="in-22"></a>
### IN-22 — Paso 8: adjuntos

- **Fecha:** 22-10-2026
- **Pedido:** fotos y documentos de entradas, vehículos y propietarios; paquete de copia con los archivos.
- **Estado:** hecho
- **Enlace:** [PRD-08](prd/PRD-08_adjuntos.md) · [PR #17](https://github.com/javymv87/Vehicle-History/pull/17)

<a id="in-23"></a>
### IN-23 — Fix 8b: `last_modified_at` con adjuntos y borrados físicos

- **Fecha:** 22-10-2026
- **Pedido:** el sello de versión del manifiesto ignoraba los adjuntos y podía retroceder tras un borrado físico. Aquí nace la regla "lo que queda del paso viejo se resuelve antes y aparte".
- **Estado:** hecho
- **Enlace:** [PR #18](https://github.com/javymv87/Vehicle-History/pull/18) (`0.8.1+9`) · corrige [PRD-08](prd/PRD-08_adjuntos.md) · [prompt](prompts/FIX_0.8.1_last_modified_at.md)

<a id="in-24"></a>
### IN-24 — Paso 9: copia en Google Drive

- **Fecha:** 26-10-2026
- **Pedido:** copia en Drive con control de versión ("una copia gana", no sincronización entre teléfonos), junto al export manual.
- **Estado:** hecho
- **Enlace:** [PRD-09](prd/PRD-09_drive.md) · [PR #19](https://github.com/javymv87/Vehicle-History/pull/19)

<a id="in-25"></a>
### IN-25 — Paso 9b: vincular una cuenta manualmente

- **Fecha:** 27-10-2026
- **Pedido:** OAuth + PKCE en el navegador del sistema, sin añadir la cuenta a Android (el teléfono de Yade usaba la cuenta de Javier añadida a Android).
- **Estado:** hecho
- **Enlace:** [PRD-09b](prd/PRD-09b_drive_manual.md) · [PR #20](https://github.com/javymv87/Vehicle-History/pull/20)

<a id="in-26"></a>
### IN-26 — Paso 10: archivo de vehículos

- **Fecha:** 27-10-2026
- **Pedido:** archivar vehículos vendidos, desguazados… al estilo de los chats archivados, en solo lectura.
- **Estado:** hecho
- **Enlace:** [PRD-10](prd/PRD-10_archivo.md) · [PR #21](https://github.com/javymv87/Vehicle-History/pull/21)

<a id="in-27"></a>
### IN-27 — Paso 11: unidades de medida

- **Fecha:** 29-10-2026
- **Pedido:** preset internacional / imperial y ajuste por magnitud; datos siempre en SI.
- **Estado:** hecho
- **Enlace:** [PRD-11](prd/PRD-11_unidades.md) · [PR #22](https://github.com/javymv87/Vehicle-History/pull/22)

<a id="in-28"></a>
### IN-28 — Proyección km/día para los recordatorios

- **Fecha:** 29-10-2026
- **Pedido:** estimar cuándo vence un recordatorio por km a partir de los km/día.
- **Estado:** descartado
- **Enlace:** [PRD-12](prd/PRD-12_consumo.md)
- **Notas:** motivo no registrado.

<a id="in-29"></a>
### IN-29 — Paso 12: consumo de combustible e Informes

- **Fecha:** 02-11-2026
- **Pedido:** consumo por la cadena de llenos, campos del repostaje e Informes por vehículo.
- **Estado:** hecho
- **Enlace:** [PRD-12](prd/PRD-12_consumo.md) · [PR #23](https://github.com/javymv87/Vehicle-History/pull/23)

<a id="in-30"></a>
### IN-30 — Gráfico de consumo

- **Fecha:** 02-11-2026 (aplazado en el paso 12)
- **Pedido:** gráfico del consumo en Informes, "cuando toque".
- **Estado:** pendiente sin PRD (opcional, sin orden)
- **Enlace:** [planner](02_planner.md#próximos-pasos)

<a id="in-31"></a>
### IN-31 — Paso 13a: recordatorios dentro de la app

- **Fecha:** 03-11-2026
- **Pedido:** recordatorios por vehículo con criterio de referencia y aplicado, estado calculado y carga desde el manual fuera de la app.
- **Estado:** hecho
- **Enlace:** [PRD-13a](prd/PRD-13a_recordatorios.md) · [PR #24](https://github.com/javymv87/Vehicle-History/pull/24)

<a id="in-32"></a>
### IN-32 — IA dentro de la app e importación de recordatorios

- **Fecha:** 03-11-2026
- **Pedido:** que la app lea el manual con IA o importe recordatorios.
- **Estado:** descartado
- **Enlace:** [PRD-13a](prd/PRD-13a_recordatorios.md) · [documento base](00_documento_base.md#fuera-de-alcance-y-descartado)
- **Notas:** la IA trabaja fuera, en el proyecto, para que el know-how quede en el proyecto.

<a id="in-33"></a>
### IN-33 — Catálogo editable de tipos de mantenimiento (`MaintenanceType`)

- **Fecha:** 03-11-2026
- **Pedido:** catálogo común modificable por el usuario.
- **Estado:** descartado
- **Enlace:** [anexo](#anexo--texto-mudado-desde-docs-17-12-2026) (textos de `Docs/02`, `04` y `08`)
- **Notas:** cubierto por la lista fija `ReminderKind` + "Otro".

<a id="in-34"></a>
### IN-34 — Rediseño de las pantallas de recordatorios (0.13.1)

- **Fecha:** 04-11-2026
- **Pedido:** tras la revisión del 13a en el teléfono: detalle "una tarjeta por pregunta", Inicio como agenda (solo vencidos y próximos), colores de acción por significado con icono y palabra; aprobado en un lienzo de diseño.
- **Estado:** hecho
- **Enlace:** [PR #25](https://github.com/javymv87/Vehicle-History/pull/25) (`0.13.1+16`) · corrige [PRD-13a](prd/PRD-13a_recordatorios.md) · [prompt](prompts/FIX_0.13.1_reminders_screens.md)

<a id="in-35"></a>
### IN-35 — Homogeneizar todas las pantallas (arquetipos de UI)

- **Fecha:** 04-11-2026
- **Pedido:** llevar todas las pantallas a la forma del detalle de recordatorio. Por eso el número 14 son los arquetipos (14a–14e) y las mediciones pasan al 15 y el PDF al 16.
- **Estado:** hecho
- **Enlace:** [PRD-14a](prd/PRD-14a_widgets_compartidos.md) · [PRD-14b](prd/PRD-14b_detalle.md) · [PRD-14cde](prd/PRD-14cde_formularios_listas_dialogos.md)

<a id="in-36"></a>
### IN-36 — Sesión de estilo

- **Fecha:** 04-11-2026
- **Pedido:** revisar el estilo visual de la app.
- **Estado:** descartado
- **Enlace:** [documento base](00_documento_base.md#fuera-de-alcance-y-descartado)
- **Notas:** "demasiado"; el tema se queda (azul, Roboto, Material 3).

<a id="in-37"></a>
### IN-37 — Paso 14a: widgets compartidos

- **Fecha:** 04-11-2026
- **Pedido:** sacar las piezas de las pantallas de recordatorios a widgets compartidos, sin cambio visual.
- **Estado:** hecho
- **Enlace:** [PRD-14a](prd/PRD-14a_widgets_compartidos.md) · [PR #26](https://github.com/javymv87/Vehicle-History/pull/26)
- **Notas:** primera excepción a la prueba en el teléfono declarada por el owner.

<a id="in-38"></a>
### IN-38 — Paso 14b: pantallas de detalle

- **Fecha:** 09-11-2026
- **Pedido:** ficha del vehículo, detalle de entrada y propietario sobre el arquetipo de detalle.
- **Estado:** hecho
- **Enlace:** [PRD-14b](prd/PRD-14b_detalle.md) · [PR #27](https://github.com/javymv87/Vehicle-History/pull/27)

<a id="in-39"></a>
### IN-39 — Fix: "Añadir adjunto" en la entrada de un vehículo archivado

- **Fecha:** 10-11-2026
- **Pedido:** el detalle de una entrada de un vehículo archivado mostraba "Añadir adjunto"; anotado en la revisión del 14b como fallo aparte. Sin teléfono: lo cubre una prueba de widget (excepción del owner).
- **Estado:** hecho
- **Enlace:** [PR #28](https://github.com/javymv87/Vehicle-History/pull/28) (`0.14.1+19`) · corrige [PRD-10](prd/PRD-10_archivo.md) · sin prompt original

<a id="in-40"></a>
### IN-40 — Pasos 14c, 14d y 14e: formularios, listas y diálogos

- **Fecha:** 01-12-2026
- **Pedido:** los tres arquetipos restantes en toda la app, en una sola ejecución autónoma.
- **Estado:** hecho
- **Enlace:** [PRD-14cde](prd/PRD-14cde_formularios_listas_dialogos.md) · [PR #29](https://github.com/javymv87/Vehicle-History/pull/29)

<a id="in-41"></a>
### IN-41 — Limpiar los datos de prueba del Punto

- **Fecha:** 02-12-2026
- **Pedido:** borrar por la interfaz los recordatorios, entradas y lecturas de prueba del Punto y exportar un paquete limpio, como preparación de la carga desde el manual.
- **Estado:** hecho (tarea sin PR ni cambio de código)
- **Enlace:** [prompt](prompts/TASK_2026-12-02_clean_test_data.md)

<a id="in-42"></a>
### IN-42 — Carga real de los recordatorios del Punto desde el manual

- **Fecha:** 02-12-2026
- **Pedido:** cargar los recordatorios del manual del Fiat Punto con `/load-reminders` (runbook "Carga desde el manual" de `Docs/08`).
- **Estado:** aplazado
- **Enlace:** [`Docs/08`](../08_recordatorios.md)
- **Notas:** el owner aclaró que ningún dato de la app es real; se hará cuando los haya.

<a id="in-43"></a>
### IN-43 — Paso 13b: notificaciones locales

- **Fecha:** 10-12-2026
- **Pedido:** una notificación del teléfono cuando un recordatorio llega a su fecha, con la app cerrada, que abre el recordatorio.
- **Estado:** hecho
- **Enlace:** [PRD-13b](prd/PRD-13b_notificaciones.md) · [PR #33](https://github.com/javymv87/Vehicle-History/pull/33) (`0.16.0+22`) · [prompt del Pass 0](prompts/P13b_FEAT_local_notifications.md) · [prompt de implementación](prompts/P13b_FEAT_local_notifications_impl.md)

<a id="in-44"></a>
### IN-44 — Fix: aplazamiento sin su eje (0.15.1)

- **Fecha:** 10-12-2026
- **Pedido:** un aplazamiento seguía activo después de que un override, una edición o la restauración de la referencia quitaran su eje; encontrado en el Pass 0 del 13b y hecho antes y aparte.
- **Estado:** hecho
- **Enlace:** [PR #30](https://github.com/javymv87/Vehicle-History/pull/30) (`0.15.1+21`) · corrige [PRD-13a](prd/PRD-13a_recordatorios.md) · [prompt](prompts/FIX_0.15.1_snooze_without_axis.md)

<a id="in-45"></a>
### IN-45 — Sprints y rama `develop`

- **Fecha:** 17-12-2026
- **Pedido:** organizar el trabajo en sprints con una rama `develop`.
- **Estado:** descartado
- **Enlace:** [documento base](00_documento_base.md#método-de-trabajo)
- **Notas:** un paso = un PRD = un prompt = un PR, directo a `main`.

<a id="in-46"></a>
### IN-46 — Estructura de planificación

- **Fecha:** 17-12-2026
- **Pedido:** documento base, intake, PRD y planner, como si el proyecto se hubiera hecho desde el principio con este método; la historia sale de `Docs/`.
- **Estado:** hecho
- **Enlace:** [PR #31](https://github.com/javymv87/Vehicle-History/pull/31) · [prompt](prompts/DOCS_2026-12-17_planning_structure.md) · [planner](02_planner.md#historial-de-entregas)
- **Notas:** solo documentación; sin prueba en el teléfono por excepción declarada por el owner el 17-12-2026.

<a id="in-47"></a>
### IN-47 — `OwnerDocument` y recordatorios de carné o DNI

- **Fecha:** sin fecha
- **Pedido:** documentos del propietario con tipo, número y vencimiento que generen recordatorios.
- **Estado:** descartado
- **Enlace:** [anexo](#anexo--texto-mudado-desde-docs-17-12-2026) (textos de `Docs/02`, `03` y `08`)
- **Notas:** los documentos del propietario son sus adjuntos (paso 8). `CLAUDE.md` §5 aún lo daba como regla ("An owner carries personal documents (driving licence, ID card, residence permit) with expiry dates that feed reminders."); se alineó con este descarte el 17-12-2026 ([IN-53](#in-53)).

<a id="in-48"></a>
### IN-48 — Paso 15: mediciones con umbrales

- **Fecha:** sin fecha
- **Pedido:** mediciones con umbral; los umbrales salen del manual, son modificables y se cargan como los recordatorios.
- **Estado:** PRD borrador
- **Enlace:** [PRD-15](prd/PRD-15_mediciones_umbrales.md)

<a id="in-49"></a>
### IN-49 — Paso 16: informe PDF

- **Fecha:** sin fecha
- **Pedido:** informe PDF personalizable en qué incluir y en el periodo (fechas o km, como el filtro de Informes).
- **Estado:** PRD borrador
- **Enlace:** [PRD-16](prd/PRD-16_informe_pdf.md)

<a id="in-50"></a>
### IN-50 — Elegir qué copia de Drive restaurar

- **Fecha:** sin fecha
- **Pedido:** selector de la copia de Drive a restaurar (hoy se restaura la última).
- **Estado:** pendiente sin PRD (opcional, sin orden)
- **Enlace:** [planner](02_planner.md#próximos-pasos)

<a id="in-51"></a>
### IN-51 — Número de copias en Drive

- **Fecha:** sin fecha
- **Pedido:** hoy se conservan 3 copias; el owner valora 2. Bajar a 1 está descartado.
- **Estado:** pendiente sin PRD (pregunta abierta: ¿3 o 2?)
- **Enlace:** [`Docs/05`](../05_sync_and_storage.md) · `driveKeptCopies = 3` en `lib/data/drive/drive_config.dart`

<a id="in-52"></a>
### IN-52 — "Editado" en el historial: ¿texto o pastilla?

- **Fecha:** sin fecha
- **Pedido:** decidir si la acción "Editado" (terciario) del historial de un recordatorio se pinta como texto o como pastilla `tertiaryContainer`.
- **Estado:** pendiente sin PRD (pregunta abierta)
- **Enlace:** [`Docs/07`](../07_design_and_theming.md) ("Colores de acción")
- **Notas:** comprobado el 17-12-2026: el código lo pinta como texto (`ActionLabel`: icono + palabra en `tertiary`, desde la 0.13.1) y ninguna pastilla usa `tertiaryContainer`; el paso 14 no lo cambió y no consta una decisión, así que sigue abierto.

<a id="in-53"></a>
### IN-53 — Adelgazar CLAUDE.md

- **Fecha:** 17-12-2026
- **Pedido:** dejar `CLAUDE.md` en unas 300 líneas sin perder ninguna regla: lo que solo importa al tocar ciertos archivos pasa a `.claude/rules/` con ámbito por rutas, lo que repite `Docs/` se enlaza y la historia sale a los PRD.
- **Estado:** hecho
- **Enlace:** [PR #32](https://github.com/javymv87/Vehicle-History/pull/32) · [prompt](prompts/CHORE_2026-12-17_slim_claude_md.md)
- **Notas:** chore de solo documentación, sin PRD; sin prueba en el teléfono por excepción declarada por el owner el 17-12-2026. `CLAUDE.md` pasó de 1.228 a 302 líneas; doce archivos en `.claude/rules/`.

<a id="in-54"></a>
### IN-54 — Icono propio de la app

- **Fecha:** 17-12-2026
- **Pedido:** icono propio de la app (hoy usa el de Flutter por defecto).
- **Estado:** pendiente sin PRD
- **Enlace:** [PRD-13b](prd/PRD-13b_notificaciones.md) ("Limitaciones conocidas")
- **Notas:** pedido por el owner al cerrar el 13b. En MIUI las notificaciones muestran el icono de la app, no el icono pequeño del coche, en la barra de estado y en el panel.

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 01_concept_overview.md § Las secciones de la app

Destino: intake: pendiente

Punto 1 (la foto de perfil del vehículo no se elige en la app):

> 1. **Lista de vehículos** — icono del tipo, nombre/matrícula (la foto de
>    perfil está pendiente).

Texto quitado: "(la foto de perfil está pendiente)".

### 02_data_model.md § Tablas › OwnerDocument (documento del propietario)

Destino: intake: descartado

Sección entera quitada (título incluido):

> ### OwnerDocument (documento del propietario)
>
> *Previsto, no implementado todavía (paso 14 o posterior).* Hoy los documentos
> del propietario son adjuntos sin datos propios (ver "Attachment").
>
> Documentos personales vinculados a un Owner. Cada uno es un archivo
> (foto/escaneo) con sus datos y su vencimiento, de modo que puede generar
> recordatorios.
>
> - Tipo: permiso de conducir, documento de identidad, permiso de residencia,
>   otro
> - Número de documento
> - Fecha de expedición
> - Fecha de vencimiento
> - Categorías (para el permiso de conducir: B, A, C, etc.)
> - Archivo/foto
> - Notas
>
> Un Owner puede tener varios OwnerDocument.

(El hecho actual "los documentos del propietario se adjuntan (ver "Attachment")" ya está en la sección Owner.)

### 02_data_model.md § Tablas › LogEntry (último punto de la lista)

Destino: intake: pendiente (partidas de gasto) / PRD-15 (mediciones)

Original:

> - Los campos del repostaje existen desde el esquema v10 (abajo); las
>   partidas de gasto y las mediciones llegarán en pasos posteriores. Las fotos
>   y los documentos de una entrada son **adjuntos** (ver "Attachment").

Ahora: "Los campos del repostaje están abajo. Las fotos y los documentos de una entrada son **adjuntos** (ver "Attachment")."

### 02_data_model.md § Tablas › Document (documento del vehículo)

Destino: intake: pendiente

> ### Document (documento del vehículo)
>
> *Previsto, no implementado todavía (paso 14 o posterior).* Hoy los documentos
> del vehículo son adjuntos sin datos propios (pestaña Documentos, ver
> "Attachment").
>
> Documentos del vehículo que representan un **estado actual**, distintos de los
> eventos del historial.
>
> - Referencia al Vehicle
> - Tipo: permiso de circulación, seguro en vigor, otro
> - Archivo/foto
> - Fecha de vencimiento (opcional, para los recordatorios)
> - Notas

### 02_data_model.md § Tablas › MaintenanceType (catálogo de tipos de mantenimiento)

Destino: intake: descartado

Se conserva el título. El cuerpo original era:

> *Por ahora una lista fija en el código (`ReminderKind`, 85 tipos en 12
> grupos, ver doc 08); el catálogo modificable sigue previsto (paso 14 o
> posterior).*
>
> Catálogo **común** y modificable de los tipos de mantenimiento disponibles,
> agrupados por familia. Se comparte entre todos los vehículos.
>
> - Nombre (p. ej. "Aceite de motor", "Frenos delanteros", "Rotación de
>   neumáticos")
> - Grupo/familia: Fluidos, Filtros, Neumáticos, Batería, Motor, Frenos, Otro
> - Naturaleza de la intervención: control / sustitución (puede valer ambas)
> - Precargado por el sistema o creado por el usuario

Ahora: "*Una lista fija en el código (`ReminderKind`, 85 tipos en 12 grupos, ver doc 08), común a todos los vehículos.*" (85 tipos y 12 grupos comprobados en `lib/data/models/reminder_kind.dart:5-41` y la enumeración).

### 02_data_model.md § Tablas › MaintenanceRule › Caso frenos

Destino: intake: pendiente

Original del párrafo:

> **Caso frenos** (ver detalle en `04_maintenance_logic.md`): para los tipos
> "Frenos delanteros" / "Frenos traseros" la regla lleva consigo el tipo de
> sistema (disco+pastillas o tambor+zapatas) y **dos subvencimientos
> independientes**: el elemento que se desgasta (pastilla/zapata) y el elemento
> que lo contiene (disco/tambor), cada uno con su propio vencimiento en km y/o
> tiempo. En el paso 13a se modela con **tipos separados por componente y eje**
> (`brake_pads_front`, `brake_discs_rear`…), cada uno su propio recordatorio;
> la regla "el contenedor solo si existe el que se desgasta" queda pendiente
> para el paso del catálogo.

### 02_data_model.md § Resumen de relaciones

Destino: intake: descartado (OwnerDocument, MaintenanceType modificable) / intake: pendiente (Document) / PRD-15 (Measurement)

Quitado el bloque entero y la etiqueta "Implementadas:" que lo precedía:

> Implementadas:

> Previstas (no implementadas todavía):
>
> - Owner 1 — N OwnerDocument
> - Vehicle 1 — N Document
> - LogEntry 1 — 1 Measurement (solo para el tipo "control con medición")
> - MaintenanceType 1 — N Reminder (el catálogo modificable sustituirá la
>   lista fija `ReminderKind`)

### 03_features.md § Gastos dentro del mantenimiento

Destino: intake: pendiente (no está en el mapa de pasos; el informe PDF de gastos de PRD-16 lo cita: "Incluye los gastos de los mantenimientos (ver abajo)")

> ## Gastos dentro del mantenimiento
>
> *Previsto, no implementado todavía.*
>
> El coste ya es un campo de la entrada base (`LogEntry`). Además, dentro de una
> entrada de mantenimiento se pueden enumerar las **partidas de gasto
> individuales** (p. ej. "pastillas — 45 €", "mano de obra — 60 €"), cuya suma da
> el coste total del mantenimiento. Se introducen en una **sección desplegable**
> dentro de la entrada, no en una pantalla separada, y son opcionales (coherente
> con el principio "la rapidez de uso ante todo").

### 03_features.md § Adjuntos (final)

Destino: intake: pendiente (foto de perfil del vehículo y del propietario) / intake: descartado (datos propios de los documentos para recordatorios: `OwnerDocument` cerrado por el owner)

> Pendiente: foto de perfil del vehículo y del propietario, y los datos propios
> de los documentos (tipo, número, vencimiento) para los recordatorios.

### 04_maintenance_logic.md § Catálogo de tipos de mantenimiento (MaintenanceType)

Destino: intake: descartado (catálogo editable `MaintenanceType`, cubierto por `ReminderKind` + "Otro")

La nota en cursiva de cabecera era (la primera frase se queda, sin "Desde el paso 13a", como párrafo normal):

> *Desde el paso 13a, una lista fija en el código (`ReminderKind`: 85 tipos en
> 12 grupos, ver `08_recordatorios.md`). El catálogo común **modificable** que
> describe esta sección sigue previsto (paso 14 o posterior).*

Y la frase de introducción de la lista (la lista de familias se queda, introducida ahora por "Entre sus tipos, por familia:"):

> Lista común, agrupada por familia para encontrarla fácilmente cuando crece.
> Precargada con las entradas más comunes, y modificable por el usuario.

### 04_maintenance_logic.md § Catálogo de tipos de mantenimiento (párrafo "Motos y ciclomotores")

Destino: intake: descartado (la parte del "futuro catálogo"); PRD-13a (la marca de cuándo llegó la aplicabilidad)

Texto original completo del párrafo (ahora dice que la lista fija marca cada tipo con los tipos de vehículo y de combustible, y que la marca es solo un filtro del selector):

> **Motos y ciclomotores tienen su propio camino.** El vehículo tiene un tipo
> (coche, furgoneta, moto, ciclomotor; ver `02_data_model.md`), y el futuro
> catálogo de mantenimiento marcará cada tipo de mantenimiento con los tipos de
> vehículo a los que se aplica: por ejemplo la cadena de transmisión para las
> motos, y no para los coches. La lógica de frenos por eje sigue valiendo en
> las motos como delantero / trasero. Desde el paso 13a la lista fija de tipos
> de recordatorio ya lo hace (por tipo de vehículo y de combustible), como un
> filtro del selector con "Mostrar todos": la lista ayuda, nunca bloquea.

### 04_maintenance_logic.md § Frenos (lógica por eje)

Destino: intake: pendiente (la regla dependía del "paso del catálogo", y el catálogo editable está descartado: el owner debe decidir si la regla del contenedor pasa a descartada o se replantea sobre `ReminderKind`)

Frase quitada de la nota en cursiva:

> La regla del componente contenedor (abajo) todavía no
> se aplica: queda para el paso del catálogo (14 o posterior).

Viñeta quitada (regla prevista, no implementada):

> - El componente "contenedor" (disco/tambor) solo existe si existe el que se
>   desgasta (no tiene sentido un disco sin pastilla).

Final de la frase sobre los manuales (la primera parte se queda):

> : por eso la
> distinción control frente a sustitución (abajo) se aplica también aquí.

### 04_maintenance_logic.md § Control frente a sustitución

Destino: intake: pendiente

> ## Control frente a sustitución
>
> *Previsto, no implementado todavía (paso 14 o posterior).*
>
> Son dos cosas distintas y complementarias, ambas registrables:
>
> - **Sustitución** — he cambiado un componente. Pone a cero el contador del
>   criterio y reinicia el vencimiento.
> - **Control** — he inspeccionado. No pone nada a cero. Puede ser:
>   - **con medición** (ver abajo)
>   - **genérico no clasificado** (solo nota libre)

### 05_sync_and_storage.md § Preparación para el futuro (sin implementarla ahora)

Destino: intake: aplazado (ojo: CLAUDE.md §5 dice "No automatic merging, ever"; puede que el owner lo quiera como intake: descartado)

> ## Preparación para el futuro (sin implementarla ahora)
>
> El modelo de datos ya está preparado para una futura sincronización con fusión
> (merge por entrada individual), **aunque ahora NO la implementamos**:
>
> - cada registro tiene un `id` único (UUID) y `updated_at`;
> - el borrado es **lógico** (indicador `deleted`), no físico inmediato — así
>   una futura sincronización sabría distinguir "borrado a propósito" de "nunca
>   existió".
>
> Esto cuesta muy poco ahora y no cierra la puerta a una evolución, pero el
> comportamiento de la versión 1 sigue siendo la Strada A.

(Los hechos actuales de esta sección, UUID + `updated_at` y borrado lógico, siguen descritos en `02_data_model.md` y en la propia § Papelera y limpieza de 05.)

### 06_settings_and_i18n.md § Pantalla de Ajustes

Destino: intake: pendiente

> - Posibles preferencias futuras (formato de fecha, etc.)

(Era el último punto de la lista de lo que contiene la pantalla de Ajustes, justo después del punto **Recordatorios**.)

### 07_design_and_theming.md § Coherencia claro/oscuro en las imágenes

Destino: intake: pendiente

> ; las fotos de perfil de los
> vehículos y propietarios están pendientes

(Iba dentro del paréntesis: "La app muestra fotos (documentos y entradas; las fotos de perfil de los vehículos y propietarios están pendientes)". Queda "La app muestra fotos (documentos y entradas).")

### 08_recordatorios.md § Qué es un recordatorio

Destino: intake: descartado (catálogo editable `MaintenanceType`, cubierto por `ReminderKind` + "Otro"); el "describían" registra PRD-13a

> Implementa lo que el doc 02
> y el doc 04 describían como `MaintenanceRule` ("criterio configurado por
> vehículo"), con una simplificación consciente: el catálogo de tipos es una
> **lista fija** en el código (`ReminderKind`, abajo) en lugar de la tabla
> `MaintenanceType` modificable, que sigue prevista para un paso posterior.

Queda en Docs/08: "Implementa el "criterio configurado por vehículo" (`MaintenanceRule` en los docs 02 y 04); el catálogo de tipos es una **lista fija** en el código (`ReminderKind`, abajo)."

### 08_recordatorios.md § El catálogo de tipos (`ReminderKind`)

Destino: intake: descartado (el "paso del catálogo" era el catálogo editable, descartado; si el propietario quiere la regla del contenedor sin ese paso, pasaría a intake: pendiente)

> **no** se aplica todavía:
>   queda para el paso del catálogo.

Queda en Docs/08: "La regla "el contenedor (disco / tambor) solo existe si existe el que se desgasta" del doc 04 **no** se aplica."

### 08_recordatorios.md § El catálogo de tipos (`ReminderKind`)

Destino: intake: descartado (`OwnerDocument` y recordatorios de carné / DNI: los documentos del propietario son sus adjuntos)

> - Los **documentos del propietario** (permiso de conducir, DNI) **no** son
>   recordatorios en el 13a: llegarán con `OwnerDocument`.

Queda en Docs/08: "- Los **documentos del propietario** (permiso de conducir, DNI) **no** son recordatorios."
