import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/centered_body.dart';
import 'package:proyecto_seminario_alvaro/components/labeled_field.dart';
import 'package:proyecto_seminario_alvaro/services/auth_service.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// The authentication screen where users log in or navigate to registration.
// Ruta '/login'. Llega desde StartScreen o al cerrar sesión. Spec F-01 / F-14.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;
  bool _isLoading = false;
  bool _obscure = true;
  bool _remember = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      // Cambia el estado y Flutter vuelve a ejecutar build.
      setState(() {
        _error = 'Escribe tu correo y tu contraseña';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // AuthService.signIn: Supabase Auth valida la clave y lee la fila de usuarios.
      final user = await AuthService.signIn(email, password);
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

  void _goToRegister() {
    // Abre RegisterScreen ('/register') encima; el await espera lo que devuelva con pop.
    Navigator.pushNamed(context, '/register');
  }

  @override
  // Dibuja con el estado actual; se vuelve a ejecutar en cada setState.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: CenteredBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 56),
            Text(
              'ProyectoSeminarioAlvaro',
              textAlign: TextAlign.center,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'La siguiente edición de tu evento, a partir de la anterior',
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: AppColors.mutedText),
            ),
            const SizedBox(height: 28),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 18,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        spacing: 6,
                        children: [
                          const Icon(
                            Icons.event_available,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          Text(
                            'Portal de Coordinación Académica',
                            style: textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                    LabeledField(
                      label: 'Correo',
                      child: TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          hintText: 'correo@ejemplo.com',
                          suffixIcon: Icon(Icons.alternate_email),
                        ),
                      ),
                    ),
                    LabeledField(
                      label: 'Contraseña',
                      trailing: Text(
                        '¿Olvidaste tu contraseña?',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      child: TextField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        onSubmitted: (_) => _isLoading ? null : _login(),
                        decoration: InputDecoration(
                          hintText: 'Mínimo 6 caracteres',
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
                    Row(
                      children: [
                        Checkbox(
                          value: _remember,
                          onChanged: (value) {
                            setState(() {
                              _remember = value ?? false;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            'Mantener sesión activa en este dispositivo',
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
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
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.late,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    FilledButton(
                      onPressed: _isLoading ? null : _login,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          Text(_isLoading ? 'Entrando…' : 'Entrar'),
                          const Icon(Icons.arrow_forward, size: 20),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _isLoading ? null : _goToRegister,
                      child: const Text(
                        'Crear cuenta',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 16,
                  color: AppColors.mutedText,
                ),
                Text(
                  'Conexión institucional segura',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Cuentas de prueba (clave 123456): laura@eventos.co · valentina.rios@correo.co',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
