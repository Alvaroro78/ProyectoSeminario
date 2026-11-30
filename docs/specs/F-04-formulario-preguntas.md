---
id: F-04
titulo: Formulario de inscripción y preguntas personalizadas
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-06]
depende_de: [F-03]
---

# F-04 · Formulario de inscripción y preguntas personalizadas

## Objetivo

Permitir que el organizador configure las preguntas que responderán los invitados al momento de inscribirse en la edición, pudiendo agregar preguntas nuevas o eliminar preguntas existentes mientras la edición esté en borrador.

## Flujo principal

1. El organizador ingresa a la configuración del formulario de una edición en borrador.
2. El sistema lista las preguntas actuales, indicando su etiqueta, tipo, si es obligatoria u opcional, y si fue heredada de la edición anterior.
3. El organizador pulsa la opción para agregar una nueva pregunta.
4. Define la etiqueta de la pregunta, selecciona el tipo (texto libre, número o sí/no) y marca si la respuesta es obligatoria u opcional.
5. El sistema valida la información, agrega la pregunta al final del formulario con la marca de no heredada y actualiza la lista.

## Flujos alternos

- **A1 · Eliminar una pregunta:**
  1. En la lista de preguntas, el organizador pulsa el botón de eliminar en una pregunta.
  2. El sistema solicita confirmación de eliminación.
  3. El organizador confirma y la pregunta es retirada del formulario de esa edición.
- **A2 · Intento de modificación en edición publicada o cerrada:**
  1. El organizador abre el formulario de una edición publicada o cerrada.
  2. El sistema muestra las preguntas en modo de solo lectura, sin permitir agregar ni eliminar campos.
- **A3 · Etiqueta de pregunta vacía:**
  1. El organizador intenta guardar una pregunta sin ingresar texto en la etiqueta.
  2. El sistema muestra un mensaje indicando que la pregunta debe tener un texto descriptivo.

## Reglas

- Los tipos de pregunta permitidos son exclusivamente: `texto`, `numero` y `si_no`.
- Las preguntas de nombre y correo electrónico no forman parte del formulario personalizado, ya que se obtienen automáticamente del perfil del usuario registrado.
- Toda pregunta agregada manualmente queda con la marca de heredado en `falso`.
- No se permite editar una pregunta ya creada; para cambiarla se debe eliminar y crear nuevamente.
- Solo se pueden agregar o quitar preguntas si la edición está en estado `borrador`.

## Estados

- **Cargando:** Indicador de carga mientras se obtienen las preguntas de la edición.
- **Vacío:** Si la edición no tiene preguntas personalizadas, muestra el mensaje: "Esta edición no tiene preguntas adicionales. Los invitados solo se inscribirán con su nombre y correo".
- **Error:** Alerta visual ante fallas en la validación o persistencia de los datos.

## Datos

- Etiqueta o texto de la pregunta
- Tipo de dato (`texto`, `numero`, `si_no`)
- Obligatoriedad (Sí / No)
- Orden de presentación
- Marca de heredado (Sí / No)

## Criterios de aceptación

- **CA-1:** Dado un organizador en una edición en borrador, cuando agrega una pregunta de tipo `si_no` con etiqueta "¿Requiere parqueadero?" marcada como opcional, entonces la pregunta aparece en la lista de preguntas de la edición.
- **CA-2:** Dado un organizador en una edición en borrador, cuando pulsa eliminar sobre una pregunta existente y confirma, entonces la pregunta desaparece del listado.
- **CA-3:** Dado un organizador que visualiza una edición en estado `publicada`, cuando accede a la sección del formulario, entonces no se muestran controles para agregar ni eliminar preguntas.

## Fuera de alcance

- Opciones de selección múltiple (dropdown o checkboxes múltiples).
- Reordenamiento mediante arrastrar y soltar (drag & drop).
- Lógica condicional entre preguntas (mostrar pregunta B según respuesta a pregunta A).

## Preguntas abiertas

- Ninguna por el momento.

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2).
