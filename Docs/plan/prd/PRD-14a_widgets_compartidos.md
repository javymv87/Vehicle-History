# PRD-14a — Widgets compartidos de los arquetipos

> Superado en parte por PRD-14cde (el título del diálogo pasa a ser la acción y su objeto, con línea de contexto solo si aporta).

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-11-04 |
| Paso | 14a |
| Versión | `0.13.2+17` |
| Esquema | sin cambios (v11) |
| PR | [#26](https://github.com/javymv87/Vehicle-History/pull/26) |
| Rama | `refactor/shared-widgets` |
| Fuente original | [`../prompts/P14a_REFACTOR_shared_widgets.md`](../prompts/P14a_REFACTOR_shared_widgets.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Las pantallas de recordatorios (PR #25) son la referencia visual de la app y
el owner quiere que todos los tipos de pantalla las sigan. Este paso es la
base: mover sus piezas a `lib/shared/widgets/`, con nombre, compartidas y
documentadas, sin cambiar ni un píxel; las pantallas de recordatorios son su
primer consumidor [P "Why"].

## Alcance

- Extraer `AppCard` (con `AppCardTint`), `SectionLabel`, `StatusCard` (y
  `twoAxes`), `StateLine` (y `heading`), `AppChip`, `ListRow`,
  `ListSections`, `EmptyState`, `HistoryLine`, `ActionDialog` y
  `FormSection`; `ActionLabel` se queda como estaba [P][PR].
- Reconstruir las pantallas de recordatorios sobre ellos y borrar las copias
  locales (`reminder_card.dart`, `ReminderChip`, `_Hero`, `_Axis`,
  `_Context`) [PR].
- Un test de humo por widget compartido, en claro y oscuro [P][PR].
- `Docs/07` sección "Arquetipos"; `CLAUDE.md` §4 apunta a ella; versión en
  `Docs/00` y README [P][PR].

## Fuera de alcance

- Cualquier cambio visual, de comportamiento, de provider, de repositorio o
  de claves ARB [P Pass 0].
- Aplicar los arquetipos a las demás pantallas: pasos 14b–14e [P "Why"].
- Cambios de esquema [P].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Homogeneizar todas las pantallas a partir del detalle de recordatorio, en un paso 14 por arquetipos | 2026-11-04 | Lo quiso Javier; motivo no registrado | [H §8.2][P] |
| D2 | 14a no cambia ningún píxel: las pantallas de recordatorios se ven exactamente como en 0.13.1 | 2026-11-04 | Ser la base de los pasos siguientes | [P] |
| D3 | Nombres de los widgets fijados por el prompt | 2026-11-04 | motivo no registrado | [P] |
| D4 | Un widget recibe roles del tema, nunca colores literales: `ColorScheme` o la extensión `StatusColors` existente (`lib/app/theme/status_colors.dart`) | 2026-11-04 | motivo no registrado | [P][PR][D `07`] |
| D5 | Regla: una pantalla nueva o rehecha usa estos widgets; si uno no sirve, se amplía, no se copia | 2026-11-04 | motivo no registrado | [P][D `07`] |
| D6 | Donde el documento y el código difieran en valores, manda el código (16 dp de relleno, espaciado 0,8) | 2026-11-04 | motivo no registrado | [PR][D `07`] |
| D7 | `MessageView` pasa a llamarse `EmptyState` en las quince pantallas que lo usaban; `AsyncValueView` delega en él | 2026-11-04 | motivo no registrado | [PR] |
| D8 | Primera excepción a la prueba en el teléfono declarada por Javier: Claude Code comparó él solo las capturas al píxel | 2026-11-04 | motivo no registrado | [H §8.2] |

## Alternativas descartadas en este paso

- Sesión de estilo: descartada por Javier por "demasiado"; tema sin cambios
  (azul, Roboto, Material 3) (4 de noviembre de 2026) [H §8.2, §8.3].

## Reglas de dominio introducidas

Ninguna regla de dominio. Regla de UI: la de D5, recogida en `Docs/07`
"Arquetipos" [D].

## Impacto en datos

- Esquema y migración: sin cambios [P][PR].
- Paquete de copia / Drive: sin cambios [P].

## Criterios de aceptación

- Los tests de widgets existentes pasan sin cambios (`reminder_pages_test.dart`
  y `app_theme_test.dart` sin tocar) [P Pass 1][PR].
- Un test de humo por widget compartido, claro y oscuro
  (`test/widget/shared_widgets_test.dart`) [P][PR].
- Capturas de las pantallas de recordatorios iguales a las de 0.13.1 [P Pass 3].
- `dart format`, `flutter analyze` limpio, tests en verde [P][PR].

## Prueba en el teléfono

Excepción declarada por el owner (D8): no la hizo el owner. Claude Code
instaló sobre 0.13.1 y comparó seis pares de capturas claro / oscuro con cero
píxeles distintos [PR][H §8.2]. El prompt preveía enseñar las capturas al
owner para que confirmara [P Pass 3].

## Desviaciones durante la implementación

- Los colores de estado ya eran la extensión `StatusColors` en
  `lib/app/theme/`; no se creó `lib/shared/theme/state_colors.dart` [P][PR][D].
- `AppCard` con 16 dp de relleno (el prompt decía 16 × 18) y `SectionLabel`
  con espaciado 0,8 (el prompt decía 0,6): valores del código [PR].
- `EmptyState` nace renombrando `MessageView`, no moviéndolo desde
  `async_value_view.dart` [P][PR].
- `StateLine` gana la variante `heading` (icono 20 dp, `titleSmall` 600);
  `reminderStatusStyle` devuelve también el tinte de la tarjeta [PR][D `07`].
- La validación en el teléfono la hizo Claude Code, no el owner (D8) [H §8.2].

## Enlaces a Docs/

- [`../../07_design_and_theming.md`](../../07_design_and_theming.md), "Arquetipos".
- [`../../08_recordatorios.md`](../../08_recordatorios.md), "Pantallas" (primer consumidor).
- [`../../../CLAUDE.md`](../../../CLAUDE.md), §4 "Archetype widgets".

## Fuentes

- [P] [`../prompts/P14a_REFACTOR_shared_widgets.md`](../prompts/P14a_REFACTOR_shared_widgets.md).
- [PR] Cuerpo del PR #26 (merge `35c9b1b`, 2026-11-04).
- [H] §8.2 (paso 14) y §8.3 de
  [`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md).
- [D] `Docs/07_design_and_theming.md` en el commit `35c9b1b`.

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 07_design_and_theming.md § Arquetipos

Destino: PRD-14a (con las fechas de aplicación de PRD-14b y PRD-14cde)

> Desde la versión 0.13.2 las piezas con las que se construyeron las pantallas
> de recordatorios viven en `lib/shared/widgets/` y son el canon de **toda
> pantalla nueva o rehecha**. Hay cuatro tipos de pantalla, y desde la
> versión 0.15.0 **los cuatro están aplicados en toda la app**: el detalle
> desde la 0.14.0 y el formulario, la lista y el diálogo desde la 0.15.0
> (doc 03, "Formularios, listas y diálogos"). Una pantalla nueva no tiene
> otra forma que elegir:

Queda en Docs/07 así: "Las piezas de las pantallas viven en `lib/shared/widgets/` y son el canon de **toda pantalla nueva o rehecha**. Hay cuatro tipos de pantalla, y **los cuatro están aplicados en toda la app** (doc 03, "Pantallas de detalle" y "Formularios, listas y diálogos"). Una pantalla nueva no tiene otra forma que elegir:" (la remisión a "Pantallas de detalle" de doc 03 sustituye a "el detalle desde la 0.14.0").
