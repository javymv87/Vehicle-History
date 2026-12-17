# PRD-11 — Unidades de medida (ajustes, almacenamiento en SI, un solo formateador)

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-29 |
| Paso | 11 |
| Versión | `0.11.0+13` |
| Esquema | v9 |
| PR | [#22](https://github.com/javymv87/Vehicle-History/pull/22) |
| Rama | `feature/units` |
| Fuente original | [`../prompts/P11_FEAT_units.md`](../prompts/P11_FEAT_units.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Un ajuste global de unidades para que cada distancia, volumen, temperatura, presión y consumo
se escriba y se muestre en la unidad elegida, mientras la base de datos sigue guardando valores
SI; cambiar el ajuste nunca toca datos guardados [P] [PR].

## Alcance

- `UnitPreferences`, los cinco enums de unidad con códigos y factores, preajuste derivado y
  umbral amigable del salto grande (`lib/data/models/units.dart`) [PR].
- `UnitFormatter` / `QuantityFormatter` (`lib/shared/utils/unit_formatter.dart`) [PR].
- Cinco claves `unit_*` en `settings`, `watchMany` / `writeMany`, `unitPreferencesProvider` y
  acciones del controlador [PR].
- Sección Unidades en Ajustes [P] [PR].
- Barrido de la app: toda pantalla que mostraba o leía km pasa por el formateador [P] [PR].
- Esquema v9: columnas de distancia a `REAL` [PR].

## Fuera de alcance

- Pantallas de volumen, temperatura, presión y consumo: solo ajuste, formateador y tests (pasos
  12 y 14) [P] [PR].
- Dependencias nuevas: todo con `intl` y Dart [P].
- Cambios en el paquete o el manifest de la copia [P].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Todo se guarda en SI (km, litros, °C, bar); base de datos, repositorios, reglas de dominio y paquete de copia no conocen las unidades; la conversión solo en el borde de la interfaz. La moneda sigue siendo el euro fijo ("€/gal" con galones es lo esperado) | 2026-10-29 | motivo no registrado | [P] [PR] [H] §8.2 |
| D2 | Ida y vuelta exacta para el usuario (100 mi se ve 100 mi tras guardar): las cuatro columnas de distancia (`mileage_readings.km`, `log_entries.km`, `vehicles.current_odometer_km`, `vehicles.archived_km`) pasan a `REAL`, con los valores copiados tal cual | 2026-10-29 | motivo no registrado | [P] [PR] [H] §8.2 |
| D3 | Decimales mostrados: distancia 0, volumen 2, temperatura 1, presión 1 en bar y 0 en psi, consumo 1 | 2026-10-29 | motivo no registrado | [P] [D] |
| D4 | Cinco claves de texto: `unit_distance` (`km` / `mi`), `unit_volume` (`l` / `gal_us` / `gal_uk`), `unit_temperature` (`c` / `f`), `unit_pressure` (`bar` / `psi`), `unit_consumption` (`l_100km` / `km_l` / `mpg_us` / `mpg_uk`); sin fila = unidad SI; ninguna clave de preajuste | 2026-10-29 | motivo no registrado | [P] [C] |
| D5 | Preajustes derivados, nunca guardados: Internacional (km, l, c, bar, l_100km), Imperial (mi, gal_us, f, psi, mpg_us), Personalizado (cualquier otra combinación, se muestra pero no se elige). Tocar un preajuste escribe las cinco claves; cambiar una magnitud escribe solo esa y el preajuste se desmarca. `gal_uk` y `mpg_uk` solo en los selectores por magnitud | 2026-10-29 | motivo no registrado | [P] [D] [H] §8.2 [C] |
| D6 | Cambiar el volumen no cambia el consumo; si no casan, una nota discreta bajo el selector de consumo | 2026-10-29 | motivo no registrado | [P] [PR] |
| D7 | Un solo formateador por magnitud: formato con símbolo, solo valor, símbolo, `parse` a SI con cualquier separador decimal, texto de edición, `toDisplay` / `toSI`. `parse(sameAs:)` devuelve el valor guardado cuando se reescribe exactamente lo que se muestra | 2026-10-29 | Que un redondeo nunca deje una lectura por debajo de aquella de la que se copió | [P] [PR] |
| D8 | Factores: 1 mi = 1,609344 km; 1 gal EE. UU. = 3,785411784 L; 1 gal imperial = 4,54609 L; °F = °C × 9/5 + 32; 1 bar = 14,503773773 psi; mpg EE. UU. con el galón estadounidense, mpg imperial con el británico | 2026-10-29 | motivo no registrado | [P] [D] [C] |
| D9 | Ningún símbolo de unidad escrito a mano en pantallas, widgets, diálogos ni PDF; los símbolos son textos ARB; grep de símbolos sueltos antes de entregar | 2026-10-29 | motivo no registrado | [P] [PR] |
| D10 | Todo lo que muestra o pide una distancia se convierte (lecturas, lectura inicial, km finales del archivo, km de entradas, oferta "¿Actualizar el cuentakilómetros?", salto grande, banner y chip de archivo, cabecera, listas). Las reglas comparan en km; los umbrales mostrados se redondean a una cifra amigable (50.000 km → "30.000 mi"), en un solo sitio junto al formateador | 2026-10-29 | motivo no registrado | [P] [PR] [C] |
| D11 | Campos de distancia con el símbolo como sufijo, que aceptan números enteros en la unidad elegida | 2026-10-29 | motivo no registrado | [D] |
| D12 | Sección Unidades en Ajustes bajo idioma y tema: segmentos de preajuste y un tile con diálogo de opciones por magnitud; los cambios se aplican al momento, sin botón Guardar | 2026-10-29 | motivo no registrado | [P] [PR] |
| D13 | Las claves `unit_*` tienen ámbito `shared`, como `language` / `theme`: viajan en el paquete y una importación trae sus unidades | 2026-10-29 | Por coherencia | [PR] [H] §8.2 [D] |
| D14 | Paquete y manifest sin cambios: los valores ya son SI; dos teléfonos con unidades distintas ven los mismos datos | 2026-10-29 | motivo no registrado | [P] [D] |

## Alternativas descartadas en este paso

- Guardar las distancias como metros enteros (opción del STOP 0 frente a `REAL`) [P] [PR].
- Clave de preajuste guardada [P].

## Reglas de dominio introducidas

- Toda magnitud física se guarda en SI; las unidades son cosa de la interfaz y solo del
  formateador (`CLAUDE.md` §11 "Physical quantities") [P] [PR].
- Los umbrales de dominio se comparan en km; el usuario ve la cifra amigable de su unidad [P] [PR].

## Impacto en datos

- Esquema y migración: v8 → v9 recrea `mileage_readings`, `log_entries` y `vehicles` con
  `TableMigration` y copia cada fila tal cual; índices y claves foráneas comprobados por los tests
  de integridad (v8 → v9, toda la cadena y actualización real de un archivo v8) [PR].
- Paquete de copia / Drive: sin cambios en el paquete; las claves `unit_*` viajan en `settings`
  con ámbito `shared`; un paquete v8 se migra al importar [P] [PR].

## Criterios de aceptación

- Tests del formateador en todas las magnitudes y ambas direcciones, ida y vuelta exacta de
  valores representativos y lectura con coma o punto según el idioma [P]; tests de preajuste
  derivado [P].
- Entregado: tests de unidades y formateador (idas y vueltas, idiomas, umbrales), repositorio de
  ajustes, widgets, integridad v8 → v9 y actualización real; `flutter analyze` limpio, 759 tests
  en verde [PR].

## Prueba en el teléfono

Build de depuración instalada encima de `0.10.0+12` en el teléfono del owner: migración a v9 con
la copia previa, valores intactos y la lista de nueve puntos (preajustes, ida y vuelta en millas,
ofertas y diálogos, exportar / importar, subida a Drive) superada [PR].

## Desviaciones durante la implementación

- Ajustes con un tile y diálogo de opciones por magnitud en lugar de cinco desplegables [P] [PR].
- El prompt pedía filas de auditoría al cambiar una unidad; las claves `unit_*` no se auditan,
  como el resto de `settings`, que no tienen historial de operaciones desde el paso 7 [P] [D] [C].
- Añadidos `watchMany` / `writeMany` al DAO y al repositorio de ajustes [PR].

## Enlaces a Docs/

- [`../../06_settings_and_i18n.md`](../../06_settings_and_i18n.md), sección "Unidades de medida".
- [`../../02_data_model.md`](../../02_data_model.md), columnas de distancia `REAL`.
- [`../../03_features.md`](../../03_features.md) y [`../../04_maintenance_logic.md`](../../04_maintenance_logic.md),
  valores mostrados en la unidad elegida.
- [`../../../CLAUDE.md`](../../../CLAUDE.md), §2 "Units of measurement (step 11, schema v9)" y
  §11 "Physical quantities".

## Fuentes

- [P] [`../prompts/P11_FEAT_units.md`](../prompts/P11_FEAT_units.md).
- [PR] [#22](https://github.com/javymv87/Vehicle-History/pull/22), fusionado el 2026-10-29,
  commit `dc8e86d`.
- [D] `Docs/06_settings_and_i18n.md` en `dc8e86d` ("Unidades de medida"; ajustes "sin historial
  de operaciones"), igual que en `0504868` (paso 7).
- [H] §8.2 "Paso 11" de
  [`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md).
- [C] `lib/data/models/units.dart`, `lib/data/models/setting_key.dart`,
  `lib/data/repositories/settings_repository.dart`, `lib/features/settings/widgets/units_section.dart`.

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 02_data_model.md § Tablas › MileageReading › Esquema v9: distancias con decimales

Destino: PRD-11

Original:

> **Esquema v9: distancias con decimales.** Las cuatro columnas de distancia
> (`mileage_readings.km`, `log_entries.km`, `vehicles.current_odometer_km` y
> `vehicles.archived_km`) pasaron de `INTEGER` a `REAL` en el paso 11
> (unidades de medida), para guardar como km exactos un valor escrito en
> millas (100 mi = 160,9344 km) y devolverlo tal cual. La migración v8 → v9
> recrea las tres tablas copiando cada fila como está: 85000 pasa a 85000.0 y
> sigue siendo km; ningún valor cambia. La base de datos sigue sin conocer
> unidades: siempre km (ver `06_settings_and_i18n.md`).

Ahora: "**Distancias con decimales.** Las cuatro columnas … son `REAL`, para guardar … La base de datos no conoce unidades: siempre km …". La migración v8 → v9 se queda.
