# PRD-07 — Ajustes: idioma y tema dentro de la app, arreglos del paso 6

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-21 |
| Paso | 7 |
| Versión | `0.7.0+7` |
| Esquema | v6 sin cambios |
| PR | [#16](https://github.com/javymv87/Vehicle-History/pull/16) |
| Rama | `feature/settings-language-theme` |
| Fuente original | [`../prompts/P07_FEAT_settings.md`](../prompts/P07_FEAT_settings.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Antes del Drive, Javier quiso poder cambiar el idioma dentro de la app ([H] §8.2 "Octubre de
2026"). Página de Ajustes con idioma y tema, aplicados al momento y transportados en el paquete
de copia, más tres arreglos pequeños del paso 6 (F1–F3). Paso pequeño: sin cambio de esquema y
sin dependencias nuevas [P] [PR] [H] §8.2.

## Alcance

- Enums `AppLanguage` / `AppThemeMode` con códigos estables y claves `language` / `theme` [PR].
- Accesores tipados en `SettingsRepository` y providers de locale y tema [PR].
- Página Ajustes `/settings` (U21) con diálogo de opciones y entrada en el menú [P] [PR].
- F1 (`last_export_at` dentro del paquete), F2 (versión de `archive` y regla de dos semanas),
  F3 (versión `0.7.0+7`) [P] [PR].

## Fuera de alcance

Cambio de esquema (sigue v6) y dependencias nuevas [P]. Adjuntos (paso 8) y Drive (paso 9) [P].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Claves `language` (`system` / `it` / `es` / `en`) y `theme` (`system` / `light` / `dark`); códigos estables, nunca nombres de enum en disco; fila ausente o valor desconocido = `system` | 2026-10-21 | motivo no registrado | [P] [PR] [C] |
| D2 | El idioma gobierna `MaterialApp.locale` (`system` = `null`, idioma del dispositivo con respaldo en inglés) y se aplica al momento, sin reiniciar; fechas, números e importes siguen el idioma elegido | 2026-10-21 | motivo no registrado | [P] [PR] |
| D3 | El tema gobierna `MaterialApp.themeMode` y se aplica al momento; los temas claro y oscuro no cambian | 2026-10-21 | motivo no registrado | [P] [PR] |
| D4 | `settings` vive en la base: importar un paquete trae su idioma y su tema y la app cambia en cuanto termina la importación | 2026-10-21 | motivo no registrado | [P] [PR] |
| D5 | Los ajustes se leen cuando la base está abierta; hasta entonces, idioma y tema del sistema; si la lectura falla, `system` y se registra el error | 2026-10-21 | Que no aparezca un idioma equivocado después del splash | [P] [PR] |
| D6 | Sin auditoría ni borrado lógico para los ajustes | 2026-10-21 | Así lo dice `Docs/06` | [P] |
| D7 | U21: página "Ajustes" `/settings` en el menú junto a Copia de seguridad, Papelera y Acerca de; dos filas (Idioma, Tema) que abren un diálogo de opciones; cada idioma escrito en su propio idioma | 2026-10-21 | motivo no registrado | [P] [PR] [C] |
| D8 | F1: `last_export_at` se escribe antes de la copia `VACUUM INTO`, para que el paquete lleve su propia fecha de exportación y una importación la muestre en vez de "Nunca" | 2026-10-21 | El paquete debe llevar su fecha de exportación | [P] [PR] |
| D9 | F1, caso de cancelación o fallo: se repone el valor anterior (`BackupService.discardExport`) | 2026-10-21 | Que la página Copia de seguridad nunca muestre una exportación que no dejó archivo | [PR] |
| D10 | F2: fijar la versión más nueva de `archive` publicada hace al menos 14 días; regla de las dos semanas para toda versión de dependencia, anotada en `CLAUDE.md` | 2026-10-21 | motivo no registrado | [P] [PR] |
| D11 | F3: versión `0.7.0+7` y constante `appVersion` | 2026-10-21 | Convención del paso 6 | [P] [PR] |

## Alternativas descartadas en este paso

- F1: el prompt ofrecía conservar el valor escrito aunque la exportación se cancele, o escribirlo
  después de la copia y también dentro de ella; se eligió reponer el valor anterior si el paquete
  no se guarda (D9) [P] [PR]. Motivo del descarte de las otras dos: no registrado salvo el de D9.

## Reglas de dominio introducidas

- Idioma y tema son ajustes del paquete: viajan con la copia [P] [PR].
- Regla de las dos semanas para versiones de dependencias [PR] [D] §2.

## Impacto en datos

- Esquema y migración: sin cambios (v6); dos claves nuevas en `settings` [P] [PR].
- Paquete de copia / Drive: el paquete trae `language`, `theme` y su propio `last_export_at`
  [PR]. Drive aún no existe.

## Criterios de aceptación

- Unitarios: ida y vuelta código ↔ enum, desconocido → `system`, repositorio, providers ante una
  escritura, una reapertura por importación y un fallo de lectura, F1 en el servicio [P] [PR].
- Widget: la página muestra los valores, elegir Español cambia una etiqueta al momento, elegir
  Oscuro cambia `themeMode`, entrada en el menú [P] [PR]; diseño a 360 dp con texto 2x de la
  página y sus diálogos [PR].
- Puertas de CI [P] [PR].

## Prueba en el teléfono

Plan del prompt: instalar encima, solo en el Xiaomi del owner (si MIUI rechaza `adb install`,
instalar desde Archivos); comprobar datos intactos, cada idioma y cada tema al momento, exportar →
cambiar idioma → importar (vuelve el idioma del paquete y se ve su fecha de exportación),
reapertura con idioma y tema desde la primera pantalla, texto grande a 360 dp [P]. Resultado: no
registrado.

## Desviaciones durante la implementación

- El enum del tema se llama `AppThemeMode`, no `AppTheme` como pedía el prompt, porque `AppTheme`
  ya contiene los temas [PR] [D].
- F1 resuelto con una tercera vía (D9) en lugar de las dos que ofrecía el prompt [PR].
- F2: `archive` fijada en `4.3.0` (publicada el 13-09-2026; 4.4.0 y posteriores tenían menos de
  dos semanas), en lugar de `^4.5.2` [PR].
- `Docs/05` actualizado por F1 [PR].

## Enlaces a Docs/

- [`../../06_settings_and_i18n.md`](../../06_settings_and_i18n.md) — "Pantalla de Ajustes",
  "Tabla de ajustes (`settings`)", "Idioma y tema: cómo se aplican".
- [`../../03_features.md`](../../03_features.md) — U21.
- [`../../05_sync_and_storage.md`](../../05_sync_and_storage.md) — paquete de copia
  (`last_export_at`).
- [`../../../CLAUDE.md`](../../../CLAUDE.md) — §2 "Language and theme providers",
  "`last_export_at` and the package", regla de las dos semanas.

## Fuentes

- [P] [`../prompts/P07_FEAT_settings.md`](../prompts/P07_FEAT_settings.md).
- [PR] Cuerpo del PR #16 (fusionado el 21-10-2026, commit `0504868`).
- [H] §8.2 "Octubre de 2026" y "Paso 7".
- [C] `main:lib/data/models/app_preferences.dart`, `main:lib/l10n/app_*.arb`
  (`languageName*`), `main:pubspec.yaml` (`archive: 4.3.0`).
- [D] `CLAUDE.md` en `main`, §2.
