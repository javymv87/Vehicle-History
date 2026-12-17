FEAT PROMPT 9b — Google Drive, Mode 2: "Vincular cuenta manualmente" (AppAuth + PKCE)
You are working in the Vehicle History repo (`javymv87/Vehicle-History`). Read `CLAUDE.md` and `Docs/05_*` (backup / Drive) before touching anything. Talk to Javier in Spanish. Code, identifiers, comments and commit messages in English. Follow the branch, commit and PR rules in `CLAUDE.md` §10. Work autonomously; stop only at the STOP gates below.
Goal
Add a second way to link the Google account used for Drive backup, next to the existing Mode 1 (system account picker, `google_sign_in`), without changing anything in how the backup itself works (one copy wins, version guard, history of 5 days, mobile-data flag, `drive.file` scope, `appProperties` lookup — all unchanged, same DB schema v7).
Mode 2 = "Vincular cuenta manualmente":

* OAuth 2.0 Authorization Code + PKCE in the system browser / Chrome Custom Tab via `flutter_appauth`. Never a WebView. The app never sees the password.
* The Google account is not added to Android — it lives only inside the app.
* Same scope: `https://www.googleapis.com/auth/drive.file`, plus `openid email` to show which account is linked.
* Refresh token stored only in `flutter_secure_storage` (Android Keystore). Never in the `settings` table, never in files, never in logs.
* "Desvincular" revokes the token at Google (`https://oauth2.googleapis.com/revoke`) and wipes secure storage, even if revocation fails offline (then wipe anyway and tell the user).

Use case (keep it in mind for UX copy): Yade's phone links Javier's account in Mode 2 so that Javier's account does not appear in Gmail/Play/Chrome on her phone.
Fixed facts (do not change, do not ask)

