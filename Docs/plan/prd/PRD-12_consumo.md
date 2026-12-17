# PRD-12 — Consumo, campos del repostaje e Informes

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-11-02 |
| Paso | 12 |
| Versión | `0.12.0+14` |
| Esquema | v10 |
| PR | [#23](https://github.com/javymv87/Vehicle-History/pull/23) |
| Rama | `feature/fuel-consumption` |
| Fuente original | [`../prompts/P12_FEAT_fuel.md`](../prompts/P12_FEAT_fuel.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Dar a los repostajes sus campos de carburante (cantidad, depósito lleno,
repostaje olvidado, carburante en los bifuel) y calcular el consumo, sin
guardarlo nunca, por la cadena de llenos sobre el km del cuentakilómetros que
cada repostaje ya pide. Añadir una sección de Informes de solo lectura en la
ficha del vehículo y auditar la coherencia de toda la documentación con los
pasos 5–12 [P].

## Alcance

- Esquema v10: cuatro columnas nulas en `log_entries` y migración v9 → v10
  que rellena los repostajes existentes [P][PR].
- Servicio de cadenas en Dart puro, con filtros por fechas y por km [P][PR].
- Formulario del repostaje con el triángulo importe / cantidad / precio,
  avisos suaves y aviso tras guardar; sección Consumo en el detalle [P][PR].
- Pestaña Informes con filtro común y tres informes: consumo, gasto en
  carburante, distancia frente al tiempo [P][PR].
- La pestaña Kilometraje muestra los días desde la lectura anterior [P][PR].
- Auditoría de coherencia de `Docs/00`–`07`, `README.md` y `CLAUDE.md` [P][PR].

## Fuera de alcance

- Gráficos y cualquier librería de gráficos: aplazados; sin dependencias
  nuevas [P][H §8.2].
- Proyección km/día para recordatorios: no se construye ni se dejan
  enganches [P D8][H §8.3].
- Recordatorios, mediciones, catálogo e informe PDF: pasos posteriores [P].

## Decisiones

Fecha = día del merge; las decisiones del prompt son anteriores, en fecha no
registrada.

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Método de la cadena de llenos con el odómetro total: un tramo va de un lleno al siguiente lleno del mismo carburante; km = diferencia de km; cantidad = la del cierre + los parciales intermedios. Sustituye el método de "km parciales por lleno" | 2026-11-02 | Se tiene en cuenta que pueden olvidarse repostajes | [P][H §8.2] |
| D2 | La media solo usa tramos calculables y nunca estima | 2026-11-02 | "sería suponer" (Javier) | [H §8.2][P] |
| D3 | Media del vehículo = cantidad total ÷ km totales, no media de consumos | 2026-11-02 | motivo no registrado | [P][PR] |
| D4 | Tramo sospechoso: con ≥ 3 tramos calculables en la cadena, desviación > 40 % de la media de la cadena; se marca en ámbar, nunca se excluye | 2026-11-02 | motivo no registrado | [P][C] |
| D5 | Un tramo pertenece al filtro solo si apertura **y** cierre caen dentro (el prompt decía solo el cierre) | 2026-11-02 | Un tramo que cruza el borde no se reparte, "sería suponer" | [H §8.2][PR][D] |
| D6 | Línea de cobertura "X km de Y" en el informe de consumo | 2026-11-02 | Hacer visible lo que no se pudo calcular | [P][H §8.2] |
| D7 | Filtro por fechas o por km, nunca los dos; estado de pantalla, no ajuste | 2026-11-02 | motivo no registrado | [P][H §8.2] |
| D8 | El consumo es un informe dentro de "Informes" en el detalle del vehículo, no una pestaña propia | 2026-11-02 | motivo no registrado | [H §8.2] |
| D9 | Tipo de combustible único en la ficha (bifuel es un solo valor) y bloqueado si hay repostajes vivos incompatibles, con el número en el mensaje | 2026-11-02 | motivo no registrado | [P D2][H §8.2][PR] |
| D10 | Eléctrico = solo gasto: sin campos de carburante ni informe de consumo | 2026-11-02 | motivo no registrado | [P D2][H §8.2] |
| D11 | GNC en kg, sin conversión; consumo en kg/100 km o km/kg (con mpg, km/kg) | 2026-11-02 | motivo no registrado | [P D2] |
| D12 | Precio por unidad solo en el formulario, con 3 decimales, nunca guardado | 2026-11-02 | motivo no registrado | [P D3][H §8.2] |
| D13 | La migración rellena por SQL sin tocar `updated_at` ni escribir auditoría | 2026-11-02 | Así Drive no ve un cambio local | [H §8.2][PR] |
| D14 | Avisos que no bloquean: precio fuera de 0,5–3,5 €/L (o €/kg), cantidad > 200 L (o kg) | 2026-11-02 | motivo no registrado | [P D4][C] |
| D15 | La regla de consumo de CLAUDE.md §5 se sustituye por la cadena de llenos | 2026-11-02 | motivo no registrado (el PR lo da como decisión explícita) | [PR] |

## Alternativas descartadas en este paso

- Método antiguo de `Docs/04`: km del viaje ÷ litros por lleno, sin total
  automático. Retirado [P D1].
- Proyección km/día para recordatorios (descartada el 29 de octubre de 2026)
  [P D8][H §8.3].
- Guardar el precio por unidad o el consumo [P D3].

## Reglas de dominio introducidas

- Tramo no calculable (se lista, nunca entra en medias): "me salté uno" en un
  repostaje del tramo salvo el de apertura, parcial sin cantidad, falta de km,
  km que no aumentan, cantidad 0 [D `04` "La cadena de llenos"].
- Solo un lleno con cantidad abre o cierra un tramo; el primer lleno no tiene
  tramo ("A partir del siguiente lleno verás el consumo") [D][P].
- Coste por distancia no calculado si falta algún importe del tramo [D].
- Sin cantidad, un repostaje es solo gasto y queda fuera de la cadena [P D4].
- "Me salté uno" solo se marca desde el formulario; los informes nunca
  escriben [P D5].
- El km de un repostaje no alimenta el historial de kilometraje [D].
- El gasto en carburante es la suma de importes escritos; no infiere nada [D].

## Impacto en datos

- Esquema y migración: v10 añade `volume` (REAL, `CHECK ≥ 0`, litros o kg con
  GNC, redondeado a 3 decimales), `full_tank`, `missed_previous` y `fuel`
  (`petrol`, `diesel`, `lpg`, `cng`, `other`). La migración da a cada
  repostaje existente (también borrados) el carburante principal del
  vehículo, `full_tank = 1` y `missed_previous = 0`; copia previa, test de
  integridad con fixture v9 de todos los combustibles y volcado de esquema
  [P D3][PR][D CLAUDE.md §2].
- Paquete de copia / Drive: las columnas viajan como las demás; un paquete v9
  se importa y migra; sin cambio de manifiesto [P D9][PR].

## Criterios de aceptación

Los nueve puntos del guion de la Pass 6 del prompt: migración sin cambios en
los datos existentes; triángulo; lleno / parcial / lleno con cifras iguales
en el aviso y en Informes; "me salté uno" invalida y restaura el tramo;
unidades imperiales; filtros; export / import y subida a Drive; borrar con
Deshacer [P]. Puertas: `flutter analyze` limpio, 840 tests en verde [PR].

## Prueba en el teléfono

En el Xiaomi del owner, instalada sobre `0.11.0+13`: migración de los datos
reales, triángulo, cadena lleno / parcial / lleno, cambio de "me salté uno",
unidades imperiales, filtros de Informes, export / import y subida a Drive
[PR].

## Desviaciones durante la implementación

- Pertenencia al filtro: apertura y cierre dentro, no solo el cierre (D5)
  [PR][D].
- Sospechoso respecto a la media de la cadena (por carburante, sin filtro),
  no "del vehículo" [D][C].
- El informe "Km frente a tiempo" se llama "Distancia frente a tiempo", porque
  la distancia se muestra en la unidad elegida; el modo "Tramo de km" del
  filtro se llama "Cuentakilómetros" [D `03` "Informes de la ficha del
  vehículo"].
- Tras guardar, un único aviso de unos 8 s que integra la oferta de
  actualizar el cuentakilómetros o el botón "Ver" [D `03` "Repostajes"].
- Gasto en carburante: precio medio por carburante en los bifuel (no se
  mezclan €/L y €/kg) [D].

## Enlaces a Docs/

- [`../../04_maintenance_logic.md`](../../04_maintenance_logic.md), "Repostajes y consumos".
- [`../../03_features.md`](../../03_features.md), "Repostajes" e "Informes de la ficha del vehículo".
- [`../../02_data_model.md`](../../02_data_model.md), "Repostaje (esquema v10)".
- [`../../../CLAUDE.md`](../../../CLAUDE.md), §2 "Refuels" y "Consumption", §5 "Fuel economy".

## Fuentes

- [P] [`../prompts/P12_FEAT_fuel.md`](../prompts/P12_FEAT_fuel.md), D1–D9 y passes.
- [PR] Cuerpo del PR #23 (merge `0788128`, 2026-11-02).
- [H] Hechos del owner, §8.2 (paso 12) y §8.3 de
  [`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md).
- [D] `Docs/02`, `03`, `04` y `CLAUDE.md` en el commit `0788128`.
- [C] `lib/data/models/fuel_consumption.dart`, `report_filter.dart`, `refuel.dart`.

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 03_features.md § Repostajes

Destino: PRD-12

> - Los repostajes anteriores al paso 12 se abren con la cantidad vacía y los
>   valores por defecto, y se pueden completar.

### 04_maintenance_logic.md § Repostajes y consumos › La cadena de llenos

Destino: PRD-12 (migración v9 → v10, `AppDatabase.fillExistingRefuels`)

> - Los repostajes registrados antes del paso 12 recibieron el carburante
>   principal del vehículo y "depósito lleno", pero no tienen cantidad: no
>   forman tramos hasta que el usuario los completa.

## Anexo — texto mudado desde CLAUDE.md (17-12-2026)

Texto que estaba en `CLAUDE.md` y salió de allí el 17-12-2026, al adelgazarlo ([IN-53](../01_intake.md#in-53)). Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### §5 Domain rules › Fuel economy (introducción)

Destino: PRD-12 (D15). Ahora `CLAUDE.md` §5, "Fuel economy", sin la frase histórica.

> Decided in step 12; it replaces the earlier per-fill-up rule (trip km ÷
> litres, no automatic total).
