---
id: F-03
titulo: Creación y clonación de ediciones
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-02, RF-03, RF-04, RF-05]
depende_de: [F-02]
---

# F-03 · Creación y clonación de ediciones

## Objetivo

Permitir que el organizador cree la primera edición de una serie desde cero o genere una nueva edición clonando automáticamente la más reciente, recalculando las fechas de tareas y mensajes a partir de la nueva fecha fijada.

## Flujo principal (Clonación de la edición anterior)

1. El organizador ingresa al detalle de una serie que ya tiene al menos una edición.
2. Selecciona la opción "Nueva edición".
3. El sistema identifica la edición más reciente de la serie y propone los datos base:
   - Número de edición incrementado en 1.
   - Fecha propuesta calculada sumando a la última fecha el intervalo en días entre las dos últimas ediciones (o 30 días si solo hay una edición previa, ajustando a fecha futura si el intervalo ya venció).
   - Mismo lugar, hora, capacidad y cupo de la edición base.
4. El organizador revisa o ajusta la fecha, hora, lugar, capacidad y cupo, y confirma la creación.
5. El sistema crea la nueva edición en estado borrador, copiando todos los campos del formulario, mensajes y tareas de la edición origen, recalculando las fechas límites de tareas y fechas de envío de mensajes en función de la nueva fecha del evento y su desplazamiento en días (`dias_offset`). Todos los elementos copiados quedan marcados como heredados.

## Flujos alternos

- **A1 · Creación de la primera edición desde cero:**
  1. En una serie sin ediciones previas, el organizador pulsa "Crear primera edición".
  2. El sistema muestra el formulario vacío solicitando fecha, hora, lugar, capacidad y cupo máximo.
  3. El organizador ingresa los datos y confirma.
  4. El sistema crea la Edición 1 en estado borrador, sin preguntas personalizadas, mensajes ni tareas (elementos a configurar posteriormente).
- **A2 · Fecha del evento en el pasado:**
  1. El organizador ingresa una fecha anterior al día actual.
  2. El sistema rechaza la fecha indicando que la edición debe programarse para una fecha futura.
- **A3 · Capacidad o cupo inválidos:**
  1. El organizador deja la capacidad o el cupo vacíos, en 0 o con texto.
  2. El sistema muestra «Capacidad y cupo deben ser números mayores que 0» y no crea la edición.

## Reglas

- Las ediciones se numeran de forma secuencial ascendente iniciando en 1.
- La edición clonada siempre toma como base la edición más reciente de la serie.
- La fecha del evento debe ser estrictamente posterior a la fecha actual.
- Capacidad y cupo deben ser mayores que 0. El cupo puede superar la capacidad cuando se espera inasistencia (sobreinscripción; ver F-08, R1).
- Toda edición nueva inicia en estado `borrador`.
- Las tareas y mensajes heredados conservan su `dias_offset` original respecto a la nueva fecha del evento.

## Estados

- **Cargando:** Se muestra un indicador de carga mientras se duplica la estructura de datos.
- **Vacío:** No aplica (el formulario siempre se precarga con valores propuestos o campos vacíos listos para captura).
- **Error:** Si la fecha, la capacidad o el cupo no cumplen las reglas, se señala el campo específico con el motivo de error.

## Datos

- Número de edición
- Fecha y hora del evento
- Lugar o recinto
- Capacidad máxima del lugar
- Cupo asignado de inscripciones
- Edición origen (referencia a la edición clonada)
- Estado de la edición (`borrador`)

## Criterios de aceptación

- **CA-1:** Dado un organizador en una serie con una edición previa celebrada el 15 de octubre, cuando pulsa "Nueva edición", entonces ve el formulario precargado con el lugar, la hora y el cupo de la edición previa y una fecha propuesta posterior a hoy.
- **CA-2:** Dado que se clona una edición con una tarea a 14 días antes del evento (offset -14), cuando se crea la nueva edición para el 20 de diciembre, entonces la tarea clonada vence el 6 de diciembre.
- **CA-3:** Dado un organizador que ingresa capacidad 20 y cupo 0, cuando intenta guardar, entonces ve el mensaje "Capacidad y cupo deben ser números mayores que 0" y la edición no se crea.

## Fuera de alcance

- Clonar seleccionando una edición distinta a la última disponible de la serie.
- Reprogramación manual de tareas en bloque durante el paso de clonación.

## Preguntas abiertas

- Ninguna por el momento.

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2); criterios reescritos con Dado / cuando / entonces; se quita la regla «cupo ≤ capacidad», que contradecía F-08 (R1).
