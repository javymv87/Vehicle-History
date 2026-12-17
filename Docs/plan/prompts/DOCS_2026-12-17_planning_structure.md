PROMPT PARA CLAUDE CODE — Estructura de planificación completa (documento base, intake, PRD, planner)
Repositorio: `C:\Code\Vehicle-History`. Parte de `main` actualizado (`git pull`; debe estar en `2b6aebb` o posterior).
Trabajas en autonomía y sin STOP. Es una tarea solo de documentación: no tocas código, `pubspec.yaml`, la versión, el esquema, los tests ni la CI. Háblame en español; los commits van en inglés.
1. Objetivo
Dejar el repo como si el proyecto se hubiera hecho desde el principio con el método que Javier usa en el trabajo: documento base → intake → PRD → planner → PR, sin sprints. Aquí un paso = un PRD = un prompt de Claude Code = un PR.
Las tres reglas de fondo:

* Documento base = `Docs/01–08`, vivo. Describe cómo es la app hoy. Es lo que lee cada sesión de Claude Code y no se borra.
* PRD = uno por paso, congelado al fusionarse. Registra qué se decidió, por qué y cómo se aceptó, tal como era en ese momento. Un PRD cerrado no se edita nunca. Si un paso posterior cambia algo, el PRD viejo solo recibe una línea al principio: `> Superado en parte por PRD-XX (motivo en una línea).`
* Sin duplicación. La historia que hoy está mezclada en `Docs/` (hojas de ruta, "pendiente: paso X", notas de qué cambió en tal paso) sale de `Docs/` y queda en los PRD, el intake o el planner. `Docs/` termina siendo estado actual puro.

Eres fiel a lo que Javier decidió y a lo que está implementado. No tomas decisiones de producto ni inventas nada. Lo que no consta queda como `no registrado`. Lo que falta decidir para el futuro queda como pregunta abierta, sin respuesta propuesta.
2. Jerarquía de fuentes (de mayor a menor)

1. El código en `main`.
2. `Docs/01–08`, `CLAUDE.md`, `README.md`.
3. Los prompts originales de cada paso (sección 3).
4. Historial de git y PR fusionados (`git log`, y `gh pr list --state merged --limit 100` + `gh pr view <n>` si `gh` está disponible).
5. Los hechos registrados por Javier de la sección 8 de este prompt.

El resultado tiene que ser totalmente coherente: documento base, intake, PRD, planner, PR e implementación cuentan la misma historia y el mismo estado. Javier no decide nada en esta tarea. Las discrepancias se resuelven así:

* `Docs/` (documento base) contra el código: el documento base describe la app tal como es hoy, así que corriges `Docs/` para que diga lo que hace el código. Es un error de documentación, no una decisión. Cada corrección va al informe.
* El código contra una decisión registrada de Javier (prompt, PR o sección 8) sin que conste ningún cambio de decisión posterior: puede ser un defecto. No tocas el código ni decides. `Docs/` sigue describiendo el código; en el PRD del paso queda la decisión original con la nota `posible defecto: el código hace X (ver informe)`, y en el intake abres una entrada `pendiente sin PRD` del tipo `IN-NN — posible defecto: …`. Según la regla "primero y aparte", Javier lo corregirá en un `fix` antes del siguiente paso.
* Entre fuentes de historia (prompt, PR, sección 8): gana la más tardía, porque refleja la última decisión. Si no se puede saber cuál es la más tardía, va al informe.
* En un PRD congelado escribes lo que se decidió en aquel momento, aunque un paso posterior lo cambiara a propósito, y añades la línea "Superado en parte por…".

3. Prompts originales: búscalos tú
Javier no tiene que buscar nada. Busca en su PC los archivos de prompt de los pasos anteriores:

* Patrones: `*PROMPT*.md` (`FEAT_PROMPT_*`, `FIX_PROMPT_*`, `UI_PROMPT_*`, `REFACTOR_PROMPT_*`, `CHORE_PROMPT_*`, `INTAKE_PROMPT*`, `DOCS_PROMPT_*`).
* Dónde: el repo (también lo no rastreado), `%USERPROFILE%\Downloads`, `Documents`, `Desktop`, `C:\Temp`, `C:\Code`, `C:\WORK` si existe. No recorras el disco entero.
* Si hay varias versiones del mismo prompt, la buena es la más reciente (Javier reenviaba el prompt completo en cada cambio).