* Android OAuth client ID (already registered, package `io.github.javymv87.vehicle_history`, SHA-1 of the project signing key): `724262826629-83b26p1jk89l4bgjtpb0dqk41h77ebfd.apps.googleusercontent.com`
* Redirect URI for AppAuth (reversed client ID, Google's convention for Android clients): `com.googleusercontent.apps.724262826629-83b26p1jk89l4bgjtpb0dqk41h77ebfd:/oauth2redirect` → `appAuthRedirectScheme` in `android/app/build.gradle(.kts)` = `com.googleusercontent.apps.724262826629-83b26p1jk89l4bgjtpb0dqk41h77ebfd`
* Discovery URL: `https://accounts.google.com/.well-known/openid-configuration`
* No client secret. Android client type is a public client; never add, read or store one.
* The Google Cloud consent screen is already "In production".
* New version: `0.9.1+11` in `pubspec.yaml`.
* New dependencies allowed: `flutter_appauth`, `flutter_secure_storage`. Apply the project's two-week rule (pick a version published ≥ 14 days ago; check pub.dev dates).
* iOS is ignored (Android-first); do not add iOS plist config beyond what the plugins need to compile.

Pass 0 — Verify before coding (STOP if anything fails)

1. Check `flutter_appauth` and `flutter_secure_storage` latest versions and their publish dates on pub.dev; choose versions respecting the two-week rule. Confirm compatibility with the pinned Flutter version in CI.
2. Confirm that `flutter_appauth` supports the custom-scheme redirect above with Google's discovery document and PKCE (S256) out of the box.
3. Check whether `flutter_appauth` (or the underlying AppAuth-Android version it bundles) can request an ephemeral / incognito Custom Tab so the browser does not keep Javier's Google session on Yade's phone. Report: supported / not supported.
   * If not supported: plan a one-line notice in the UI after linking: "La sesión de Google puede quedar abierta en el navegador del teléfono; ciérrala desde Chrome si no quieres que quede guardada." (externalised in ARB, IT/ES/EN).
4. Read the current Drive code: find the single place where the `googleapis` Drive client obtains credentials (Mode 1 → `google_sign_in` auth headers). Identify what needs to become an abstraction so Mode 2 can plug in.

STOP 0 — Report findings (versions chosen, ephemeral tab yes/no, where the auth abstraction will go, any surprise). Wait for Javier.
Pass 1 — Auth abstraction

* Introduce a `DriveAuthProvider` (or equivalent, follow existing naming) with implementations `SystemAccountAuthProvider` (existing Mode 1, behaviour unchanged) and `ManualAuthProvider` (Mode 2). Both expose: current account email, whether linked, `getAccessToken()` (refresh if expired, Mode 2 via `flutter_appauth` token refresh), `link()`, `unlink()`.
* The Drive client depends only on the abstraction. All existing Mode 1 tests keep passing untouched.
* Persist which mode is active in the `settings` table (key e.g. `drive_auth_mode`, values `system` | `manual`) and the linked email for display (key e.g. `drive_account_email`). Tokens never go in `settings`. No schema migration (v7 stays).
* Only one mode can be linked at a time. Linking in one mode when the other is linked is not allowed from the UI (unlink first).

Pass 2 — Mode 2 implementation

* `ManualAuthProvider.link()`: `authorizeAndExchangeCode` with PKCE, scopes `openid email https://www.googleapis.com/auth/drive.file`, `prompt=select_account` (so the user can pick/enter another account even if the browser has a session), `access_type=offline` if required to obtain a refresh token. Store refresh token (and nothing else sensitive) in `flutter_secure_storage`. Read email from the ID token (no extra network call).
* Token refresh: on `invalid_grant` (revoked/expired) → mark as unlinked, clear storage, surface a clear state in the UI ("Cuenta desvinculada, vuelve a vincularla").
* Logging: never log tokens, codes, or the full auth response. Log only event names.
* `unlink()`: revoke, then clear secure storage and settings keys.

Pass 3 — UI
In the Drive backup settings screen (existing), next to the current link button:

* Two clearly distinct actions: "Vincular con cuenta del teléfono" (Mode 1, existing) and "Vincular cuenta manualmente" (Mode 2), with a one-line explanation each.
* When linked, show mode + email and the "Desvincular" action.
* Error states for Mode 2: user cancelled the browser flow (no error, just back), network error, revoked token.
* If Pass 0 found no ephemeral tab support: show the notice from Pass 0.3 once after linking (dismissible).
* All strings in ARB files (IT/ES/EN). Colours only for state, always with icon/text.

Pass 4 — Tests

* Unit tests for `ManualAuthProvider` with `flutter_appauth` and `flutter_secure_storage` mocked: link success stores refresh token; refresh on expired access token; `invalid_grant` → unlinked + storage cleared; unlink → revoke called + cleared.
* Existing Drive tests unchanged and green.
* `flutter analyze` clean.

Pass 5 — Docs

* `Docs/05_*`: section "Modalidad 2" from "pendiente: paso 9b" → implemented, with the flow, where tokens live, the ephemeral-tab outcome, and the unlink behaviour.
* `Docs/00` "Estado" and `README.md` "Status": 9b done, next → 10 (recordatorios).
* `CLAUDE.md`: add the two dependencies to the stack list if not already there; add the rule "tokens only in secure storage, never in settings/files/logs" if not present.

Pass 6 — Phone test (STOP)
Build debug on the signed key as usual. Hand Javier this test script and watch `adb logcat` while he runs it:

1. Javier's phone (Mode 1 already linked): nothing changed, backup still works.
2. Yade's phone: remove Javier's Google account from Android settings. Open the app → Drive settings → "Vincular cuenta manualmente" → browser opens → sign in as Javier → back in the app, linked with his email shown.
3. Trigger a manual upload; check the copy lands in the same "Vehicle History" folder and the version guard sees the same lineage as Javier's phone.
4. Restore from cloud on Yade's phone → works.
5. Check Gmail, Play Store and Chrome account switcher on Yade's phone: Javier's account must not appear as a device account. Check Chrome's Google session state and report it (expected to persist if ephemeral tab was not available).
6. Kill the app, reopen after > 1 h (or force token expiry): refresh works silently.
7. "Desvincular" → app shows unlinked; in Google Account → Security → Third-party access, "Vehicle History" is gone.

STOP 6 — Wait for Javier's results. Fix in the same branch. Do not start anything beyond 9b.
Pass 7 — Ship
When Javier confirms: commit (English, Conventional Commits, no Co-Authored-By, no "Generated with Claude Code"), push, open the PR to `main` from branch `feature/drive-manual-auth`, wait for CI, squash-and-merge when green. Report the PR number and remind Javier to install the new build on both phones.
