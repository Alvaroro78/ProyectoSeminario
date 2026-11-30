---
id: F-15
titulo: Persistencia de series, ediciones e inscripciones en Supabase
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-01, RF-02, RF-03, RF-04, RF-05, RF-06, RF-07, RF-08, RF-09, RF-10, RF-11, RF-12, RF-13, RF-14, RF-15, RF-16, RF-17, RF-19, RF-20, RF-21, RF-22, RF-23, RNF-03]
depende_de: [F-02, F-03, F-04, F-05, F-06, F-07, F-08, F-09, F-10, F-11, F-12, F-13, F-14]
---

# F-15 · Persistencia en Supabase

## Objetivo

Que toda la información de la app (series, ediciones, preguntas, mensajes, tareas, inscripciones, respuestas y decisiones) se lea y se escriba en las tablas de Supabase descritas en `docs/modelo.md`, sin listas en memoria como fuente principal. Las reglas de negocio de F-02 a F-09 no cambian.

## Comportamiento esperado

1. **Organizador:** al entrar se cargan sus series con todas sus ediciones y lo que cuelga de ellas. Crear serie, crear o clonar edición, publicar, cerrar, agregar o quitar preguntas, mensajes y tareas, marcar enviados, hechas y asistencia, y aceptar o descartar recomendaciones se guarda en la base en el mismo momento.
2. **Invitado:** al entrar se cargan las ediciones publicadas. Inscribirse crea una fila en `inscripciones` (con el `id` del usuario de Auth) y sus `respuestas`.
3. **Recarga:** cerrar y abrir la app muestra exactamente lo mismo.
4. **Carga:** mientras se lee la base se muestra un indicador; mientras se guarda, la pantalla sigue usable.
5. **Error:** si una lectura falla se muestra el mensaje con un botón «Reintentar»; si una escritura falla se avisa con un aviso inferior (SnackBar); en las pantallas principales además se recarga desde la base.
6. **Datos de demostración:** si la base no tiene series, el organizador ve el botón «Cargar datos de demostración», que inserta las series de ejemplo (para que haya historial y recomendaciones).

## Escenarios (Gherkin)

```gherkin
Escenario: crear una serie persiste
  Dado el organizador en la pestaña Series
  Cuando crea la serie «Club de lectura» y recarga la página
  Entonces la serie sigue en la lista y existe en la tabla series

Escenario: guardar sin internet
  Dado el organizador sin conexión
  Cuando crea una serie
  Entonces ve un aviso de error y la serie no queda en la lista

Escenario: aceptar una recomendación
  Dado una edición con 2 o más ediciones cerradas antes y la recomendación «Abrir más cupos»
  Cuando pulsa «Aceptar»
  Entonces el cupo cambia en ediciones, hay una fila en decisiones y la recomendación no vuelve a aparecer

Escenario: inscripción
  Dado una invitada con sesión y un evento con cupos
  Cuando llena el formulario y confirma
  Entonces hay una fila en inscripciones con sus respuestas y el organizador la ve en Asistencia
```

## Criterios de aceptación

- [x] CA-1 · Crear una serie y recargar la página: la serie sigue ahí y está en la tabla `series`.
- [x] CA-2 · Clonar una edición crea la fila en `ediciones` con `edicion_origen_id` y copia sus `campos`, `mensajes` y `tareas` con `heredado = true`.
- [x] CA-3 · Marcar una tarea, un mensaje o una asistencia cambia la fila correspondiente.
- [x] CA-4 · Aceptar o descartar una recomendación crea una fila en `decisiones`.
- [x] CA-5 · Una inscripción del invitado aparece en `inscripciones` y en la pantalla de Asistencia del organizador.
- [x] CA-6 · `lib/data/mock_data.dart` solo se usa para cargar los datos de demostración, nunca como fuente de las pantallas.
