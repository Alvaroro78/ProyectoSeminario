import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/services/auth_service.dart';

/// First screen: if a session is remembered, goes straight to the user's
/// area; otherwise to the login (spec F-14, CA-3).
// Ruta '/' (primera pantalla). Revisa la sesión guardada y manda al login o al área del rol.
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _check();
  }

  // Lo llama: un botón.
  Future<void> _check() async {
    // Cambia el estado y Flutter vuelve a ejecutar build.
    setState(() {
      _error = null;
    });
    try {
      // AuthService.currentUser: ¿hay sesión guardada? si sí, lee su fila de usuarios.
      final user = await AuthService.currentUser();
      // Hubo await: si la pantalla ya no está, no sigue.
      if (!mounted) return;
      if (user == null) {
        // Cambia esta pantalla por otra (no se puede volver).
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        // Va a otra ruta y borra toda la pila: atrás no regresa.
        Navigator.pushNamedAndRemoveUntil(
          context,
          user.role == 'organizer' ? '/organizer' : '/attendee',
          (route) => false,
          arguments: user,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = friendlyError(e);
      });
    }
  }

  @override
  // Dibuja con el estado actual; se vuelve a ejecutar en cada setState.
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _error == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  Text(_error!, textAlign: TextAlign.center),
                  FilledButton(
                    // onPressed → _check de esta Screen.
                    onPressed: _check,
                    child: const Text('Reintentar'),
                  ),
                  TextButton(
                    onPressed: () async {
                      // AuthService.signOut: borra la sesión guardada.
                      await AuthService.signOut();
                      if (!context.mounted) return;
                      // Cambia esta pantalla por otra (no se puede volver).
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    child: const Text('Ir al inicio de sesión'),
                  ),
                ],
              ),
      ),
    );
  }
}
