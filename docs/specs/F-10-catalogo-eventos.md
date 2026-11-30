---
id: F-10
titulo: Catálogo y detalle de eventos para invitados
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-19]
depende_de: [F-01, F-07]
---

# F-10 · Catálogo y detalle de eventos para invitados

## Objetivo

Permitir que un usuario con rol de invitado explore los eventos publicados de todas las series disponibles, consulte sus fechas, horarios, lugares y disponibilidad de cupos, y acceda al detalle para iniciar su proceso de inscripción.

## Flujo principal

1. El invitado inicia sesión y accede a la pestaña de Eventos.
2. El sistema muestra la lista de todas las ediciones en estado `publicada` con fecha futura, indicando:
   - Nombre de la serie y número de edición.
   - Fecha y hora formateadas en lenguaje natural (ej. "15 nov 2026 · 18:00").
   - Lugar del evento.
   - Disponibilidad de cupos: cupos libres restantes o aviso de "Sin cupos disponibles".
   - Distintivo visual si el usuario ya se encuentra inscrito en esa edición.
3. El invitado pulsa sobre un evento para ver su detalle.
4. El sistema presenta la información completa del evento, la descripción de la serie y el botón de acción:
   - Si tiene cupos y el usuario no está inscrito: "Inscribirme".
   - Si no tiene cupos libres: botón deshabilitado con texto "Cupos agotados".
   - Si el usuario ya está inscrito: botón "Ya estás inscrito - Ver mi inscripción".

## Flujos alternos

- **A1 · Catálogo sin eventos publicados:**
  1. No existen ediciones en estado `publicada` con fecha futura en el sistema.
  2. El sistema muestra el estado vacío: "No hay eventos disponibles en este momento. Vuelve a consultar pronto".
- **A2 · Intento de inscripción en evento agotado:**
  1. El invitado accede a un evento cuyos cupos se completaron recientemente.
  2. El botón de inscripción se presenta deshabilitado y se muestra la etiqueta "Cupos agotados".

## Reglas

- El catálogo solo exhibe ediciones cuyo estado sea exactamente `publicada` y cuya fecha sea igual o posterior al día actual.
- Las ediciones en estado `borrador` o `cerrada` son totalmente invisibles para los invitados.
- Los cupos libres se calculan en tiempo real como:
  $$\text{cupos libres} = \max(0, \text{cupo} - \text{total de inscritos actuales})$$

## Estados

- **Cargando:** Indicador de carga mientras se consultan los eventos publicados.
- **Vacío:** Mensaje indicativo cuando no hay eventos disponibles en cartelera.
- **Error:** Alerta visual con opción de recargar si se interrumpe la conexión.

## Datos

- Nombre de la serie
- Descripción de la serie
- Número de edición
- Fecha y hora del evento
- Lugar
- Cupos libres disponibles
- Estado de inscripción del usuario activo

## Criterios de aceptación

- **CA-1:** Dados dos eventos publicados con fecha futura, cuando el invitado abre Eventos, entonces ve ambos con fecha, lugar y cupos libres.
- **CA-2:** Dado un evento con cupo 12 y 12 inscritos, cuando el invitado abre Eventos, entonces la tarjeta muestra "Sin cupos" y no ofrece «Inscribirme».
- **CA-3:** Dado un evento en `borrador`, cuando el invitado abre Eventos, entonces ese evento no aparece.

## Fuera de alcance

- Filtros por categoría, etiquetas o búsqueda por rango de fechas.
- Lista de espera para eventos con cupos agotados.

## Preguntas abiertas

- Ninguna por el momento.

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2); criterios reescritos con Dado / cuando / entonces.
