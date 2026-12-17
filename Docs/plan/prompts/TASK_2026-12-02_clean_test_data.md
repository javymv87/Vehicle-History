TASK: Clean the test data of the Fiat Punto on the phone, then export a clean
backup package to the PC. No code changes, no commits, no version bump.

Talk to me in Spanish.

CONTEXT
- App 0.15.0+20, schema v11, installed on my phone. Repo on main, clean.
- The Punto still holds test data from steps 13a/14: test reminders (e.g.
  "Bujías", "Correa de distribución edit"), test maintenance entries at
  180.000, 190.000 and 200.000 km, and the odometer readings created by them.
- Next step after this is /load-reminders from the Punto manual. A leftover
  test reminder of the same kind as a manual one would break the partial
  unique index, so every test reminder must go.

RULES
- Delete ONLY through the app UI, driven by adb (uiautomator dump + input).
  Never write to the app database directly, never use run-as to push files,
  never edit the phone's data by SQL.
- Do not touch any other vehicle, owner, attachment or setting.
- Do not uninstall or reinstall the app. Do not clear app data.
- Odometer readings can only be deleted from the last one backwards; follow
  that order. The initial reading is never deleted.
- If any step behaves differently from what you expect, stop and tell me.
  Do not improvise a workaround.

PASS 0 — Safety copy and inventory (ends with a STOP)
1. Check the phone is connected and unlocked (adb devices). If not, say
   "Conecta el teléfono" and wait.
2. In the app, export a backup package (Ajustes → export) to Download, pull
   it with adb to a folder outside the repo (e.g. C:\Temp\vh_cleanup\) and
   name it punto_before_cleanup_<timestamp>.zip. Verify the zip opens and
   the sqlite passes integrity_check (py -3 for scripts; python3 does not
   work on this PC).
3. From that pulled copy (read-only), list for the Punto: all reminders with
   their history, all entries, all odometer readings, with dates and km.
4. Show me two lists: "Voy a borrar" and "Se queda", with the reason for each
   doubtful row. Anything you are not sure is test data goes to "Se queda"
   with a question.
STOP. Wait for my "ok" or my corrections.

PASS 1 — Delete
1. Delete the approved reminders, then the entries, then the readings from
   the last one backwards.
2. After each deletion confirm on screen (uiautomator dump) that the row is
   gone. Let the Undo snackbar expire; do not tap it.
3. Check that the current odometer of the Punto is the value from the
   "Se queda" list.

PASS 2 — Verify and export clean
1. Export a new package from the app, pull it to the same folder as
   punto_clean_<timestamp>.zip, run integrity_check.
2. In the clean copy verify: no live reminders for the Punto (deleted_at
   set on all of them or none present), no test entries or readings alive,
   last reading and current odometer consistent.
3. Tell me whether soft-deleted reminder rows still occupy the partial
   unique index, i.e. whether /load-reminders can insert the same kinds
   now or needs the 30-day purge first. Only report it; do not fix it.
4. Remove temporary files from the phone's Download folder that you created.

FINAL REPORT (Spanish)
- What was deleted, what stayed, final odometer.
- Paths of both packages on the PC.
- Answer to point 3 of Pass 2.
- "Qué mirar tú": two or three things to check on the phone in one minute.
