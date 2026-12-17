# 08 — Recordatorios

Este documento es la fuente de verdad de los recordatorios: qué son, cómo se
guardan, cómo se calcula su estado, qué reglas aplica la app, cómo avisan con
notificaciones del teléfono y cómo se cargan desde el manual del fabricante.

## Qué es un recordatorio

Un recordatorio es el **criterio de un vehículo** sobre el que el usuario
quiere que se le avise: un mantenimiento periódico (aceite cada 15.000 km o
12 meses), un vencimiento legal periódico (revisión cada 24 meses) o una
**fecha única** (el seguro vence el 31 de marzo). Implementa el "criterio
configurado por vehículo" (`MaintenanceRule` en los docs 02 y 04); el
catálogo de tipos es una **lista fija** en el código (`ReminderKind`,
abajo).

El recordatorio es **su propia fila**: no son campos de la entrada del
historial. Una entrada puede **cerrar** un recordatorio (ver "Cerrar"), y el
recordatorio guarda cuál fue la última, solo como información.

Tiene dos capas que nunca se mezclan:

- **Criterio de referencia** (`ref_*`): lo que dice el manual del fabricante,
  o lo que el usuario escribió. Se edita en el formulario del recordatorio.
- **Criterio aplicado** (`applied_*`, con `override_active`): el que la app
  usa cuando el usuario **ha decidido conscientemente** apartarse de la
  referencia, siempre con un motivo. La referencia **nunca se pierde** y se
  muestra siempre junto al aplicado.

Además, un **aplazamiento** (posponer solo esta vez, con un motivo) y un
**historial de cambios** de solo añadir (`reminder_changes`), para ver
siempre *por qué* se tomó cada decisión sobre el criterio.

El **estado** (vencido, próximo, al día) **nunca se guarda**: se calcula en
cada lectura con el ancla, el criterio aplicado, el aplazamiento, el aviso
anticipado y el km actual del vehículo.

## Tablas

### `reminders`

Los campos técnicos comunes (`id`, `created_at`, `updated_at`, `deleted`,
`deleted_at`, ver doc 02) y:

| Columna | Contenido |
| --- | --- |
| `vehicle_id` | El vehículo (clave externa, `ON DELETE RESTRICT`) |
| `kind` | Código del tipo (`ReminderKind`, abajo) |
| `title` | Título que se ve en todas partes; nunca vacío. El formulario lo rellena con el nombre del tipo |
| `note` | Nota libre (intervalos de uso severo, lo que dice el manual…) |
| `source` | `manual` (escrito en la app) o `generated` (cargado desde el manual, ver el procedimiento) |
| `manual_ref` | Dónde está en el manual ("p. 174, Piano di manutenzione") |
| `ref_interval_km` | Intervalo de referencia en km (SI), > 0 |
| `ref_interval_months` | Intervalo de referencia en meses, > 0 |
| `due_date` | Fecha de vencimiento (`yyyy-MM-dd`), **solo** en los de fecha única |
| `last_done_date` | **Ancla**: el día de la última intervención |
| `last_done_km` | **Ancla**: los km de la última intervención, ≥ 0 |
| `last_entry_id` | La entrada que lo cerró por última vez (clave externa `ON DELETE SET NULL`). Informativa: el ancla es una **copia**, no se deriva de ella |
| `override_active` | Si manda el criterio aplicado |
| `applied_interval_km`, `applied_interval_months` | El criterio aplicado (> 0). Con el override activo, `NULL` = **ese eje desactivado** |
| `override_reason`, `override_at` | El motivo (obligatorio) y el instante UTC del override |
| `lead_days`, `lead_km` | Aviso anticipado propio (≥ 0); vacío = el ajuste general |
| `snooze_until_date`, `snooze_until_km`, `snooze_reason` | El aplazamiento y su motivo (obligatorio) |
| `completed_at` | Instante UTC en que se cerró uno de fecha única |

Restricciones de la tabla (la app las comprueba antes que SQLite):

- **Periódico o fecha única, nunca los dos:** hay `due_date` si y solo si no
  hay intervalo de referencia.
- Un periódico tiene siempre **ancla de día**, y **ancla de km** en cuanto
  existe un eje de km, de referencia **o aplicado**.
- Un override **nunca desactiva los dos ejes**.
- Solo un recordatorio de fecha única puede estar **completado**.
- El título no puede quedar en blanco.

