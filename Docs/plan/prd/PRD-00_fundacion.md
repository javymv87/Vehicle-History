# PRD-00 — Fundación: diseño conceptual, intake técnico y repositorio

> Superado en parte por PRD-01 (la regla 6 de CLAUDE.md pasa a commit sin atribución de IA; el estado "en orden" pasa a verde).

> Superado en parte por PRD-02 (la regla 6 pasa al ciclo completo: push, PR y squash merge).

> Superado en parte por PRD-05b (los borrados se purgan físicamente a los 30 días en lugar de conservarse).

> Superado en parte por PRD-06 (la exportación es un paquete `.zip` con manifiesto, no el archivo de la base tal cual).

> Superado en parte por PRD-08 (la tabla `attachments` sustituye a `EntryImage`; los documentos del propietario son adjuntos).

> Superado en parte por PRD-09 (el contador de versión se sustituye por el sello `last_modified_at` y `upload_id`).

> Superado en parte por PRD-12 (el consumo por lleno se sustituye por la cadena de llenos).

> Superado en parte por PRD-13a (el catálogo editable `MaintenanceType` pasa a la lista fija `ReminderKind`; `MaintenanceRule` se implementa como `reminders`).

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-16 (último merge, PR #6); PRs #1–#5 fusionados el 25 y 26-07-2026 |
| Paso | 00 |
| Versión | sin versión (pubspec `1.0.0+1` de la plantilla de `flutter create`) |
| Esquema | sin esquema (no había base de datos) |
| PR | [#1](https://github.com/javymv87/Vehicle-History/pull/1), [#2](https://github.com/javymv87/Vehicle-History/pull/2), [#3](https://github.com/javymv87/Vehicle-History/pull/3), [#4](https://github.com/javymv87/Vehicle-History/pull/4), [#5](https://github.com/javymv87/Vehicle-History/pull/5), [#6](https://github.com/javymv87/Vehicle-History/pull/6); antes, commits directos en `main`: e24a889, 2657520 (21-07-2026), 44a5e5e, 1e75ba0, 0a518a7 (25-07-2026) |
| Rama | `docs/contribution-workflow` (#1), `docs/add-concept-docs` (#2), `chore/align-docs-and-ci` (#3), `chore/set-android-label-and-licence` (#4), `docs/record-architecture-decisions` (#5), `docs/translate-docs-to-spanish` (#6) |
| Fuente original | sin prompt original para julio de 2026; PR #6: [`P00_DOCS_translate_docs_es.md`](../prompts/P00_DOCS_translate_docs_es.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Tener un documento general con todas las características antes de la primera
línea de código [H §8.2], y dejar el repositorio listo para trabajar: proyecto
Flutter creado, reglas técnicas escritas, CI obligatoria y `main` protegida
[G]. En octubre, que el owner, hispanohablante, pudiera revisar `Docs/` en su
idioma [P][PR #6].

## Alcance

- `README.md` inicial con visión, funciones previstas y stack (21-07-2026) [G 2657520].
- Proyecto Flutter con application id `io.github.javymv87.vehicle_history`,
  estructura de `lib/` de `CLAUDE.md`, lints estrictos, `main.dart` mínimo y
  primer `CLAUDE.md` con la toolchain Flutter 3.44.8 / Dart 3.12.2 [G 44a5e5e].
- CI `analyze-and-test` (formato, análisis, tests; Flutter fijado), plantilla
  de PR y smoke test [G 1e75ba0]; `actions/checkout` v5 [G 0a518a7].
- Flujo de contribución en `CLAUDE.md` §10 (ruleset `main-protection`) [PR #1].
- Diseño conceptual en italiano, `Docs/00`–`07` [PR #2] (resumen abajo).
- Estado del repo alineado, nombre visible `Vehicle History`, paso de
  generación de código en la CI protegido hasta que exista `build_runner` [G 8a925e6].
- Etiqueta Android `Vehicle History` y decisión de licencia [G c11afeb].
- Intake técnico en `CLAUDE.md` y euro fijo en `Docs/02` y `Docs/06` [G 42736f6].
- Traducción fiel de `Docs/` al español [PR #6].

### Diseño conceptual de entonces (`Docs/00`–`07`, julio de 2026)

- **00** Índice y resumen: app monousuario, offline, varios vehículos, copia en Drive, informes PDF.
- **01** Visión: registro manual (sin OBD), varios vehículos con propietario;
  principio guía "la rapidez de uso ante todo"; fuera de la versión 1: recall,
  estimación de costes y talleres, OBD y vehículos eléctricos (sin cerrarles la
  puerta); ocho secciones de la app.
- **02** Modelo de datos: campos técnicos (`id` UUID, `created_at`,
  `updated_at`, borrado lógico `deleted`); tablas Owner, OwnerDocument,
  Vehicle, LogEntry (entrada base única), EntryImage, Measurement, Document,
  MaintenanceType (catálogo común modificable), MaintenanceRule (por
  vehículo, frenos con subvencimientos), MileageReading, AuditLog, Settings.
- **03** Funciones: historial con filtros (fecha, tipo, texto), recordatorios
  manuales y automáticos, informes PDF (gastos, por tipo, consumo, km frente a
  tiempo, general), partidas de gasto, reglas de los mensajes, fotos.
- **04** Lógica de mantenimiento: catálogo por familias, "vence el primero de
  los dos", frenos por eje, control frente a sustitución, controles con
  medición y umbral, consumo autosuficiente por lleno, reglas del
  cuentakilómetros.
- **05** Almacenamiento y copia: local en SQLite; copia en Drive como un único
  paquete; dos modalidades de vinculación (selector del sistema; OAuth + PKCE
  en Custom Tab); "Strada A" con control de versión y cuatro casos; borrado
  lógico preparado para un futuro merge que no se implementa.
- **06** Ajustes (idioma, tema, nube) e IT / ES / EN con textos fuera del código.
- **07** Material 3, tema claro / oscuro con "Sistema" por defecto, un color
  semilla, color solo para estados y siempre con icono o texto, FAB siempre a mano.

## Fuera de alcance

- Código de la aplicación: el estado de entonces decía que aún no se había escrito [D `Docs/00` en 42736f6].
- Prueba en el teléfono: no existía app.

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Diseño conceptual completo antes de escribir código | 07-2026 | "tener un documento general con todas las características antes de la primera línea" | [H §8.2] |
| D2 | `Docs/` en italiano; `CLAUDE.md` y `README.md` en inglés; código en inglés | 07-2026 | motivo no registrado | [H §8.2][G 2657520] |
| D3 | Un solo `CLAUDE.md` en la raíz, sin `CLAUDE.md` anidados ni submódulos | 07-2026 | motivo no registrado | [H §8.2] |
| D4 | CI `analyze-and-test` como puerta obligatoria; ruleset `main-protection`: merge solo por PR, rama al día, sin revisores obligatorios | 2026-07-25 | motivo no registrado | [H §8.2][PR #1] |
| D5 | Application id fijado en `flutter create`, no se cambia tras publicar | 2026-07-25 | motivo no registrado | [G 44a5e5e][D] |
| D6 | Android primero; iOS debe seguir siendo posible | 07-2026 | motivo no registrado | [D][G 2657520] |
| D7 | Sin archivo `LICENSE`: todos los derechos reservados, decisión deliberada | 2026-07-26 | motivo no registrado | [H §8.2][G c11afeb] |
| D8 | Riverpod para el estado | 2026-07-26 | es lo más caro de cambiar después | [H §8.2][G 42736f6] |
| D9 | `go_router`; las rutas destino de una notificación toman los ids de la ruta | 2026-07-26 | los recordatorios tendrán que abrir una pantalla concreta desde una notificación | [H §8.2][G 42736f6] |
| D10 | Drift a través de `drift_flutter`; migraciones obligatorias desde la primera versión del esquema | 2026-07-26 | la base local es la única copia que el usuario no puede recrear; una migración rota es pérdida de datos permanente | [H §8.2][G 42736f6] |
| D11 | Euro fijo, sin campo ni ajuste de moneda; el formato sigue el idioma | 2026-07-26 | uso personal en la zona euro; varias monedas exigirían tipos de cambio históricos | [H §8.2][G 42736f6] |
| D12 | Fechas de calendario sin zona ni hora; timestamps técnicos en UTC | 2026-07-26 | un servicio del 4 de marzo sigue siendo del 4 de marzo en cualquier zona horaria | [H §8.2][G 42736f6] |
| D13 | Importes en céntimos enteros, nunca `double` | 2026-07-26 | evita errores de coma flotante al sumar | [H §8.2][G 42736f6] |
| D14 | Claves primarias UUID generadas en el dispositivo | 07-2026 | evitar colisiones entre dispositivos | [D `Docs/02`][G 42736f6] |
| D15 | Tests siempre en repositorios, lógica de dominio y migraciones; widget tests mínimos | 2026-07-26 | poner el esfuerzo donde un error silencioso es caro | [H §8.2][G 42736f6] |
| D16 | Inglés como plantilla ARB y como idioma de respaldo | 07-2026 | motivo no registrado | [H §8.2] |
| D17 | Material 3 con color semilla azul profundo | 07-2026 | motivo no registrado | [H §8.2] |
| D18 | Orden inicial: tema M3 + `gen_l10n` → Drift con `vehicles` y `owners` → vehículos de punta a punta (ver Desviaciones) | 07-2026 | motivo no registrado | [H §8.2] |
| D19 | Asistente sin efectos git salvo petición explícita (regla 6 de `CLAUDE.md`) | 2026-07-26 | motivo no registrado | [G 42736f6] |
| D20 | Traducir `Docs/` al español; `CLAUDE.md`, `README.md`, código, commits y PR siguen en inglés | 2026-10-16 | el owner es hispanohablante y revisa `Docs/` como fuente de verdad | [P][PR #6][H §8.2] |
| D21 | Traducción fiel, sin reescribir; nombres de tablas, campos, código y "Strada A" sin traducir; glosario fijo | 2026-10-16 | motivo no registrado | [P] |
| D22 | Orden de los pasos 3–6: pantallas de vehículos y propietarios → entradas base → kilometraje → export/import con clave de firma fija; antes del Drive, idioma cambiable, fotos y adjuntos | 10-2026 | llegar pronto a una versión usable (proyecto de hobby) | [H §8.2 "Octubre de 2026"] |

## Alternativas descartadas en este paso

- Inicio de sesión de Google en una WebView interna: solo navegador del
  sistema / Custom Tab, porque es menos segura y Google la bloquea [D `Docs/05`][H §8.3].
- Sincronización con fusión automática: se elige "Strada A", una copia manda;
  el modelo queda preparado pero el merge no se implementa [D `Docs/05`].
- Varias monedas (ver D11) [D `Docs/02`].
- Un sistema de diseño propio: sería trabajo desperdiciado para una app utilitaria [D `Docs/07`].

## Reglas de dominio introducidas

Recogidas en `CLAUDE.md` §5 de entonces [G 42736f6]: varios vehículos, cada
uno con un propietario con documentos personales que vencen; modelo único de
entrada con campos por tipo; catálogo común de mantenimiento con reglas por
vehículo, un tipo asignado desaparece del selector, km y/o tiempo con "gana el
primero"; frenos por eje con componentes independientes; controles con medición
y umbral; consumo por lleno y autosuficiente, sin gasto total automático;
historial del odómetro independiente de las entradas, actualizado solo a mano y
borrable solo desde la última lectura; auditoría de cada alta, cambio y baja;
copia "Strada A" con control de versión y elección honesta del usuario en la
divergencia; dos modalidades de vinculación; tokens solo en
`flutter_secure_storage`. Principio guía: mantenerlo simple y manual.

## Impacto en datos

- Esquema y migración: ninguno (sin base de datos). El modelo conceptual de `Docs/02` es la referencia de partida.
- Paquete de copia / Drive: solo concepto en `Docs/05` (un paquete con datos,
  ajustes e imágenes; número de versión y fecha de última modificación).

## Criterios de aceptación

- PRs #1, #2 y #6: checklist de la plantilla marcada; en #2 y #6 los puntos de
  código como "N/A, solo documentación" [PR]. PRs #3–#5: cuerpo vacío, no registrado.
- PR #6: misma estructura, secciones, listas y orden; ninguna frase en
  italiano; enlaces relativos válidos [P Pass 4].

## Prueba en el teléfono

No hubo: todavía no existía la app.

## Desviaciones durante la implementación

- Orden de implementación: `Docs/00` y `README.md` de julio ponían primero la
  capa de datos y después el tema y la localización [G 8a925e6][G 42736f6];
  §8.2 registra tema primero. El prompt del paso 1 (16-10-2026) declara ese
  texto desfasado y lo corrige, así que vale el orden de D18 [P01].
- El título del README pasó de "Vehicle Log" a "Vehicle History" al crear el proyecto [G 44a5e5e].
- PR #6: el commit lleva una coautoría de Claude y el cuerpo del PR la línea
  "Generated with Claude Code"; la regla de no atribución llegó después, con el PR #7 [G].

## Enlaces a Docs/

[`01_concept_overview.md`](../../01_concept_overview.md),
[`02_data_model.md`](../../02_data_model.md),
[`03_features.md`](../../03_features.md),
[`04_maintenance_logic.md`](../../04_maintenance_logic.md),
[`05_sync_and_storage.md`](../../05_sync_and_storage.md),
[`06_settings_and_i18n.md`](../../06_settings_and_i18n.md),
[`07_design_and_theming.md`](../../07_design_and_theming.md),
[`CLAUDE.md`](../../../CLAUDE.md) (§1, §2, §5, §10, §11).

## Fuentes

- [G]: commits e24a889, 2657520, 44a5e5e, 1e75ba0, 0a518a7, af91a59, 920f82d,
  8a925e6, c11afeb, 42736f6, 7e1aa38; `CLAUDE.md` y `Docs/` en 920f82d y
  42736f6 (`git show`).
- [PR]: cuerpos de los PRs #1, #2 y #6 (#3–#5 sin cuerpo).
- [P]: [`P00_DOCS_translate_docs_es.md`](../prompts/P00_DOCS_translate_docs_es.md)
  (solo PR #6); [P01]: [`P01_FEAT_theme_l10n.md`](../prompts/P01_FEAT_theme_l10n.md),
  tabla de decisiones ("Implementation order").
- [H]: hechos del owner del 17-12-2026, §8.2 "Fundación" y "Octubre de 2026", §8.3.
