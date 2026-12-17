PROMPT PARA CLAUDE CODE — Paso 13b: notificaciones locales (implementación)
Repositorio: `C:\Code\Vehicle-History`. Parte de `main` actualizado (`git pull`; debe estar en `e214a60` o posterior).
Háblame en español. Código, identificadores, comentarios y commits en inglés, sin firma ni atribución de Claude.

* Versión: `0.16.0+22`
* Rama: `feature/local-notifications`
* Esquema: v11 sin cambios (sin migración, sin tabla ni columna nueva).
* Solo Android. iOS debe seguir compilando, sin configurarlo ni probarlo.

1. Qué leer primero (en este orden)

1. `CLAUDE.md`.
2. Las reglas de `.claude/rules/`, leídas explícitamente con la herramienta de lectura, aunque deberían cargarse solas por ruta (todavía no está confirmado que esta versión las cargue): `reminders.md`, `database.md`, `architecture.md`, `ui-archetypes.md`, `localization.md`, `android.md`, `dependencies.md`, `units.md`, `backup-and-drive.md`.
3. `Docs/plan/prd/PRD-13b_notificaciones.md`: es la especificación del paso. Sus decisiones D1–D20 están cerradas y aprobadas por Javier (Pass 0 del 10 de diciembre de 2026).
4. `Docs/plan/prompts/P13b_FEAT_local_notifications.md`: el prompt original, para el detalle de cada pass, de las pruebas y de la prueba en el teléfono.
5. `Docs/08_recordatorios.md`, `Docs/03_features.md`, `Docs/06_settings_and_i18n.md`, `Docs/07_design_and_theming.md`.

