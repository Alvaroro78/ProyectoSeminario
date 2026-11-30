---
id: F-05
titulo: Mensajes de comunicación con variables
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-07, RF-08]
depende_de: [F-03]
---

# F-05 · Mensajes de comunicación con variables

## Objetivo

Permitir que el organizador defina plantillas de mensajes (invitación, recordatorio, agradecimiento) con fechas relativas al evento y variables automáticas, visualizar su vista previa con los datos reales del evento y marcar cada mensaje como enviado una vez copiado.

## Flujo principal

1. El organizador ingresa a la sección de mensajes de una edición.
2. El sistema lista los mensajes configurados, mostrando su tipo, asunto, fecha prevista de envío (calculada con base en `dias_offset`), estado de envío (enviado o pendiente) y una vista previa con las variables resueltas.
3. El organizador pulsa la opción para agregar un nuevo mensaje.
4. Selecciona el tipo de mensaje, define el asunto, el cuerpo (incorporando variables entre llaves `{}`), y los días respecto al evento (número negativo para días antes, 0 para el día del evento, o número positivo para días después).
5. El sistema valida los datos y agrega el mensaje con estado no enviado.
6. El organizador pulsa sobre un mensaje para copiar el texto con las variables reemplazadas y lo marca como enviado.

## Flujos alternos

- **A1 · Eliminar un mensaje:**
  1. En una edición en borrador, el organizador pulsa eliminar sobre un mensaje.
  2. El sistema remueve el mensaje de la lista de la edición.
- **A2 · Desmarcar mensaje enviado:**
  1. El organizador pulsa sobre un mensaje marcado como enviado.
  2. El sistema conmuta su estado a no enviado.

## Reglas

- Las variables reconocidas en el asunto y cuerpo del mensaje son: `{evento}`, `{fecha}`, `{hora}`, `{lugar}` y `{nombre}` (en vista previa de organizador se reemplaza `{nombre}` por "invitado").
- Tipos de mensaje válidos: `invitacion`, `recordatorio`, `agradecimiento` u `otro`.
- La fecha programada del mensaje se calcula sumando algebraicamente el valor de `dias_offset` a la fecha del evento.
- La aplicación no envía correos, SMS ni mensajes de WhatsApp de forma autónoma: el organizador copia el texto resultante para difundirlo por sus propios canales.
- En ediciones cerradas no se pueden agregar ni eliminar mensajes, ni cambiar el estado de enviado.

## Estados

- **Cargando:** Indicador de carga mientras se recuperan las plantillas de mensajes.
- **Vacío:** Si no hay mensajes configurados, muestra el mensaje: "No hay mensajes programados para esta edición".
- **Error:** Si los días de desplazamiento no son un número entero válido o faltan asunto o cuerpo, el sistema señala el error.

## Datos

- Tipo de mensaje (`invitacion`, `recordatorio`, `agradecimiento`, `otro`)
- Asunto del mensaje
- Cuerpo del mensaje (texto con variables entre llaves)
- Desplazamiento en días (`dias_offset`, entero relativo a la fecha del evento)
- Estado de envío (Sí / No)
- Marca de heredado (Sí / No)

## Criterios de aceptación

- **CA-1:** Dado un mensaje con el texto "Hola {nombre}: te esperamos en {evento} el día {fecha}", cuando el organizador abre la vista previa, entonces ve el texto con los datos reales de la edición y la palabra "invitado" en lugar de `{nombre}`.
- **CA-2:** Dado un mensaje programado 1 día antes de un evento el 20 de diciembre, cuando el organizador consulta la lista, entonces ve como fecha prevista de envío el 19 de diciembre.
- **CA-3:** Dado un mensaje pendiente, cuando el organizador pulsa "Marcar enviado", entonces el estado del mensaje cambia a "Enviado".

## Fuera de alcance

- Envío automatizado mediante SMTP, pasarelas de SMS o API de mensajería instantánea.
- Adjuntar imágenes o archivos PDF dentro del mensaje.

## Preguntas abiertas

- Ninguna por el momento.

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2); criterios reescritos con Dado / cuando / entonces.
