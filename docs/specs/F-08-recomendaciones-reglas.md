---
id: F-08
titulo: Recomendaciones automáticas por reglas fijas
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-12, RF-13, RF-14, RF-15, RF-16]
depende_de: [F-03, F-04, F-06, F-07]
---

# F-08 · Recomendaciones automáticas por reglas fijas

## Objetivo

Calcular y presentar al organizador hasta cinco sugerencias de ajuste para una edición en preparación (o publicada), basadas estrictamente en los datos históricos de las ediciones cerradas anteriores de la misma serie, mostrando la evidencia numérica que respalda cada una.

## Flujo principal

1. El organizador ingresa a la sección de Recomendaciones de una edición en preparación (`borrador` o `publicada`).
2. El sistema recupera el historial de las ediciones cerradas de la serie (hasta las últimas 3 ediciones cerradas, ordenadas por número).
3. Si el historial cuenta con al menos 2 ediciones cerradas, el sistema evalúa las 5 reglas fijas:
   - **R1 · Ajuste de cupo:** Calcula la tasa de asistencia histórica ($T = \text{asistentes} / \text{inscritos}$). Si $T < 0.90$, sugiere un nuevo cupo: $\text{cupo sugerido} = \text{redondear}(\text{capacidad} / T)$, sin exceder el doble de la capacidad.
   - **R2 · Adelantar tareas que se retrasaron:** Por cada tarea pendiente que existía en el historial y cuyo retraso promedio respecto a su fecha límite fue de 1 día o más, sugiere adelantar su fecha límite restando ese promedio a sus `dias_offset`.
   - **R3 · Quitar preguntas con baja respuesta:** Identifica preguntas opcionales del formulario que fueron respondidas por menos del 20 % de los inscritos en el historial, sugiriendo quitarlas del formulario de la edición actual (si aún no tienen respuestas en la edición actual).
   - **R4 · Invitados frecuentes pendientes de inscripción:** Identifica a las personas que asistieron a 2 o más ediciones cerradas del historial y que aún no se han inscrito en la edición actual.
   - **R5 · Estimación de asistencia esperada:** Si la edición actual tiene inscritos, proyecta cuántos de ellos asistirán multiplicando los inscritos actuales por la tasa de asistencia histórica $T$ (redondeado al entero más cercano).
4. El sistema presenta cada recomendación que aplique en tarjetas visuales destacadas, acompañadas de su evidencia numérica explícita.

## Flujos alternos

- **A1 · Menos de dos ediciones cerradas:**
  1. La serie tiene 0 o 1 edición cerrada en su historial.
  2. El sistema muestra un mensaje informativo indicando que se requieren al menos dos ediciones cerradas para generar recomendaciones estadísticas.
- **A2 · Ninguna regla aplica:**
  1. Con 2 o más ediciones cerradas, la tasa de asistencia es perfecta (≥90%), las tareas se hicieron a tiempo y las preguntas se respondieron masivamente.
  2. El sistema muestra: "No hay recomendaciones pendientes para esta edición. Tu configuración previa ha funcionado de manera óptima".

## Reglas

- Las recomendaciones provienen exclusivamente de reglas aritméticas fijas; no se utilizan modelos de inteligencia artificial ni heurísticas no deterministas.
- Solo computan las ediciones en estado `cerrada` de la misma serie (hasta las 3 últimas cerradas).
- Cada recomendación debe mostrar su regla, título, acción sugerida y evidencia numérica concreta (ejemplo: "Asistieron 41 de 58 inscritos en las últimas 3 ediciones (71 %)").
- Una recomendación que ya fue aceptada o descartada en la edición actual no se vuelve a mostrar (se filtra mediante las decisiones tomadas).
- La regla R5 no aplica si la edición actual no tiene inscritos registrados todavía.

## Estados

- **Cargando:** Indicador de carga mientras se realiza el análisis numérico del historial.
- **Vacío:** Muestra el mensaje correspondiente si hay menos de 2 ediciones cerradas o si ninguna regla aplica.
- **Error:** Alerta visual ante fallas en la consulta del historial.

## Datos

- Regla (`R1` a `R5`)
- Título descriptivo de la sugerencia
- Evidencia numérica (asistencias, porcentajes, retrasos promedio, conteos)
- Valor o ajuste propuesto (nuevo cupo, nuevo offset, lista de nombres)

## Criterios de aceptación

- **CA-1:** Dado un historial de 3 ediciones cerradas con 41 asistentes de 58 inscritos (71 %) y capacidad 20, cuando el organizador abre la edición siguiente, entonces ve la recomendación R1 «Abrir más cupos» con cupo 28 y la evidencia "asistieron 41 de 58 inscritos (71 %)".
- **CA-2:** Dada la tarea "Publicar la invitación" con retrasos de 3, 2 y 4 días en las 3 ediciones anteriores y offset actual -10, cuando el organizador abre la edición, entonces ve la recomendación R2 de adelantarla a D-13.
- **CA-3:** Dada una serie con una sola edición cerrada, cuando el organizador abre la edición siguiente, entonces ve "Se necesitan 2 ediciones cerradas para recomendar. Esta serie tiene 1." y ninguna recomendación.

## Fuera de alcance

- Configuración personalizada de los umbrales de las reglas por parte del organizador (los umbrales son fijos en el sistema).
- Comparación de métricas entre series diferentes.

## Preguntas abiertas

- Ninguna por el momento.

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2); criterios reescritos con Dado / cuando / entonces.
