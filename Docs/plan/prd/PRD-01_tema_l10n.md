# PRD-01 — Tema Material 3 y esqueleto de `gen_l10n`

> Superado en parte por PRD-02 (la regla 6 de CLAUDE.md pasa al ciclo completo: push, PR y squash merge).

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-16 |
| Paso | 1 |
| Versión | sin versión (pubspec `1.0.0+1`) |
| Esquema | sin esquema (aún no hay base de datos) |
| PR | [#7](https://github.com/javymv87/Vehicle-History/pull/7) (merge 95c8f7a) |
| Rama | `feature/theme-and-l10n` |
| Fuente original | [`P01_FEAT_theme_l10n.md`](../prompts/P01_FEAT_theme_l10n.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Primer paso del orden acordado (tema + l10n → Drift → vehículos): preparar el
entorno de este PC con Flutter fijado y dejar el tema Material 3 y la
localización IT / ES / EN listos antes de cualquier pantalla [P][PR].

## Alcance

- Entorno: FVM sin tocar el Flutter global, Flutter 3.44.8 fijado en `.fvmrc`,
  licencias de Android, línea base de la CI antes de cambiar nada [P Pass 0][PR].
- `gen_l10n`: `flutter_localizations` e `intl`, `l10n.yaml`, `app_en.arb`
  (plantilla), `app_it.arb`, `app_es.arb` con `appTitle` y las tres etiquetas
  de estado [P][PR].
- Tema: temas claro y oscuro desde una semilla y la extensión `StatusColors`
  (vencido / próximo / en orden) con `copyWith` y `lerp` [P][PR].
- `VehicleHistoryApp` movida a `lib/app/app.dart`, resolución del idioma por
  código de idioma, página de inicio provisional para revisar tema y l10n a ojo [P][PR].
- `CFBundleLocalizations` en iOS [P][PR].
- Tests unitarios (tema, resolución del idioma) y de widget (título traducido) [P][PR].
- Alineación de `CLAUDE.md`, `README.md` y `Docs/` (03, 04, 05, 06, 07, 00) [P Pass 7][G].

## Fuera de alcance

- Riverpod, `go_router`, Drift y cualquier otro paquete [P].
- Selector de tema del usuario (Sistema / Claro / Oscuro): necesita
  persistencia; queda `ThemeMode.system` con un comentario [P Pass 3].
- `.github/`, el ruleset, el application id y la restricción `environment.sdk` [P].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Color semilla azul profundo `Color(0xFF1F4E8C)`, una constante documentada | 2026-10-16 | motivo no registrado | [P][PR][C] |
| D2 | Colores de estado: vencido rojo, próximo ámbar, en orden verde (sustituye a la opción "verde / neutro" de `Docs/07`) | 2026-10-16 | motivo no registrado | [P][G] |
| D3 | El color nunca es la única señal: siempre con icono y texto | 2026-10-16 | motivo no registrado | [P] |
| D4 | Inglés como plantilla ARB (`app_en.arb`) y como idioma de respaldo; coincidencia por código de idioma (`it_CH` → `it`) | 2026-10-16 | motivo no registrado | [P][PR][C] |
| D5 | `Vehicle.km_attuale` de `Docs/04` pasa a `current_odometer_km` / `currentOdometerKm`; en este paso solo cambian los documentos | 2026-10-16 | motivo no registrado | [P] |
| D6 | Los documentos del propietario en `Docs/03` son permiso de conducir, documento de identidad y permiso de residencia (el "permiso..." truncado era el de residencia) | 2026-10-16 | coherencia con `Docs/02` | [P] |
| D7 | Nota de Google Cloud en `Docs/05`: las dos modalidades necesitan la app registrada y la pantalla de consentimiento; la 1 además un client ID Android (paquete + SHA-1); solo el navegador + PKCE es propio de la 2 | 2026-10-16 | aclarar "y en parte también la 1" | [P] |
| D8 | Orden: tema + l10n primero, luego Drift, luego vehículos; el texto de `README.md` y `Docs/00` que ponía primero la capa de datos estaba desfasado | 2026-10-16 | motivo no registrado | [P] |
| D9 | Flutter solo a través de FVM (`fvm flutter` / `fvm dart`) | 2026-10-16 | en este PC hay otro Flutter global (3.35.5) para otros proyectos | [P][PR] |
| D10 | Los archivos generados de l10n no se commitean: `flutter pub get` los regenera ya formateados (`format: true`) | 2026-10-16 | elegido en Pass 2 tras comprobar que `pub get` basta para la CI | [P][PR][G] |
| D11 | Tonos de `StatusColors` con contraste WCAG AA: claro `#B3261E` / `#8A5100` / `#1B6D2F`, oscuro `#FFB4AB` / `#FFB95C` / `#8BD78F` | 2026-10-16 | contraste suficiente en ambos modos | [P][PR][G] |
| D12 | El asistente habla al owner en español; código, comentarios, commits y PR en inglés; `Docs/` en español (`CLAUDE.md` §9) | 2026-10-16 | motivo no registrado | [P Pass 7][G] |

## Alternativas descartadas en este paso

- Commitear los archivos generados de l10n: era la alternativa si `pub get`
  no los regeneraba [P Pass 2].
- Paquete sintético `package:flutter_gen`: ya no es compatible; la salida va a `lib/l10n/` [P][G `l10n.yaml`].

## Reglas de dominio introducidas

Ninguna regla de datos. Regla de presentación: estados en rojo / ámbar / verde, siempre con icono y texto (D2, D3).

## Impacto en datos

- Esquema y migración: ninguno.
- Paquete de copia / Drive: ninguno.

## Criterios de aceptación

- `fvm flutter --version` da Flutter 3.44.8 / Dart 3.12.2 y el Flutter global sigue en 3.35.5 [P Pass 0].
- Esquemas claro y oscuro desde la misma semilla y con el brillo correcto;
  `StatusColors` en los dos temas; `lerp` correcto en t = 0, t = 1 y con null [P Pass 5].
- `it`, `es`, `en` se resuelven a sí mismos; un idioma no admitido (`de`) da `en` [P Pass 5].
- La app muestra `appTitle` traducido en los tres idiomas; el smoke test sigue siendo útil [P Pass 5].
- Formato sin cambios, `analyze --fatal-infos --fatal-warnings` sin avisos,
  tests en verde, `build apk --debug` compila [P Pass 6]; checklist del PR marcada [PR].

## Prueba en el teléfono

No registrado. El prompt no la preveía (pedía una página provisional para
comprobar tema y l10n a ojo en claro y oscuro); la regla de prueba en el
teléfono entró en `CLAUDE.md` con el PR #8 [P][G].

## Desviaciones durante la implementación

- `CLAUDE.md` regla 6: pasó de "sin efectos git" a "commit sí, nunca
  publicar", con mensajes Conventional Commits y **sin atribución de IA**. El
  Pass 7 del prompt no lo pedía ("Make no other edits") y el prompt decía que
  el asistente no hacía commits. Motivo no registrado [G 95c8f7a][P].

## Enlaces a Docs/

- [`06_settings_and_i18n.md`](../../06_settings_and_i18n.md): idiomas, plantilla y respaldo en inglés.
- [`07_design_and_theming.md`](../../07_design_and_theming.md): sección "Color".
- [`03_features.md`](../../03_features.md), [`04_maintenance_logic.md`](../../04_maintenance_logic.md),
  [`05_sync_and_storage.md`](../../05_sync_and_storage.md): las correcciones D5–D7.
- [`CLAUDE.md`](../../../CLAUDE.md) §2 (FVM), §3 regla 6, §7 (localización), §9 (idioma).

## Fuentes

- [P]: [`P01_FEAT_theme_l10n.md`](../prompts/P01_FEAT_theme_l10n.md) (tabla "Decisions already taken", Pass 0–7).
- [PR]: cuerpo del [PR #7](https://github.com/javymv87/Vehicle-History/pull/7).
- [G]: commit 95c8f7a (mensaje y diff de `CLAUDE.md`, `l10n.yaml`, `lib/app/theme/status_colors.dart`).
- [C]: `lib/app/theme/app_theme.dart`, `lib/app/locale_resolution.dart`, `l10n.yaml` en `main`.
