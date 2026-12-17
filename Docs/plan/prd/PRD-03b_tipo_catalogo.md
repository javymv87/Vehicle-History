# PRD-03b — Tipo de vehículo, catálogo de marcas y modelos, año, versión y nacionalidad

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-16 |
| Paso | 3b |
| Versión | sin versión (pubspec `1.0.0+1`) |
| Esquema | v2 (primera migración real, v1 → v2) |
| PR | [#11](https://github.com/javymv87/Vehicle-History/pull/11) (merge 6563231) |
| Rama | `feature/vehicle-kind-and-catalog` |
| Fuente original | [`P03b_FEAT_vehicle_kind_catalog.md`](../prompts/P03b_FEAT_vehicle_kind_catalog.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Paso corto antes de las entradas (paso 4): que el vehículo tenga tipo (coche,
furgoneta, moto, ciclomotor), marca y modelo de un catálogo sin conexión o
escritos a mano, año y versión; y que la nacionalidad del propietario sea un
selector de países. Contiene la primera migración real del esquema [P][PR].

## Alcance

- Catálogo: script `tool/build_vehicle_catalog.dart` sobre VehiclesDB
  **v2026.09.1** (CC BY 4.0) → `assets/catalog/vehicle_catalog.json` (400 KB,
  commiteado) con `ATTRIBUTION.md` y `LICENSE.md`; servicio `VehicleCatalog`
  en Dart puro; spot-check sobre el asset real [P][PR].
- Países: `tool/build_country_names.dart` con los 249 códigos ISO 3166-1
  alfa-2 y nombres EN / ES / IT de Unicode CLDR **48.2.3**, sin dependencia nueva [PR].
- Esquema v2 en `vehicles`: `kind`, `make`, `make_slug`, `model`,
  `model_slug`, `model_year`, `version`; paso que solo llama a `addColumn` [PR].
- Tests de migración, del catálogo, de los selectores y de países [P][PR].
- UI: tipo como primer campo, selectores de marca y modelo, año, versión,
  nombre común al final; fila y ficha actualizadas; selector de nacionalidad;
  entrada "Acerca de" con créditos y página de licencias [PR].
- Documentación en `Docs/00`–`04`, `CLAUDE.md` y `README.md` (créditos, estado) [PR].

## Fuera de alcance

- Camiones y autobuses [P].
- Catálogo de mantenimiento por tipo de vehículo: solo se documenta en `Docs/04`, no se implementa [P Pass 7].
- Dependencias, salvo como mucho una para los nombres de países si se justificaba (no se usó) [P][PR].
- Corregir el asset a mano: un modelo que falte se cubre con "Otro modelo…" [P][D].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Fuente del catálogo: VehiclesDB (CC BY 4.0), tipos `car`, `van`, `motorcycle`, `moped` | 2026-10-16 | marcas y modelos conciliados con registros oficiales; los scooters son muy comunes en Italia | [P] |
| D2 | Release fijada, nunca `@latest`: la más reciente con al menos dos semanas (`v2026.09.1`) | 2026-10-16 | motivo no registrado | [P][PR][C] |
| D3 | Catálogo empaquetado: script en `tool/`, asset commiteado; la app nunca va a internet para esto; refrescar = relanzar el script con otra release | 2026-10-16 | builds sin conexión y reproducibles | [P] |
| D4 | Atribución: `ATTRIBUTION.md` y aviso CC BY junto al asset, `LicenseRegistry` y entrada "Acerca de" con la línea de crédito | 2026-10-16 | lo exige CC BY | [P][PR] |
| D5 | `kind` texto `NOT NULL DEFAULT 'car'`; las filas v1 pasan a `car` | 2026-10-16 | valor por defecto no destructivo | [P][PR] |
| D6 | Marca y modelo: se guarda siempre el nombre y, opcional, el slug del catálogo (`null` si se escribió a mano); obligatorios en el formulario al crear y al editar, columnas nulables | 2026-10-16 | el nombre manda en lo que se muestra: un cambio de nombre en el catálogo no cambia lo que vio el usuario; el slug solo sirve para casar con el catálogo | [P] |
| D7 | `model_year` opcional, `CHECK (model_year BETWEEN 1886 AND 2100)` como CHECK de columna; el formulario lo limita a año actual + 1 | 2026-10-16 | `ALTER TABLE ADD COLUMN` no puede añadir una restricción de tabla | [P][PR][C] |
| D8 | `version` texto libre (motor y acabado); nombre común opcional, al final del formulario | 2026-10-16 | motivo no registrado | [P] |
| D9 | El tipo va primero y cambiarlo borra marca y modelo; cambiar la marca borra el modelo | 2026-10-16 | las listas del catálogo cambian por tipo y por marca | [P][C] |
| D10 | Selector de marcas del tipo elegido: búsqueda sin mayúsculas ni acentos y en cualquier parte del nombre; las 20 más populares primero, luego alfabético; "Otra marca…" siempre visible → texto libre | 2026-10-16 | motivo no registrado | [P][PR] |
| D11 | Selector de modelos de la marca elegida, por decil de popularidad y alfabético, con "Otro modelo…"; con marca propia, modelo en texto libre | 2026-10-16 | motivo no registrado | [P][PR] |
| D12 | Nacionalidad: selector de países en el idioma de la app con "Otra…"; se guarda el código alfa-2 o el texto escrito, sin cambio de esquema; un código conocido se muestra traducido, lo demás tal cual | 2026-10-16 | mantener legibles los datos de prueba en texto libre | [P][PR] |
| D13 | Regla de los tres selectores: la lista ayuda, nunca bloquea | 2026-10-16 | motivo no registrado | [P] |
| D14 | Fila de la lista: icono del tipo, marca + modelo como línea principal, matrícula secundaria, después nombre común, propietario y km; sin marca, la matrícula es la línea principal | 2026-10-16 | motivo no registrado | [P][PR] |
| D15 | Nombres de países desde datos empaquetados de CLDR, sin paquete (opción del Pass 4) | 2026-10-16 | el prompt prefería datos empaquetados si era sencillo | [P][PR] |

## Alternativas descartadas en este paso

- Un paquete de nombres de países (D15) [P][PR].
- Descargar el catálogo en tiempo de ejecución o seguir `@latest` (D2, D3) [P].
- Una proyección más ligera del catálogo: solo si el asset pasaba de ~3 MB; quedó en 400 KB [P][PR].

## Reglas de dominio introducidas

- La app gestiona coches, furgonetas, motos y ciclomotores [G `Docs/01`].
- Motos y ciclomotores tendrán su propio camino: el futuro catálogo de
  mantenimiento marcará cada tipo con los tipos de vehículo a los que se
  aplica; los frenos por eje siguen valiendo como delantero / trasero. Hoy el
  tipo solo filtra marcas y modelos [P][G `Docs/04`].
- D5–D14.

## Impacto en datos

- Esquema y migración: v2. El paso v1 → v2 solo añade columnas (`kind` con
  valor por defecto, el resto nulables); volcado v2 y archivos generados
  commiteados. Test de integridad de datos rellenado: propietarios con fecha
  de nacimiento y nacionalidad en texto libre, vehículos con todos los campos
  v1, un vehículo borrado y filas de auditoría; todo intacto, `kind = car`,
  columnas nuevas nulas, claves foráneas válidas y CHECK activo tras la
  actualización. Actualización real v1 → v2 sobre archivo con la copia
  `pre_v1` [PR].
- Paquete de copia / Drive: ninguno (aún no existía).

## Criterios de aceptación

- Catálogo filtrado por tipo; búsqueda con acentos, mayúsculas, subcadena y orden de popularidad [P Pass 6].
- Spot-check del asset: Fiat Punto, Panda, Ducato, Doblò; Toyota Yaris; VW
  Golf; Renault Clio; Dacia Sandero; Lancia Ypsilon; Honda SH; Piaggio Vespa y
  Liberty; Yamaha MT-07; Ducati Monster. Resultado no registrado en el PR [P].
- Widget: marca → modelo → guardar; "Otra marca…"; "Otro modelo…"; cambiar la
  marca borra el modelo; un vehículo v1 sin marca la pide al editar; "cub" →
  Cuba en español [P].
- Tests de migración del Pass 3; puertas de la CI y simulación en árbol limpio con el control de volcados [P].

## Prueba en el teléfono

Prevista en el Pass 9 del prompt: instalar sobre la app existente sin
desinstalar (prueba real de v1 → v2 con los datos de prueba), comprobar que
siguen los vehículos y propietarios, crear coche Fiat Punto y moto Honda SH,
"Otra marca…", editar un vehículo sin marca, nacionalidad en español e
italiano, créditos en "Acerca de" [P]. Resultado: no registrado.

## Desviaciones durante la implementación

- Corrección incluida: el formulario del vehículo pasa a
  `SingleChildScrollView` + `Column`, porque con un `ListView` perezoso los
  campos fuera de pantalla no se validaban [PR].
- "Acerca de" en el menú de desbordamiento de las dos listas (el prompt decía el de la barra del shell de inicio) [P][PR].
- `CLAUDE.md` recoge además la excepción del CHECK de columna y las
  convenciones de selectores y formularios largos [PR].

## Enlaces a Docs/

- [`01_concept_overview.md`](../../01_concept_overview.md): tipos de vehículo gestionados.
- [`02_data_model.md`](../../02_data_model.md): campos nuevos de Vehicle y nacionalidad del Owner.
- [`03_features.md`](../../03_features.md): los selectores y "la lista ayuda, nunca bloquea".
- [`04_maintenance_logic.md`](../../04_maintenance_logic.md): el camino propio de motos y ciclomotores.
- [`CLAUDE.md`](../../../CLAUDE.md) §2 "Bundled reference data", "CHECK constraints" y "Make and model"; §4 "Routing" (selectores, formularios largos).

## Fuentes

- [P]: [`P03b_FEAT_vehicle_kind_catalog.md`](../prompts/P03b_FEAT_vehicle_kind_catalog.md) (decisiones, Pass 0–9).
- [PR]: cuerpo del [PR #11](https://github.com/javymv87/Vehicle-History/pull/11).
- [G]: commit 6563231 (diff de `Docs/01` y `Docs/04`).
- [C]: `tool/build_vehicle_catalog.dart`, `lib/data/db/vehicles_table.dart`,
  `lib/features/vehicles/pages/vehicle_form_page.dart`,
  `lib/features/vehicles/controllers/vehicle_form_controller.dart` en `main`.
- [D]: `CLAUDE.md` en `main`, "Bundled reference data".

## Anexo — texto mudado desde CLAUDE.md (17-12-2026)

Texto que estaba en `CLAUDE.md` y salió de allí el 17-12-2026, al adelgazarlo ([IN-53](../01_intake.md#in-53)). Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### §2 Tech stack › Drift and schema migrations › Workflow

Destino: PRD-03b (primera migración real, v1 → v2). Ahora en `.claude/rules/database.md`, sin la frase histórica.

> At v1 `make-migrations` only writes the dump (the steps file and
> `migration_test.dart` appear from v2)