Índices: `(vehicle_id, deleted)`, `(vehicle_id, kind)` y un **índice único
parcial**: un solo recordatorio vivo y no completado de cada tipo por
vehículo, salvo los tipos `other` y `other_document`, que se pueden repetir.
Aplica el doc 04: "un tipo ya asignado a un vehículo no vuelve a aparecer".
La app comprueba la misma regla antes y lo explica con un mensaje ("Ya hay un
recordatorio de este tipo en este vehículo"); el índice es la red de
seguridad para quien escriba fuera de la app (el procedimiento de carga).

### `reminder_changes`

Historial de **solo añadir**, como el historial de operaciones: una fila por
cada cambio de un recordatorio, escrita **en la misma transacción**, con:
el recordatorio, el instante UTC, el tipo de cambio (`create`, `edit`,
`override`, `restoreReference`, `snooze`, `unsnooze`, `close`, `complete`),
el motivo del usuario (override, aplazamiento), la entrada (al cerrar) y una
**foto del estado después del cambio**: `due_date`, el ancla, los intervalos
de referencia, el override y sus intervalos y el aplazamiento. El estado de
antes es la fila anterior. La primera fila de todo recordatorio es su
`create`. Sin borrado lógico ni `updated_at`; se borra físicamente solo con
su recordatorio.

### Historial de operaciones

Entidad `reminder` con `create`, `update` (toda acción: editar, personalizar,
posponer, cerrar…), `delete`, `restore` y `purge`. Las filas de
`reminder_changes` no tienen fila propia en el historial de operaciones: ya
son un historial.

## El catálogo de tipos (`ReminderKind`)

85 tipos con código de texto estable, en 12 grupos para el selector: motor,
refrigeración, transmisión, frenos, suspensión y dirección, neumáticos y
ruedas, sistema eléctrico, combustible y escape, instalación de GLP / GNC,
alta tensión, vencimientos legales y general. La lista exacta (códigos y
nombres en los tres idiomas) está en el código y la comprueba un test.

- Los **frenos por eje** (CLAUDE.md §5) son tipos separados por componente y
  eje (pastillas, discos, zapatas y tambores, delanteros y traseros), cada
  uno con su vencimiento. La regla "el contenedor (disco / tambor) solo
  existe si existe el que se desgasta" **no** se aplica.
- **Aplicabilidad:** cada tipo dice a qué tipos de vehículo y de combustible
  se aplica (p. ej. bujías: no diésel ni eléctrico; cadena: motos). Es **solo
  un filtro del selector**, con el interruptor "Mostrar todos": la lista
  ayuda, nunca bloquea, y el repositorio acepta cualquier tipo. Un vehículo
  de combustible "otro" entra en todo lo que es "no X" y en ningún grupo
  positivo; un híbrido puede ser diésel, así que ve las bujías y no las de
  precalentamiento (las encuentra con "Mostrar todos").
- **Qué entradas lo cierran:** mantenimiento o reparación para todo lo que
  no es legal; vencimiento legal o gasto para el grupo legal.
- **Únicos:** todos menos `other` y `other_document`.
- Los **documentos del propietario** (permiso de conducir, DNI) **no** son
  recordatorios.

## El estado

Se calcula, nunca se guarda, con: el recordatorio, **hoy** (el día local del
teléfono), el **km actual** del vehículo y el **aviso anticipado** general.

- Intervalos en uso: los aplicados si el override está activo, los de
  referencia si no.
- **Vencimiento por fecha:** la fecha única, o el ancla + los meses (el día se
  ajusta al último del mes: 31 de enero + 1 mes = 28 o 29 de febrero).
- **Vencimiento por km:** el ancla de km + el intervalo de km.
- El **aplazamiento** sustituye el vencimiento **de su eje**, y solo
  mientras el criterio en uso **tiene ese eje**: un aplazamiento que quedó
  en un eje que ya no existe se ignora (ver "Aplazamiento sin su eje").
- **Vencido** si la fecha ya pasó o el cuentakilómetros llegó al km; **próximo**
  si faltan como mucho los días o los km del aviso; **al día** si no.
  **Vence el primero de los dos** (CLAUDE.md §5): cada eje decide solo.
- Un recordatorio de fecha única **completado** nunca aparece como activo.
- **Menos exigente que la referencia:** con el override activo, si en algún
  eje de la referencia el aplicado vence más tarde o está desactivado. Se
  avisa con la etiqueta **Menos exigente** (con icono) en el detalle y con el
  icono en la etiqueta Personalizado de la fila; nunca se impide.
- **Color** solo para el estado y siempre con icono y texto (doc 07): rojo
  vencido, ámbar próximo, verde al día.

## Ajustes

Dos claves **compartidas** (viajan con el paquete, como el idioma):
`reminder_lead_days` (30 por defecto) y `reminder_lead_km` (1000 por
defecto, en km). En Ajustes, la sección **Recordatorios**: "Avisar N días
antes" y "Avisar N km antes" (la distancia en la unidad elegida, número
entero). Cada recordatorio puede tener su propio aviso.

