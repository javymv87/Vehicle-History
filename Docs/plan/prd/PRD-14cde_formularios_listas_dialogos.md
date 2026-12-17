# PRD-14cde — Formularios, listas y diálogos sobre los arquetipos

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-12-01 |
| Paso | 14c + 14d + 14e |
| Versión | `0.15.0+20` |
| Esquema | sin cambios (v11) |
| PR | [#29](https://github.com/javymv87/Vehicle-History/pull/29) |
| Rama | `refactor/forms-lists-dialogs` |
| Fuente original | [`../prompts/P14cde_UI_forms_lists_dialogs.md`](../prompts/P14cde_UI_forms_lists_dialogs.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Aplicar a toda la app los otros tres arquetipos de `Docs/07`, con las
pantallas de recordatorios como referencia: formularios (14c), listas de
registros (14d) y diálogos de confirmación (14e). Solo se reagrupa y se
reestiliza: cada campo, fila, acción y texto visible sigue visible [P].

## Alcance

- Formularios de vehículo, entrada, propietario y lectura del
  cuentakilómetros en tarjetas `FormSection` [P][PR].
- Listas de vehículos, archivados, propietarios, historial, lecturas y
  Papelera como `ListRow` en `ListSections` [P][PR].
- Toda confirmación como `ActionDialog` a través de `confirmAction` /
  `confirmDelete` [P][PR].
- Ampliación de widgets compartidos con su test de humo [P][PR].
- `Docs/03`, `04`, `07`, `08`, `00`, README y `CLAUDE.md` [P][PR].
- Capturas antes / después y página `review/14cde.html`, sin commitear [P].

## Fuera de alcance

- Cambios de repositorio, DAO, lógica de providers, validadores o
  significado de ARB [P][PR].
- Snackbars, Deshacer y hojas inferiores (no son diálogos) [P].
- Avisos "Aceptar", diálogos que piden un valor y selectores: conservan su
  forma [D `03`].
- Listas de adjuntos y documentos, Ajustes e Informes: no son listas de
  registros de este tipo [D `03`].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Los tres arquetipos en una sola ejecución autónoma y un solo PR | 2026-12-01 | motivo no registrado | [P][H §8.2] |
| D2 | Ejecución sin parar salvo tres casos (brief imposible sin cambiar comportamiento, puertas en rojo tras dos intentos, sin teléfono); el resto se resuelve como en 14b: manda el código, nada inventado, toda desviación listada | 2026-12-01 | El owner no miraba | [P] |
| D3 | Formularios: `FormSection` con etiqueta, 20 dp a los lados y entre tarjetas, 16 dp bajo la etiqueta; campos, validadores, selectores y Guardar sin cambios; el formulario del propietario pasa a `SingleChildScrollView` + `Column` | 2026-12-01 | 16 dp: que el rótulo flotante del primer campo no toque la etiqueta | [P][PR][D `03`] |
| D4 | Listas: `ListRow` sin separadores ni flecha; lo que ocupaba varias líneas se une con " · "; el coste de una entrada cierra la línea del título | 2026-12-01 | motivo no registrado | [P][PR] |
| D5 | Título del diálogo = la acción y su objeto ("Eliminar entrada", "Mover a la papelera"), nunca una pregunta | 2026-12-01 | Revisión del owner de la 0.15.0; motivo no registrado | [PR][D `03`] |
| D6 | Botón principal = el verbo; repite el título si cabe junto a "Cancelar", si no solo el verbo; destructivos en color de error | 2026-12-01 | Que los dos botones queden en una línea | [PR][D `03`] |
| D7 | Línea gris de contexto solo cuando el texto no nombra ya el objeto | 2026-12-01 | motivo no registrado | [PR][D `03`] |
| D8 | Avisos antes de guardar: titulados con lo que pasa ("Repostaje inusual") y "Guardar igualmente" como botón de texto | 2026-12-01 | Para no invitar a aceptar | [PR][D `03`] |
| D9 | Campos de diálogo con borde, como los de los formularios | 2026-12-01 | motivo no registrado | [PR][D `03`] |
| D10 | `review/` pasa a `.gitignore` | 2026-12-01 | Capturas de una sesión en el teléfono con datos personales | [H §8.2][PR][G `.gitignore`] |

## Alternativas descartadas en este paso

- Un PR por arquetipo (el paso 14a preveía cuatro PR posteriores: detalles,
  formularios, listas, diálogos): formularios, listas y diálogos van juntos
  (D1); motivo no registrado [P (14a)][P][H §8.2].

## Reglas de dominio introducidas

Ninguna regla de dominio. Reglas de UI de `Docs/03` "Formularios, listas y
diálogos" y `Docs/07` "Arquetipos": los tres arquetipos aplicados en toda la
app y las reglas de diálogos D5–D9 [D].

## Impacto en datos

- Esquema y migración: sin cambios [P][PR].
- Paquete de copia / Drive: sin cambios [P].
- ARB (en / es / it): etiquetas de sección y títulos de diálogo añadidos,
  títulos en forma de pregunta eliminados; los mensajes de borrar un vehículo
  dicen "se moverán a la papelera" [PR][D `03`].

## Criterios de aceptación

- Plan de la Pass 0 en `review/plan.md` con formularios, listas y diálogos
  mapeados, cambios de ARB y tests afectados [P].
- Tests de widgets actualizados solo por estructura, explicados en el commit;
  `layout_test` cubre cada formulario a 360 dp con texto ×2 [P].
- Puertas en verde; aprobación del owner por número y sección en
  `review/14cde.html` y "PR" antes del ciclo §10 [P].

## Prueba en el teléfono

Capturas antes (versión instalada) y después en claro y oscuro en el
teléfono del owner, revisadas por él y ajustadas tras la revisión [P][PR].
Sin captura, cubiertos solo por tests de widgets: la lista de la Papelera y
sus dos diálogos, la lista de archivados y la fila "Archivados (n)", el
diálogo de importación y el de subir sobre una copia más nueva (no había esos
datos en el teléfono) [PR].

## Desviaciones durante la implementación

- Diálogos: el brief pedía título = verbo y siempre una línea de contexto;
  tras la revisión, título = acción y objeto y contexto solo si aporta
  (D5–D7) [P][PR].
- Formulario de vehículo con una tarjeta Kilometraje (km actual, solo al
  crear), que el brief no listaba [P][D `03`].
- Formulario de entrada: Repostaje antes de Detalle (en un repostaje el
  importe va en su tarjeta) y una tarjeta Adjuntos [P][D `03`].
- Lectura del cuentakilómetros: tarjeta Lectura con km y fecha, sin nota [D `03`].
- Lista de propietarios: segunda línea teléfono o email, no "N vehículos" del
  brief [P][D `03`].
- `ListSections` construye de forma perezosa y gana sección sin título,
  `footer` y 8 dp sobre las cabeceras; `SectionHeader` con semántica de
  encabezado; `ListRow` gana `value`, `moreLines`, `thirdLineMaxLines`;
  `ActionDialog` gana `destructive` y `filled` [PR].
- Arreglo hallado por un test de layout nuevo: el desplegable del motivo de
  archivo desbordaba su diálogo a 360 dp con texto ×2 [PR].

## Enlaces a Docs/

- [`../../03_features.md`](../../03_features.md), "Formularios, listas y diálogos (pasos 14c, 14d y 14e)".
- [`../../07_design_and_theming.md`](../../07_design_and_theming.md), "Arquetipos".
- [`../../08_recordatorios.md`](../../08_recordatorios.md), "Pantallas".
- [`../../../CLAUDE.md`](../../../CLAUDE.md), §4 "Archetype widgets".

## Fuentes

- [P] [`../prompts/P14cde_UI_forms_lists_dialogs.md`](../prompts/P14cde_UI_forms_lists_dialogs.md)
  y, para el plan de cuatro PR, [`../prompts/P14a_REFACTOR_shared_widgets.md`](../prompts/P14a_REFACTOR_shared_widgets.md).
- [PR] Cuerpo del PR #29 (merge `33cbcb3`, 2026-12-01).
- [H] §8.2 (paso 14) de
  [`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md).
- [D] `Docs/03_features.md` en el commit `33cbcb3`.
- [G] `.gitignore` en `main`.

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 03_features.md § Formularios, listas y diálogos (pasos 14c, 14d y 14e)

Destino: PRD-14cde

Introducción original (se queda "**Todos** los formularios, las listas de registros y los diálogos de confirmación siguen los arquetipos de `07_design_and_theming.md` ("Arquetipos"), con el mismo aspecto en toda la app."):

> Desde la versión 0.15.0 **todos** los formularios, las listas de registros y
> los diálogos de confirmación siguen los arquetipos de
> `07_design_and_theming.md` ("Arquetipos"), como ya hacían las pantallas de
> recordatorios. No cambia lo que hace cada pantalla: mismos campos, mismas
> validaciones, mismos textos y mismas acciones, agrupados y con el mismo
> aspecto en toda la app.

### 03_features.md § Formularios, listas y diálogos — Listas

Destino: PRD-14cde

Original (ahora: "los datos de una misma línea se unen con " · ". Las listas agrupadas llevan cabeceras de sección."):

> lo que
> antes ocupaba varias líneas se une con " · ". Las listas agrupadas llevan las
> cabeceras de sección que ya tenían.
