# PRD-16 — Informe PDF

| Campo | Valor |
| --- | --- |
| Estado | `borrador` |
| Fecha | 17-12-2026 (creado como borrador) |
| Paso | 16 |
| Versión | no registrado |
| Esquema | no registrado |
| PR | — |
| Rama | no registrado |
| Fuente original | sin prompt todavía |
| Horas | est. no registrado / real — |

## Problema / objetivo

Exportar un informe en PDF del vehículo. Lo único decidido está en
"Decisiones"; todo lo demás está en "Preguntas abiertas".

## Alcance

Solo lo decidido (D1–D2). El resto, abierto.

## Fuera de alcance

No registrado.

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | El informe es personalizable en qué incluir. | sin fecha | motivo no registrado | [H §8.1] |
| D2 | El informe es personalizable en el periodo: por fechas o por rango de km, como el filtro de Informes. | sin fecha | motivo no registrado | [H §8.1] |

## Alternativas descartadas en este paso

Ninguna registrada.

## Reglas de dominio introducidas

Ninguna decidida todavía.

## Impacto en datos

No registrado.

## Criterios de aceptación

No registrado.

## Prueba en el teléfono

No registrado.

## Desviaciones durante la implementación

—

## Preguntas abiertas

1. ¿Qué secciones se pueden incluir (gastos, entradas por tipo, consumo,
   km frente al tiempo, recordatorios, lecturas, adjuntos…) y cuáles
   vienen marcadas por defecto?
2. ¿Se pueden incluir o excluir las imágenes y los importes?
3. ¿Un informe es de un vehículo o puede abarcar varios?
4. ¿El filtro por fechas o por km se comporta exactamente como el de
   Informes (un tramo cuenta solo si apertura y cierre caen dentro) y es
   fechas **o** km, nunca los dos?
5. ¿Hay un informe "general" con toda la información del vehículo, pensado
   para la reventa?
6. ¿En qué idioma y con qué unidades se genera: los de la app en ese
   momento?
7. ¿Cómo sale el PDF del teléfono: "Guardar en…", "Compartir", o ambos (el
   canal nativo ya tiene `saveFile` y `shareFiles`)?
8. ¿Qué dependencia genera el PDF? (Ninguna está en la pila acordada de
   `CLAUDE.md`; se añade una sola, a petición, con la regla de las dos
   semanas.)
9. ¿Se puede generar el informe de un vehículo archivado?
10. ¿Hace falta guardar la configuración del último informe (ajustes) o se
    elige cada vez?

## Antecedentes (texto mudado desde Docs/, diseño previo sin confirmar)

Este texto estaba en `Docs/03_features.md` como funcionalidad prevista y
salió de allí el 17-12-2026, porque `Docs/` solo describe la app tal como
es. Es el diseño conceptual de la fundación y no constituye una decisión de
este paso.

> ### Informes en PDF
>
> *Previsto, no implementado todavía (paso 14 o posterior), sobre los informes
> de la ficha.*
>
> Todos los informes ofrecerán la opción **incluir / excluir imágenes** y, donde
> corresponda, **incluir / excluir importes**. La exportación de referencia es
> en **PDF** (adecuado para imprimir, enviar o entregar a un comprador).
>
> Informes previstos:
>
> - **Gastos** — por vehículo, por periodo, con totales. Incluye los gastos de
>   los mantenimientos (ver abajo) y los gastos genéricos.
> - **Entradas por tipo** — solo mantenimientos, solo repostajes, etc.; con la
>   opción de incluir o no los importes.
> - **Consumo de combustible** — el de la pestaña Informes (detalle del cálculo
>   en `04_maintenance_logic.md`).
> - **Km recorridos frente a tiempo** — basado en el historial de kilometraje
>   (`MileageReading`), como la pestaña Informes.
> - **General** — TODA la información de un vehículo en un único documento.
>   Pensado como registro completo para la reventa / cambio de titularidad. Es
>   un punto fuerte de la app.
>
> Los informes en PDF podrán generarse para **un** vehículo o para **varios**
> vehículos.

("Ver abajo" remitía a "Gastos dentro del mantenimiento", también mudado:
entrada del [intake](../01_intake.md).)

## Enlaces a Docs/

- [`../../03_features.md`](../../03_features.md) — "Informes de la ficha del vehículo" (filtro por fechas o por km).
- [`../../04_maintenance_logic.md`](../../04_maintenance_logic.md) — consumo por la cadena de llenos.

## Fuentes

- [H §8.1] Hechos registrados por el owner el 17-12-2026
  ([`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md), §8.1).
- Antecedentes: texto literal de `Docs/03_features.md` en `main` a
  17-12-2026 (commit `2b6aebb`).

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 01_concept_overview.md § Qué problema resuelve

Destino: PRD-16

Final del punto "Poder demostrar el historial…" (el informe exportable no existe; queda "Poder **demostrar** el historial de mantenimiento del vehículo — útil para la reventa o el cambio de titularidad."):

> - Poder **demostrar** el historial de mantenimiento del vehículo — útil para la
>   reventa o el cambio de titularidad — mediante un informe completo
>   exportable.

Texto quitado: "— mediante un informe completo exportable".

### 01_concept_overview.md § Las secciones de la app

Destino: PRD-16

Punto 6, segunda mitad:

> 6. **Informes** — desde el paso 12, en la ficha de cada vehículo: consumo,
>    gasto en carburante y distancia frente al tiempo; los informes en PDF
>    (gastos, por tipo, consumos, general) llegarán después.

Texto quitado: "desde el paso 12, " (va a la tabla) y "; los informes en PDF (gastos, por tipo, consumos, general) llegarán después".
