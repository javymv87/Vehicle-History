# PRD-13b — Notificaciones locales de los recordatorios

| Campo | Valor |
| --- | --- |
| Estado | `fusionado` |
| Fecha | 10-12-2026 (Pass 0 aprobado) · 17-12-2026 (fusionado) |
| Paso | 13b |
| Versión | `0.16.0+22` |
| Esquema | v11, sin cambios (sin migración, sin tabla ni columna nueva) |
| PR | [#33](https://github.com/javymv87/Vehicle-History/pull/33) |
| Rama | `feature/local-notifications` |
| Fuente original | [`../prompts/P13b_FEAT_local_notifications.md`](../prompts/P13b_FEAT_local_notifications.md) (prompt con el que se hizo el Pass 0) · [`../prompts/P13b_FEAT_local_notifications_impl.md`](../prompts/P13b_FEAT_local_notifications_impl.md) (prompt de implementación) |
| Horas | est. no registrado / real ≈ 6 h (duración de la ejecución de Claude Code el 17-12-2026, del primer commit a la fusión; no son horas del owner) |

## Problema / objetivo

El teléfono muestra una notificación local cuando un recordatorio llega a su
fecha, aunque la app esté cerrada, y al tocarla se abre ese recordatorio.
Nada más cambia en cómo funcionan los recordatorios. [P]

## Alcance

- Planificador puro (sin plugin) que, a partir de los recordatorios vivos,
  el día de hoy, los anticipos y el idioma, devuelve la lista de
  notificaciones a programar; un servicio que las programa. [P]
- Resincronización al arrancar y con cada cambio que pueda alterar el plan. [P] [H §8.5]
- Ajustes: interruptor "Notificaciones" y "Hora del aviso". [P] [H §8.5]
- Permiso de Android 13+ (`POST_NOTIFICATIONS`), pedido una sola vez. [P] [H §8.5]
- Toque = enlace profundo al detalle del recordatorio (también en arranque
  en frío), con vuelta a la agenda si ya no existe. [P]
- Solo Android; iOS debe seguir compilando, sin configurar ni probar. [P]

## Fuera de alcance

- Notificar vencimientos por km (la app no conoce los km en tiempo real). [P] [H §8.5]
- Permiso de alarma exacta, servicio en primer plano, trabajador en segundo plano. [P]
- Cualquier cambio de esquema, de formato del paquete o de las propiedades
  de Drive (el formato sigue en 1). [P]
- IA dentro de la app o importación de recordatorios. [P]

## Decisiones

Cuando el prompt (10-12-2026, 20:04) y las decisiones aprobadas en el
Pass 0 (10-12-2026, [H §8.5]) no coinciden, vale lo aprobado en el Pass 0,
que es posterior; la columna "Fuente" lo indica.

| # | Decisión | Fecha | Motivo | Fuente |
| --- | --- | --- | --- | --- |
| D1 | Solo notifica el eje fecha; los km se quedan dentro de la app; no hay notificación al actualizar el odómetro. | 10-12-2026 | La app no conoce los km en tiempo real. | [P] [H §8.5] |
| D2 | Notificaciones nunca guardadas: se derivan y se recalculan al arrancar y con cada cambio relevante. Sin tabla ni indicador por recordatorio. | 10-12-2026 | Mismo principio que el estado del recordatorio. | [P] [H §8.5] |
| D3 | Al resincronizar se cancelan **solo las pendientes** (no las ya mostradas) y se programa el plan de nuevo. | 10-12-2026 | motivo no registrado | [H §8.5] (el prompt decía "cancela todo") |
| D4 | Se notifican los recordatorios vivos, no completados, de vehículos activos (ni archivados ni en la papelera) con fecha efectiva en el eje fecha: fecha única, ancla + meses aplicados/de referencia, o la del aplazamiento por fecha. Se reutiliza el cálculo de fechas existente. | 10-12-2026 | motivo no registrado | [P] |
| D5 | Un aplazamiento ignorado por falta de su eje (fix 0.15.1) no programa notificaciones. | 10-12-2026 | motivo no registrado | [H §8.5] |
| D6 | Máximo dos avisos por recordatorio: al entrar en "próximo" (vencimiento − anticipo propio o general; se omite con anticipo 0 o si ese día es hoy o ya pasó) y el día del vencimiento (se omite si ya pasó). Un vencido no recibe nada: sin repeticiones. | 10-12-2026 | La agenda y el distintivo ya cubren los vencidos. | [P] [H §8.5] |
| D7 | Hora del aviso ajustable en Ajustes, 09:00 por defecto, la misma para todos; si hoy ya pasó esa hora, se omite. | 10-12-2026 | La app está abierta y la agenda lo muestra. | [P] [H §8.5] |
| D8 | Programación no exacta (inexact, allow-while-idle); nunca `SCHEDULE_EXACT_ALARM` ni `USE_EXACT_ALARM`. | 10-12-2026 | La precisión de día basta. | [P] [H §8.5] |
| D9 | Puntos de resincronización: arranque, cualquier escritura de recordatorios, archivar / reactivar / papelera / restaurar / purgar vehículo, importación, restauración de Drive, cambio de anticipo, idioma, interruptor u hora. Preferible un único punto que escuche los datos. Un fallo de resincronización nunca rompe la escritura: se registra y se reintenta en el siguiente arranque. | 10-12-2026 | motivo no registrado | [P] |
| D10 | Sobrevive al reinicio del teléfono (receptor de arranque del plugin + `RECEIVE_BOOT_COMPLETED`). | 10-12-2026 | motivo no registrado | [P] |
| D11 | Texto localizado IT / ES / EN, fijado al programar: título = título del recordatorio; cuerpo = vehículo y estado ("Vence hoy" / "Vence el 3 ene 2027"). Un canal "Recordatorios", importancia por defecto. | 10-12-2026 | motivo no registrado | [P] |
| D12 | Icono de notificación vectorial "directions_car" (monocromo, no el del lanzador). | 10-12-2026 | motivo no registrado | [H §8.5] |
| D13 | Toque = enlace profundo con `go_router` al detalle, también en frío; si el recordatorio ya no existe o su vehículo está en la papelera, se abre la agenda. La carga útil lleva solo el id del recordatorio. | 10-12-2026 | motivo no registrado | [P] |
| D14 | Ids de notificación por posición en el plan, sin mapa guardado. | 10-12-2026 | Cada resincronización reconstruye el plan. | [P] |
| D15 | Ajustes con ámbito de teléfono (no viajan en el paquete y se conservan al importar): `notifications_enabled` (sin fila = `true`), `notification_time` (`HH:mm`, sin fila o desconocido = `09:00`) y `notification_permission_asked`. Sin fila de auditoría. | 10-12-2026 | motivo no registrado | [P] [H §8.5] |
| D16 | Permiso pedido una sola vez y solo cuando hace falta (interruptor activo y al menos un recordatorio programable), con un diálogo explicativo (`ActionDialog`) antes del del sistema; sin permiso no se programa nada y nada falla; estado "Bloqueadas en los ajustes del teléfono" con acceso a los ajustes del sistema. | 10-12-2026 | motivo no registrado | [P] [H §8.5] |
| D17 | Botón "Probar notificación" solo en debug (`kDebugMode`). | 10-12-2026 | Comprobar el camino completo sin esperar días. | [P] [H §8.5] |
| D18 | `flutter_local_notifications` **22.3.3**, versión exacta. | 10-12-2026 | La 23 obligaría a tocar compileSdk / AGP. | [H §8.5] |
| D19 | Zona horaria por un canal nativo propio, sin `flutter_timezone`; se relee al volver a primer plano. | 10-12-2026 | motivo no registrado | [H §8.5] (el prompt proponía `timezone` + `flutter_timezone`) |
| D20 | Versión `0.16.0+22`. | 10-12-2026 | El build 21 lo usó el fix 0.15.1. | [H §8.1] (el prompt decía `0.16.0+21`) |

## Alternativas descartadas en este paso

- `flutter_timezone` como fuente de la zona horaria (sustituido por un canal
  nativo propio, D19). [H §8.5]
- `flutter_local_notifications` 23 (D18). [H §8.5]
- Repetir avisos de los vencidos (D6). [P]

## Reglas de dominio introducidas

- Una notificación se deriva siempre del estado actual; nunca se guarda (D2).
- Solo el eje fecha notifica (D1); como mucho dos avisos por recordatorio (D6).

## Impacto en datos

- Esquema y migración: ninguno (v11). [P]
- Paquete de copia / Drive: nada de notificaciones; los tres ajustes nuevos
  son de ámbito de teléfono y una importación conserva los del teléfono. [P] [H §8.5]

## Criterios de aceptación

Tomados de los passes del prompt [P]:

- Pruebas unitarias del planificador: recurrentes y de fecha única, override
  con el eje fecha desactivado, aplazamiento por fecha, anticipo propio y
  general, anticipo 0, día de anticipo ya pasado, vencimiento hoy antes y
  después de la hora, hora distinta de la de defecto, vencido, completado,
  borrado, vehículo archivado o en la papelera, solo km, fin de mes
  (31 ene + 1 mes) y los tres idiomas.
- Pruebas de las claves nuevas (ámbito, valores por defecto, valor
  desconocido) y de que una importación las conserva.
- El programador tras una interfaz con un falso en las pruebas; una
  escritura dispara la resincronización y un programador que falla no hace
  fallar la escritura.
- Pruebas de widget del interruptor y de la fila de la hora (por defecto,
  cambiada, desactivada con el interruptor apagado).
- `flutter analyze` limpio y la batería de pruebas en verde.

## Prueba en el teléfono

Prevista en el Pass 5 del prompt [P]: instalar sobre la versión anterior
sin desinstalar; crear por la interfaz los recordatorios de prueba; ver el
diálogo de permiso una sola vez (claro y oscuro) y las tres variantes de la
sección de Ajustes; comparar las pendientes con el planificador
(`dumpsys alarm`); "Probar notificación" con la app cerrada y en segundo
plano, y abrir el detalle al tocarla; reiniciar y ver la lista restaurada;
borrar un recordatorio, cambiar el idioma y la hora y ver el efecto; dejar
el teléfono limpio.

En MIUI hacen falta **Inicio automático** y **batería sin restricciones**
para que las notificaciones lleguen con la app cerrada. [H §8.5]

### Resultado (17-12-2026)

Xiaomi 22101316G (Android 14, HyperOS 2), `0.16.0+22` instalada sobre la
`0.15.1+21` sin desinstalar, datos intactos. Antes de probar con la app
cerrada se activaron Inicio automático, batería "Nessuna restrizione" y la
lista blanca de Doze; por decisión del owner se quedan activados. [I]

| Comprobación | Resultado |
| --- | --- |
| Recordatorio solo de km y recordatorio ya vencido | No piden permiso ni programan nada |
| Diálogo de permiso | Sale una sola vez (al guardar el primer recordatorio programable), en claro y en oscuro, y después el del sistema |
| Ajustes: activadas, apagadas, bloqueadas | Las tres variantes, en claro y en oscuro; al volver de los ajustes del sistema con el permiso dado desaparece "Bloqueadas" y se programa todo |
| Pendientes contra el plan | 3 planificadas, 3 pendientes y 3 alarmas en `dumpsys alarm` (18, 19 y 22 de diciembre, 09:00) |
| "Probar notificación" con la app cerrada (deslizada, proceso muerto) | Llega y abre el detalle del recordatorio |
| "Probar notificación" con la app en segundo plano | Llega y abre el detalle sobre la pantalla en que estaba; Atrás vuelve a ella |
| Cambio de hora | Las alarmas pasan a las 18:00 y vuelven a las 09:00 |
| Cambio de idioma | Los textos pendientes pasan a italiano y vuelven a español |
| Borrado de un recordatorio | Desaparecen sus dos notificaciones |
| Reinicio del teléfono | La alarma pendiente se restaura sola tras el primer desbloqueo, sin abrir la app |

- **Prueba del owner, con el dedo (17-12-2026):** la notificación de prueba
  llegó con la app cerrada y al tocarla abrió el detalle de su recordatorio
  al primer toque. (Por `adb`, el primer toque simulado sobre la
  notificación no entraba y el segundo sí.) [I]
- **Icono (D12):** la notificación entregada lleva como icono pequeño el
  recurso `ic_stat_directions_car` (`dumpsys notification`), pero en este
  teléfono no se ve: MIUI dibuja el icono de la app, hoy el de Flutter por
  defecto, en la barra de estado y en el panel. Ver
  [IN-54](../01_intake.md#in-54). [I]
- El teléfono quedó sin recordatorios de prueba, sin alarmas y con sus
  ajustes como estaban. [I]

## Desviaciones durante la implementación

Todas de la implementación del 17-12-2026. [I]

- **Dependencia `timezone` 0.11.2** añadida como dependencia directa: es la
  base de datos de zonas que necesita el plugin; la zona del teléfono sale
  del canal nativo, como dice D19.
- **Hora en 24 h** en los tres idiomas, en la fila de Ajustes y en el
  selector (con el formato del idioma: "9:00" en español, "09:00" en
  italiano e inglés).
- **"Bloqueadas en los ajustes del teléfono"** solo aparece después de
  haber respondido a la pregunta del permiso (D16 no lo precisaba).
- **Estado bloqueado en ámbar**, con icono y texto, y al tocarlo abre los
  ajustes de notificaciones de la app en el sistema.
- **"Probar notificación" responde con un mensaje**: "en un minuto
  aproximadamente" o "nada que probar" (sin pendientes o sin permiso).
- **"Probar notificación" (solo debug, D17) no tiene texto propio:** repite
  la primera notificación pendiente del plan tal cual. Como esa suele ser
  la del día del vencimiento, la prueba dice "Vence hoy" aunque el
  recordatorio venza otro día (y diría "Vence el …" si la primera pendiente
  fuese el aviso de "próximo").
- **Defecto encontrado y corregido en el Pass 5:** en el arranque en frío
  la app programaba las notificaciones un instante con los textos en el
  idioma del teléfono (italiano) antes de reprogramarlas en el idioma de la
  app (español). La resincronización espera ahora a leer el idioma guardado
  (`notificationLanguageProvider`), con su prueba.
- D9: un fallo de resincronización se reintenta en la **siguiente
  resincronización**, no solo en el siguiente arranque.
- D14: los ids son la posición en el plan **saltando los que están visibles
  en la bandeja** (consecuencia de D3); la notificación de prueba usa un id
  aparte.
- Los km tampoco **quitan** un aviso: un recordatorio ya vencido por km con
  fecha futura sigue avisando de su fecha (D1 solo decía que no añaden).
- Cancelar el diálogo explicativo también cuenta como "ya preguntado"
  (D16).
- El aviso de "vence hoy" se omite si la hora del aviso ya pasó (D7), y el
  programador descarta además cualquier instante que no sea futuro.
- La resincronización no toca nada cuando el plan, la zona horaria y el
  nombre del canal son iguales a los de la última vez.
- El planificador es puro y vive en `data/models` con una interfaz de
  textos; la implementación con l10n está en `features/reminders/widgets`.
  Fuera de Android se usa un programador vacío.

### Limitaciones conocidas

- **Suspensión por inactividad de Android:** tras meses sin abrir la app,
  el sistema puede retirarle el permiso de notificaciones y dejar de
  entregar los avisos. En MIUI se evita desmarcando "Sospendi l'attività
  dell'app se inutilizzata" en la ficha de la app (el owner lo desmarcó a
  mano el 17-12-2026). Está en `Docs/08`, "Notificaciones", límites.
- **La hora no es exacta (D8):** medido en el teléfono, Android da a cada
  alarma una ventana de hasta una hora (el aviso de las 09:00 puede llegar
  entre las 09:00 y las 10:00); `Docs/08` y `Docs/03` lo dicen así.
- **Reinicio:** las pendientes se restauran tras el primer desbloqueo del
  teléfono, no antes.
- **No verificado:** el comportamiento tras días con la app cerrada (solo
  se probaron minutos) y la política real del ahorro de batería de MIUI,
  que no se puede leer por `adb`.
- **Icono:** en MIUI las notificaciones muestran el icono de la app, que es
  el de Flutter por defecto ([IN-54](../01_intake.md#in-54)).

## Preguntas abiertas

Ninguna registrada.

## Notas para el prompt de implementación

- El prompt archivado es anterior a esta estructura de planificación: su
  Pass 4 pide alinear la hoja de ruta en `Docs/00`. La hoja de ruta vive
  ahora en el [planner](../02_planner.md) y `Docs/` solo describe el estado
  actual; el prompt de implementación debe apuntar ahí.
- El prompt de implementación debe incorporar D3, D5, D12, D15, D18, D19 y
  D20, que se decidieron en el Pass 0, después del prompt.

## Enlaces a Docs/

- [`../../08_recordatorios.md`](../../08_recordatorios.md) — recordatorios (estado, aplazamiento, "Aplazamiento sin su eje").
- [`../../06_settings_and_i18n.md`](../../06_settings_and_i18n.md) — ajustes y su ámbito.
- [`../../07_design_and_theming.md`](../../07_design_and_theming.md) — `ActionDialog` y colores.

## Fuentes

- [P] Prompt del paso 13b (10-12-2026), archivado en `../prompts/`.
- [I] Implementación del 17-12-2026: el
  [prompt de implementación](../prompts/P13b_FEAT_local_notifications_impl.md),
  el informe final de su Pass 5 y los mensajes del owner durante la prueba
  en el teléfono.
- [H §8.1] [H §8.5] Hechos registrados por el owner el 17-12-2026
  ([`../prompts/DOCS_2026-12-17_planning_structure.md`](../prompts/DOCS_2026-12-17_planning_structure.md), §8.1 y §8.5).

## Anexo — texto mudado desde Docs/ (17-12-2026)

Texto que estaba en `Docs/` y salió de allí el 17-12-2026, al dejar `Docs/` como estado actual puro. Se cita literal (bloques `>`); las líneas sin `>` dicen de qué sección salió y cómo quedó el texto vigente. Es registro histórico, no una decisión nueva.

### 01_concept_overview.md § Las secciones de la app

Destino: PRD-13b

Punto 5, segunda mitad:

> 5. **Vencimientos / recordatorios** — desde el paso 13a, recordatorios por
>    vehículo, creados a mano o cargados desde el manual del fabricante (ver
>    [08](../../08_recordatorios.md)); las notificaciones llegarán en el paso 13b.

Texto quitado: "desde el paso 13a, " (va a la tabla) y "; las notificaciones llegarán en el paso 13b".

### 03_features.md § Recordatorios y notificaciones — Previsto (13b)

Destino: PRD-13b

> - **Previsto (13b):** los vencimientos **por tiempo** generarán una
>   **notificación** del teléfono en la fecha prevista (incluso con la app
>   cerrada), con un enlace directo al recordatorio. Los vencimientos **por km**
>   no pueden "saltar" solos (la app no conoce los km en tiempo real): se
>   señalan en la app, con el distintivo y los colores, al abrirla y al
>   actualizar el cuentakilómetros.

### 04_maintenance_logic.md § Cómo saltan los vencimientos

Destino: PRD-13b

Texto original de la viñeta (ahora: "**Por tiempo**: calculable en el tiempo; la app no genera notificaciones."):

> - **Por tiempo**: calculable en el tiempo → generará una notificación en la
>   fecha prevista (paso 13b, todavía no).

### 08_recordatorios.md § (introducción, bajo "08 — Recordatorios")

Destino: PRD-13b

> Las
> notificaciones del teléfono son el paso 13b y **no** están aquí.

Queda en Docs/08: "La app no envía notificaciones del teléfono." (Comprobado: `flutter_local_notifications` no está en `pubspec.yaml`.) El "Desde el paso 13a (esquema v11)." del principio va en la tabla de marcas triviales.
