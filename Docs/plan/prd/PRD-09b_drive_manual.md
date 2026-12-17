# PRD-09b — Drive, modalidad 2: vincular una cuenta manualmente (AppAuth + PKCE)

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 2026-10-27 |
| Paso | 9b |
| Versión | `0.9.1+11` |
| Esquema | v7 sin cambios |
| PR | [#20](https://github.com/javymv87/Vehicle-History/pull/20) |
| Rama | `feature/drive-manual-auth` |
| Fuente original | [`../prompts/P09b_FEAT_drive_manual_auth.md`](../prompts/P09b_FEAT_drive_manual_auth.md) |
| Horas | est. no registrado / real no registrado |

## Problema / objetivo

Una segunda forma de vincular la cuenta de Google de la copia en Drive, junto a la modalidad 1
(selector de cuentas del sistema): iniciar sesión en el navegador del sistema / Custom Tab con
OAuth 2.0 Authorization Code + PKCE, para una cuenta que no se añade al teléfono. La copia en sí
(guarda, subida, restauración) no cambia [P] [PR].
Motivo: el teléfono de Yade usaba la cuenta de Javier añadida a Android, lo que no restringía
nada [H] §8.2.

## Alcance

- `ManualDriveAuthService` (modalidad 2) junto a la modalidad 1, y `DriveTokenProvider` /
  `DriveAuthRouter` para que el cliente de Drive reciba los tokens de la modalidad vinculada [PR].
- Refresh token en `flutter_secure_storage`, revocación al desvincular [P] [PR].
- Ajuste `drive_auth_mode` (ámbito del teléfono; ausente = `system`) [PR] [C].
- Página Copia de seguridad: dos botones de vincular con su explicación, línea de modalidad bajo
  el email, aviso único de la sesión del navegador, mensaje cuando Google no pudo ser avisado
  al desvincular [PR].

## Fuera de alcance

- Cambios en la copia: guarda, `drive.file`, `appProperties`, datos móviles, historial; esquema
  v7 sin cambios [P].
- iOS, más allá de lo que los plugins necesiten para compilar [P].
- Cualquier otra dependencia que no sea `flutter_appauth` y `flutter_secure_storage` [P].

## Decisiones

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | OAuth 2.0 Authorization Code + PKCE (S256) en el navegador del sistema / Custom Tab, nunca WebView; la app nunca ve la contraseña y la cuenta no se añade a Android | 2026-10-27 | El teléfono de Yade usaba la cuenta de Javier añadida a Android, lo que no restringía nada | [P] [PR] [H] §8.2 |
| D2 | Cliente Android público, sin client secret; redirect con el client ID invertido (`appAuthRedirectScheme`); documento de descubrimiento de Google; consentimiento ya "En producción" | 2026-10-27 | motivo no registrado | [P] [PR] |
| D3 | Ámbitos `openid email` + `drive.file` (el email se lee del ID token para mostrar la cuenta); `prompt=select_account`; se rechaza un consentimiento sin Drive | 2026-10-27 | Poder elegir otra cuenta aunque el navegador tenga sesión | [P] [PR] [C] |
| D4 | Solo el refresh token, y nada más, en `flutter_secure_storage` (Android Keystore); nunca en `settings`, archivos ni logs; el log lleva solo nombres de evento | 2026-10-27 | motivo no registrado | [P] [PR] [H] §8.2 |
| D5 | Desvincular revoca el token en Google y borra el almacén seguro aunque la revocación falle (entonces se avisa al usuario) | 2026-10-27 | motivo no registrado | [P] [PR] [H] §8.2 |
| D6 | `invalid_grant` al refrescar: se borra el token y la app pasa al estado "vuelve a vincular" | 2026-10-27 | motivo no registrado | [P] [PR] |
| D7 | Una sola modalidad vinculada a la vez; para cambiar de modalidad hay que desvincular | 2026-10-27 | motivo no registrado | [P] [PR] |
| D8 | Sin pestaña efímera en Android con estos plugins: tras vincular se muestra una vez el aviso de que la sesión de Google puede quedar en el navegador | 2026-10-27 | Previsto por el prompt si no había soporte | [P] [PR] [D] |
| D9 | `flutter_appauth` 12.1.0 y `flutter_secure_storage` 11.2.0 | 2026-10-27 | Regla de las dos semanas | [PR] |
| D10 | Los archivos de `flutter_secure_storage` se excluyen del backup de Android y de la transferencia entre dispositivos (`backup_rules.xml`, `data_extraction_rules.xml`); se quitan los permisos biométricos del plugin | 2026-10-27 | motivo no registrado | [PR] |
| D11 | Se quita `android:taskAffinity=""` de `MainActivity` | 2026-10-27 | Con él, la vuelta de Google llegaba a `RedirectUriReceiverActivity` en una tarea nueva y AppAuth descartaba la respuesta ("No stored state") | [PR] |

## Alternativas descartadas en este paso

- Login por WebView [P] (descartado ya en el diseño inicial, [H] §8.3).
- Pestaña efímera / incógnito: no disponible en Android con estos plugins [PR] [D].

## Reglas de dominio introducidas

- Tokens solo en almacenamiento seguro; la modalidad 1 no guarda ninguno, la 2 solo su refresh
  token [P] [PR] [D].
- Una modalidad vinculada a la vez [P] [PR].

## Impacto en datos

- Esquema y migración: sin cambios (v7) [P] [PR].
- Paquete de copia / Drive: sin cambios en el paquete; clave nueva `drive_auth_mode` con ámbito
  `device`, que una importación no sobrescribe [PR] [C].

## Criterios de aceptación

- Tests unitarios de la modalidad 2 con `flutter_appauth` y `flutter_secure_storage` simulados
  (vincular guarda el refresh token, refresco, `invalid_grant`, desvincular revoca y borra) [P];
  entregados: 18 tests del servicio de autenticación manual, 7 de modalidades en el servicio de
  sincronización y tests de widget de vincular manual y revocación fallida [PR].
- Los tests de Drive existentes siguen en verde; `flutter analyze` limpio [P] [PR].

## Prueba en el teléfono

Guion previsto: teléfono de Javier en modalidad 1 sin cambios; en el teléfono de Yade, quitar la
cuenta de Javier de Android, vincular a mano, subir, restaurar, comprobar que la cuenta no
aparece en el dispositivo y el estado de la sesión del navegador, refresco silencioso tras
reabrir, desvincular y comprobar el acceso de terceros en Google [P].
Registrado: probado en el teléfono del owner (cancelar, vincular a mano con Brave como navegador
predeterminado, subir, refresco silencioso del token tras reiniciar, desvincular con revocación
en Google) [PR]; probado también en modo avión [H] §8.2. La parte en el teléfono de Yade: no
registrado.

## Desviaciones durante la implementación

- Se quita `android:taskAffinity=""` de `MainActivity` (D11), fallo encontrado al probar [PR].
- Exclusión del almacén seguro del backup de Android y retirada de los permisos biométricos del
  plugin, no pedidas en el prompt [PR].
- El prompt describía el historial de Drive como "5 días" y pedía no cambiarlo; el historial real
  era y siguió siendo de 3 copias [P] [H] §8.2 [C].

## Enlaces a Docs/

- [`../../05_sync_and_storage.md`](../../05_sync_and_storage.md), "Modalidad 2" y reglas de
  seguridad de las dos modalidades.
- [`../../03_features.md`](../../03_features.md), página Copia de seguridad.
- [`../../06_settings_and_i18n.md`](../../06_settings_and_i18n.md), clave `drive_auth_mode`.
- [`../../../CLAUDE.md`](../../../CLAUDE.md), §2 (dependencias del paso 9b, `taskAffinity`) y §5
  "Backup and sync".

## Fuentes

- [P] [`../prompts/P09b_FEAT_drive_manual_auth.md`](../prompts/P09b_FEAT_drive_manual_auth.md).
- [PR] [#20](https://github.com/javymv87/Vehicle-History/pull/20), fusionado el 2026-10-27,
  commit `48d42de`.
- [H] §8.2 "Paso 9b" y §8.3 de
  [`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md).
- [D] `CLAUDE.md` §2 (sin Custom Tab efímera en Android).
- [C] `lib/data/drive/manual_drive_auth_service.dart`, `lib/data/models/setting_key.dart`,
  `android/app/src/main/AndroidManifest.xml`.
