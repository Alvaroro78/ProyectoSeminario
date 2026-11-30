import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// The header at the top of a page: eyebrow, big title, badge and subtitle.
// Componente. Lo usa: casi todas las Screens y Pages.
class PageHeader extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final IconData? eyebrowIcon;
  final String? subtitle;
  final Widget? badge;

  const PageHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.eyebrowIcon,
    this.subtitle,
    this.badge,
  });

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          if (eyebrow != null)
            Row(
              spacing: 4,
              children: [
                if (eyebrowIcon != null)
                  Icon(eyebrowIcon, size: 16, color: AppColors.primary),
                Text(
                  eyebrow!.toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.primary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 8,
            children: [
              Flexible(child: Text(title, style: textTheme.headlineSmall)),
              ?badge,
            ],
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
            ),
        ],
      ),
    );
  }
}
