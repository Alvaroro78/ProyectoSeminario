import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A notice box with an icon, a bold title and a short text.
// Componente. Lo usa: SeriesPage, EventsPage, MyRegistrationsPage.
class InfoBanner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final bool warm;

  const InfoBanner({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.warm = true,
  });

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = warm ? AppColors.recommendationTitle : AppColors.primary;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warm ? AppColors.recommendationBackground : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
        border: warm ? Border.all(color: AppColors.recommendationBorder) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Icon(icon, color: color),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(color: warm ? color : AppColors.text),
                ),
                Text(
                  text,
                  style: textTheme.bodySmall?.copyWith(
                    color: warm ? AppColors.recommendationText : AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