Tres claves **del teléfono** (no viajan con el paquete: una importación o
una restauración de Drive conserva las de este teléfono), sin fila de
auditoría: `notifications_enabled` (activadas por defecto),
`notification_time` (`09:00` por defecto) y `notification_permission_asked`
(el permiso ya se pidió en este teléfono). En la misma sección, debajo de
los avisos: el interruptor **Notificaciones** con su línea de ayuda, el
estado **Bloqueadas en los ajustes del teléfono** cuando falta el permiso
(con icono y texto; al tocarlo abre los ajustes de notificaciones del
sistema) y la fila **Hora del aviso**, que abre el selector de hora de
Material en formato de 24 horas y queda desactivada con el interruptor
apagado. Ver "Notificaciones".

## Reglas

Toda escritura comprueba que el vehículo esté **activo** (uno archivado es de
solo lectura), escribe su fila del historial de operaciones y su fila de
`reminder_changes`, todo en una transacción.

- **Crear / editar** (formulario): título, tipo, referencia, ancla o fecha
  única, aviso propio, nota y referencia del manual. El ancla de día nunca es
  posterior a hoy; la fecha única sí puede ser futura. Editar escribe un
  cambio `edit`. No se puede pasar a fecha única mientras haya override.
  **Tras el primer cierre**, el tipo y la modalidad (periódico o fecha
  única) quedan fijos: sus cierres pertenecen a ese tipo, y otro tipo es un
  recordatorio nuevo. Antes del primer cierre se pueden corregir. "Cerrado"
  = hay un cambio `close` en su historial; el repositorio lo rechaza
  también, no solo el formulario.
- **Personalizar criterio:** al menos un eje activo y motivo obligatorio. Si
  el override **añade el eje de km** a un recordatorio sin ancla de km, pide
  también **los km de la última vez** (obligatorios, sin valor por defecto: el
  ancla es un hecho, no se supone) y los guarda en la misma transacción.
  Editar un override activo es la misma acción. Solo en los periódicos.
- **Restaurar referencia:** quita el override y conserva el historial y el
  ancla, también `last_done_km`. Pide confirmación.
- **Posponer:** fecha y / o km, motivo obligatorio. Cada valor debe ser
  **posterior al vencimiento aplicado** de su eje (nunca al de referencia ni
  a un aplazamiento anterior) y ese eje debe tener vencimiento. Un nuevo
  aplazamiento sustituye al anterior. **Quitar aplazamiento** lo borra.
