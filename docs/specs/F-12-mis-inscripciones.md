---
id: F-12
titulo: Consulta de inscripciones del invitado (Mis inscripciones)
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-21]
depende_de: [F-01, F-11]
---

# F-12 · Consulta de inscripciones del invitado (Mis inscripciones)

## Objetivo

Permitir que un invitado consulte en cualquier momento el historial de sus inscripciones en la app móvil, visualizando el nombre del evento, la fecha, el lugar, su código único de inscripción asignado y si ya fue registrada su asistencia.

## Flujo principal

1. El invitado autenticado ingresa a la pestaña "Mis inscripciones".
2. El sistema recupera y muestra la lista de todas las inscripciones asociadas a su cuenta, ordenadas por fecha del evento (eventos futuros primero, luego eventos pasados).
3. Cada tarjeta de inscripción exhibe claramente:
   - Nombre de la serie y número de edición.
   - Fecha y hora del evento.
   - Lugar físico donde se llevará a cabo.
   - Código de inscripción en texto resaltado (ej. `R4-009`).
   - Estado de asistencia: distintivo "Asististe" si el organizador ya marcó su ingreso, o "Inscrito" si el evento aún no se realiza o no se ha registrado su ingreso.

## Flujos alternos

- **A1 · Usuario sin inscripciones:**
  1. El invitado entra a la sección y aún no se ha inscrito a ningún evento.
  2. El sistema muestra el estado vacío: "Aún no te has inscrito a ningún evento. Explora el catálogo de eventos para participar".

## Reglas

- Cada invitado solo puede ver sus propias inscripciones; bajo ninguna circunstancia tiene acceso a inscripciones de otras personas.
- La información de cada inscripción (especialmente el código y la asistencia) debe estar accesible de forma permanente, incluso después de que el evento haya sido cerrado por el organizador.

## Estados

- **Cargando:** Indicador de carga mientras se obtienen las inscripciones del usuario.
- **Vacío:** Mensaje explicativo con enlace o invitación a la pestaña de eventos si no hay registros.
- **Error:** Alerta visual ante dificultades de conexión.

## Datos

- Nombre de la serie y edición
- Fecha y hora del evento
- Lugar
- Código de inscripción
- Estado de asistencia (Registrada / Pendiente)

## Criterios de aceptación

- **CA-1:** Dado un invitado inscrito en la edición 4 con el código "R4-009", cuando abre "Mis inscripciones", entonces ve la tarjeta con el evento, la fecha 15 de noviembre y el código "R4-009".
- **CA-2:** Dado un invitado cuya asistencia marcó el organizador, cuando abre sus inscripciones, entonces la tarjeta dice "Asististe".
- **CA-3:** Dado un invitado sin inscripciones, cuando abre la pestaña, entonces ve el mensaje de estado vacío.

## Fuera de alcance

- Descarga de comprobantes en PDF o envío de entradas al monedero del celular (Apple Wallet / Google Wallet).
- Transferencia de la inscripción o del código a otra persona.

## Preguntas abiertas

- Ninguna por el momento.

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2); criterios reescritos con Dado / cuando / entonces.
