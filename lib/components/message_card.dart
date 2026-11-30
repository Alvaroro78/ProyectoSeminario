import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/models/event_message.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Card for a message: type, send date, subject, preview and status.
// Componente. Lo usa: MessagesScreen.
class MessageCard extends StatelessWidget {
  final EventMessage message;
  final String typeLabel;
  final String sendDateText;
  final String statusText;
  final String subject;
  final String preview;
  final bool canEdit;
  // Avisa hacia arriba: la Screen le pasa su propia función en onToggleSent.
  final Function() onToggleSent;
  // Avisa hacia arriba: la Screen le pasa su propia función en onDelete.
  final Function() onDelete;

  const MessageCard({
    super.key,
    required this.message,
    required this.typeLabel,
    required this.sendDateText,
    required this.statusText,
    required this.subject,
    required this.preview,
    required this.canEdit,
    required this.onToggleSent,
    required this.onDelete,
  });

  Color _statusColor() {
    if (message.sent) return AppColors.published;
    if (statusText.startsWith('Pendiente')) return AppColors.late;
    return AppColors.mutedText;
  }

  IconData _typeIcon() {
    switch (message.type) {
      case 'invitation':
        return Icons.mail_outline;
      case 'reminder':
        return Icons.schedule;
      case 'thanks':
        return Icons.check_circle_outline;
      default:
        return Icons.campaign_outlined;
    }
  }

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = _statusColor();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              spacing: 6,
              children: [
                Icon(_typeIcon(), size: 18, color: AppColors.primary),
                Text(typeLabel, style: textTheme.titleSmall),
                Tag(text: sendDateText),
                const Spacer(),
                Tag(
                  text: statusText,
                  background: color.withValues(alpha: 0.15),
                  foreground: color,
                ),
              ],
            ),
            Text(subject, style: textTheme.titleMedium),
            Text(
              preview,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
            ),
            if (canEdit)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  IconButton(
                    // Aquí avisa a la Screen (llama la función que le pasaron).
                    onPressed: () => onDelete(),
                    tooltip: 'Quitar',
                    icon: const Icon(Icons.delete_outline, color: AppColors.mutedText),
                  ),
                  FilledButton.icon(
                    onPressed: () => onToggleSent(),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      backgroundColor: AppColors.primarySoft,
                      foregroundColor: AppColors.text,
                    ),
                    icon: Icon(message.sent ? Icons.undo : Icons.check, size: 18),
                    label: Text(message.sent ? 'Marcar sin enviar' : 'Marcar enviado'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
