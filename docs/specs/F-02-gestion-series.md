---
id: F-02
titulo: Gestión de series de eventos
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-01]
depende_de: [F-01]
---

# F-02 · Gestión de series de eventos

## Objetivo

Permitir que un organizador cree series para agrupar sus eventos recurrentes, consulte sus series existentes y acceda al detalle de cada una para ver sus ediciones.

## Flujo principal

1. El organizador autenticado ingresa a su sección de series.
2. El sistema muestra la lista de todas las series creadas por él.
3. El organizador pulsa la opción para crear una nueva serie.
4. Ingresa el nombre de la serie y una descripción explicativa.
5. El sistema valida los datos, registra la nueva serie y la agrega a su lista de series.

## Flujos alternos

- **A1 · Consulta de una serie existente:**
  1. El organizador selecciona una serie de su lista.
  2. El sistema abre la vista detallada de la serie, mostrando su nombre, descripción y el listado ordenado de sus ediciones.
- **A2 · Nombre de serie duplicado:**
  1. El organizador ingresa un nombre idéntico al de otra serie suya ya registrada.
  2. El sistema muestra una alerta indicando que ya tiene una serie con ese nombre y le solicita uno diferente.

## Reglas

- Solo un usuario con rol de organizador puede crear y ver sus series.
- Cada organizador ve exclusivamente las series que él ha creado.
- El nombre de la serie es obligatorio y debe tener entre 3 y 80 caracteres.
- La descripción de la serie es obligatoria y debe tener entre 10 y 300 caracteres.

## Estados

- **Cargando:** Se muestra un indicador de carga mientras se recuperan las series del organizador.
- **Vacío:** Si el organizador no tiene series creadas, se muestra el mensaje "Aún no tienes series creadas. Crea tu primera serie para comenzar a organizar eventos".
- **Error:** Si ocurre una falla de conexión o lectura, se muestra un mensaje de error con un botón para reintentar.

## Datos

- Nombre de la serie
- Descripción de la serie
- Fecha de creación

## Criterios de aceptación

- **CA-1:** Dado un organizador en su lista de series, cuando completa el formulario con nombre y descripción válidos, entonces la serie queda creada y visible en su lista.
- **CA-2:** Dado un organizador sin series registradas, cuando entra a su pantalla principal, entonces visualiza el estado vacío con la invitación a crear una serie.
- **CA-3:** Dado un organizador en el formulario de serie, cuando deja el campo nombre vacío e intenta guardar, entonces ve el mensaje "El nombre de la serie es obligatorio" y no se crea la serie.

## Fuera de alcance

- Eliminación o archivado de series completas.
- Múltiples organizadores colaborando en la misma serie.

## Preguntas abiertas

- Ninguna por el momento.

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2).
