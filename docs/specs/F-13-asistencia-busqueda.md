---
id: F-13
titulo: Control de asistencia y búsqueda de participantes
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-22, RF-23]
depende_de: [F-03, F-07, F-11]
---

# F-13 · Control de asistencia y búsqueda de participantes

## Objetivo

Permitir que el organizador consulte la lista de todos los inscritos en una edición, busque rápidamente a cualquier participante por su nombre o por su código de inscripción, y marque o desmarque su asistencia con un solo toque durante o después del evento.

## Flujo principal

1. El organizador accede a la sección de Asistencia de una edición publicada o cerrada.
2. El sistema muestra:
   - Contador resumen: total de asistentes confirmados versus total de inscritos (ej. "14 / 20 asistentes").
   - Campo de búsqueda por texto.
   - Lista alfabética o secuencial de todos los inscritos, con su nombre completo, correo, código de inscripción y estado de asistencia.
3. El organizador escribe parte del nombre o el código en el buscador (ejemplo: "R4-002" o "Felipe").
4. El sistema filtra instantáneamente la lista mostrando solo los participantes coincidentes.
5. El organizador pulsa sobre el control de asistencia del participante encontrado.
6. El sistema conmuta el estado de asistencia a "Asistió", actualiza el contador global de la edición y conserva el cambio.

## Flujos alternos

- **A1 · Desmarcar asistencia por error:**
  1. El organizador marcó por equivocación la asistencia de un participante.
  2. Pulsa nuevamente sobre el control de asistencia del participante.
  3. El sistema conmuta el estado a no asistió y descuenta 1 del contador de asistentes confirmados.
- **A2 · Búsqueda sin coincidencias:**
  1. El organizador ingresa un término de búsqueda que no coincide con ningún inscrito.
  2. El sistema muestra el mensaje: "No se encontraron inscritos que coincidan con la búsqueda".
- **A3 · Consulta en edición cerrada:**
  1. El organizador entra a la sección de asistencia de una edición cerrada.
  2. El sistema muestra la lista completa y los asistentes confirmados en modo de solo lectura, sin permitir alterar los registros de asistencia.

## Reglas

- La búsqueda debe filtrar tanto por nombre completo (ignorando mayúsculas y minúsculas) como por código de inscripción.
- Marcar la asistencia se realiza con una sola acción táctil (un solo toque).
- Los cambios en la asistencia se reflejan de inmediato en los contadores de la edición y pasan a alimentar las métricas de asistencia de las recomendaciones históricas una vez que la edición se cierre.
- En ediciones cerradas no se puede alterar la asistencia registrada.

## Estados

- **Cargando:** Indicador de carga mientras se obtienen los inscritos y sus asistencias.
- **Vacío:** Si la edición no tiene ningún inscrito registrado, muestra: "Aún no hay personas inscritas en esta edición".
- **Error:** Alerta visual ante problemas al registrar la asistencia.

## Datos

- Nombre completo del inscrito
- Correo electrónico
- Código de inscripción
- Estado de asistencia (Sí / No)
- Total de inscritos
- Total de asistentes confirmados

## Criterios de aceptación

- **CA-1:** Dado un organizador en Asistencia, cuando escribe "R4-005" en el buscador, entonces solo ve al participante con ese código.
- **CA-2:** Dado un participante sin asistencia, cuando el organizador pulsa «Marcar asistencia», entonces el participante queda como "Asistió" y el contador sube en 1.
- **CA-3:** Dado un participante marcado como "Asistió" en una edición no cerrada, cuando el organizador lo pulsa de nuevo, entonces se desmarca y el contador baja en 1.

## Fuera de alcance

- Lectura o escaneo de códigos de barra o QR mediante la cámara del dispositivo.
- Exportación de la lista de asistencia a hojas de cálculo (CSV o Excel).

## Preguntas abiertas

- ¿La búsqueda de inscritos debe ser insensible a tildes (ej. buscar "Julian" encontrando "Julián")? *(Por el momento busca texto insensible a mayúsculas/minúsculas).*

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2); criterios reescritos con Dado / cuando / entonces.
