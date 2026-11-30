---
id: P-10
spec: F-10
estado: ejecutado
---

# P-10 · Plan técnico de F-10 (Auth)

## Decisiones

- Paquete `supabase_flutter`. `Supabase.initialize` en `main()` antes de `runApp`, con `SUPABASE_URL` y `SUPABASE_ANON_KEY` leídos con `String.fromEnvironment` (vienen de `env.json`, que está en `.gitignore`; en el repo solo va `env.example.json`).
- La fila de `usuarios` la crea la base con el trigger `al_crear_cuenta` (`supabase/02_auth_trigger.sql`), no la app: así un registro nunca queda a medias.
- Roles: en la base `organizador`/`invitado`; en la app `organizer`/`attendee`. La traducción vive en `lib/services/mappers.dart`.
- `AppUser` pierde `password` (la clave ya no la guarda la app) y gana `photoUrl`.

## Componentes afectados

| Archivo | Cambio |
|---|---|
| `lib/main.dart` | Inicializa Supabase; ruta `/` pasa a `StartScreen`. |
| `lib/screens/start_screen.dart` | Nueva. Si hay sesión, carga el usuario y navega a su área; si no, al login. |
| `lib/services/auth_service.dart` | Nuevo. `signIn`, `signUp`, `signOut`, `currentUser`. |
| `lib/screens/login_screen.dart` | Usa `AuthService.signIn`, estados de carga y error. |
| `lib/screens/register_screen.dart` | Usa `AuthService.signUp`; al crear entra directo al área del rol. |
| Screens principales | `_logout` llama `AuthService.signOut`. |
