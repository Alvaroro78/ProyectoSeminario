import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A small rounded label such as "Edición 5" or "3 activas".
// Componente. Lo usa: varias tarjetas y encabezados.
class Tag extends StatelessWidget {
  final String text;
  final Color background;
  final Color foreground;

  const Tag({
    super.key,
    required this.text,
    this.background = AppColors.primarySoft,
    this.foreground = AppColors.text,
  });

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
            ),
      ),
    );
  }
}
