---
id: F-09
titulo: Decisión sobre recomendaciones (aceptar o descartar)
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-17]
depende_de: [F-08]
---

# F-09 · Decisión sobre recomendaciones (aceptar o descartar)

## Objetivo

Permitir que el organizador acepte o descarte individualmente cada una de las recomendaciones sugeridas por el sistema, aplicando automáticamente el cambio correspondiente sobre la edición en caso de aceptación y registrando la decisión tomada.

## Flujo principal

1. El organizador visualiza una tarjeta de recomendación en la sección de recomendaciones de una edición.
2. Cada tarjeta presenta dos opciones de acción: "Aceptar" y "Descartar".
3. El organizador pulsa "Aceptar" en una recomendación:
   - Si es **R1 (Cupo)**: el cupo de la edición se actualiza inmediatamente al valor sugerido.
   - Si es **R2 (Adelantar tarea)**: la tarea referenciada actualiza sus `dias_offset` al nuevo valor y recalcula su fecha límite.
   - Si es **R3 (Quitar pregunta)**: la pregunta referenciada se elimina del formulario de la edición actual.
   - Si es **R4 (Invitados frecuentes)**: se despliega la lista con los nombres y correos de las personas para copiar sus datos.
   - Si es **R5 (Asistencia esperada)**: se confirma la toma de conocimiento del pronóstico.
4. El sistema registra la decisión como aceptada para esa regla y referencia en la edición actual, y retira la tarjeta de la vista activa de recomendaciones.

## Flujos alternos

- **A1 · Descartar recomendación:**
  1. El organizador pulsa "Descartar" sobre una tarjeta de recomendación.
  2. El sistema registra la decisión como descartada en la edición actual, no aplica ninguna alteración a los datos y retira la tarjeta de la vista activa.
- **A2 · Intento de decisión en edición cerrada:**
  1. En una edición cerrada, el organizador consulta recomendaciones.
  2. Las tarjetas se presentan en modo meramente informativo o histórico, sin botones de acción disponibles.

## Reglas

- Al aceptar una recomendación, el cambio sobre la edición es inmediato y definitivo para la sesión de trabajo.
- Toda decisión (aceptada o descartada) queda guardada asociando la edición, la regla, la referencia específica (título de tarea para R2 o etiqueta de campo para R3) y la fecha/hora de la decisión.
- Una recomendación ya decidida no vuelve a generarse ni mostrarse para la misma edición.

## Estados

- **Cargando:** Indicador de carga breve mientras se persiste el ajuste en la edición y en el registro de decisiones.
- **Vacío:** Cuando el organizador ha decidido sobre todas las recomendaciones disponibles, se muestra el estado: "Has revisado todas las recomendaciones para esta edición".
- **Error:** Alerta visual si ocurre una falla al aplicar el cambio en los datos.

## Datos

- Regla evaluada (`R1` a `R5`)
- Referencia del elemento afectado (título de tarea o etiqueta de pregunta, o vacía)
- Decisión tomada (Aceptada / Descartada)
- Fecha y hora de la decisión

## Criterios de aceptación

- **CA-1:** Dada la recomendación R1 con cupo sugerido 28 en una edición con cupo 20, cuando el organizador pulsa "Aceptar", entonces el cupo pasa a 28 y la tarjeta desaparece.
- **CA-2:** Dada la recomendación R2 de adelantar "Publicar la invitación" a D-13, cuando el organizador pulsa "Aceptar", entonces la tarea queda en D-13 y su fecha límite se recalcula.
- **CA-3:** Dada cualquier recomendación, cuando el organizador pulsa "Descartar", entonces la edición no cambia y esa recomendación no vuelve a aparecer.

## Fuera de alcance

- Deshacer una decisión previamente aceptada o descartada desde la interfaz.
- Aceptación en lote de todas las recomendaciones con un solo clic.

## Preguntas abiertas

- Ninguna por el momento.

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2); criterios reescritos con Dado / cuando / entonces.