Los prompts encontrados se archivan en el repo, en `Docs/plan/prompts/`, renombrados por paso (`P04_FEAT_entries.md`, `P13a_FEAT_reminders.md`, …), con el contenido intacto salvo el saneado de abajo. Cada PRD los enlaza como "Fuente original". Hoy esos archivos solo están sueltos en el PC, igual de volátiles que un chat; en el repo quedan a salvo.
Saneado obligatorio antes de commitear (política de la empresa: nada de credenciales ni datos personales de terceros en claro):

* Contraseñas, contraseñas del keystore, tokens, refresh tokens, client secret, connection strings con contraseña → `<redactado>`.
* Correos y teléfonos de personas → `<correo>` / `<teléfono>`. Los identificadores públicos de la app (package, client ID de OAuth, SHA-1 del certificado) no son secretos y se dejan.
* Comprueba con `gh repo view --json visibility` si el repo es público o privado y dilo en el informe. Si es público, sé más estricto: ante la duda, redacta.

Si falta el prompt de un paso, su PRD se construye con las fuentes 1, 2, 4 y 5, y en el informe lo marcas como "sin prompt original".
4. Estructura final

```
Docs/
  01–08 …                      ← documento base (se queda; se le quita la historia)
  plan/
    00_documento_base.md       ← portada del documento base: índice de Docs/01–08 + visión, principios, método
    01_intake.md
    02_planner.md
    prd/
      PRD-00_fundacion.md
      PRD-01_… … PRD-14cde_…  ← un PRD por paso fusionado
      PRD-13b_notificaciones.md
      PRD-15_mediciones_umbrales.md
      PRD-16_informe_pdf.md
    prompts/                   ← prompts originales archivados (sección 3)
    plantillas/
      intake_entrada.md
      prd.md
      prompt_claude_code.md
```

Idioma: español (como `Docs/`). Nombres de archivo como los de `Docs/`.
`Docs/00_README.md`: si su contenido se solapa con `Docs/plan/00_documento_base.md`, se fusionan en uno solo y el otro se elimina o queda como un enlace de una línea. Elige la opción que deje menos duplicación y explícalo en el informe.
5. Contenido
5.1 `00_documento_base.md`

* Visión y propósito (1 párrafo).
* Usuarios: Javier y Yade, cada uno en su teléfono, con el mismo Drive. El teléfono de Yade se usa solo para pruebas.
* Índice del documento base: cada capítulo de `Docs/01–08` con una línea de qué contiene.
* Fuera de alcance / descartado (sección 8.3), con fecha y motivo cuando conste.
* Principios permanentes: offline-first; nunca romper ni perder datos de versiones anteriores al instalar o migrar; nada de IA dentro de la app (la IA trabaja fuera, en el proyecto); EUR fijo; color reservado al estado, siempre con icono o texto; el resto de reglas de `CLAUDE.md`, enlazadas, no copiadas.
* Método de trabajo (sección 8.4) y el flujo intake → PRD → prompt → PR, con la regla de congelado de los PRD.
* Glosario corto: paso, pass, STOP, PRD, intake, fix, excepción, página de revisión.

5.2 `01_intake.md`
Registro de pedidos con entradas `IN-NN` en orden cronológico. Cada entrada: fecha (o "sin fecha") · pedido de Javier en una o dos líneas · estado (`hecho` / `PRD aprobado` / `PRD borrador` / `pendiente sin PRD` / `aplazado` / `descartado`) · enlace (PRD, PR o `Docs/`).

* Una entrada por cada paso hecho, enlazada a su PRD.
* Los fixes (8b, 0.14.1, 0.15.1 y cualquier otro que encuentres en el historial) no tienen PRD propio: son entradas del intake enlazadas al PRD del paso que corrigen y a su PR. En ese PRD se añade una línea "Corregido después por PR #NN (motivo)"; esa línea y la de "Superado" son las únicas modificaciones permitidas en un PRD congelado.
* Pendientes, aplazados y descartados: los de la sección 8.
* Al principio, cómo se agrega una entrada (con enlace a la plantilla).

5.3 `02_planner.md`

