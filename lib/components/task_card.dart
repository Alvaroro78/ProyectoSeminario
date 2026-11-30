import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/models/event_task.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Card for a task: title, owner, due date and status.
// Componente. Lo usa: TasksScreen.
class TaskCard extends StatelessWidget {
  final EventTask task;
  final String dueText;
  final String statusText;
  final bool isOverdue;
  final bool canEdit;
  // Avisa hacia arriba: la Screen le pasa su propia función en onToggleDone.
  final Function() onToggleDone;
  // Avisa hacia arriba: la Screen le pasa su propia función en onDelete.
  final Function() onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.dueText,
    required this.statusText,
    required this.isOverdue,
    required this.canEdit,
    required this.onToggleDone,
    required this.onDelete,
  });

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final done = task.doneAt != null;
    final statusColor = isOverdue
        ? AppColors.late
        : (done ? AppColors.published : AppColors.mutedText);

    Widget leading;
    if (done) {
      leading = const CircleAvatar(
        radius: 13,
        backgroundColor: AppColors.primary,
        child: Icon(Icons.check, size: 16, color: AppColors.surface),
      );
    } else if (isOverdue) {
      leading = const CircleAvatar(
        radius: 13,
        backgroundColor: Color(0xFFFDE0E0),
        child: Icon(Icons.priority_high, size: 16, color: AppColors.late),
      );
    } else {
      leading = const CircleAvatar(
        radius: 13,
        backgroundColor: AppColors.primarySoft,
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        // Aquí avisa a la Screen (llama la función que le pasaron).
        onTap: canEdit ? () => onToggleDone() : null,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            spacing: 12,
            children: [
              leading,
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
                            task.title,
                            style: textTheme.titleSmall?.copyWith(
                              decoration: done ? TextDecoration.lineThrough : null,
                              color: done ? AppColors.mutedText : null,
                            ),
                          ),
                        ),
                        if (!task.inherited)
                          const Tag(text: 'NUEVA', background: Color(0xFF8EEBD8)),
                      ],
                    ),
                    Row(
                      spacing: 4,
                      children: [
                        const Icon(Icons.person_outline, size: 14, color: AppColors.mutedText),
                        Text(
                          task.owner,
                          style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.event_outlined,
                          size: 14,
                          color: isOverdue ? AppColors.late : AppColors.mutedText,
                        ),
                        Flexible(
                          child: Text(
                            dueText,
                            style: textTheme.bodySmall?.copyWith(
                              color: isOverdue ? AppColors.late : AppColors.mutedText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Tag(
                text: statusText,
                background: statusColor.withValues(alpha: 0.12),
                foreground: statusColor,
              ),
              if (canEdit)
                IconButton(
                  onPressed: () => onDelete(),
                  icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.mutedText),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
