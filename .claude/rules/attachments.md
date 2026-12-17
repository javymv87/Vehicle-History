---
paths:
  - "lib/data/attachments/**"
  - "lib/data/**/*attachment*"
  - "lib/features/attachments/**"
  - "lib/features/entries/**"
  - "lib/features/vehicles/**"
  - "lib/features/owners/**"
  - "test/**/*attachment*"
---

Covers how attachment files are stored, staged, swept and selected; moved
from the old `CLAUDE.md` §2 ("Drift and schema migrations", "Attachments").

# Attachments

`Docs/02_data_model.md`, "Attachment".

- One row
  ↔ one file `attachments/<id>.<ext>` under the application support
  directory, never in public storage.
- Picked files are staged by
  `AttachmentStaging` in `attachments_tmp/<session>/` (wiped on cancel and at
  every start) and moved in with the row in one transaction
  (`AttachmentWriter.runWithMovedFiles`).
- Files are physically deleted only
  by the 30-day cleanup, the vehicle purge and the orphan sweep at start; a
  row whose file is missing is kept.
- `pickAndStage` calls
  `PickedFile.deleteSource` once a file is staged or refused, so the
  plugin's own cache copy goes at once; whatever is left goes with the cache
  at the next start.
- Photos are named `IMG_yyyyMMdd_HHmmss[_n].<ext>`
  (`photoFileName`, local time).
- Selection mode (U29) is the auto-disposed
  `attachmentSelectionProvider` family keyed by `AttachmentTarget`, shown by
  `AttachmentSelectionAppBar` on the three pages that list attachments;
  several are deleted with `AttachmentRepository.deleteMany` and brought
  back by one `restoreMany`, each all-or-nothing in one transaction.