* Próximos pasos en el orden de la sección 8.1: paso · PRD · versión prevista · esquema previsto · dependencias · estado · horas (est./real).
* Historial de entregas: todos los PR fusionados (número, título, fecha, paso o fix, versión, esquema, PRD). Horas = "no registrado" para el pasado.
* Convenciones: numeración de pasos y fixes, versionado (+1 de minor por paso fusionado, +1 de patch por fix), ramas y commits (enlace a `CLAUDE.md` §10), cuándo nace un PRD (cuando un paso pasa a ser el siguiente o tiene decisiones cerradas), regla de congelado.
* Desde ahora cada paso registra horas estimadas y reales.

5.4 PRD
Plantilla `plantillas/prd.md` con: estado (`borrador` / `aprobado` / `fusionado`) · fecha · paso · versión · esquema · PR · rama · fuente original (prompt) · problema / objetivo · alcance · fuera de alcance · decisiones (con fecha y motivo cuando conste; si no, `motivo no registrado`) · alternativas descartadas en ese paso · reglas de dominio introducidas · impacto en datos (esquema, migración, backup/Drive) · criterios de aceptación · prueba en el teléfono (cómo se probó y en qué teléfono) · desviaciones durante la implementación · enlaces a `Docs/`.

* Pasos fusionados: estado `fusionado`. Las secciones sin fuente quedan como `no registrado`; nunca se rellenan por deducción. Mapea cada PR a su paso con el historial y la sección 8.2; si la numeración de los primeros pasos no está clara, asígnala por orden cronológico y explica en el informe cómo lo hiciste.
* PRD-13b: estado `aprobado (Pass 0 hecho)`, con la sección 8.5.
* PRD-15 y PRD-16: estado `borrador`. Solo lo decidido (sección 8.1); todo lo demás va a "Preguntas abiertas", formulado como pregunta y sin respuesta propuesta.

5.5 Limpieza de `Docs/01–08` (historia fuera)

* Quita de `Docs/` las hojas de ruta, los "pendiente: paso X", los "en el paso N se cambió…" y cualquier nota de evolución. Cada cosa quitada debe quedar en el PRD, el intake o el planner que corresponda; no se pierde nada, se muda.
* Si `Docs/` contradice el código, corriges `Docs/` para que describa el código (sección 2). No inventas comportamiento que el código no tenga y no borras especificación que el código cumple.
* `README.md` "Status" y `CLAUDE.md`: una línea que remita al planner como fuente de la hoja de ruta, y en `CLAUDE.md` una sección corta "Planning" (en inglés, como el resto del archivo) con el flujo intake → PRD → prompt → PR, la regla de congelado y la ruta `Docs/plan/`. `CLAUDE.md` no debe pasar de 300 líneas.

5.6 Plantillas

* `intake_entrada.md`, `prd.md` (la de 5.4).
* `prompt_claude_code.md`: la estructura real de los prompts del proyecto (contexto, decisiones cerradas, Pass 0 con STOP, pass de implementación con commit local, pass de documentación, prueba en el teléfono con STOP, git/PR, informe final con "Qué mirar tú"), tomada de los prompts que encuentres. Incluye que el prompt de cada paso nuevo se guarda en `Docs/plan/prompts/` y se enlaza desde su PRD.

6. Pass y reanudación

* Pass 1 — Inventario (no escribes): fuentes de la sección 2, búsqueda de prompts, mapa PR → paso, lista de historia a mudar desde `Docs/`, discrepancias.
* Pass 2 — Prompts y PRD de pasos fusionados, en tandas de 4–5 PRD con un commit local por tanda.
* Pass 3 — PRD 13b/15/16, intake, planner, documento base, plantillas.
* Pass 4 — Limpieza de `Docs/` y enlaces (5.5).
* Pass 5 — Coherencia cruzada: el código y `Docs/` dicen lo mismo; intake, planner, PRD, `Docs/`, `CLAUDE.md` y `README.md` coinciden en versiones, esquemas, PR y orden; cada PR del historial tiene su PRD o su entrada de intake; todos los enlaces relativos existen; cada afirmación de un PRD tiene fuente; nada se perdió en la mudanza de la historia; no queda ningún secreto ni dato personal de terceros (`git diff main` revisado con ese fin).
* Pass 6 — Git (sección 9) e informe (sección 10).

