# Reporte de specs · ProyectoSeminarioAlvaro

Fecha: 2026-11-30 · Revisado con la skill `sdd-critica`: prd 0.1.0 · requisitos 0.1.0 · spine 0.2.0 · modelo · 16 specs (F-01…F-16)

> Se corrió al final del proyecto, no antes de implementar como pide la skill. Lo que encontró se cruzó también con el código.

## Métricas

- **Completitud** (verde): 23/23 · 100 %. Todos los RF aparecen en el campo `requisitos` de alguna spec.
- **Trazabilidad** (verde): RF → objetivo 23/23 · 100 % (cada RF está bajo su `O-xx`); spec → RF 16/16 · 100 %.
- **Verificabilidad** (rojo): 24/52 · 46 % con la forma completa Dado / cuando / entonces.
  - F-01, F-02 y F-04 la cumplen siempre; F-14…F-16, en sus escenarios Gherkin.
  - F-03, F-05…F-13 empiezan con «Dado…» y su resultado es concreto (fechas, mensajes y códigos exactos), pero les falta el «entonces» y, en varias, el «cuando». Ninguna spec está sin criterios.
- **Ambigüedad** (verde): 0 palabras vagas (fácil, rápido, intuitivo, adecuado, etc., algunos, varios, y/o).
- **Consistencia** (amarillo): 2.
  1. **F-03 · Reglas, A3 y CA-3** dicen que el cupo no puede superar la capacidad. **F-08 · CA-1** recomienda cupo 28 con capacidad 20 (sobreinscripción para compensar a quienes no llegan). Se contradicen. El código sigue a F-08: `new_edition_screen.dart` no valida cupo > capacidad.
  2. **F-08 · CA-3** pide el texto «Se necesitan al menos 2 ediciones cerradas para generar recomendaciones»; la app muestra «Se necesitan 2 ediciones cerradas para recomendar. Esta serie tiene N.».
- **Atomicidad** (rojo): 8 títulos llevan «y» (F-01, F-03, F-04, F-06, F-07, F-10, F-11, F-13). Revisándolas, la mayoría describe un solo flujo; la que de verdad junta dos funcionalidades es **F-07** (resumen y porcentaje / publicar y cerrar).
- **Pureza funcional** (rojo): 5.
  - F-14, F-15 y F-16 nombran Supabase, tablas y Storage. Es a propósito: son las specs técnicas de la entrega 3, pero según la skill eso va en los plans.
  - F-03 y F-06 nombran la columna `dias_offset`.
- **Preguntas abiertas:** 0 en las specs (todas dicen «Ninguna por el momento»); 2 en `requisitos.md`.
- **Avance de implementación:** F-14…F-16 `implementada` (3/3). **F-01…F-13 siguen en `borrador`** aunque están implementadas desde la entrega 2: el estado no refleja la realidad.
- **Estabilidad:** sin cambios de versión mayor.

## Correcciones propuestas

1. **F-03 · Reglas, flujo A3 y CA-3.** Contradicen F-08. Propuesta: «El cupo puede superar la capacidad cuando se espera inasistencia (ver F-08, R1); capacidad y cupo deben ser mayores que 0». CA-3 nuevo: *Dado* capacidad 20 y cupo 0, *cuando* intenta guardar, *entonces* ve «Capacidad y cupo deben ser números mayores que 0» y la edición no se crea. Así spec y código dicen lo mismo.
2. **F-01…F-13 · `estado`.** Pasar de `borrador` a `implementada`, con una línea en *Historial*. Además, **F-01** debe decir que la autenticación simulada fue reemplazada por **F-14**.
3. **F-03, F-05…F-13 · Criterios de aceptación.** Reescribir con «cuando … entonces …». Ejemplo, F-06 CA-2: *Dado* que hoy es 8 de noviembre y una tarea pendiente vencía el 5, *cuando* el organizador abre Tareas, *entonces* la ve con «Atrasada 3 días».

## Lo que está bien

- Cobertura y trazabilidad completas: cada RF tiene spec y cada spec cita sus RF.
- Criterios con datos concretos (41 de 58, 28 cupos, D-13, R4-009), que coinciden con la lógica y sus pruebas.
- Sin palabras vagas.

## Después de aplicar las correcciones (paso 6 de la skill)

Se aplicaron las tres correcciones (decisión del autor) y se recalcularon las métricas:

- **Verificabilidad** (verde): 52/52 · 100 %. F-03 y F-05…F-13 reescritas con Dado / cuando / entonces (versión 0.2.0).
- **Consistencia** (verde): 0.
  - F-03 ya no exige cupo ≤ capacidad, como F-08 y el código.
  - F-08 · CA-3 usa el texto real de la app.
  - Además, F-10 · CA-2 decía «0 cupos disponibles» y la app muestra «Sin cupos»; se alineó.
- **Avance de implementación:** 16/16 · 100 %. F-01…F-13 pasan a `implementada`; F-01 aclara que su parte técnica la reemplaza F-14.
- **Siguen pendientes, reconocidos:**
  - **Atomicidad:** F-07 junta resumen y ciclo de vida; se podría partir en dos specs.
  - **Pureza funcional:** F-14…F-16 nombran Supabase; lo técnico debería vivir solo en P-14…P-16. F-03 y F-06 nombran `dias_offset`.
