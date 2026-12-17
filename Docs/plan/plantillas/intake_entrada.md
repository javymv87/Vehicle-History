# Plantilla — entrada del intake

<!--
Copiar el bloque al final de "Registro" en `Docs/plan/01_intake.md`, con el
siguiente número libre (IN-NN, nunca se reutiliza ni se renumera).

Estados:
- `pendiente sin PRD`  pedido registrado, sin PRD todavía.
- `PRD borrador`       tiene PRD en borrador (preguntas abiertas).
- `PRD aprobado`       PRD aprobado; listo para su prompt.
- `hecho`              fusionado (enlazar PR y PRD).
- `aplazado`           se hará más adelante; decir por qué y hasta cuándo.
- `descartado`         no se hará; decir por qué.

Un fix no tiene PRD: su entrada enlaza el PR y el PRD del paso que corrige,
y ese PRD recibe la línea "> Corregido después por PR #NN (motivo)".
-->

### IN-NN — <título corto>

- **Fecha:** <dd-mm-aaaa | sin fecha>
- **Pedido:** <lo que pidió el owner, en una o dos líneas>
- **Estado:** <estado>
- **Enlace:** <PRD | PR | Docs/ | prompt>
- **Notas:** <opcional: motivo de un aplazamiento o descarte, quién lo encontró>
