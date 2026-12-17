# Documento base — Vehicle History

Portada del documento base. El documento base son los capítulos
[`Docs/01–08`](../): describen **cómo es la app hoy**, están vivos (se
actualizan en cada paso) y son lo que lee cada sesión de Claude Code antes
de tocar nada. No contienen historia: lo que se decidió en cada paso, y
por qué, está en los [PRD](prd/); los pedidos, en el [intake](01_intake.md);
el orden y las entregas, en el [planner](02_planner.md).

Las reglas técnicas y las convenciones están en [`CLAUDE.md`](../../CLAUDE.md)
(en inglés); si el código y `Docs/` no coinciden, `Docs/` se corrige para
describir el código, y una decisión del owner que el código no cumple se
registra como posible defecto en el intake.

## Visión y propósito

App móvil monousuario (Flutter, primero Android, iOS posible) para llevar
el historial completo de uno o varios vehículos — mantenimientos,
repostajes, gastos, kilometraje, recordatorios y documentos — sin
conexión, como un registro digital llevado a mano: rápido de usar,
predecible y con el control siempre en manos del usuario. Los datos viven
en el teléfono; Google Drive se usa solo como copia de seguridad, con un
control de versión que nunca fusiona ni decide en silencio.

## Usuarios

- **Javier** (el owner), en su teléfono.
- **Yade**, en su teléfono, con el mismo Drive. El teléfono de Yade se usa
  solo para pruebas.

Un usuario por teléfono: sin cuentas, sin multiusuario, sin servidor.

## Índice del documento base

| Capítulo | Qué contiene |
| --- | --- |
| [01 — Visión general](../01_concept_overview.md) | Qué problema resuelve, a quién sirve, el principio guía y las secciones de la app. |
| [02 — Modelo de datos](../02_data_model.md) | Tablas de la base de datos local, campos, relaciones, columnas técnicas, borrado lógico, papelera y historial de operaciones. |
| [03 — Funcionalidades](../03_features.md) | Pantallas y comportamiento: vehículos y propietarios, detalle, formularios / listas / diálogos, historial, repostajes, kilometraje, papelera, copia, filtros, recordatorios, Informes, archivo y adjuntos. |
| [04 — Lógica de mantenimiento](../04_maintenance_logic.md) | Catálogo de tipos (`ReminderKind`), criterios por vehículo, vencimientos por km y tiempo, frenos por eje, repostajes y consumo por la cadena de llenos, kilometraje. |
| [05 — Sincronización y almacenamiento](../05_sync_and_storage.md) | Almacenamiento local, paquete de copia (exportar / importar), copia en Google Drive ("Strada A") con su control de versión y sus dos modos de vinculación. |
| [06 — Ajustes e idiomas](../06_settings_and_i18n.md) | Ajustes (idioma, tema, unidades, anticipo de los recordatorios), su ámbito en las copias, IT / ES / EN. |
| [07 — Diseño y tema](../07_design_and_theming.md) | Material 3 con un color semilla, claro / oscuro, color reservado al estado, colores de acción, "una tarjeta por pregunta" y los arquetipos de pantalla. |
| [08 — Recordatorios](../08_recordatorios.md) | Recordatorios: criterio de referencia y aplicado, aplazamiento, historial de cambios, estado calculado, cierre con una entrada y el procedimiento de carga desde el manual. |

## Fuera de alcance y descartado

| Qué | Fecha | Motivo |
| --- | --- | --- |
| Catálogo editable de tipos de mantenimiento (`MaintenanceType`) | 03-11-2026 | Cubierto por la lista fija `ReminderKind` + "Otro". |
| `OwnerDocument` y recordatorios de carné o DNI | sin fecha | Los documentos del propietario son sus adjuntos (paso 8). |
| IA dentro de la app e importación de recordatorios | 03-11-2026 | La IA lee el manual fuera, en el proyecto, y escribe en un paquete exportado: el know-how queda en el proyecto. |
| Sesión de estilo | 04-11-2026 | El tema se queda como está (azul, Roboto, Material 3); "demasiado". |
| Login por WebView | diseño inicial (julio de 2026) | La vinculación manual usa el navegador del sistema (Custom Tab), nunca un WebView. |
| Bajar las copias en Drive a 1 | sin fecha | Hoy son 3; si pasan a 2 está abierto ([intake](01_intake.md)). |
| Proyección km/día para los recordatorios | 29-10-2026 | motivo no registrado |
| Sprints y rama `develop` en este proyecto | 17-12-2026 | Un paso = un PRD = un PR, directo a `main`. |

Lo aplazado y lo pendiente están en el [intake](01_intake.md); el orden,
en el [planner](02_planner.md).

## Principios permanentes

- **Offline-first.** Los datos viven en el teléfono; la nube es solo copia
  de seguridad, nunca el almacén vivo.
- **Nunca romper ni perder datos de versiones anteriores** al instalar o
  migrar ([`.claude/rules/database.md`](../../.claude/rules/database.md),
  "Upgrade safety"; la firma fija evita tener que desinstalar).
