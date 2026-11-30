# Memoria · Stack técnico

Restricciones estables. El agente no usa versiones ni paquetes distintos de estos sin preguntar.

- Flutter 3.47 o superior, Dart 3.
- Widgets: `package:material_ui/material_ui.dart`. `flutter/material.dart` está deprecado desde 3.47 y no se usa.
- Estado: `StatefulWidget` + `setState`. Prohibido Provider, Riverpod, Bloc, Cubit, GetX e `InheritedWidget`.
- Navegación: `Navigator` con rutas nombradas; datos en `arguments`, vuelven con `pop`.
- Backend: Supabase con `supabase_flutter` 2.18 (Auth, Postgres por PostgREST y Storage). Se inicializa con `publishableKey` (antes `anonKey`).
- Archivos: `image_picker` 1.2 (web y móvil), leído como bytes.
- Credenciales: `env.json` + `--dart-define-from-file`; `env.json` en `.gitignore`. La llave secreta (`service_role` / `sb_secret_`) nunca va en la app ni en el repo.
- Calidad: `flutter analyze` sin avisos y `flutter test` para `lib/logic/`.
