# Tareas · Entrega 3 (F-10, F-11, F-12)

Cada tarea es un commit. Se marca `[x]` cuando `flutter analyze` queda limpio y se probó en Chrome.

## Base

- [x] **T-01** · Base de datos: trigger `al_crear_cuenta` y cuentas demo (`supabase/02_auth_trigger.sql`, `03_cuentas_demo.sql`). → P-10, P-11
- [x] **T-02** · Dependencias y configuración: `supabase_flutter`, `image_picker`, `env.example.json`, `.gitignore`, `main.dart` inicializa Supabase, README. → P-10
- [x] **T-03** · IDs UUID (`lib/logic/ids.dart`) en clonación, recomendaciones y formularios; pruebas siguen pasando. → P-11

## Auth (F-10)

- [x] **T-04** · `AuthService` + `mappers.dart` (roles) + `AppUser` sin clave y con `photoUrl`. → P-10
- [x] **T-05** · `StartScreen` (sesión recordada), login y registro reales, cerrar sesión. → P-10 · CA-1…CA-5

## Persistencia (F-11)

- [x] **T-06** · `repository.dart`: `loadOrganizerSeries`, `loadPublishedSeries`, `insertSeries`, `saveEdition`, `register`. → P-11
- [x] **T-07** · Organizador lee y escribe en Supabase (main, serie, nueva serie, nueva edición) con carga y error. → CA-1, CA-2
- [x] **T-08** · Edición, formulario, mensajes, tareas y asistencia guardan con `saveEdition`. → CA-3, CA-4
- [x] **T-09** · Invitado lee eventos e inscripciones de Supabase e inscribirse guarda. → CA-5
- [x] **T-10** · `seed.dart` y botón «Cargar datos de demostración». → CA-6

## Storage (F-12)

- [x] **T-11** · `StorageService` y foto en Perfil y avatar. → CA-1…CA-4

## Cierre

- [x] **T-12** · Probar todos los criterios de aceptación y marcar estas tareas.

## Registro de ejecución

- T-02 a T-11 se implementaron con el agente de IA a partir de cada spec y plan; cada tarea es un commit `Entrega 3 T-xx`.
- Revisión con `flutter analyze`: aparecieron 6 errores en `attendee_main_screen.dart` (faltaba `async` en `_register`) y el aviso de `anonKey` obsoleta; se corrigieron en el commit «corrige _register async y publishableKey».
- Prueba manual (T-12): login de Laura y Valentina, carga de datos demo, recomendación aceptada, recarga con datos persistentes, foto de perfil subida a `fotos/` y visible en `usuarios.foto_url`.
- Ajuste tras la prueba: se quitaron del Perfil las filas de opciones que venían del prototipo de Figma, porque no tienen requisito ni spec que las respalde.
