---
id: F-14
titulo: Autenticación con Supabase Auth
version: 0.1.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-18]
depende_de: [F-01]
---

# F-14 · Autenticación con Supabase Auth

## Objetivo

Reemplazar las cuentas simuladas de F-01 por cuentas reales de Supabase Auth, de modo que registrarse, entrar y salir funcione igual en la interfaz pero quede guardado en el servidor.

## Comportamiento esperado

1. **Registro:** nombre, correo, contraseña (mínimo 6) y rol. Se crea la cuenta en Supabase Auth con `nombre` y `rol` en los metadatos; un trigger (`al_crear_cuenta`) crea la fila en `usuarios` con el mismo `id`.
2. **Inicio de sesión:** correo y contraseña contra Supabase Auth. Con la sesión, se lee la fila de `usuarios` y se entra al área del rol (organizador → Series, invitado → Eventos).
3. **Sesión recordada:** al abrir de nuevo la app con una sesión activa, se entra directo al área del rol sin pedir clave.
4. **Cierre de sesión:** desde Perfil, `signOut` y vuelta al login sin poder regresar con atrás.

## Errores

- Credenciales incorrectas → «Correo o contraseña incorrectos».
- Correo ya registrado → «Ese correo ya tiene una cuenta».
- Sin conexión → «No se pudo conectar. Revisa tu internet e intenta de nuevo.»
- Mientras se espera la respuesta, el botón muestra «Entrando…» / «Creando…» y no se puede pulsar otra vez.

## Escenarios (Gherkin)

```gherkin
Escenario: inicio de sesión correcto
  Dado la cuenta laura@eventos.co con clave 123456 y rol organizador
  Cuando escribe sus datos y pulsa «Entrar»
  Entonces ve la pestaña Series sin poder volver al login con atrás

Escenario: clave incorrecta
  Dado una cuenta existente
  Cuando escribe una clave equivocada y pulsa «Entrar»
  Entonces ve «Correo o contraseña incorrectos» y el botón vuelve a estar activo

Escenario: sin internet
  Dado que el dispositivo no tiene conexión
  Cuando pulsa «Entrar»
  Entonces ve «No se pudo conectar. Revisa tu internet e intenta de nuevo.»

Escenario: registro
  Dado un correo que no tiene cuenta
  Cuando llena nombre, correo, clave de 6 o más y rol, y pulsa «Crear cuenta»
  Entonces existe una fila en usuarios con ese rol y entra al área de su rol

Escenario: sesión recordada
  Dado que inició sesión y cerró la pestaña
  Cuando vuelve a abrir la app
  Entonces entra directo a su área sin pedir clave
```

## Criterios de aceptación

- [x] CA-1 · Una cuenta creada en la app aparece en Auth → Users y en la tabla `usuarios` con su rol.
- [x] CA-2 · `laura@eventos.co` / `123456` entra como organizadora; `valentina.rios@correo.co` / `123456` entra como invitada.
- [x] CA-3 · Cerrar la pestaña y abrir de nuevo mantiene la sesión.
- [x] CA-4 · Cerrar sesión lleva al login y la sesión ya no existe.
- [x] CA-5 · Ninguna clave aparece en el repositorio: URL y anon key llegan por `--dart-define-from-file=env.json`.