Si la sesión se corta por límite de uso: al retomar, mira la rama `docs/planning-structure` (local y remota) y los commits por tanda, y sigue desde la siguiente tanda sin rehacer lo hecho. Haz push de la rama al terminar cada pass para que el avance no se pierda.
7. Qué NO hacer

* No tocar `lib/`, `test/`, `android/`, `ios/`, `tool/`, `pubspec.yaml`, la versión, la CI ni el esquema.
* No cambiar en `Docs/01–08` nada que no sea mudar la historia o alinear el texto con el código.
* No corregir el código aunque parezca un defecto: solo se registra (sección 2).
* No proponer respuestas a las preguntas abiertas ni rellenar huecos con suposiciones.
* No editar un PRD congelado salvo con las líneas "Superado…" y "Corregido después…".
* No añadir dependencias ni herramientas.

8. Hechos registrados por Javier (fuente de rango 5)
8.1 Hoja de ruta

* Estado actual: `0.15.1+21`, esquema v11, último PR #30 (10 de diciembre de 2026).
* Orden pendiente:
   1. 13b — notificaciones locales (`0.16.0+22`, esquema v11 sin cambios, rama `feature/local-notifications`).
   2. 15 — mediciones con umbrales. Decidido: los umbrales salen del documento técnico / manual de uso del vehículo, son modificables como los recordatorios y usan el mismo mecanismo de carga desde el manual (IA fuera de la app). Lo demás está abierto, incluido si hace falta migración.
   3. 16 — informe PDF. Decidido: personalizable en qué incluir y en el periodo (por fechas o por rango de km, como el filtro de Informes). Lo demás está abierto.
   4. Opcionales, sin orden: gráfico de consumo ("cuando toque") y selector de la copia de Drive a restaurar.
* Aplazado: carga real de recordatorios desde el manual del Punto (`/load-reminders`, runbook en `Docs/08`). El 2 de diciembre de 2026 Javier aclaró que ningún dato de la app es real; se hará cuando los haya.
* El número 14 se usó para los arquetipos de UI (14a–14e), por eso las mediciones son el 15 y el PDF el 16.

8.2 Decisiones por paso (con motivo cuando consta)

