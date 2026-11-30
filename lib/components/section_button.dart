import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A button representing a major section with an icon, title, detail and tap action.
// Componente. Lo usa: EditionScreen.
class SectionButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  // Avisa hacia arriba: la Screen le pasa su propia función en onTap.
  final Function() onTap;

  const SectionButton({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        // Aquí avisa a la Screen (llama la función que le pasaron).
        onTap: () => onTap(),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            spacing: 14,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(title, style: textTheme.titleMedium),
                    Text(
                      detail,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.text),
            ],
          ),
        ),
      ),
    );
  }
}
