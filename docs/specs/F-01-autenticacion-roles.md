---
id: F-01
titulo: Autenticación y roles de usuario
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Álvaro José Roa Álvarez]
requisitos: [RF-18]
depende_de: []
---

# F-01 · Autenticación y roles de usuario

> Las cuentas simuladas de esta spec fueron reemplazadas por Supabase Auth en **F-14**. Los flujos y criterios siguen valiendo.

## Objetivo

Permitir que una persona cree una cuenta indicando su rol (organizador o invitado), inicie sesión con sus credenciales y la cierre de forma segura cuando lo desee.

## Flujo principal

1. El usuario abre la aplicación y visualiza la pantalla de inicio de sesión.
2. Ingresa su correo electrónico y su contraseña.
3. El sistema valida las credenciales y el rol asignado a la cuenta.
4. El sistema redirige al usuario a su área principal correspondiente:
   - Organizador: panel de administración de sus series de eventos.
   - Invitado: catálogo de eventos disponibles para inscripción.

## Flujos alternos

- **A1 · Registro de nueva cuenta:**
  1. En la pantalla de inicio de sesión, el usuario selecciona la opción para crear una cuenta.
  2. Ingresa su nombre completo, correo electrónico, contraseña y selecciona su rol (Organizador o Invitado).
  3. El sistema valida que el correo tenga formato válido y no esté registrado previamente.
  4. El sistema crea la cuenta e inicia la sesión automáticamente en el área correspondiente.
- **A2 · Credenciales incorrectas:**
  1. El usuario ingresa un correo o contraseña que no coinciden con los registros.
  2. El sistema muestra un mensaje indicando que las credenciales son incorrectas y mantiene el correo ingresado en pantalla.
- **A3 · Cierre de sesión:**
  1. Desde su perfil, el usuario pulsa la opción de cerrar sesión.
  2. El sistema finaliza la sesión activa y retorna a la pantalla de inicio de sesión.

## Reglas

- Cada cuenta debe tener exactamente un rol asignado: `organizador` o `invitado`.
- El correo electrónico debe ser único en el sistema.
- La contraseña debe tener al menos 6 caracteres.

## Estados

- **Cargando:** Se muestra un indicador de actividad deshabilitando los botones de acción para evitar envíos duplicados.
- **Vacío:** Los campos de texto inician vacíos con textos guía indicando el dato requerido.
- **Error:** Si los datos son inválidos o falta alguno obligatorio, se muestra un mensaje explicativo bajo el formulario.

## Datos

- Nombre completo
- Correo electrónico
- Contraseña
- Rol (Organizador / Invitado)

## Criterios de aceptación

- **CA-1:** Dado un usuario no registrado, cuando completa el formulario de registro con datos válidos y rol Invitado, entonces el sistema crea la cuenta y lo dirige al catálogo de eventos.
- **CA-2:** Dado un usuario con cuenta existente, cuando ingresa su correo y contraseña correcta, entonces accede inmediatamente a su área principal según su rol.
- **CA-3:** Dado un usuario en la pantalla de ingreso, cuando ingresa una contraseña errónea, entonces ve el mensaje "Correo o contraseña incorrectos" y permanece en la misma pantalla.
- **CA-4:** Dado un usuario autenticado, cuando pulsa "Cerrar sesión" en su perfil, entonces se borra la sesión activa y vuelve a la pantalla inicial.

## Fuera de alcance

- Recuperación de contraseña por correo electrónico o mensaje SMS.
- Autenticación mediante redes sociales o proveedores externos.
- Cambio de rol para una cuenta existente.

## Preguntas abiertas

- Ninguna por el momento.

## Historial

- 0.1.0 · 2026-11-30 · Primera versión.
- 0.2.0 · 2026-11-30 · Tras `sdd-critica`: estado `implementada` (ya estaba implementada desde la entrega 2); nota: reemplazada por F-14 en la parte técnica.
