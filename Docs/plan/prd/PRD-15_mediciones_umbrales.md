# PRD-15 — Mediciones con umbrales

| Campo | Valor |
| --- | --- |
| Estado | `borrador` |
| Fecha | 17-12-2026 (creado como borrador) |
| Paso | 15 |
| Versión | no registrado (por la convención, la siguiente minor tras el 13b) |
| Esquema | no registrado (si hace falta migración está abierto) |
| PR | — |
| Rama | no registrado |
| Fuente original | sin prompt todavía |
| Horas | est. no registrado / real — |

## Problema / objetivo

Registrar mediciones de componentes del vehículo con un umbral que avise.
Lo único decidido está en "Decisiones"; todo lo demás está en "Preguntas
abiertas".

## Alcance

Solo lo decidido (D1–D3). El resto, abierto.

## Fuera de alcance

- IA dentro de la app (principio permanente; la carga desde el manual se
  hace fuera, como la de los recordatorios). [H §8.1] [D `../00_documento_base.md`]

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Los umbrales salen del documento técnico / manual de uso del vehículo. | sin fecha | motivo no registrado | [H §8.1] |
| D2 | Los umbrales son modificables, como los recordatorios. | sin fecha | motivo no registrado | [H §8.1] |
| D3 | Se cargan con el mismo mecanismo de carga desde el manual que los recordatorios (la IA trabaja fuera de la app, sobre un paquete exportado; `Docs/08`, "Carga desde el manual"). | sin fecha | motivo no registrado | [H §8.1] |

## Alternativas descartadas en este paso

Ninguna registrada.

## Reglas de dominio introducidas

Ninguna decidida todavía.

## Impacto en datos

Abierto (ver preguntas 1 y 2).

## Criterios de aceptación

No registrado.

## Prueba en el teléfono

No registrado.

## Desviaciones durante la implementación

—

## Preguntas abiertas

1. ¿Hace falta migración del esquema? ¿Las mediciones son una tabla
   propia, campos de `log_entries` o otra cosa?
2. ¿Viajan las mediciones y sus umbrales en el paquete de copia y en las
   propiedades de Drive (recuentos del manifiesto)?
3. ¿Qué magnitudes se miden (dibujo del neumático, grosor de pastillas,
   tensión de la batería, presión, temperatura…) y es una lista cerrada,
   como `ReminderKind`, o abierta?
4. ¿Cómo se registra una medición: como un tipo de entrada del historial
   (el tipo "control" existe en el esquema pero el formulario no lo
   ofrece), desde un recordatorio, o en una pantalla propia?
5. ¿Qué hace la app cuando el último valor cruza el umbral: estado y
   color dentro de la app, aparición en la agenda de Inicio, notificación
   del teléfono, o varias?
6. ¿Un umbral es solo inferior, o también puede ser superior?
7. ¿Tiene el umbral dos capas como los recordatorios (referencia del
   manual + aplicado con motivo obligatorio y su historial de cambios)?
8. ¿Qué relación hay entre una medición y un recordatorio del mismo
   componente (p. ej. pastillas por km frente a pastillas por grosor)?
9. ¿Se distingue "control" de "sustitución" (ver Antecedentes) y, si es
   así, qué pone a cero cada uno?
10. ¿Cómo se ve la tendencia (lista de valores, gráfico) y dónde (ficha
    del vehículo, Informes)?
11. ¿Qué cambia en el runbook "Carga desde el manual" de `Docs/08` y en
    `/load-reminders` para cargar umbrales?
12. ¿Las mediciones de un vehículo archivado siguen la misma regla de solo
    lectura?

## Antecedentes (texto mudado desde Docs/, diseño previo sin confirmar)

Este texto estaba en `Docs/` como funcionalidad prevista y salió de allí el
17-12-2026, porque `Docs/` solo describe la app tal como es. Es el diseño
conceptual de la fundación y no constituye una decisión de este paso.

De `Docs/04_maintenance_logic.md`, sección "Control con medición":

> ## Control con medición
>
> *Previsto, no implementado todavía (paso de las mediciones).*
>
> Registra un valor numérico inspeccionado en una fecha/km determinados,
> construyendo un **historial de valores** en el que se ve la tendencia (p. ej.
> dibujo del neumático 7 → 5 → 3 mm).
>
> - Magnitud (dibujo del neumático, grosor de las pastillas, tensión de la
>   batería, ...)
> - Valor + unidad (mm, V, ...)
> - **Umbral de alarma** opcional: si el último valor baja del umbral, la app
>   avisa. Útil para anticipar una sustitución antes de que salte un
>   vencimiento fijo.

De `Docs/03_features.md`, sección "Recordatorios y notificaciones":

> - **Previsto (14+):** los documentos del propietario y del vehículo con
>   vencimiento, y los controles con medición con **umbral**, que avisarán
>   cuando el último valor baje del umbral.

(Los documentos con vencimiento están descartados: ver el
[intake](../01_intake.md).)

De `Docs/06_settings_and_i18n.md`, sección "Unidades de medida":

> Desde el paso 12 el volumen y el consumo tienen pantallas
>   (repostajes e Informes); temperatura y presión todavía no (paso 14 o
>   posterior): existen el ajuste, el formateador y sus pruebas.

El resto del texto mudado sobre mediciones (modelo de datos, tipos de
entrada) está en el anexo al final de este PRD.

## Enlaces a Docs/

- [`../../04_maintenance_logic.md`](../../04_maintenance_logic.md) — lógica de mantenimiento.
- [`../../08_recordatorios.md`](../../08_recordatorios.md) — recordatorios y "Carga desde el manual".
- [`../../06_settings_and_i18n.md`](../../06_settings_and_i18n.md) — unidades (temperatura y presión ya tienen ajuste y formateador).

## Fuentes

- [H §8.1] Hechos registrados por el owner el 17-12-2026
  ([`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md), §8.1).
- Antecedentes: texto literal de `Docs/` en `main` a 17-12-2026 (commit `2b6aebb`).

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 02_data_model.md § Tablas › LogEntry › tipos y sus códigos

Destino: PRD-15

Original:

> - **Tipos y sus códigos:** mantenimiento (`maintenance`), reparación
>   (`repair`), vencimiento legal (`legalDue`), repostaje (`refuel`), gasto
>   (`expense`), control con medición (`measuredCheck`), control genérico
>   (`genericCheck`) y nota (`note`). El control con medición existe en el
>   esquema pero **el formulario todavía no lo ofrece**: sin su medición sería
>   un control genérico. Llegará con el paso de las mediciones.

Quitado: "todavía " y la frase "Llegará con el paso de las mediciones."

### 02_data_model.md § Tablas › Measurement (control con medición)

Destino: PRD-15

Sección entera quitada (título incluido):

> ### Measurement (control con medición)
>
> *Previsto, no implementado todavía (paso de las mediciones).*
>
> Campo extra para las entradas de tipo "control con medición". Registra un valor
> numérico inspeccionado, alimentando el historial de valores a lo largo del
> tiempo.
>
> - Referencia a la LogEntry
> - Magnitud medida (p. ej. dibujo del neumático, grosor de las pastillas,
>   tensión de la batería)
> - Valor numérico
> - Unidad de medida (mm, V, ...)
> - **Umbral de alarma** opcional: si el valor baja del umbral, la app avisa.
