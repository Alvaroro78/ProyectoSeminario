# Tareas · Entrega 3 (F-10, F-11, F-12)

Cada tarea es un commit. Se marca `[x]` cuando `flutter analyze` queda limpio y se probó en Chrome.

## Base

- [ ] **T-01** · Base de datos: trigger `al_crear_cuenta` y cuentas demo (`supabase/02_auth_trigger.sql`, `03_cuentas_demo.sql`). → P-10, P-11
- [ ] **T-02** · Dependencias y configuración: `supabase_flutter`, `image_picker`, `env.example.json`, `.gitignore`, `main.dart` inicializa Supabase, README. → P-10
- [ ] **T-03** · IDs UUID (`lib/logic/ids.dart`) en clonación, recomendaciones y formularios; pruebas siguen pasando. → P-11

## Auth (F-10)

- [ ] **T-04** · `AuthService` + `mappers.dart` (roles) + `AppUser` sin clave y con `photoUrl`. → P-10
- [ ] **T-05** · `StartScreen` (sesión recordada), login y registro reales, cerrar sesión. → P-10 · CA-1…CA-5

## Persistencia (F-11)

- [ ] **T-06** · `repository.dart`: `loadOrganizerSeries`, `loadPublishedSeries`, `insertSeries`, `saveEdition`, `register`. → P-11
- [ ] **T-07** · Organizador lee y escribe en Supabase (main, serie, nueva serie, nueva edición) con carga y error. → CA-1, CA-2
- [ ] **T-08** · Edición, formulario, mensajes, tareas y asistencia guardan con `saveEdition`. → CA-3, CA-4
- [ ] **T-09** · Invitado lee eventos e inscripciones de Supabase e inscribirse guarda. → CA-5
- [ ] **T-10** · `seed.dart` y botón «Cargar datos de demostración». → CA-6

## Storage (F-12)

- [ ] **T-11** · `StorageService` y foto en Perfil y avatar. → CA-1…CA-4

## Cierre

- [ ] **T-12** · Probar todos los criterios de aceptación y marcar estas tareas.
