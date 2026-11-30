# ProyectoSeminarioAlvaro

App en Flutter para organizar **eventos recurrentes**: cada evento es una serie con ediciones numeradas; una edición nueva copia la anterior (preguntas, mensajes y tareas) y la app recomienda ajustes con reglas fijas a partir de las ediciones cerradas. Dos roles: **organizador** e **invitado**.

Backend: **Supabase** (Postgres + Auth + Storage).

## Requisitos

- Flutter 3.47 o superior (`flutter --version`).
- Un proyecto de Supabase.

## 1. Configurar Supabase

1. En **SQL Editor**, ejecuta en orden:
   1. `supabase/schema.sql`: tablas, restricciones, RLS y bucket `fotos`.
   2. `supabase/02_auth_trigger.sql`: crea la fila de `usuarios` al registrarse.
   3. `supabase/03_cuentas_demo.sql` (opcional): 27 cuentas de prueba con clave `123456`.
2. En **Authentication → Sign In / Providers → Email**, desactiva **Confirm email** (la app entra apenas se registra).
3. En **Project Settings → API**, copia la **Project URL** y la **anon public key**.

## 2. Variables de entorno

La app lee dos variables con `--dart-define-from-file`:

| Variable | Valor |
|---|---|
| `SUPABASE_URL` | Project URL de Supabase |
| `SUPABASE_ANON_KEY` | anon public key (es pública; la protege RLS) |

```bash
cp env.example.json env.json
# edita env.json con tus valores
```

`env.json` está en `.gitignore`. **Nunca** pongas la `service_role` key en la app ni en el repo.

## 3. Ejecutar

```bash
flutter pub get
flutter run -d chrome --dart-define-from-file=env.json
```

Revisar y probar:

```bash
flutter analyze
flutter test
```

## 4. Probar

- Organizadora: `laura@eventos.co` / `123456`. Si la base está vacía, en Series aparece **Cargar datos de demostración**, que inserta las series de ejemplo con historial (para ver recomendaciones).
- Invitada: `valentina.rios@correo.co` / `123456`.
- O crea una cuenta nueva desde **Crear cuenta**.

## Estructura

| Carpeta | Qué hay |
|---|---|
| `lib/screens`, `lib/pages`, `lib/components` | Interfaz (estado con `setState`). |
| `lib/logic` | Reglas de negocio puras (clonación, recomendaciones, fechas). |
| `lib/services` | Acceso a Supabase: `auth_service`, `repository`, `storage_service`, `mappers`. |
| `lib/models` | Modelos inmutables. |
| `supabase/` | SQL de la base. |
| `docs/` | PRD, requisitos, modelo, MER, specs, plans y tasks (SDD). |
| `.agents/skills/` | Skills usadas con el agente de IA. |

## Proceso SDD

`docs/specs/` (qué y criterios de aceptación) → `docs/plans/` (cómo, decisiones y archivos) → `docs/tasks/` (un commit por tarea). El historial de commits sigue el orden de las tareas.
