import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/services/auth_service.dart';

/// First screen: if a session is remembered, goes straight to the user's
/// area; otherwise to the login (spec F-10, CA-3).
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

  Future<void> _check() async {
    setState(() {
      _error = null;
    });
    try {
      final user = await AuthService.currentUser();
      if (!mounted) return;
      if (user == null) {
        Navigator.pushReplacementNamed(context, '/login');
      } else {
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
                    onPressed: _check,
                    child: const Text('Reintentar'),
                  ),
                  TextButton(
                    onPressed: () async {
                      await AuthService.signOut();
                      if (!context.mounted) return;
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
