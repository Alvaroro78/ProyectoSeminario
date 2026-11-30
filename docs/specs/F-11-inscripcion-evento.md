---
id: F-11
titulo: Inscripción al evento y generación de código
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-20]
depende_de: [F-04, F-10]
---

# F-11 · Inscripción al evento y generación de código

## Objetivo

Permitir que un invitado con sesión iniciada se inscriba a un evento publicado respondiendo las preguntas del formulario configurado y reciba de forma inmediata su código único de inscripción.

## Flujo principal

1. Desde el detalle de un evento con cupos libres, el invitado pulsa el botón "Inscribirme".
2. El sistema presenta el formulario de inscripción mostrando:
   - Datos prellenados del invitado tomados de su cuenta: nombre completo y correo electrónico (solo lectura).
   - Las preguntas personalizadas configuradas en la edición (texto, número, o botones Sí/No), señalando cuáles son obligatorias.
3. El invitado responde las preguntas y pulsa "Confirmar inscripción".
4. El sistema valida que todas las preguntas obligatorias tengan respuesta válida y que aún existan cupos libres.
5. El sistema genera un código secuencial único de formato `R{edicion}-{consecutivo}` (ejemplo: `R4-009`).
6. El sistema crea el registro de inscripción con sus respuestas, reduce en 1 los cupos disponibles de la edición y muestra la pantalla de confirmación con el código de inscripción en tipografía destacada.
7. El sistema redirige al usuario a su sección de "Mis inscripciones".

## Flujos alternos

- **A1 · Campos obligatorios sin responder:**
  1. El invitado pulsa "Confirmar inscripción" omitiendo responder una o más preguntas obligatorias.
  2. El sistema resalta las preguntas faltantes con el mensaje "Este campo es obligatorio" y no procesa la inscripción.
- **A2 · Cupos agotados durante el llenado:**
  1. Otro usuario ocupa el último cupo mientras el invitado completaba el formulario.
  2. Al enviar el formulario, el sistema informa: "Lo sentimos, los cupos para este evento se acaban de agotar" y retorna al catálogo.
- **A3 · Usuario ya inscrito previamente:**
  1. Si por alguna condición el usuario intenta reinscribirse a la misma edición.
  2. El sistema bloquea el reintento indicando: "Ya te encuentras inscrito a este evento" y muestra su código ya existente.

## Reglas

- Un usuario solo puede tener una inscripción por edición.
- No se permite completar la inscripción si falta responder alguna pregunta marcada como obligatoria.
- El formato del código de inscripción es inmutable: `R{numero_edicion}-{tres_digitos_secuenciales}` (ej. `R1-001`, `R4-012`).
- Las preguntas de tipo sí/no se responden mediante botones mutuamente excluyentes ("Sí" / "No").
- El flujo completo desde el catálogo de eventos hasta la visualización del código toma como máximo 3 pantallas.

## Estados

- **Cargando:** Indicador de carga durante la validación y generación del código.
- **Vacío:** No aplica (el formulario carga las preguntas de la edición).
- **Error:** Alertas visuales claras si faltan datos requeridos o no hay cupo.

## Datos

- Identificador del evento y edición
- Identificador del usuario invitado
- Respuestas a cada pregunta del formulario
- Código de inscripción asignado
- Fecha y hora exacta de inscripción
- Estado de asistencia (inicialmente `falso`)

## Criterios de aceptación

- **CA-1:** Dada la edición 4 con 8 inscritos, cuando el invitado completa las preguntas obligatorias y confirma, entonces ve su código "R4-009".
- **CA-2:** Dada una pregunta obligatoria de tipo número vacía, cuando el invitado pulsa confirmar, entonces no se crea la inscripción y ve qué campo falta.
- **CA-3:** Dado un invitado con sesión en la lista de eventos, cuando elige un evento, completa el formulario y confirma, entonces ve su código en 3 pantallas o menos.

## Fuera de alcance

- Pago de boletería o tarifa de inscripción (todos los eventos son gratuitos en esta versión).
- Cancelación voluntaria de la inscripción por parte del invitado.

## Preguntas abiertas

- Ninguna por el momento.

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2); criterios reescritos con Dado / cuando / entonces.