- **Nada de IA dentro de la app.** La IA trabaja fuera, en el proyecto
  (p. ej. la carga de recordatorios desde el manual, `Docs/08`).
- **Euro fijo**, sin campo ni ajuste de moneda (`CLAUDE.md` §11).
- **El color se reserva al estado** y va siempre con icono o texto
  (`Docs/07`).
- **Simple y manual**: control explícito del usuario, sin cálculos ni
  propagaciones automáticas que `Docs/` no pida (`CLAUDE.md` §3, "Keep it
  simple, keep it manual").
- El resto de reglas técnicas y de dominio: [`CLAUDE.md`](../../CLAUDE.md)
  §3 (no negociables), §5 (dominio), §8 (calidad), §11 (tipos de datos), y
  las reglas por rutas de [`.claude/rules/`](../../.claude/rules/) (índice
  en `CLAUDE.md` §13).

## Método de trabajo

- El chat (claude.ai) decide y prepara los prompts; Claude Code implementa.
- Prompts por *pass*, con STOP en los puntos de decisión. Claude Code habla
  en español; código, identificadores, comentarios y commits en inglés, sin
  firma ni atribución de Claude.
- Claude Code hace commit, push, PR y squash merge con la CI verde
  (`CLAUDE.md` §10). El owner no revisa el código: prueba la app en su
  teléfono.
- **Prueba en el teléfono antes del merge.** Las excepciones solo las
  declara el owner, caso por caso, y quedan registradas en el PRD o en el
  intake.
- **"Primero y aparte"**: un defecto de un paso cerrado se corrige antes
  del siguiente paso y en su propio PR `fix` (nació con el fix 8b).
- Las ejecuciones sin supervisión terminan con **"Qué mirar tú"**: capturas
  a comparar, checklist de tres minutos y lo que no se pudo verificar.
- **Página de revisión** `review/<paso>.html` (no se commitea): antes /
  después en claro y oscuro, numerado; el owner responde por número y dice
  "PR".
- Modelo para ejecuciones largas y autónomas: Fable en `high` si la ventana
  semanal lo permite; si no, Opus en `high`.

### Flujo: intake → PRD → prompt → PR

1. **Intake.** Todo pedido entra como una entrada `IN-NN` en
   [`01_intake.md`](01_intake.md) ([plantilla](plantillas/intake_entrada.md)).
2. **PRD.** Cuando un pedido pasa a ser el siguiente paso, o tiene
   decisiones cerradas, nace su PRD en [`prd/`](prd/)
   ([plantilla](plantillas/prd.md)): `borrador` con preguntas abiertas,
   `aprobado` cuando no queda ninguna.
3. **Prompt.** Del PRD aprobado sale el prompt de Claude Code
   ([plantilla](plantillas/prompt_claude_code.md)), que se archiva tal cual
   en [`prompts/`](prompts/) y se enlaza desde el PRD.
4. **PR.** Un paso = un PRD = un prompt = un PR. Al fusionarse, el PRD pasa
   a `fusionado`, el intake a `hecho` y el planner registra la entrega y
   las horas reales. `Docs/01–08` se actualizan en el mismo PR para
   describir la app como queda.

**Regla de congelado.** Un PRD fusionado no se edita nunca. Si un paso
posterior cambia algo a propósito, el PRD viejo solo recibe una línea al
principio: `> Superado en parte por PRD-YY (motivo en una línea).` Si un
fix lo corrige: `> Corregido después por PR #NN (motivo en una línea).`
Son las dos únicas modificaciones permitidas. Un fix no tiene PRD propio:
es una entrada del intake enlazada a su PR y al PRD que corrige.

## Glosario

| Término | Significado |
| --- | --- |
| **Paso** | Unidad de la hoja de ruta (1, 3b, 13a, 14cde…). Un paso = un PRD = un prompt = un PR; sube la versión minor. |
| **Pass** | Fase de un prompt de Claude Code (Pass 0 plan, Pass 1… implementación, docs, teléfono). Cada pass termina con un commit local. |
| **STOP** | Punto de un pass en el que Claude Code se detiene y espera la decisión del owner. |
| **PRD** | Documento de requisitos de un paso: decisiones, alcance, criterios de aceptación. Congelado al fusionarse. |
| **Intake** | Registro cronológico de todos los pedidos (`IN-NN`), con su estado. |
| **Planner** | Orden de los próximos pasos, historial de entregas y convenciones de numeración y versionado. |
| **Fix** | Corrección de un paso ya fusionado, en su propio PR; sube la versión patch; sin PRD, con entrada en el intake. |
| **Excepción** | Paso o fix que se fusiona sin prueba en el teléfono porque el owner lo declara así, caso por caso. |
| **Página de revisión** | `review/<paso>.html`, local y sin commitear, con capturas antes / después numeradas para que el owner responda por número. |