* Fundación (julio de 2026): diseño conceptual completo antes de escribir código ("tener un documento general con todas las características antes de la primera línea"); `Docs/` en italiano, traducido al español en octubre de 2026 porque Javier es hispanohablante (`CLAUDE.md` y `README.md` en inglés); un solo `CLAUDE.md` en la raíz, sin `CLAUDE.md` anidados ni submódulos; CI `analyze-and-test` como puerta obligatoria y ruleset `main-protection` (merge solo por PR). Intake técnico: Riverpod (es lo más caro de cambiar después); `go_router` (los recordatorios tendrán que abrir una pantalla concreta desde una notificación); `drift_flutter`; EUR fijo sin campo de moneda; fechas de calendario sin zona + timestamps técnicos en UTC; costes en céntimos enteros, nunca `double` (evita errores de coma flotante al sumar); tests en repositorios y lógica de dominio, widget tests mínimos; inglés como plantilla ARB y como idioma de respaldo; Material 3 con color semilla azul profundo. Orden inicial: tema M3 + `gen_l10n` → Drift con `vehicles` y `owners` → vehículos de punta a punta. Licencia: sin archivo `LICENSE`, decisión deliberada.
* Octubre de 2026: Javier quiere llegar pronto a una versión usable (hobby); orden de pasos 3–6: pantallas de vehículos y propietarios → entradas base → kilometraje → export/import con clave de firma fija. Antes del Drive quiso idioma cambiable, fotos y adjuntos.
* Paso 4 — entradas base (esquema v3, PR #12): se pueden registrar entradas pasadas (mantenimientos olvidados); fecha futura solo para vencimiento legal, gasto y nota; si una entrada tiene más km que el odómetro, se ofrece actualizarlo (la lectura se crea solo si el usuario acepta); entrada con fecha pasada y km superiores → aviso con confirmación, sin bloqueo.
* Paso 5 — kilometraje (v4, PR #13, 19 de octubre de 2026): historial del odómetro independiente de los km de las entradas; lectura inicial siempre presente, no borrable pero corregible mientras sea la única; fecha ≤ hoy y ≥ última lectura; salto > 50.000 km pide confirmación sin bloquear; solo se borra la última, con Deshacer; pestaña "Kilometraje"; `.gitattributes` con `eol=lf` (ruido CRLF entre los dos PC).
* Paso 5b — Papelera (v5 con `deleted_at`, PR #14, 20 de octubre de 2026): borrar un vehículo pide confirmación diciendo qué se pierde, luego Deshacer unos segundos, luego Papelera; restaurar o eliminar definitivamente (también "Vaciar"); limpieza física a los 30 días al abrir la app; un propietario con vehículos en la Papelera no se puede borrar; entradas, lecturas y propietarios sueltos solo tienen Deshacer.
* Paso 6 — export/import (v6, PR #15, 20 de octubre de 2026): paquete `.zip` (manifest + sqlite + `attachments/`); dependencias `file_picker` y `archive`; importación con copia `pre_import` y restauración automática si falla; esquema más nuevo rechazado, más viejo migrado; tabla `settings`; clave de firma de Javier fuera del repo, usada también en debug; una sola app en el teléfono ("trátalas como la misma"); cambio de firma una sola vez; versión +1 por paso fusionado.
* Paso 7 — ajustes (idioma y tema, sin migración, `0.7.0+7`, PR #16, 21 de octubre de 2026).
* Paso 8 — adjuntos (v7, `0.8.0+8`, PR #17, 22 de octubre de 2026): tabla única `attachments` para entradas, vehículos y propietarios (sustituye a `EntryImage`); cámara, galería y archivo (`image_picker`, `open_filex`); fotos reducidas a 2.000 px / calidad 85, máximo 25 MB; borrado con Deshacer y archivo físico eliminado solo en la limpieza; exportación por streaming con código Kotlin propio (diálogo "guardar como", copia por bloques), sin `share_plus` ni cargar el zip en memoria; iOS ignorado. Fix 8b (`last_modified_at` del manifest también para adjuntos y purga, `0.8.1+9`, PR #18): aquí nace la regla "lo que queda del paso viejo se resuelve antes y aparte".
* Paso 9 — Drive (`0.9.0+10`, v7, PR #19, 26 de octubre de 2026): "una copia gana", no es sincronización entre teléfonos; las dos vías conviven (export manual y copia automática en Drive), para usos distintos; scope `drive.file` (no sensible), carpeta visible "Vehicle History", copia localizada por `appProperties` y no por nombre; subida automática solo cuando cambió solo lo local, bajada nunca automática, divergencia siempre con elección del usuario; 3 copias conservadas (el "5 días" inicial no se implementó); datos móviles desactivados por defecto; sin cifrado; app de Google Cloud publicada "En producción", con páginas en `javymv87.github.io`.
* Paso 9b — modo 2 con AppAuth (`0.9.1+11`, PR #20, 27 de octubre de 2026): OAuth 2.0 + PKCE en el navegador del sistema / Custom Tab, nunca WebView; la app nunca ve la contraseña y la cuenta no se añade a Android (motivo: el teléfono de Yade usaba la cuenta de Javier añadida a Android, lo que no restringía nada); refresh token en `flutter_secure_storage`; Desvincular revoca el token; probado también en modo avión.
* Paso 10 — archivo de vehículos (v8, `0.10.0+12`, PR #21, 27 de octubre de 2026): estilo "chats archivados" de WhatsApp; motivos (vendido, desguazado, robado, destruido, cedido, fin de alquiler/leasing, ninguno, otro + nota); independiente de la Papelera; archivado = solo lectura estricta; los km finales son una lectura del odómetro con la fecha de cierre; los archivados no generan recordatorios.
* Paso 11 — unidades (v9, `0.11.0+13`, PR #22, 29 de octubre de 2026): preset internacional/imperial + ajuste por magnitud (al cambiar una sola, el preset se desmarca); datos siempre guardados en SI y mostrados según los ajustes; columnas de km a REAL con los valores copiados tal cual; claves `unit_*` con el mismo ámbito que `language`/`theme` (viajan en el backup, por coherencia).
* Paso 12 — consumo (v10, `0.12.0+14`, PR #23, 2 de noviembre de 2026): cadena entre llenos consecutivos con odómetro total (en lugar de "km parciales por lleno"); se tiene en cuenta que pueden olvidarse repostajes; la media solo usa tramos calculables, nunca estima (motivo de Javier: "sería suponer"); un tramo cuenta solo si apertura y cierre caen dentro del filtro; línea de cobertura "X km de Y"; filtro por fechas o por km, no ambos; es un informe dentro de "Informes" en el detalle del vehículo, no una pestaña; tipo de combustible único en la ficha (bifuel es un solo valor) y bloqueado si hay repostajes incompatibles; eléctrico = solo gasto; precio por unidad con 3 decimales, nunca guardado; la migración rellena por SQL sin tocar `updated_at` ni el historial (así Drive no ve un cambio local); se descarta la proyección km/día para recordatorios; gráfico aplazado; auditoría de coherencia de toda la documentación.
* Paso 13a — recordatorios (v11, `0.13.0+15`, PR #24, 3 de noviembre de 2026): sin IA dentro de la app y sin función de importación: la IA lee el manual fuera, en el proyecto, y escribe en el paquete exportado (motivo: que el know-how quede en el proyecto); tipo de lista cerrada (85 `ReminderKind`) + título libre; km y/o meses ("gana el primero") o fecha única; ancla obligatoria que la IA pide a Javier y no inventa; anticipo global + override; un recurrente se cierra solo registrando un mantenimiento ("Marcar hecho" crea la entrada); estado nunca guardado, siempre calculado; criterio del fabricante anulable a conciencia con motivo obligatorio y sin perder el original (idea de Javier); aplazamiento de una sola ocurrencia con motivo; historial de cambios; `Docs/08` con el runbook "Carga desde el manual" y el comando `/load-reminders`. Durante la prueba: tipo y modo quedan bloqueados tras el primer cierre (antes el historial podía quedar incoherente).
* Rediseño 13a-UI (`0.13.1+16`, PR #25, 4 de noviembre de 2026): aprobado en un lienzo de diseño: detalle "una tarjeta por pregunta"; la Home pasa a agenda (solo vencidos y próximos); colores de acción por significado (nace = primario, se cumple = verde, se aplaza = ámbar, cambia la regla = terciario, desaparece = error), siempre con icono y palabra.
* Paso 14 — arquetipos de UI: Javier quiso homogeneizar todas las pantallas a partir del detalle de recordatorio y descartó la sesión de estilo por "demasiado". 14a (widgets compartidos sin cambio visual, `0.13.2+17`, PR #26, 4 de noviembre de 2026): primera excepción a la prueba en el teléfono declarada por Javier (Claude Code comparó él solo las capturas al píxel). 14b (detalles, `0.14.0+18`, PR #27, 9 de noviembre de 2026): revisión por número en `review/14b.html`. Fix "Añadir adjunto" oculto en archivados (`0.14.1+19`, PR #28). 14c+14d+14e (formularios, listas y diálogos en una sola ejecución autónoma, `0.15.0+20`, PR #29, 1 de diciembre de 2026): `review/` pasa a `.gitignore`.
* Fix aplazamiento sin eje (`0.15.1+21`, PR #30, 10 de diciembre de 2026): encontrado en el Pass 0 del 13b; se hizo antes y aparte según la regla; misma regla para los dos ejes, el aplazamiento sin su eje se ignora y se anula al guardar, con línea en el historial.

8.3 Descartado o cerrado

* Catálogo editable `MaintenanceType`: cubierto por `ReminderKind` + "Otro" (3 de noviembre de 2026).
* `OwnerDocument` y recordatorios de carné o DNI: los documentos del propietario son sus adjuntos (paso 8).
* IA dentro de la app e importación de recordatorios (3 de noviembre de 2026).
* Sesión de estilo (4 de noviembre de 2026): tema sin cambios (azul, Roboto, Material 3).
* Login por WebView (diseño inicial).
* Copias en Drive: queda descartado bajar a 1; hoy son 3 y Javier valora 2 (abierto).
* Proyección km/día para recordatorios (29 de octubre de 2026).
* Sprints en este proyecto y rama `develop` (17 de diciembre de 2026).

8.4 Método de trabajo

* El chat (claude.ai) decide y prepara prompts; Claude Code implementa.
* Prompts por pass con STOP en los puntos de decisión. Claude Code habla en español; código, identificadores, comentarios y commits en inglés, sin firma ni atribución de Claude.
* Claude Code hace commit, push, PR y squash merge con la CI verde. Javier no revisa el código: prueba la app en su teléfono.
* Prueba en el teléfono antes del merge. Las excepciones solo las declara Javier, caso por caso.
* "Primero y aparte": un defecto de un paso cerrado se corrige antes y en su propio PR `fix`.
* Las ejecuciones sin supervisión terminan con "Qué mirar tú" (capturas a comparar, checklist de tres minutos, lo que no se pudo verificar).
* Página de revisión `review/<paso>.html` (no se commitea) con antes/después en claro y oscuro, numerada; Javier responde por número y dice "PR".
* Modelo para ejecuciones largas autónomas: Fable en `high` si la ventana semanal lo permite; si no, Opus en `high`.

8.5 Decisiones del 13b (Pass 0 aprobado el 10 de diciembre de 2026)

* Solo se notifica el eje fecha; los km quedan dentro de la app.
* Máximo dos avisos por recordatorio (al entrar en "próximo" y el día del vencimiento); sin repeticiones para los vencidos.
* Hora del aviso ajustable en Ajustes (09:00 por defecto) e interruptor "Notificaciones".
* Notificaciones nunca guardadas: se recalculan al arrancar y con cada cambio relevante; al resincronizar se cancelan solo las pendientes.
* Ajustes con ámbito de teléfono (no viajan en el backup): interruptor, hora y `notification_permission_asked`.
* Permiso de Android pedido una sola vez, cuando hace falta; horario no exacto; botón de prueba solo en debug.
* `flutter_local_notifications` 22.3.3 exacta (la 23 obligaría a tocar compileSdk/AGP); zona horaria por canal nativo propio (sin `flutter_timezone`), releída al volver a primer plano; icono vectorial "directions_car".
* Un aplazamiento ignorado por falta de su eje (fix 0.15.1) no programa notificaciones.
* En MIUI hacen falta Inicio automático y batería sin restricciones.

8.6 Abiertos ya conocidos (se listan, no se resuelven)

* "Editado" (terciario lila): ¿texto o pastilla `tertiaryContainer`? Comprueba en el código si quedó resuelto en el paso 14; si no, sigue abierto.
* Copias en Drive: ¿3 o 2?

9. Git

* Rama `docs/planning-structure` desde `main`.
* Commits por tanda (sección 6), Conventional Commits en inglés (p. ej. `docs: add frozen PRDs for steps 4-8`). Sin `Co-Authored-By` ni "Generated with Claude Code".
* Push, PR hacia `main`, espera la CI. Excepción declarada por Javier el 17 de diciembre de 2026: como el PR es solo documentación y la app no cambia, no hay prueba en el teléfono; con la CI verde haces squash merge (mensaje: `docs: adopt base document, intake, PRDs and planner`) y borras la rama. Si la CI falla, te detienes y me dices por qué.
* Limpieza: si en el remoto sigue `fix/snooze-without-time-axis` (ya fusionada como PR #30), bórrala; después `git fetch --prune`.

10. Informe final (en español)

1. PR: número, enlace y commit de merge. Visibilidad del repo.
2. Prompts encontrados y archivados (de dónde venía cada uno) y pasos sin prompt original.
3. Lista de PRD con su estado y una línea cada uno.
4. Qué historia se mudó de `Docs/` y adónde.
5. Discrepancias entre fuentes, numeradas, en dos grupos:
   * Corregidas en `Docs/` para alinearlas con el código: qué decía, qué dice ahora.
   * Posibles defectos (el código contra una decisión de Javier): qué se decidió, qué hace el código, entrada del intake abierta. Esta es la única lista sobre la que Javier tendrá que actuar después, con un `fix` cada uno, antes del 13b.
6. Secciones `no registrado` por PRD (recuento) y cómo numeraste los primeros pasos.
7. Preguntas abiertas de los PRD 15 y 16: son para cuando llegue cada paso, Javier no tiene que contestarlas ahora.
8. Qué se redactó en el saneado (sin repetir el valor).
9. Qué mirar tú (3 minutos): los dos o tres puntos que más conviene que Javier lea.
