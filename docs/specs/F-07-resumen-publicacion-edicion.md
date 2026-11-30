---
id: F-07
titulo: Resumen, porcentaje reutilizado y ciclo de vida de la edición
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-10, RF-11]
depende_de: [F-03, F-04, F-05, F-06]
---

# F-07 · Resumen, porcentaje reutilizado y ciclo de vida de la edición

## Objetivo

Mostrar al organizador el resumen integral de la edición (inscritos, cupos, capacidad, métrica de trabajo reutilizado), gestionar sus transiciones de estado (`borrador` → `publicada` → `cerrada`) y bloquear cualquier modificación una vez la edición se encuentre cerrada.

## Flujo principal

1. El organizador ingresa a la pantalla de detalle de una edición.
2. El sistema presenta el panel de resumen con:
   - Número de edición, fecha, hora, lugar y estado actual (`borrador`, `publicada` o `cerrada`).
   - Métrica de inscritos actuales versus cupo total y capacidad del lugar.
   - Porcentaje de trabajo reutilizado respecto a la edición de origen.
   - Acceso a las secciones de Formulario, Mensajes, Tareas, Asistencia y Recomendaciones.
3. Si la edición está en `borrador`, el organizador pulsa "Publicar edición".
4. El sistema valida que la fecha del evento sea futura y cambia el estado a `publicada`, habilitándola para recibir inscripciones de invitados.

## Flujos alternos

- **A1 · Cierre de una edición publicada:**
  1. En una edición en estado `publicada`, el organizador pulsa "Cerrar edición".
  2. El sistema solicita confirmación advirtiendo que una edición cerrada no podrá modificarse.
  3. El organizador confirma y el estado cambia a `cerrada`.
  4. Los datos de la edición quedan en modo de solo lectura y se incorporan al historial para alimentar futuras recomendaciones.
- **A2 · Intento de publicación de evento en fecha pasada:**
  1. El organizador pulsa "Publicar edición" en una edición en borrador cuya fecha programada ya pasó respecto al día de hoy.
  2. El sistema rechaza la acción mostrando una alerta: "No se puede publicar una edición con fecha en el pasado".

## Reglas

- Los tres estados posibles son:
  - `borrador`: configurable libremente; no visible en el catálogo de invitados.
  - `publicada`: visible y disponible para inscripción; formulario, tareas y mensajes no pueden alterarse en estructura.
  - `cerrada`: evento finalizado; solo lectura; inmutable.
- Transiciones permitidas: `borrador` → `publicada` y `publicada` → `cerrada`. No se permite reabrir una edición cerrada ni devolver una publicada a borrador.
- Fórmula de porcentaje de trabajo reutilizado:
  $$\text{Porcentaje reutilizado} = \frac{\text{elementos heredados}}{\text{total de elementos}} \times 100$$
  donde los elementos son la suma de preguntas del formulario + mensajes + tareas de la edición actual.
  Si la edición se creó desde cero (edición 1), el porcentaje reutilizado es 0 %.

## Estados

- **Cargando:** Indicador de carga mientras se recopila la información de la edición y sus dependencias.
- **Vacío:** No aplica.
- **Error:** Alerta visual ante fallos en la actualización del estado.

## Datos

- Estado de la edición (`borrador`, `publicada`, `cerrada`)
- Total de inscritos
- Cupo asignado
- Capacidad física
- Porcentaje de trabajo reutilizado (0 % a 100 %)

## Criterios de aceptación

- **CA-1:** Dada una edición con 6 preguntas (5 heredadas), 3 mensajes (3 heredados) y 7 tareas (6 heredadas), cuando el organizador abre la edición, entonces ve "88 % reutilizado" (14 de 16).
- **CA-2:** Dada una edición en `borrador` con fecha futura, cuando el organizador pulsa "Publicar", entonces su estado pasa a `publicada`.
- **CA-3:** Dada una edición `publicada`, cuando el organizador confirma el cierre, entonces su estado pasa a `cerrada` y ya no puede editarla ni registrar asistencia.

## Fuera de alcance

- Cancelación o eliminación de ediciones publicadas o cerradas.
- Reapertura de ediciones cerradas.

## Preguntas abiertas

- Ninguna por el momento.

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2); criterios reescritos con Dado / cuando / entonces.