- **Aplazamiento sin su eje.** Un aplazamiento solo tiene
  sentido mientras su eje tiene vencimiento: el de fecha con un eje de
  tiempo, el de km con un eje de km. "Eje" es siempre el del **criterio en
  uso** (el aplicado con override, la referencia sin él); un recordatorio
  de fecha única tiene siempre eje de tiempo y nunca de km.
  - **Al guardar:** toda escritura que puede quitar un eje borra, en su
    misma transacción, el aplazamiento de ese eje: **Personalizar** que
    desactiva el tiempo o los km, **Editar** que vacía el intervalo de
    meses o de km de la referencia (o pasa de fecha única a periódico sin
    meses, o de periódico a fecha única, que no tiene km) y **Restaurar
    referencia** cuando la referencia no tiene un eje que el override sí
    tenía. Si no queda aplazamiento en ningún eje, se borra también su
    motivo; si queda el del otro eje, el motivo se conserva. La anulación
    se ve en el historial en la línea de ese mismo cambio ("Criterio
    personalizado · … · «motivo» · aplazamiento hasta el 30 nov 2026
    anulado", o "… hasta 98.000 km anulado"): sale de comparar su foto con
    la del cambio anterior, sin columnas ni códigos propios.
    La fila `snooze` de antes no se toca: el historial es de solo añadir.
  - **Al calcular:** el estado, la etiqueta **Pospuesto**, la línea
    "Pospuesto hasta…", el menú **Quitar aplazamiento** y el diálogo
    Posponer solo usan el aplazamiento de un eje que existe. Así una fila
    que quedó incoherente (escrita por una versión anterior, o llegada en
    un paquete o desde Drive) se lee bien sin migración y sin tocarla; se
    limpia en su próxima escritura de las de arriba.
  - **Aviso antes de guardar:** el diálogo Personalizar y el formulario de
    edición muestran, en cuanto el cambio quitaría el eje de un
    aplazamiento, una línea ámbar con el icono de aviso: "Pospuesto hasta
    el 30 nov 2026. Al quitar el tiempo se anula el aplazamiento." o
    "Pospuesto hasta 98.000 km. Al quitar el límite de km se anula el
    aplazamiento." No pide otra confirmación.
  - Un cambio que **mantiene** el eje (otro intervalo, otro título)
    conserva el aplazamiento: sigue posponiendo esa vez. Restaurar la
    referencia después **no** devuelve un aplazamiento anulado. Cerrar con
    una entrada y Marcar hecho borran el aplazamiento como siempre.
- **Cerrar** (la única forma de que un periódico avance): con una entrada
  viva del mismo vehículo, fechada **hoy o antes**, de un tipo que cierre ese
  recordatorio. Los km de la entrada son obligatorios si el recordatorio
  tiene intervalo de km, de referencia o aplicado, esté o no activo el
  override. Se rechaza una entrada **anterior al ancla** (fecha anterior, o
  menos km); el mismo día se acepta. Efecto: el ancla toma la fecha y los km
  de la entrada (una **copia**: editar la entrada después no la mueve; el
  ancla se corrige desde el formulario del recordatorio), `last_entry_id`
  apunta a la entrada, el aplazamiento se borra y el override se conserva.
  Uno de fecha única queda **completado**.
- **Marcar hecho:** atajo que crea la entrada que lo cierra (mantenimiento, o
  vencimiento legal en el grupo legal) y lo cierra con ella, todo en una
  transacción. Después, la oferta de actualizar el cuentakilómetros (E3)
  como tras cualquier entrada.
- **Completados:** de solo lectura; solo se pueden borrar.
- **Acciones sin efecto** (restaurar sin override, quitar un aplazamiento que
  no existe) se rechazan.
- **Borrar** es lógico, con Deshacer, y no borra nada más. Deshacer se rechaza
  si mientras tanto apareció otro del mismo tipo, o si el vehículo ya no está
  activo.

## Pantallas

Siguen la regla del doc 07: una tarjeta por pregunta, la más importante
arriba, sin etiquetas que repitan lo que el valor ya dice.

- **Inicio → Recordatorios (agenda):** tercer destino, entre Vehículos y
  Propietarios. Lista **solo lo que pide atención**: los vencidos y los
  próximos de los vehículos activos, en las secciones **Vencidos /
  Próximos**, los más urgentes primero. Los recordatorios al día no se
  listan aquí: viven en la pestaña de su vehículo. El **distintivo** cuenta
  lo mismo que la lista (sin distintivo con 0). Sin nada pendiente: "Nada
  pendiente" y debajo "N recordatorios al día", o, si no hay ninguno, "Crea
  recordatorios desde la pestaña de cada vehículo". Sin botón de añadir.
- **Vehículo → Recordatorios:** pestaña justo después de Historial
  (`?tab=reminders`) con el **plan completo**: Vencidos / Próximos / Al día y
  los completados plegados en "Completados (n)". Botón flotante **Nuevo
  recordatorio**; en un vehículo archivado todo se ve y no hay acciones.
- **Fila** (las dos listas): icono del tipo en un círculo de 40 dp; título;
  una segunda línea en el color del estado con su icono, con la palabra del
  estado y los ejes, primero el que va peor y, si van igual, el más cerca de
  vencer medido en su propio aviso ("Vencido · hace 3 días", "Pronto · en
  850 km", "Al día · en 12.000 km · 10 meses": el segundo eje, si el primero
  también está por venir, va sin "en"); en Inicio, una tercera línea gris con
  el vehículo ("Fiat Punto · FS548KS"). A la derecha, apiladas, las etiquetas
  **Personalizado** (con el icono de aviso si es menos exigente) y
  **Pospuesto**. Alto mínimo 72 dp, sin separadores, 4 dp entre filas.
- **Detalle**, de arriba abajo, con 20 dp entre bloques y a los lados:
  1. **Barra:** el título del recordatorio; acciones **Marcar hecho** y
     **Editar**; en el menú, Posponer / Quitar aplazamiento, Personalizar /
     Editar criterio, Restaurar referencia y Eliminar.
  2. **Cabecera:** icono del tipo en un círculo de 48 dp, el vehículo
     ("Fiat Punto · FS548KS") y debajo, en gris, el origen: "Creado a mano"
     o "Del manual", seguido de la referencia del manual si la hay ("Del
     manual · p. 174"). El título no se repite.
  3. **Tarjeta de estado**, teñida del color del estado (verde al día, ámbar
     pronto, rojo vencido; siempre con icono): "Al día" / "Vence pronto" /
     "Vencido" y el próximo vencimiento como cifra grande. Con un eje, su
     valor y debajo lo que falta ("faltan 100.000 km · sin límite de
     tiempo"); con dos, dos columnas **Por km** / **Por fecha**, cada una con
     su valor y lo que falta. Un recordatorio de fecha única completado
     enseña "Completado" y su día.
  4. **Tarjeta de criterio:** sin override, "CRITERIO", la referencia en una
     línea ("Cada 15.000 km o 1 año") y "Según el fabricante" (cargado del
     manual) o "Tu referencia" (creado a mano). Con override, "CRITERIO
     APLICADO" con la etiqueta **Menos exigente** si lo es, el criterio
     aplicado ("Cada 100.000 km · sin límite de tiempo"), el motivo y la
     fecha ("«motivo» · personalizado el 3 nov 2026"), una línea divisoria,
     la referencia en gris ("Fabricante: cada 100.000 km o 5 años", o
     "Referencia: …" si se creó a mano), solo para los ejes que cambian lo
     que diría la referencia ("Por tiempo vencería el …", "Por km vencería a
     los …") y el botón **Restaurar referencia** (también en el menú). Si
     está pospuesto, la etiqueta **Pospuesto** y una línea "Pospuesto hasta
     el 30 nov 2026 · «taller cerrado»"; si tiene aviso propio, "Aviso: 15
     días antes · 500 km antes". En un recordatorio de fecha única la
     tarjeta solo aparece con aplazamiento o aviso propio, y dice "Fecha
     única" sin repetir la fecha.
  5. **Última vez** (solo periódicos): "3 nov 2026 · 200.000 km" y **Ver la
     entrada** si la entrada sigue existiendo.
  6. **Nota**, en un párrafo gris, solo si la hay.
  7. **Historial del recordatorio:** una fila con borde, plegada, con el
     número de cambios ("2 cambios"); se abre en el sitio con una línea por
     cambio ("3 nov 2026 · Criterio personalizado · Cada 80.000 km · sin
     límite de tiempo · «motivo»").
- **Formulario:** cuatro tarjetas separadas 20 dp. **Tipo y título:**
  selector de tipo a pantalla completa con búsqueda, agrupado, filtrado por
  el vehículo, con "Mostrar todos" y **"Otro…"** fijo abajo (tipo `other` con
  título libre); los tipos que el vehículo ya tiene no aparecen; título
  relleno con el nombre del tipo. **Criterio:** **Periódico / Fecha única**;
  intervalos (al menos uno), ancla de día (hoy por defecto) y de km (la
  lectura actual por defecto; ayuda "Obligatorio con intervalo de km"), o la
  fecha única. Al editar, una línea dice que el criterio aplicado se cambia
  desde el detalle; si una entrada ya lo cerró, el tipo y Periódico / Fecha
  única aparecen desactivados con una línea que lo explica ("Para otro tipo,
  crea un recordatorio nuevo"). Si la edición vaciaría el intervalo de un
  eje pospuesto, la línea ámbar de "Aplazamiento sin su eje" aparece bajo
  los campos del criterio. **Aviso:** días y distancia, con "Usar el
  ajuste general" si vacíos. **Notas:** nota y referencia del manual.
- **Diálogos** (Marcar hecho, Posponer, Personalizar): el título es el verbo;
  arriba, una frase gris de contexto (qué entrada se guardará; el
  vencimiento actual; la referencia); los campos; el motivo siempre el
  último; botón principal con el verbo ("Marcar hecho", "Posponer",
  "Personalizar") y "Cancelar". En Personalizar cada eje es una fila con su
  campo y un interruptor **Sin límite**, y debajo una línea dice qué cambia
  y, si el cambio anula un aplazamiento, la línea ámbar de aviso
  ("Aplazamiento sin su eje").
  Restaurar referencia y Eliminar piden confirmación con el mismo tipo de
  diálogo: "Restaurar referencia" con el botón "Restaurar"
  y "Eliminar recordatorio" con el botón "Eliminar", y el título del
  recordatorio en la línea gris. Los campos de estos diálogos llevan borde,
  como los de los formularios.
- **Entradas:** en mantenimiento, reparación, vencimiento legal y gasto, si
  el vehículo tiene recordatorios que ese tipo cierra, el campo opcional
  **Cierra el recordatorio** ("Ninguno" por defecto). Al guardar, la entrada
  y el cierre van juntos; si el recordatorio rechaza la entrada, el error sale
  bajo el campo y no se guarda nada. Una entrada que ya cerró uno muestra
  "Cerró: …" en solo lectura, sin forma de desvincularla. Sin oferta después
  de guardar: el campo es la vía explícita (CLAUDE.md, "keep it manual").
- **Historial de entradas:** un pequeño icono en la fila de la entrada que
  cerró por última vez un recordatorio vivo.
- **Detalle de la entrada:** la cabecera muestra, en gris,
  "Cerró: …" con el recordatorio vivo que la entrada cerró por última vez; al
  tocarlo se abre ese recordatorio.

### Reglas de formato

- Los meses múltiplos de 12 se escriben en años ("1 año", "5 años"); los
  demás, en meses ("18 meses"). En todas partes: detalle, filas, historial,
  diálogos.
- Intervalos: "Cada 15.000 km o 12 meses" (los dos), "Cada 15.000 km",
  "Cada 2 años". Un eje desactivado por un override: "sin límite de tiempo"
  / "sin límite de km".
- Lo que falta: "faltan 850 km", "faltan 12 días", "faltan 4 meses" (meses
  de calendario completos, redondeando hacia abajo, a partir de 60 días; días
  por debajo). Vencido: "hace 3 días", "hace 7 meses", "hace 1.200 km". El
  mismo día (o el km exacto): "vence hoy".
- En las filas: "en 850 km", "en 12 días", "en 10 meses".
- Todo con días de calendario: la hora del día nunca interviene.
- Los símbolos de unidad salen del formateador de unidades (km o mi).

## Papelera, archivo y copia de seguridad

- Un recordatorio de un vehículo en la **papelera** se oculta con él y
  vuelve con él. El borrado del vehículo, su eliminación definitiva y la fila
  de la papelera dicen cuántos recordatorios se van con él.
- **Eliminar definitivamente** un vehículo borra antes los cambios y los
  recordatorios (las claves externas son `RESTRICT`).
- La **limpieza de los 30 días** borra los recordatorios borrados hace 30
  días o más de vehículos vivos, con su historial, y escribe una fila
  `purge` por cada uno. Si se borra físicamente la entrada que cerró un
  recordatorio, su `last_entry_id` se vacía; el ancla se queda.
- **Archivo:** los recordatorios de un vehículo archivado se ven, son de solo
  lectura y no cuentan para la lista de Inicio ni para el distintivo.
- **Fecha de última modificación** (`last_modified_at`, doc 05): incluye el
  `updated_at` de los recordatorios (también los borrados). Los cambios no
  cuentan aparte: cada cambio escribe también el `updated_at` de su
  recordatorio.
- **Paquete y Drive:** `counts.reminders` (recordatorios vivos y no
  completados de vehículos vivos) en el manifiesto y en las propiedades de la
  copia de Drive. Un paquete o una copia sin esa clave la lee como 0, como
  `counts.attachments`. El formato del paquete sigue siendo el 1. La
  confirmación de la importación añade "y R recordatorios" cuando hay alguno.

## Notificaciones

La app avisa con **notificaciones locales del teléfono** de los
recordatorios que llegan a su fecha. No hay servidor: las programa la propia
app en el teléfono. Solo Android; en otras plataformas no se programa nada.

- **Qué avisa:** solo el **eje de fecha** de los recordatorios abiertos de
  los vehículos activos. La fecha es la misma que usa el estado: la fecha
  única, el ancla más los meses del criterio en uso, o la fecha de "Posponer"
  mientras ese eje existe. Los vencimientos **por km nunca notifican** (la
  app no conoce los km en tiempo real): solo se resaltan en la app. Los km
  tampoco quitan un aviso: un recordatorio ya vencido por km cuya fecha aún
  no ha llegado sigue avisando de su fecha.
- **Cuándo:** como mucho **dos** notificaciones por recordatorio, a la
  **hora del aviso** de Ajustes (09:00 por defecto, la misma para todos, en
  la hora local del teléfono):
  - **próximo**, el día *vencimiento − aviso* (el aviso en días del propio
    recordatorio, o el general); se omite con aviso 0 y cuando ese día es
    hoy o ya pasó;
  - **vence**, el día del vencimiento; se omite si ya pasó, y hoy si la
    hora del aviso ya pasó (la app está abierta y la agenda lo muestra).

  Un recordatorio cuya fecha ya pasó no notifica nada: no se insiste.
- **Texto**, en el idioma de la app y **fijado al programar**: el título es
  el del recordatorio; el cuerpo, el vehículo y el estado ("Fiat Punto ·
  FS548KS · Vence el 3 ene 2027" o "… · Vence hoy"). Un solo canal,
  **Recordatorios**, con la importancia por defecto. El icono pequeño de
  la notificación es el coche; los teléfonos que dibujan el icono de la app
  en la barra de estado y en el panel (MIUI) muestran ese en su lugar.
- **Al tocarla** se abre el detalle de su recordatorio, también si la app
  estaba cerrada; si el recordatorio ya no existe o su vehículo está en la
  papelera, se abre la agenda Recordatorios.
- **Derivadas, nunca guardadas:** no hay tabla ni columna de notificaciones.
  El plan se calcula a partir de los datos (`planNotifications`) y se
  **resincroniza**: se cancelan las pendientes (nunca las ya mostradas) y se
  programan las del plan. Un único punto escucha los datos y resincroniza:
  al arrancar, al volver a primer plano (día nuevo, otra zona horaria,
  permiso cambiado), tras cualquier escritura de recordatorios, al archivar,
  reactivar, mover a la papelera, restaurar o eliminar un vehículo, tras
  una importación o una restauración de Drive, y al cambiar el aviso
  general, el idioma, el interruptor o la hora. Si nada de lo programado ha
  cambiado, no se toca nada. Al arrancar espera a conocer el idioma
  guardado, para no programar ni un instante en el idioma del teléfono. Un
  fallo al resincronizar **nunca rompe la escritura** que lo causó: se
  registra y se reintenta en la siguiente resincronización. Al reiniciar el
  teléfono, las pendientes se vuelven a programar solas (receptor de
  arranque), sin abrir la app, después del primer desbloqueo.
- **Permiso:** se pide **una sola vez** por teléfono y solo cuando hace
  falta (interruptor activo y al menos una notificación que programar):
  primero un diálogo que lo explica ("Permitir notificaciones") y después el
  del sistema. Cancelar el diálogo también cuenta como preguntado. Sin
  permiso no se programa nada y nada falla; Ajustes muestra **Bloqueadas en
  los ajustes del teléfono**, y al volver de los ajustes del sistema con el
  permiso dado se programa todo.
- **Límites:**
  - Los vencimientos por km no notifican.
  - La hora **no es exacta**: la app no pide el permiso de alarma exacta,
    así que el sistema la entrega dentro de una ventana que empieza a la
    hora elegida y dura hasta una hora (más con el teléfono en reposo).
    Basta la precisión de un día.
  - El ahorro de batería del fabricante puede retrasar o impedir las
    notificaciones cuando la app lleva mucho tiempo cerrada (en MIUI: sin
    "Inicio automático", o con el ahorro de batería restringido para la
    app). Al abrir la app todo se recalcula y la agenda muestra lo vencido.
  - **Suspensión por inactividad de Android:** tras meses sin abrir la app,
    el sistema puede retirarle el permiso de notificaciones y dejar de
    entregar los avisos. En MIUI se evita desmarcando "Sospendi l'attività
    dell'app se inutilizzata" en la ficha de la app, en los ajustes del
    teléfono.
  - No hay servicio en primer plano ni trabajo en segundo plano: la app
    solo programa mientras está abierta.
- **Solo en versiones de depuración:** la fila "Probar notificación" de
  Ajustes programa otra vez la primera del plan a un minuto, por el mismo
  canal y con su mismo texto, para comprobar el camino completo sin esperar
  al día. Como la primera del plan suele ser la del día del vencimiento, la
  prueba dice "Vence hoy" aunque el recordatorio venza otro día.

## Carga desde el manual (procedimiento)

Decisión del propietario: **ninguna IA dentro de la app y ninguna función de
importar recordatorios**. Los recordatorios de un vehículo los escribe Claude
Code **directamente en la base de datos de un paquete de copia exportado**, y
el propietario lo importa en el teléfono. Este procedimiento es la única
forma permitida; el comando `/load-reminders <manual.pdf> <paquete.zip>`
remite aquí. Se sigue **en este orden**, con su parada.

### 1. Condiciones previas

- El teléfono tiene una versión con **esquema ≥ 11** (0.13.0 o posterior).
- El propietario **exporta el paquete desde el teléfono que tiene los datos
  más recientes** (Copia de seguridad → Exportar) y el zip llega al PC (cable,
  o "Guardar como" en una carpeta de Drive que el PC sincroniza).
- La base de datos viva del teléfono **nunca** se edita a través de `adb`.
- Herramientas en el PC: **Python 3** con su módulo `sqlite3`, que se llama
  como **`py -3`** (`python3` es el alias de la Microsoft Store y no vale).
  La CLI `sqlite3` (en `platform-tools`) solo se usa como comprobación
  adicional de `PRAGMA integrity_check`. Python hace también el zip.
- Todo se trabaja en una carpeta nueva y vacía (el scratchpad de la sesión);
  el zip original no se modifica.

### 2. Propuesta (nada se escribe todavía)

- Claude Code lee el PDF del manual, localiza la tabla de mantenimiento
  programado y propone **una fila por elemento**: `kind` (del catálogo;
  `other` con título cuando nada encaja), título, `ref_interval_km`,
  `ref_interval_months` (la columna de **uso normal**; los valores de uso
  severo van a la nota), `manual_ref` y nota.
- **Pregunta al propietario** a qué vehículo (matrícula) van y **el ancla de
  cada fila** (fecha y km de la última vez que se hizo). Si no se sabe, el
  propietario elige la fecha de matriculación y la lectura inicial, y la nota
  lo dice.
- Los elementos "la primera vez a los X, después cada Y" se cargan con el
  intervalo que vale **ahora**, con una nota; tras el primer cierre el
  propietario edita el intervalo (el modelo tiene un intervalo por diseño).
- **PARADA:** la tabla completa se enseña al propietario y no se escribe nada
  hasta su aprobación. Nada se inventa.

### 3. Escritura en el paquete

1. Extraer `vehicle_history.sqlite` del zip a la carpeta de trabajo (sin
   cargarlo entero en memoria) y leer `manifest.json`.
2. Abrir la base de datos con `py -3` (`sqlite3`), `PRAGMA foreign_keys = ON`,
   y comprobar que `PRAGMA user_version` es **11** (el esquema del SQL de
   abajo). **Nunca** se edita un paquete de otra versión del esquema.
3. Buscar el vehículo por matrícula entre los vivos y no archivados
   (`deleted = 0 AND archived_at IS NULL`).
4. Tomar el **formato exacto de las marcas de tiempo de una fila existente**
   del mismo archivo (por ejemplo, el `updated_at` del vehículo): ISO-8601 en
   UTC. Se copia el formato; no se deduce de la documentación.
5. En **una transacción**, por cada fila aprobada, ejecutar las tres
   sentencias de [`tool/reminders/insert_reminder.sql`](../tool/reminders/insert_reminder.sql)
   (la fila de `reminders`, su cambio `create` en `reminder_changes` y su
   fila `create` en `audit_log`), separándolas por `;` y pasando los
   parámetros con nombre (`:id`, `:vehicle_id`, …) como diccionario:
   - UUID v4 en minúsculas para `:id`, `:change_id` y `:audit_id`;
   - `source = 'generated'` (lo pone el propio SQL);
   - km en **km** (SI), aunque el manual o el teléfono usen millas;
   - fechas de calendario como `yyyy-MM-dd`;
   - `:now` con el formato copiado en el paso 4, el mismo en las tres filas;
   - override, aplazamiento, aviso propio, `last_entry_id` y `completed_at`
     quedan vacíos (lo pone el propio SQL): son del propietario.
6. No se toca `user_version`, ninguna otra tabla ni ningún recordatorio que
   ya exista.
7. `PRAGMA integrity_check` (debe dar `ok`, también con la CLI `sqlite3`) y
   `PRAGMA foreign_key_check` (sin filas).
8. Si el **índice único parcial** rechaza un tipo repetido, se resuelve **con
   el propietario** (otro tipo, `other`, o dejar esa fila fuera); **nunca**
   borrando nada.
9. Leer de vuelta las filas recién escritas (`SELECT` por `id`) y enseñar al
   propietario una tabla con tipo, título, intervalos de referencia, ancla y
   nota, antes de hacer el zip.

### 4. Manifiesto y nuevo zip

1. **El zip no se hace hasta que el propietario da el visto bueno a la tabla
   del paso 9** de la sección 3. Con él, `manifest.json`: `last_modified_at`
   = el `:now` escrito (el `updated_at` más reciente del archivo) y
   `counts.reminders` = los recordatorios vivos y no completados de
   vehículos vivos tras la carga. Todo lo demás se deja igual.
2. Nuevo zip junto al original (nunca encima): cada entrada se copia **sin
   cambios y en streaming** (los adjuntos pueden ocupar cientos de MB), con
   su mismo método de compresión; solo cambian `vehicle_history.sqlite` y
   `manifest.json`. Los nombres de las entradas siguen planos:
   `manifest.json`, `vehicle_history.sqlite`, `attachments/<nombre>`.
3. Se comprueba el zip nuevo (abre, mismas entradas, la base de datos pasa
   `integrity_check`).

### 5. En el teléfono

- Copia de seguridad → **Importar** el zip nuevo → comprobar la pestaña
  Recordatorios del vehículo → **Subir a Drive** (después de una importación
  manual el control de versión dice "sin punto común": se confirma).
- Otros teléfonos: **primero actualizar la app** a 0.13.0 o posterior y
  después Restaurar desde Drive.

### Nunca

- Editar un paquete de otra versión del esquema.
- Escribir criterios aplicados (`applied_*`) o aplazamientos: son decisiones
  del propietario, desde la app.
- Cambiar la referencia de un recordatorio que ya existe sin el propietario:
  eso es un `edit` desde la app.
- Editar la base de datos viva del teléfono.

El test `test/unit/data/reminders_runbook_sql_test.dart` ejecuta el SQL de
`tool/reminders/insert_reminder.sql` sobre una base de datos v11 y comprueba
que lo escrito se lee bien, que el índice único rechaza un tipo repetido y
que la fecha de última modificación avanza: si el esquema cambia, el test
avisa de que el procedimiento también tiene que cambiar.