Jerarquía: donde el prompt original y el PRD-13b no coinciden, gana el PRD-13b, que es posterior. En particular: versión `0.16.0+22` (D20); al resincronizar se cancelan solo las pendientes (D3); zona horaria por canal nativo propio, sin `flutter_timezone` (D19); `flutter_local_notifications` 22.3.3 exacta (D18); un aplazamiento ignorado por falta de su eje no programa nada (D5); icono vectorial "directions_car" (D12); tercera clave `notification_permission_asked` (D15). Para hechos sobre el código, gana el código; anota cada desviación. No inventes nada.
2. Pass 0 — Comprobación (sin STOP, salvo desajuste)
El plan ya está aprobado; no lo repitas. Solo comprueba que sigue cuadrando con `main` actual: desde el Pass 0 entraron el fix 0.15.1 (PR #30, aplazamiento sin eje) y dos PR solo de documentación (#31 y #32).

* Si todo cuadra, escribe en el chat un resumen de 5 líneas y sigue con el Pass 1 sin esperar.
* Si algo de D1–D20 ya no encaja con el código, STOP: dime qué, por qué y tu propuesta.
* Revisa también la regla de las dos semanas (`dependencies.md`) para la 22.3.3 y para cualquier otra dependencia que haga falta. Una dependencia que no esté en el PRD es STOP.

3. Pass 1 a 3
Como en el prompt original (Pass 1 dominio, Pass 2 Android y programador, Pass 3 UI), con las decisiones del PRD-13b. Un commit local al final de cada pass, sin push.
No escribas la configuración del plugin de memoria: lee el README y el changelog de la 22.3.3 (receivers del manifiesto, permisos, desugaring en Gradle, inicialización, API de programación, launch details) y síguelos.
4. Pass 4 — Documentación y coherencia

* `Docs/08_recordatorios.md`: nueva sección "Notificaciones" (qué notifica, cuándo, resincronización, permiso, límites: los km nunca notifican, la hora no es exacta, las restricciones de batería del teléfono pueden retrasarla). Quita la línea "La app no envía notificaciones del teléfono."
* `Docs/03_features.md`: la sección vuelve a llamarse "Recordatorios y notificaciones" y describe lo implementado. `Docs/04`: la viñeta "Por tiempo" dice que genera notificación. `Docs/01` punto 5, si hace falta.
* `Docs/06_settings_and_i18n.md`: las tres claves nuevas, con su ámbito de teléfono y sus valores por defecto.
* `CLAUDE.md` y `.claude/rules/`: lo que corresponda en `reminders.md` (notificaciones derivadas, nunca guardadas), `android.md` (manifiesto, receivers, canal nativo de zona horaria, icono), `dependencies.md` (la 22.3.3 y por qué no la 23) y `localization.md` si hace falta. `CLAUDE.md` debe seguir por debajo de ~310 líneas; el detalle va a las reglas.
* `README.md`: las notificaciones pasan de previstas a hechas.
* No toques la hoja de ruta en `Docs/`: vive en el planner (`Docs/plan/02_planner.md`). Los PRD fusionados no se editan.
* Auditoría de coherencia: `Docs/`, `CLAUDE.md`, reglas y código dicen lo mismo sobre las notificaciones. Informa de cada incoherencia encontrada y corregida.

5. Pass 5 — Teléfono (STOP antes del PR)
Como el Pass 5 del prompt original, con estos cambios:

1. Instala la `0.16.0+22` encima de la `0.15.1+21`, sin desinstalar. Datos intactos.
2. Antes de probar con la app cerrada, comprueba por adb si la app tiene Inicio automático y batería sin restricciones en MIUI. Si no puedes comprobarlo o activarlo, dime exactamente dónde tengo que tocar y espera.
3. Los pasos 2 a 9 del original sin cambios (recordatorios de prueba creados desde la interfaz, permiso una sola vez en claro y oscuro, las tres variantes de Ajustes, pendientes contra el planificador, "Probar notificación" con la app cerrada y en segundo plano, reinicio, borrado / idioma / hora, limpieza completa del teléfono y de tus archivos temporales, analyze y tests en verde).
4. Si el teléfono no está conectado, dime "Conecta el teléfono" y espera.
5. STOP. Informe final en español:
   * qué se hizo en cada pass, con las decisiones numeradas y las desviaciones respecto al PRD-13b;
   * lo que no pudiste verificar (en especial si el ahorro de batería retrasa o bloquea las notificaciones con la app cerrada mucho tiempo, y qué debería configurar yo en ese caso);
   * "Qué mirar tú": checklist de tres minutos en el teléfono, con las capturas a comparar.

6. Cuando diga "PR"
Antes de abrir el PR, cierra el registro del paso en la misma rama (los PRD se congelan al fusionar):

1. `Docs/plan/prd/PRD-13b_notificaciones.md`: estado `fusionado`, sección "Desviaciones durante la implementación" con lo del informe, horas (`est.` sin registrar; `real`: duración de la ejecución de Claude Code, del primer commit al merge, marcada como tal), y enlace al prompt de implementación.
2. Archiva este prompt como `Docs/plan/prompts/P13b_FEAT_local_notifications_impl.md`.
3. `Docs/plan/01_intake.md`: la entrada del 13b pasa a `hecho`, con el PR.
4. `Docs/plan/02_planner.md`: el 13b sale de "Próximos pasos" y entra en el historial con versión `0.16.0+22` y esquema v11; el estado actual pasa a `0.16.0+22`; el siguiente paso es el 15.

Después: push, PR (cuando tengas el número, ponlo en el PRD, el intake y el planner y súbelo), espera a que `analyze-and-test` esté en verde, squash merge, borra la rama y vuelve a `main`.
7. Nunca

* Cambios de esquema, migraciones o filas de auditoría por los ajustes.
* Permiso de alarma exacta, servicio en primer plano o trabajador en segundo plano.
* Notificaciones por vencimientos de km.
* IA dentro de la app o importación de recordatorios.
* Dependencias fuera del PRD-13b sin STOP.
* Textos visibles escritos a mano en el código; color sin icono y texto.
* Escritura directa en la base de datos del teléfono.
