# PRD-14b — Arquetipo de detalle en las pantallas de detalle

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-11-09 |
| Paso | 14b |
| Versión | `0.14.0+18` |
| Esquema | sin cambios (v11) |
| PR | [#27](https://github.com/javymv87/Vehicle-History/pull/27) |
| Rama | `refactor/detail-archetype` (el prompt pedía `ui/details`) |
| Fuente original | [`../prompts/P14b_UI_detail_archetype.md`](../prompts/P14b_UI_detail_archetype.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Llevar la regla del detalle de recordatorio ("una tarjeta por pregunta", la
pregunta más importante primero, 20 dp entre tarjetas, sin etiquetas que
repitan el valor) a las otras tres pantallas de detalle: la pestaña Ficha del
vehículo, el detalle de una entrada y la ficha del propietario, usando solo
los widgets del paso 14a [P].

## Alcance

- Ficha del vehículo: tarjeta del cuentakilómetros, IDENTIFICACIÓN, MOTOR Y
  COMBUSTIBLE, propietario como fila en su tarjeta, notas del fabricante
  [P][PR].
- Detalle de entrada: cabecera con icono, vehículo y "Cerró: …"; tarjeta de
  estado con la descripción y la cuadrícula de valores; tarjeta CONSUMO en
  los repostajes; ADJUNTOS (n) [P][PR].
- Ficha del propietario: cabecera con nombre y teléfono · email; vehículos
  en `ListSections` con "Archivados (n)" plegado; DATOS PERSONALES; notas;
  DOCUMENTOS (n) [P][PR].
- Ampliación de widgets compartidos con su test de humo [P][PR].
- `Docs/03`, `Docs/07`, `Docs/08`, `Docs/00`, README y línea de versión de
  `CLAUDE.md` [P][PR].
- Página de revisión `review/14b.html` con antes / después en claro y oscuro,
  sin commitear [P][H §8.2].

## Fuera de alcance

- Cambios de esquema, repositorio, DAO, lógica de providers o significado de
  claves ARB [P][PR].
- Formularios, listas y diálogos: pasos 14c–14e [P (14a) "Why"].
- Crear, editar o borrar datos durante las capturas [P Pass 3].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Toda información visible antes sigue visible (puede moverse o plegarse) | 2026-11-09 | motivo no registrado | [P][PR] |
| D2 | Si a un widget compartido le falta una opción, se amplía el widget con su test de humo; nunca se copia | 2026-11-09 | Regla de `Docs/07` "Arquetipos" | [P][D] |
| D3 | Ejecución sin el owner: Pass 0 con STOP; Pass 1–3 seguidas, un commit local por pass, sin push | 2026-11-09 | El owner estaba fuera | [P] |
| D4 | Revisión por número en `review/14b.html` ("N ok" / "N rehacer: …") y PR solo cuando el owner dice "PR" | 2026-11-09 | motivo no registrado | [P][H §8.2] |
| D5 | Se quita de la Ficha la nota "Solo se cambia desde la pestaña Kilometraje" (`vehicleKmNote` eliminada) | 2026-11-09 | Decisión del owner en la revisión; motivo no registrado | [PR][D `03`] |
| D6 | Tarjeta de estado de la entrada sin tinte y con valores sin etiqueta (cada uno lleva su unidad) | 2026-11-09 | motivo no registrado | [PR][D `03`] |
| D7 | La barra del propietario deja de repetir el nombre (está en la cabecera) | 2026-11-09 | motivo no registrado | [PR][D `03`] |
| D8 | `StatusCard` (estado opcional, `facts`, `textValue`), `ListSections` (`embedded`, `foldedIcon`), `DetailField.row` (único constructor), `AppCard` (`padding`, tinta de filas pulsables, `action`: botón de 40 dp sobre la fila de la etiqueta sin hacerla más alta); `AttachmentsSection` con `inset` | 2026-11-09 | Opciones que faltaban para las tres pantallas | [PR] |

## Alternativas descartadas en este paso

no registrado

## Reglas de dominio introducidas

Ninguna regla de dominio. La regla de UI aplicada es la de `Docs/07` "Una
tarjeta por pregunta" [P][D].

## Impacto en datos

- Esquema y migración: sin cambios [P][PR].
- Paquete de copia / Drive: sin cambios [P].
- l10n: 7 claves nuevas en it / es / en; `vehicleKmNote` eliminada [PR].

## Criterios de aceptación

- Cada campo y sección de hoy mapeado a un bloque del brief en el plan de la
  Pass 0 [P].
- Tests de widgets: solo se actualizan los buscadores de la estructura que se
  movió, cada cambio explicado en el cuerpo del commit [P][PR].
- `layout_test` cubre la pestaña Ficha y un detalle de repostaje a 360 dp con
  texto ×2 [PR].
- Puertas en verde; aprobación del owner por número en la página de revisión
  [P][PR].

## Prueba en el teléfono

Capturas antes (0.13.2) y después en claro y oscuro en el teléfono del owner:
Ficha del Punto, detalle de un mantenimiento y de un repostaje, ficha del
propietario; revisión del owner por número en `review/14b.html` [P][PR][H §8.2].

## Desviaciones durante la implementación

- La nota del km de la Ficha se elimina en la revisión (D5): única
  información que deja de verse [PR].
- Tarjeta del cuentakilómetros: "Lectura del <día>"; el brief pedía también
  el origen ("desde una entrada"). Archivado: tarjeta gris con "Archivado ·
  <día>" [P][PR][D `03`].
- Detalle de entrada: sin tinte `ok` en un repostaje válido (el brief lo
  pedía); el estado del tramo va como `StateLine` en la tarjeta CONSUMO, con
  carburante, depósito lleno y "me salté uno" [P][PR][D `03`].
- La tarjeta "Medición" del brief no se hizo; en ese momento no había
  controles con medición (paso 15). Lo que se decidió en la Pass 0: no
  registrado [P][D].
- IDENTIFICACIÓN y MOTOR Y COMBUSTIBLE muestran los campos que existen
  (matrícula, marca, modelo, versión, año, nombre común; tipo, combustible,
  aceite recomendado), no VIN, color, cilindrada ni potencia del brief [P][D `03`].
- Propietario: cada archivado de la sección plegada lleva un chip con motivo
  y mes ("Vendido · mar 2024"), que el brief no mencionaba; DATOS PERSONALES
  son nacimiento y nacionalidad, no dirección ni código fiscal [P][PR][D `03`].
- Rama `refactor/detail-archetype` en lugar de `ui/details` [P][PR].

## Enlaces a Docs/

- [`../../03_features.md`](../../03_features.md), "Pantallas de detalle (paso 14b)".
- [`../../07_design_and_theming.md`](../../07_design_and_theming.md), "Una tarjeta por pregunta" y "Arquetipos".
- [`../../08_recordatorios.md`](../../08_recordatorios.md), línea "Cerró: …".
- [`../../../CLAUDE.md`](../../../CLAUDE.md), §4 "Archetype widgets".

## Fuentes

- [P] [`../prompts/P14b_UI_detail_archetype.md`](../prompts/P14b_UI_detail_archetype.md).
- [PR] Cuerpo del PR #27 (merge `54ba1e9`, 2026-11-09).
- [H] §8.2 (paso 14) de
  [`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md).
- [D] `Docs/03_features.md` en el commit `54ba1e9`.

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 03_features.md § Pantallas de detalle (paso 14b)

Destino: PRD-14b

Texto original de la introducción (la parte vigente se queda reescrita sin las marcas; lo quitado es "Desde la versión 0.14.0", "Muestran lo mismo que antes, reordenado;" y "siguen"):

> Desde la versión 0.14.0 la pestaña Ficha del vehículo, el detalle de una
> entrada y la ficha del propietario siguen el arquetipo de detalle
> (`07_design_and_theming.md`, "Una tarjeta por pregunta" y "Arquetipos"):
> una tarjeta por pregunta, la más importante arriba, 20 dp a los lados y
> entre bloques, y solo los campos rellenos. Muestran lo mismo que antes,
> reordenado; las acciones siguen en la barra y en su menú ⋮.

### 03_features.md § Pantallas de detalle (paso 14b) — Ficha del vehículo, tarjeta del cuentakilómetros

Destino: PRD-14b

> desde 0.14.0 sin la nota "Solo se cambia desde la pestaña
> Kilometraje" (decisión del owner en la revisión).
