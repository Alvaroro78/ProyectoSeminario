---
id: F-06
titulo: Lista de tareas y fechas relativas
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-09]
depende_de: [F-03]
---

# F-06 · Lista de tareas y fechas relativas

## Objetivo

Permitir que el organizador administre la lista de tareas preparatorias y operativas de una edición, con responsable asignado y fechas límite calculadas relativamente al día del evento, permitiendo marcarlas como realizadas o pendientes y detectando tareas con atraso.

## Flujo principal

1. El organizador entra a la sección de tareas de una edición.
2. El sistema muestra la lista de tareas ordenadas por fecha límite de cumplimiento, indicando:
   - Título de la tarea y persona o equipo responsable.
   - Fecha límite exacta calculada a partir del desplazamiento en días (`dias_offset`).
   - Etiqueta de tiempo relativo respecto al evento (por ejemplo "D-14", "Día del evento", "D+2").
   - Estado de cumplimiento (completada o pendiente).
   - Indicador visual de alerta si la tarea está pendiente y su fecha límite ya pasó respecto al día actual (atrasada).
3. El organizador pulsa sobre una tarea pendiente para marcarla como completada.
4. El sistema registra la fecha actual como fecha de finalización.

## Flujos alternos

- **A1 · Agregar una nueva tarea:**
  1. En una edición en borrador, el organizador pulsa "Nueva tarea".
  2. Ingresa el título de la tarea, el nombre del responsable y los días relativos al evento (ej. -10 para 10 días antes).
  3. El sistema valida los datos y agrega la tarea a la lista en estado pendiente y no heredada.
- **A2 · Eliminar una tarea:**
  1. En una edición en borrador, el organizador pulsa eliminar sobre una tarea.
  2. El sistema remueve la tarea de la lista de esa edición.
- **A3 · Desmarcar tarea completada:**
  1. El organizador pulsa sobre una tarea marcada como completada.
  2. El sistema borra la fecha de finalización y la devuelve a estado pendiente.

## Reglas

- Las fechas límites se calculan siempre sumando el valor de `dias_offset` a la fecha del evento.
- Una tarea se considera atrasada cuando está pendiente y la fecha límite calculada es anterior a la fecha de hoy.
- La fecha de finalización de una tarea completada queda registrada de forma inmutable a efectos del cálculo histórico de retrasos (días de diferencia entre la fecha límite y la fecha en que realmente se completó).
- En ediciones cerradas no se pueden agregar ni eliminar tareas, ni conmutar su estado.

## Estados

- **Cargando:** Indicador de carga mientras se obtienen las tareas de la edición.
- **Vacío:** Si la edición no tiene tareas, muestra el mensaje: "No hay tareas registradas para esta edición".
- **Error:** Alerta visual ante datos incompletos en el formulario de creación.

## Datos

- Título de la tarea
- Responsable
- Desplazamiento en días (`dias_offset`, entero relativo a la fecha del evento)
- Fecha de finalización (vacía si está pendiente)
- Marca de heredado (Sí / No)

## Criterios de aceptación

- **CA-1:** Dado un evento el 15 de noviembre y una tarea a 10 días antes, cuando el organizador abre Tareas, entonces ve como fecha límite el 5 de noviembre y la etiqueta "D-10".
- **CA-2:** Dado que hoy es 8 de noviembre y una tarea pendiente vencía el 5 de noviembre, cuando el organizador abre Tareas, entonces la ve resaltada con el estado "Atrasada 3 días".
- **CA-3:** Dada una tarea pendiente, cuando el organizador la pulsa, entonces queda marcada como hecha con la fecha de hoy.

## Fuera de alcance

- Notificaciones push o recordatorios automáticos por correo a los responsables.
- Subtareas o dependencias complejas entre tareas (ej. tarea B bloqueada por tarea A).

## Preguntas abiertas

- Ninguna por el momento.

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2); criterios reescritos con Dado / cuando / entonces.
