import 'package:material_ui/material_ui.dart';

/// A centered, max-width layout container with scrolling and safe area padding.
// Componente. Lo usa: el body de las Screens (centra y limita el ancho).
class CenteredBody extends StatelessWidget {
  final Widget child;

  const CenteredBody({super.key, required this.child});

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            child: child,
          ),
        ),
      ),
    );
  }
}
