import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/models/registration.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Card for a registered person with their code and attendance.
// Componente. Lo usa: AttendanceScreen.
class AttendeeCard extends StatelessWidget {
  final Registration registration;
  final bool canEdit;
  // Avisa hacia arriba: la Screen le pasa su propia función en onToggleAttended.
  final Function() onToggleAttended;

  const AttendeeCard({
    super.key,
    required this.registration,
    required this.canEdit,
    required this.onToggleAttended,
  });

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Row(
                    spacing: 6,
                    children: [
                      Flexible(
                        child: Text(
                          registration.userName,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      Tag(text: registration.code),
                    ],
                  ),
                  Text(
                    registration.userEmail,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                  ),
                ],
              ),
            ),
            if (registration.attended)
              InkWell(
                // Aquí avisa a la Screen (llama la función que le pasaron).
                onTap: canEdit ? () => onToggleAttended() : null,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8EEBD8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      const Icon(Icons.check_circle, size: 16, color: AppColors.published),
                      Text('Asistió', style: textTheme.labelMedium),
                    ],
                  ),
                ),
              )
            else
              FilledButton.icon(
                onPressed: canEdit ? () => onToggleAttended() : null,
                style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Marcar asistencia'),
              ),
          ],
        ),
      ),
    );
  }
}
