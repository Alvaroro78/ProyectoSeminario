# Clarify · Entrega 3 (F-14, F-15, F-16)

Preguntas de casos borde que surgieron antes y durante la implementación, y cómo se resolvieron.
**Nota honesta:** este archivo se escribió al cerrar la entrega, a partir de las dudas reales que se resolvieron en el chat con la IA; las respuestas ya estaban como «Decisiones» en los plans P-14…P-16. La próxima vez va antes de los plans.

| # | Pregunta | Decisión | Dónde quedó |
|---|---|---|---|
| C-1 | Al registrarse, ¿quién crea la fila de `usuarios`: la app o la base? Si la app se cae entre crear la cuenta y el insert, queda una cuenta sin perfil. | La base, con el trigger `al_crear_cuenta` (todo o nada). | P-14, `supabase/02_auth_trigger.sql` |
| C-2 | ¿Qué pasa si Supabase tiene activa la confirmación de correo? `signUp` vuelve sin sesión y RLS rechaza la siguiente consulta. | Se desactiva «Confirm email»; si igual vuelve sin sesión, error claro. | P-14, README, `auth_service.signUp` |
| C-3 | Los ids del prototipo eran texto con la hora (`'f-1700…'`) y las tablas usan `uuid`. ¿Quién genera el id? | La app genera UUID v4, para poder hacer `upsert` sin esperar a la base. | P-15, `logic/ids.dart` |
| C-4 | La base está en español (`borrador`, `si_no`) y la lógica en inglés (`draft`, `yesNo`). ¿Se reescribe la lógica? | No: un solo traductor, `mappers.dart`. La lógica y sus pruebas no cambian. | P-15 |
| C-5 | ¿Cómo guardar sin paquete de estado? | Repositorio con funciones `async`; la Screen hace `setState` y luego guarda (actualización optimista). | P-15 |
| C-6 | Si guardar falla (sin internet), ¿qué ve el usuario? | SnackBar «No se guardó»; en las pantallas principales, recarga desde la base para no mostrar datos falsos. | F-15 punto 5 |
| C-7 | Sin datos en la base no hay historial y no salen recomendaciones. ¿Cómo se prueba? | Cuentas demo por SQL y botón «Cargar datos de demostración» que reutiliza `mock_data` como semilla (no como fuente). | F-15 punto 6, T-10 |
| C-8 | Al reemplazar la foto, el navegador muestra la vieja (caché). | Misma ruta con `upsert` y `?v=<hora>` en la URL. | P-16 |
| C-9 | ¿RLS por dueño (solo el organizador edita su serie)? | Se deja RLS básica «con sesión» y la fina queda diferida en la spine. | Spine 0.2.0 |
| C-10 | Sin internet, ¿qué excepción llega del login? | Llega una `AuthException` (`AuthRetryableFetchException`), no un error de red; `friendlyError` la detecta por su mensaje. | `auth_service.friendlyError` (encontrado al revisar) |
