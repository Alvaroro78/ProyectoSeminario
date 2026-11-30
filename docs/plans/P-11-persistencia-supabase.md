---
id: P-11
spec: F-11
estado: ejecutado
---

# P-11 · Plan técnico de F-11 (Persistencia)

## Decisiones

- **Un repositorio, no un paquete de estado.** `lib/services/repository.dart` tiene funciones `async` que leen y escriben; las Screens siguen con `setState` (regla de AGENTS.md).
- **Lectura en una sola consulta** con relaciones anidadas de PostgREST: `series → ediciones → campos, mensajes, tareas, decisiones, inscripciones → (usuarios, respuestas)`. Se convierte a los modelos que ya existen con `mappers.dart`, así la lógica de `lib/logic` no cambia.
- **Escritura por edición completa:** las pantallas de edición siguen trabajando con `copyWith` y llaman `saveEdition(edition)`, que hace `upsert` de la edición y de sus campos, mensajes y tareas, borra los hijos que ya no están y reemplaza las decisiones. Una sola función sirve para publicar, cerrar, clonar, recomendaciones, formulario, mensajes, tareas y asistencia.
- **IDs:** los `id` se generan en la app como UUID v4 (`lib/logic/ids.dart`), para que `upsert` funcione antes de que la base responda.
- **Valores en español en la base:** `borrador/publicada/cerrada`, `texto/numero/si_no`, `invitacion/recordatorio/agradecimiento/otro`. Traducción en `mappers.dart`.
- **Errores:** cada escritura va en `try/catch`; si falla, SnackBar y recarga.
- **Datos de demostración:** `lib/data/seed.dart` toma `buildMockSeries`, cambia sus ids por UUID, enlaza organizadores e invitados por correo con las cuentas demo (`supabase/03_cuentas_demo.sql`) y guarda con el mismo repositorio.

## Componentes afectados

| Archivo | Cambio |
|---|---|
| `lib/services/repository.dart`, `mappers.dart` | Nuevos. |
| `lib/logic/ids.dart` | Nuevo. Reemplaza los ids con `DateTime`. |
| `lib/logic/cloning.dart`, `recommendations.dart`, forms | Usan `newId()`. |
| `organizer_main_screen`, `attendee_main_screen` | Cargan desde el repositorio con estados de carga/error. |
| `series_screen`, `edition_screen`, `form_builder`, `messages`, `tasks`, `attendance` | Llaman `saveEdition` tras cada cambio. |
| `new_series_screen` | Guarda con `insertSeries`. |
| `attendee_main_screen` | Inscribirse con `register`. |
| `lib/data/seed.dart` | Nuevo. |
