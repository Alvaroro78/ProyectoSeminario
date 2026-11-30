---
id: P-16
spec: F-16
estado: ejecutado
---

# P-16 · Plan técnico de F-16 (Storage)

## Decisiones

- Paquete `image_picker` (funciona en web, Android e iOS) para elegir la imagen; se lee como bytes con `readAsBytes()` para que sirva igual en web.
- Bucket público `fotos` (ya creado en `supabase/schema.sql`) con políticas de subir, cambiar, ver y borrar para usuarios con sesión.
- Ruta fija `<userId>/perfil.<ext>` con `upsert: true`: una sola foto por usuario. A la URL pública se le agrega `?v=<marca de tiempo>` para que el navegador no muestre la vieja en caché.
- La URL se guarda en `usuarios.foto_url`; `AppUser.photoUrl` la lleva a las pantallas.

## Componentes afectados

| Archivo | Cambio |
|---|---|
| `lib/services/storage_service.dart` | Nuevo. `uploadProfilePhoto(userId, bytes, ext)` → URL. |
| `lib/pages/profile_page.dart` | Avatar con foto o iniciales y botón «Cambiar foto». |
| `lib/components/profile_avatar.dart` | Muestra la foto si hay. |
| Screens principales | Guardan el usuario actualizado con `setState`. |
