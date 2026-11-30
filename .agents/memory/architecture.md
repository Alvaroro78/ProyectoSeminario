# Memoria · Arquitectura

Resumen estable; el detalle y las decisiones AD-01…AD-09 están en `docs/architectural_spine.md`.

## Capas

```
Screen (estado, Navigator, llama servicios y lógica)
  └─ Page (pestaña: recibe datos por constructor, avisa con Function)
       └─ Component (pieza reutilizable)
logic/     funciones puras: reciben modelos y `today`, devuelven modelos
services/  única puerta a Supabase: auth_service, repository, storage_service
mappers    fila de Supabase ⇄ modelo de Dart (español en la base, inglés en la app)
models/    clases inmutables con copyWith
```

## Reglas

- Ningún widget llama a `Supabase.instance`; solo `lib/services/`.
- Ninguna Page llama al `Navigator`; solo la Screen.
- La base es la fuente de verdad: cada cambio se guarda en el momento; si falla, se avisa (SnackBar) y las pantallas principales recargan.
- Ids UUID generados en la app (`logic/ids.dart`) para poder hacer `upsert`.
- La fila de `usuarios` la crea el trigger `al_crear_cuenta`, no la app.
