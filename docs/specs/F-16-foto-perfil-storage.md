---
id: F-16
titulo: Foto de perfil con Supabase Storage
version: 0.1.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-18]
depende_de: [F-14]
---

# F-16 · Foto de perfil con Supabase Storage

## Objetivo

Que cada usuario pueda subir una foto de perfil, que se guarde en el bucket `fotos` de Supabase Storage y se muestre en su perfil y en el avatar de la barra superior.

## Comportamiento esperado

1. En Perfil, el avatar tiene el botón «Cambiar foto». Abre el selector de imágenes del dispositivo.
2. La imagen se sube a `fotos/<id del usuario>/perfil.<ext>` (si ya había una, se reemplaza).
3. La URL pública se guarda en `usuarios.foto_url`.
4. El perfil y el avatar de la barra muestran la foto; sin foto, muestran las iniciales.
5. Mientras sube, el avatar muestra un indicador de carga. Si falla, aviso «No se pudo subir la foto».

## Escenarios (Gherkin)

```gherkin
Escenario: subir foto
  Dado un usuario con sesión en Perfil
  Cuando pulsa «Cambiar foto» y elige un PNG de 1 MB
  Entonces el archivo está en fotos/<id>/perfil.png y el avatar lo muestra

Escenario: reemplazar foto
  Dado un usuario que ya tiene foto
  Cuando sube otra
  Entonces sigue habiendo un solo archivo en fotos/<id>/ y se ve la nueva

Escenario: archivo no permitido
  Dado un usuario en Perfil
  Cuando elige una imagen de más de 5 MB
  Entonces ve «No se pudo subir la foto: …» y la foto anterior no cambia
```

## Criterios de aceptación

- [x] CA-1 · Después de subir, el archivo aparece en Storage → `fotos/<id>/`.
- [x] CA-2 · `usuarios.foto_url` tiene la URL y al recargar la foto sigue.
- [x] CA-3 · Subir otra foto reemplaza la anterior (un solo archivo por usuario).
- [x] CA-4 · Solo se aceptan imágenes (jpg, png, webp) de hasta 5 MB.
