# Prompts originales archivados

Cada archivo es el prompt con el que se lanzó un paso (o un fix, o una tarea)
en Claude Code, con el contenido intacto salvo el saneado indicado abajo.
Cada PRD lo enlaza como "Fuente original"; los fixes y tareas, desde su
entrada del [intake](../01_intake.md).

**Origen.** No había archivos `*PROMPT*.md` del proyecto en el PC; los
prompts se recuperaron el 17-12-2026 de las transcripciones locales de las
sesiones de Claude Code del proyecto (el bloque pegado con que empezó cada
sesión). Cuando el mismo prompt aparecía varias veces, se archivó la versión
más reciente (solo el paso 1 tenía dos versiones distintas; se guardó la del
16-10-2026 08:54).

**Saneado.** El serial ADB del teléfono del owner se sustituyó por
`<serial>` en `FIX_0.8.1_last_modified_at.md` y `P09_FEAT_drive.md`. No se
encontraron contraseñas, tokens, client secret, correos ni teléfonos. El
client ID de OAuth de Android que aparece en `P09b_FEAT_drive_manual_auth.md`
es un identificador público de la app y se deja.

| Archivo | Qué es | Fecha del prompt | PRD / intake |
| --- | --- | --- | --- |
| [P00_DOCS_translate_docs_es.md](P00_DOCS_translate_docs_es.md) | Traducción de `Docs/` al español (PR #6) | 16-10-2026 | [PRD-00](../prd/PRD-00_fundacion.md) |
| [P01_FEAT_theme_l10n.md](P01_FEAT_theme_l10n.md) | Paso 1: tema M3 y `gen_l10n` | 16-10-2026 | [PRD-01](../prd/PRD-01_tema_l10n.md) |
| [P02_FEAT_drift_owners_vehicles.md](P02_FEAT_drift_owners_vehicles.md) | Paso 2: capa Drift | 16-10-2026 | [PRD-02](../prd/PRD-02_capa_datos.md) |
| [P03_FEAT_vehicles_owners_screens.md](P03_FEAT_vehicles_owners_screens.md) | Paso 3: pantallas | 16-10-2026 | [PRD-03](../prd/PRD-03_pantallas_vehiculos_propietarios.md) |
| [P03b_FEAT_vehicle_kind_catalog.md](P03b_FEAT_vehicle_kind_catalog.md) | Paso 3b: tipo y catálogo | 16-10-2026 | [PRD-03b](../prd/PRD-03b_tipo_catalogo.md) |
| [P04_FEAT_entries.md](P04_FEAT_entries.md) | Paso 4: entradas | 19-10-2026 | [PRD-04](../prd/PRD-04_entradas.md) |
| [P05_FEAT_mileage.md](P05_FEAT_mileage.md) | Paso 5: kilometraje | 19-10-2026 | [PRD-05](../prd/PRD-05_kilometraje.md) |
| [P05b_FEAT_trash.md](P05b_FEAT_trash.md) | Paso 5b: papelera | 19-10-2026 | [PRD-05b](../prd/PRD-05b_papelera.md) |
| [P06_FEAT_backup_package.md](P06_FEAT_backup_package.md) | Paso 6: paquete de copia | 20-10-2026 | [PRD-06](../prd/PRD-06_paquete_copia.md) |
| [P07_FEAT_settings.md](P07_FEAT_settings.md) | Paso 7: ajustes | 21-10-2026 | [PRD-07](../prd/PRD-07_ajustes.md) |
| [P08_FEAT_attachments.md](P08_FEAT_attachments.md) | Paso 8: adjuntos | 22-10-2026 | [PRD-08](../prd/PRD-08_adjuntos.md) |
| [FIX_0.8.1_last_modified_at.md](FIX_0.8.1_last_modified_at.md) | Fix 8b (PR #18) | 22-10-2026 | [IN-23](../01_intake.md#in-23) |
| [P09_FEAT_drive.md](P09_FEAT_drive.md) | Paso 9: Drive | 23-10-2026 | [PRD-09](../prd/PRD-09_drive.md) |
| [P09b_FEAT_drive_manual_auth.md](P09b_FEAT_drive_manual_auth.md) | Paso 9b: modo 2 | 26-10-2026 | [PRD-09b](../prd/PRD-09b_drive_manual.md) |
| [P10_FEAT_archive.md](P10_FEAT_archive.md) | Paso 10: archivo | 27-10-2026 | [PRD-10](../prd/PRD-10_archivo.md) |
| [P11_FEAT_units.md](P11_FEAT_units.md) | Paso 11: unidades | 28-10-2026 | [PRD-11](../prd/PRD-11_unidades.md) |
| [P12_FEAT_fuel.md](P12_FEAT_fuel.md) | Paso 12: consumo | 29-10-2026 | [PRD-12](../prd/PRD-12_consumo.md) |
| [P13a_FEAT_reminders.md](P13a_FEAT_reminders.md) | Paso 13a: recordatorios | 03-11-2026 | [PRD-13a](../prd/PRD-13a_recordatorios.md) |
| [FIX_0.13.1_reminders_screens.md](FIX_0.13.1_reminders_screens.md) | Rediseño de las pantallas de recordatorios (PR #25) | 03-11-2026 | [IN-34](../01_intake.md#in-34) |
| [P14a_REFACTOR_shared_widgets.md](P14a_REFACTOR_shared_widgets.md) | Paso 14a: widgets compartidos | 04-11-2026 | [PRD-14a](../prd/PRD-14a_widgets_compartidos.md) |
| [P14b_UI_detail_archetype.md](P14b_UI_detail_archetype.md) | Paso 14b: detalle | 05-11-2026 | [PRD-14b](../prd/PRD-14b_detalle.md) |
| [P14cde_UI_forms_lists_dialogs.md](P14cde_UI_forms_lists_dialogs.md) | Pasos 14c–14e | 10-11-2026 | [PRD-14cde](../prd/PRD-14cde_formularios_listas_dialogos.md) |
| [TASK_2026-12-02_clean_test_data.md](TASK_2026-12-02_clean_test_data.md) | Tarea: limpiar los datos de prueba del Punto (sin PR) | 02-12-2026 | [IN-41](../01_intake.md#in-41) |
| [P13b_FEAT_local_notifications.md](P13b_FEAT_local_notifications.md) | Paso 13b: notificaciones (prompt del Pass 0) | 10-12-2026 | [PRD-13b](../prd/PRD-13b_notificaciones.md) |
| [FIX_0.15.1_snooze_without_axis.md](FIX_0.15.1_snooze_without_axis.md) | Fix aplazamiento sin eje (PR #30) | 10-12-2026 | [IN-44](../01_intake.md#in-44) |
| [DOCS_2026-12-17_planning_structure.md](DOCS_2026-12-17_planning_structure.md) | Esta estructura de planificación | 17-12-2026 | [IN-46](../01_intake.md#in-46) |
| [CHORE_2026-12-17_slim_claude_md.md](CHORE_2026-12-17_slim_claude_md.md) | Chore: adelgazar `CLAUDE.md` en reglas por rutas | 17-12-2026 | [IN-53](../01_intake.md#in-53) |
| [P13b_FEAT_local_notifications_impl.md](P13b_FEAT_local_notifications_impl.md) | Paso 13b: notificaciones (prompt de implementación) | 17-12-2026 | [PRD-13b](../prd/PRD-13b_notificaciones.md) |

Sin prompt original: la fundación de julio de 2026 (commits iniciales y PR
#1–#5), el fix de la lista vacía (PR #10) y el fix 0.14.1 (PR #28), que se
pidieron dentro de la sesión del paso correspondiente.
