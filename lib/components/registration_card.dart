import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A card displaying an attendee registration: upcoming with its access code,
/// or past with the attendance result.
// Componente. Lo usa: MyRegistrationsPage.
class RegistrationCard extends StatelessWidget {
  final String event;
  final String date;
  final String place;
  final String code;
  final String status;

  const RegistrationCard({
    super.key,
    required this.event,
    required this.date,
    required this.place,
    required this.code,
    required this.status,
  });

  Color _statusColor() {
    switch (status) {
      case 'Asististe':
        return AppColors.published;
      case 'No asististe':
        return AppColors.recommendationTitle;
      case 'Próximo':
      default:
        return AppColors.primary;
    }
  }

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = _statusColor();
    final upcoming = status == 'Próximo';

    if (!upcoming) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Row(
                spacing: 8,
                children: [
                  Tag(
                    text: status,
                    background: color.withValues(alpha: 0.15),
                    foreground: color,
                  ),
                  Text(
                    date,
                    style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                  ),
                ],
              ),
              Text(event, style: textTheme.titleSmall),
              Text(
                'REF: $code',
                style: textTheme.labelSmall?.copyWith(
                  fontFamily: 'monospace',
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: AppColors.primary, width: 5)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Tag(text: '● Próximo', foreground: AppColors.primary),
            ),
            Text(event, style: textTheme.titleLarge),
            Row(
              spacing: 6,
              children: [
                const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.primary),
                Text(date, style: textTheme.bodyMedium),
              ],
            ),
            Row(
              spacing: 6,
              children: [
                const Icon(Icons.place_outlined, size: 16, color: AppColors.primary),
                Expanded(child: Text(place, style: textTheme.bodyMedium)),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    'CÓDIGO DE ACREDITACIÓN',
                    style: textTheme.labelSmall?.copyWith(color: AppColors.mutedText),
                  ),
                  Text(
                    code,
                    style: textTheme.headlineSmall?.copyWith(
                      color: AppColors.primary,
                      fontFamily: 'monospace',
                    ),
                  ),
                  Row(
                    spacing: 4,
                    children: [
                      const Icon(Icons.check_circle_outline, size: 16, color: AppColors.published),
                      Text(
                        'Confirmado',
                        style: textTheme.labelMedium?.copyWith(color: AppColors.published),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
