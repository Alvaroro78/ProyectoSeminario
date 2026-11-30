import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/centered_body.dart';
import 'package:proyecto_seminario_alvaro/components/labeled_field.dart';
import 'package:proyecto_seminario_alvaro/services/auth_service.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// The registration screen for creating a new user account.
// Ruta '/register'. La abre LoginScreen._goToRegister. Spec F-01 / F-14.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _role = 'attendee';
  String? _error;
  bool _obscure = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    final atIndex = email.indexOf('@');
    if (atIndex <= 0) return false;
    final dotIndex = email.indexOf('.', atIndex);
    return dotIndex > atIndex + 1 && dotIndex < email.length - 1;
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty) {
      // Cambia el estado y Flutter vuelve a ejecutar build.
      setState(() {
        _error = 'Escribe tu nombre';
      });
      return;
    }

    if (!_isValidEmail(email)) {
      setState(() {
        _error = 'El correo debe incluir @ y un punto después de la @';
      });
      return;
    }

    if (password.length < 6) {
      setState(() {
        _error = 'La contraseña debe tener al menos 6 caracteres';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // AuthService.signUp: crea la cuenta; el trigger al_crear_cuenta crea la fila en usuarios.
      final user = await AuthService.signUp(
        name: name,
        email: email,
        password: password,
        role: _role,
      );
      // Hubo await: si la pantalla ya no está, no sigue.
      if (!mounted) return;
      // Va a otra ruta y borra toda la pila: atrás no regresa.
      Navigator.pushNamedAndRemoveUntil(
        context,
        user.role == 'organizer' ? '/organizer' : '/attendee',
        (route) => false,
        arguments: user,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = friendlyError(e);
      });
    }
  }

  Widget _roleButton(String value, String label, IconData icon) {
    final selected = _role == value;
    return Expanded(
      child: FilledButton.icon(
        onPressed: () {
          setState(() {
            _role = value;
          });
        },
        style: FilledButton.styleFrom(
          backgroundColor: selected ? AppColors.primary : AppColors.primarySoft,
          foregroundColor: selected ? AppColors.surface : AppColors.text,
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        icon: Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontSize: 14)),
      ),
    );
  }

  @override
  // Dibuja con el estado actual; se vuelve a ejecutar en cada setState.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear cuenta'),
      ),
      body: CenteredBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text('Registro institucional', style: textTheme.titleLarge),
                        Text(
                          'Completa tus datos para comenzar a gestionar o asistir a eventos académicos.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                    LabeledField(
                      label: 'Nombre completo',
                      child: TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          hintText: 'Ej. Álvaro Martínez',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                    ),
                    LabeledField(
                      label: 'Correo electrónico',
                      child: TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          hintText: 'correo@ejemplo.com',
                          prefixIcon: Icon(Icons.mail_outline),
                        ),
                      ),
                    ),
                    LabeledField(
                      label: 'Contraseña',
                      child: TextField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          hintText: 'Mínimo 6 caracteres',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscure = !_obscure;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    if (_error != null)
                      Row(
                        spacing: 6,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 18,
                            color: AppColors.late,
                          ),
                          Expanded(
                            child: Text(
                              _error!,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.late,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    Text('¿Cómo vas a usar la app?', style: textTheme.titleSmall),
                    Row(
                      spacing: 8,
                      children: [
                        _roleButton(
                          'organizer',
                          'Organizo eventos',
                          Icons.event_available,
                        ),
                        _roleButton(
                          'attendee',
                          'Asisto a eventos',
                          Icons.group_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    FilledButton(
                      onPressed: _isLoading ? null : _register,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          Text(_isLoading ? 'Creando…' : 'Crear cuenta'),
                          const Icon(Icons.arrow_forward, size: 20),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('¿Ya tienes una cuenta?', style: textTheme.bodyMedium),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Iniciar sesión'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 16,
                  color: AppColors.mutedText,
                ),
                Text(
                  'PROYECTOSEMINARIOALVARO',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
            Text(
              'Gestión estructurada de eventos',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
