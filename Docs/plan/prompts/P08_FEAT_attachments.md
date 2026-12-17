# FEAT_PROMPT_8 — Attachments for entries, vehicles and owners (schema v7), streamed backup

You are working on **Vehicle History** (`C:\Code\Vehicle-History`). Steps 1–7 are on `main`
(last: PR #16, `0504868`, schema v6, version 0.7.0+7). Roadmap:

| Step | Content |
| --- | --- |
| **8** | **Attachments + backup package with files**  ← this prompt |
| 9 | Google Drive automatic backup |
| 10 | Reminders |

Work autonomously. Stop **only** at the points marked **STOP**. This is the largest step so far;
keep the plan tight and the commits readable.

---

## Permanent rules (non-negotiable)

- **Talk to me in Spanish.** Code, identifiers, comments, commits, PR texts in **English**;
  `Docs/` in **Spanish**.
- Flutter / Dart through the pinned SDK (`.fvm/flutter_sdk/bin/…`). Never touch the global Flutter.
- All rules of `CLAUDE.md` apply: upgrade safety (non-destructive migration, pre-upgrade copy,
  data-integrity test, schema-dump CI guard), audit log on every user write, soft delete with
  `deleted_at`, UTC timestamps, no hard-coded user-facing strings (IT / ES / EN), `intl` formatting,
  the two-week rule for dependency versions.
- **Dependencies:** exactly two new ones, `image_picker` and `open_filex`, each at the newest
  version published at least 14 days ago. Nothing else: no `share_plus`, no image or thumbnail
  libraries, no permission helpers.
- **Native code:** one small Kotlin `MethodChannel` for streamed "save as" (see below). Android
  only; nothing for iOS.
- **Secrets:** never read, print or commit `android/key.properties` or any `.jks`.
- **Git and GitHub:** full cycle as in `CLAUDE.md`, with the **phone test session before the merge**.
  No AI attribution anywhere.
- **Phone safety** (`CLAUDE.md` §9): only the Xiaomi `22101316G`, always `-t <id>`, model checked
  before every install, always **over** the installed app, never uninstalling. If adb install is
  refused by MIUI, give me the APK path and I install it from Archivos. Another device or a
  mismatch → **STOP** and ask.

---

## Decisions already taken

### Data (record in `Docs/02`, Spanish; **replaces** `EntryImage`)

| Topic | Decision |
| --- | --- |
| Table | `attachments` (schema **v7**): technical columns (`id`, `created_at`, `updated_at`, `deleted`, `deleted_at`), `entity_type` (`logEntry` / `vehicle` / `owner`, same codes as `audit_log`), `entity_id`, `kind` (`image` / `pdf` / `other`), `file_name` (original name, shown to the user), `mime_type`, `relative_path` (`attachments/<id>.<ext>`), `size_bytes` (`CHECK >= 0`), `caption` (nullable), `sort_order` (int). Index `(entity_type, entity_id)`. No FK (polymorphic): the repository checks that the target exists and is live |
| Migration v6 → v7 | Creates the table and index only. Data-integrity test with realistic v6 rows (incl. settings rows): everything intact, chains v1 → v7 … v6 → v7, real upgrade of a v6 file with its `pre_v6` copy |
| Files | Stored under `<appSupportDir>/attachments/`, named by the attachment id plus extension. Never in the gallery or public storage. One row ↔ one file |
| Limits | Max **25 MB** per file (rejected with a message). Photos from camera and gallery are taken through `image_picker` with `maxWidth = maxHeight = 2000` and `imageQuality = 85`; files picked with `file_picker` are stored as they are |
| Caption | Optional, editable from the viewer / detail |
| Audit | `entity_type` `attachment`, operations create / update (caption, order) / delete / restore |
| Deleted parent | Attachments of a trashed vehicle (its own and its entries') stay as they are and are hidden with it. Attachments of a soft-deleted entry or owner likewise |
| Physical delete | Files are removed **only** by: the 30-day cleanup (soft-deleted attachments older than 30 days → file and row; attachments of purged owners), vehicle purge / Vaciar papelera (all attachments of the vehicle and of its entries, whatever their flags), and the orphan sweep at startup (files under `attachments/` with no row → deleted; rows whose file is missing are **kept** and shown with a "Archivo no encontrado" placeholder) |
| Staging | The entry form stages picked files under `<appSupportDir>/attachments_tmp/<formSession>/`. On save: files moved into place and rows inserted, with the entry, in one transaction (if the transaction fails, the moved files are removed). On cancel or on app start: `attachments_tmp/` wiped |
| Trash counts | The delete-vehicle dialog and the Papelera rows add "y K adjuntos" (count of the vehicle's own plus its entries' live attachments) |

### Sources and viewing

| Topic | Decision |
| --- | --- |
| Add | A bottom sheet with **Cámara**, **Galería**, **Archivo**. Camera and gallery via `image_picker` (Android 13+ photo picker, no storage permission; `CAMERA` permission in the manifest, runtime request handled by the plugin; denied → clear message). Files via the existing `file_picker` |
| View images | Full-screen viewer with pinch zoom and swipe between the images of the same owner entity; caption shown and editable; actions **Guardar en…** and **Eliminar**. Thumbnails rendered with `Image.file` + `cacheWidth` (no thumbnail files) |
| View PDF / other | Opened with the phone's app through `open_filex`; no viewer app installed → message. Same **Guardar en…** / **Eliminar** actions from the list |
| Guardar en… | Uses the native save-as channel below (streamed), with the original `file_name` |

### Screens (record in `Docs/03`, Spanish)

| # | Decision |
| --- | --- |
| U22 | **Entry form** (create and edit): an "Adjuntos" section with thumbnails, an add tile and per-item remove. On create, staged until save; on edit, additions staged and removals applied on save as soft deletes. Cancel discards staged files |
| U23 | **Entry detail**: "Adjuntos" section, thumbnails grid for images and rows for PDF / other (icon, name, size); tap opens; add from here too |
| U24 | **History row**: a paperclip with the count when the entry has attachments |
| U25 | **Vehicle page**: new tab **Documentos** after Kilometraje (Historial, Kilometraje, Documentos, Ficha). FAB on that tab = "Añadir documento". List of the vehicle's own attachments (libretto, póliza, revisión…), same actions |
| U26 | **Owner detail**: "Documentos" section with the same list and add button |
| U27 | **Copia de seguridad** page: shows "N adjuntos, 123 MB" next to the last export date |
| U28 | Material 3, ≥ 48 dp, dark mode, large text, 360 dp; loading indicators while picking, saving and exporting |

### Backup package with files (record in `Docs/05`, Spanish)

| Topic | Decision |
| --- | --- |
| Contents | `attachments/` now holds the files of **every** attachment row, live or soft-deleted (the Trash travels with the package). `format_version` stays **1**; the manifest gains `counts.attachments` and `attachments_bytes`. A step-6 package (empty `attachments/`) must still import |
| Export, streamed | The zip is written to a **temporary file on disk** with `archive`'s file-based encoder (database copy and attachments added one by one, never the whole package in memory). Then the native channel saves it (below). Temp file deleted afterwards, also on failure |
| Native save-as | Kotlin `MethodChannel` (e.g. `vehicle_history/files`) with `saveFile(sourcePath, suggestedName, mimeType)`: fires `Intent.ACTION_CREATE_DOCUMENT`, on result copies the source file to the returned `Uri` through `contentResolver.openOutputStream` with a 64 KB buffer, returns `saved` / `cancelled` / an error. Used for the package export **and** for "Guardar en…" of a single attachment. `file_picker.saveFile` is no longer used for export |
| Import | Extract to a temp dir; validate as today plus: every manifest-counted file present (missing files are tolerated and reported in the confirmation dialog as "faltan K archivos"); total size check against free space. Replace: `pre_import` now keeps **both** the database copy and the old `attachments/` dir (renamed), the new dir moved into place; any failure → both restored. After success, old `pre_import` material from the previous import is deleted |
| Confirmation | Adds "N adjuntos (123 MB)" to the dialog |

### Version

`pubspec.yaml` `version: 0.8.0+8` and the `appVersion` constant.

---

## Pass 0 — Branch and baseline

`main` up to date and clean → `git switch -c feature/attachments`. Identity, attribution setting,
pinned SDK, phone-safety rule checked. Baseline gates green.

## Pass 1 — Read and plan

`CLAUDE.md`, `Docs/02`, `03`, `05`, `lib/data/` (backup service, cleanup service, trash purge),
`lib/features/entries/`, `vehicles/`, `owners/`, `backup/`, `android/app/src/main/` (manifest,
`MainActivity`), `test/`. Check `image_picker` and `open_filex` versions and release dates on
pub.dev (two-week rule) and what `open_filex` needs in the manifest (its own `FileProvider`).
Short plan with the order of the sub-features, continue.

## Pass 2 — Schema v7

Table, index, `schemaVersion` 7, `make-migrations`, v7 dump, generated steps / tests,
data-integrity test as above.

## Pass 3 — Files and data layer

`AttachmentStore` (paths, move from staging, delete, orphan sweep, total size) behind an
interface with an in-memory fake. `AttachmentRepository` (`watchByEntity`, `create` from a
staged file, `updateCaption`, `reorder`, `delete`, `restore`). Cleanup service and vehicle purge
extended to files. Staging service for the entry form. Trash counts.

## Pass 4 — Native save-as and backup

Kotlin channel; Dart wrapper behind an interface with a fake. Backup service: streamed export,
attachments in the package, import with the extended safety net, manifest fields. Remove the
in-memory export path.

## Pass 5 — UI

U22–U28. `lib/features/attachments/{pages,widgets,controllers}` for the shared pieces (bottom
sheet, grid, list row, viewer); the entry form, entry detail, vehicle page, owner detail and
backup page use them. Strings in the three ARB files (plurals for counts).

## Pass 6 — Tests and gates

- Unit (depth here): repository rules (target must exist and be live, size limit, kinds from
  mime / extension, caption, reorder, delete / restore, audit rows); staging (save moves files
  and inserts rows atomically; cancel wipes; failure removes moved files); cleanup (30-day
  attachments with files, orphan files removed, missing-file rows kept, purge removes files of
  vehicle and entries, owner purge); trash counts; backup (package contains every attachment
  file, manifest counts and bytes, import restores files, import of a step-6 package, import with
  a missing file tolerated, failure restores database **and** attachments dir); export never
  loads the package into memory (test with a fake store of a few MB and assert the encoder
  writes to the file path, or at least that no `Uint8List` of the package size is produced).
- Widget (sparingly): entry form stages and discards; detail grid; paperclip count; Documentos
  tab; viewer caption; backup page counts.
- Migration tests from Pass 2.
- Gates as in CI + clean-tree CI simulation. The Kotlin code must compile in a debug build
  (`flutter build apk --debug`), since CI does not build Android.

## Pass 7 — Documentation

- `Docs/02` (Spanish): `attachments` replaces `EntryImage`; files, limits, physical delete rules.
- `Docs/05` (Spanish): package with files, streamed export, native save-as, import safety net.
- `Docs/03` (Spanish): U22–U28.
- `CLAUDE.md`: new dependencies and why, the native channel, staging rules, where files live.
- `README.md` "Status" + `Docs/00` "Estado": step 8 done, next step 9.

## Pass 8 — Commit, push, PR, CI (no merge yet)

One commit, e.g. `feat: add attachments for entries, vehicles and owners with streamed backup`.
Push, PR, CI green. **Do not merge yet.**

## Pass 9 — Phone test session (before the merge)

Install **over** the installed app, logs open. **Never delete my Fiat Punto.** Ask me to check, in
Spanish:
1. Data intact after the v6 → v7 upgrade (`pre_v6` copy present); nothing shows attachments yet.
2. New entry on the Punto: photo with the camera, photo from the gallery, caption on one; cancel
   a second new entry with a staged photo → nothing left (check `attachments_tmp/` is empty).
3. Edit that entry: remove one photo, add a PDF; paperclip count on the history row.
4. Vehicle → Documentos: add a PDF (any) and an image; open the PDF with the phone's app; viewer
   zoom and swipe on the images; Guardar en… of one image to Downloads.
5. Owner → Documentos: add an image. Delete it → Undo → back.
6. Export: the package size is plausible, save it to **Downloads** and then to a **Drive folder**
   from the same dialog; the backup page shows attachment count and size. Watch the log for
   memory warnings.
7. Change the caption, then import the Downloads package → the old caption is back and every
   file opens. Import the step-6 package you still have in Download/Vehicle History (or build one
   from a v6 fixture) → works, zero attachments.
8. Throw-away vehicle with two attachments and an entry with one: delete → dialog says "y 3
   adjuntos" → Papelera → Eliminar definitivamente → with `adb run-as`, count files under
   `attachments/` before and after (3 fewer).
9. Dark mode, phone language IT / EN, large text on the viewer and the Documentos tab.

Fix, reinstall, repeat until I say OK. Then CI green → `gh pr merge --squash --delete-branch`
(no `Co-authored-by`) → `git switch main && git pull` → show the merge commit. Delete the test
packages and APKs from the phone and the PC afterwards.

---

## Final report

In Spanish:
1. Migration v6 → v7 and the data-integrity test; result of the real upgrade on the phone.
2. Files: where they live, staging, the three physical-delete paths, the orphan sweep.
3. Backup: streamed export, the native channel, the import safety net with files.
4. Dependencies chosen with versions and release dates; manifest changes.
5. Files created / modified, grouped by pass.
6. Decisions you took on your own and why.
7. Gates and CI result.
8. Phone test: issues and fixes.
9. PR link and merge commit hash.

Step 9 (Google Drive) does not start until I ask for it.
