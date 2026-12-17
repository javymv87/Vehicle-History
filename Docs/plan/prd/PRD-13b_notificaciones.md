# PRD-13b — Notificaciones locales de los recordatorios

| Campo | Valor |
| --- | --- |
| Estado | `aprobado (Pass 0 hecho)` |
| Fecha | 10-12-2026 (Pass 0 aprobado) |
| Paso | 13b |
| Versión | `0.16.0+22` |
| Esquema | v11, sin cambios (sin migración, sin tabla ni columna nueva) |
| PR | — (pendiente) |
| Rama | `feature/local-notifications` |
| Fuente original | [`../prompts/P13b_FEAT_local_notifications.md`](../prompts/P13b_FEAT_local_notifications.md) (prompt con el que se hizo el Pass 0) |
| Horas | est. no registrado / real — |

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

## Desviaciones durante la implementación

Pendiente: el paso no se ha implementado.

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
