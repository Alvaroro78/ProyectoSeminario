# Tareas · Entrega 3 (F-14, F-15, F-16)

Cada tarea es un commit y trae su criterio de verificación. Se marca `[x]` cuando se cumple.

## Base

- [x] **T-01** · Base de datos: trigger `al_crear_cuenta` y cuentas demo (`supabase/02_auth_trigger.sql`, `03_cuentas_demo.sql`). → P-14, P-15
  - Verificación: en Supabase hay 27 filas en `usuarios` y el trigger aparece en Database → Triggers.
- [x] **T-02** · Dependencias y configuración: `supabase_flutter`, `image_picker`, `env.example.json`, `.gitignore`, `main.dart` inicializa Supabase, README. → P-14
  - Verificación: `flutter pub get` sin errores y `env.json` no aparece en `git status`.
- [x] **T-03** · IDs UUID (`lib/logic/ids.dart`) en clonación, recomendaciones y formularios; pruebas siguen pasando. → P-15
  - Verificación: `flutter test` pasa.

## Auth (F-14)

- [x] **T-04** · `AuthService` + `mappers.dart` (roles) + `AppUser` sin clave y con `photoUrl`. → P-14
  - Verificación: `flutter analyze` limpio.
- [x] **T-05** · `StartScreen` (sesión recordada), login y registro reales, cerrar sesión. → P-14 · CA-1…CA-5
  - Verificación: escenarios «inicio de sesión correcto», «registro» y «sesión recordada» de F-14.

## Persistencia (F-15)

- [x] **T-06** · `repository.dart`: `loadSeries`, `isEmpty`, `insertSeries`, `saveEdition`, `register`. → P-15
  - Verificación: `flutter analyze` limpio.
- [x] **T-07** · Organizador lee y escribe en Supabase (main, serie, nueva serie, nueva edición) con carga y error. → CA-1, CA-2
  - Verificación: escenarios «crear una serie persiste» y «guardar sin internet» de F-15.
- [x] **T-08** · Edición, formulario, mensajes, tareas y asistencia guardan con `saveEdition`. → CA-3, CA-4
  - Verificación: escenario «aceptar una recomendación» de F-15.
- [x] **T-09** · Invitado lee eventos e inscripciones de Supabase e inscribirse guarda. → CA-5
  - Verificación: escenario «inscripción» de F-15.
- [x] **T-10** · `seed.dart` y botón «Cargar datos de demostración». → CA-6
  - Verificación: con la base vacía aparece el botón; al pulsarlo salen series con recomendaciones.

## Storage (F-16)

- [x] **T-11** · `StorageService` y foto en Perfil y avatar. → CA-1…CA-4
  - Verificación: escenarios de F-16.

## Cierre

- [x] **T-12** · Probar todos los criterios de aceptación y marcar estas tareas.
  - Verificación: todos los escenarios de F-14, F-15 y F-16.

## Registro de ejecución

- **Lección:** la verificación se hizo al final y no después de cada tarea; por eso el `async` que faltaba desde T-09 apareció hasta después de T-11. Los criterios por tarea se agregaron al cerrar la entrega.

- T-02 a T-11 se implementaron con el agente de IA a partir de cada spec y plan; cada tarea es un commit `Entrega 3 T-xx`.
- Revisión con `flutter analyze`: aparecieron 6 errores en `attendee_main_screen.dart` (faltaba `async` en `_register`) y el aviso de `anonKey` obsoleta; se corrigieron en el commit «corrige _register async y publishableKey».
- Prueba manual (T-12): login de Laura y Valentina, carga de datos demo, recomendación aceptada, recarga con datos persistentes, foto de perfil subida a `fotos/` y visible en `usuarios.foto_url`.
- Ajuste tras la prueba: se quitaron del Perfil las filas de opciones que venían del prototipo de Figma, porque no tienen requisito ni spec que las respalde.
