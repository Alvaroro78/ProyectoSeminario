import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/models/registration_field.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Card for a registration question: label, type and tags.
// Componente. Lo usa: FormBuilderScreen.
class FieldCard extends StatelessWidget {
  final RegistrationField field;
  final int answersCount;
  final bool canEdit;
  // Avisa hacia arriba: la Screen le pasa su propia función en onDelete.
  final Function() onDelete;

  const FieldCard({
    super.key,
    required this.field,
    required this.answersCount,
    required this.canEdit,
    required this.onDelete,
  });

  String _typeLabel() {
    switch (field.type) {
      case 'number':
        return 'Número';
      case 'yesNo':
        return 'Sí/No';
      default:
        return 'Texto';
    }
  }

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
        child: Row(
          spacing: 8,
          children: [
            const Icon(Icons.drag_indicator, color: AppColors.mutedText),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(field.label, style: textTheme.titleSmall),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Tag(text: _typeLabel(), background: AppColors.background),
                      if (field.isRequired)
                        const Tag(text: 'Obligatoria', foreground: AppColors.primary),
                      field.inherited
                          ? const Tag(text: 'Heredada')
                          : const Tag(text: 'Nueva', background: Color(0xFF8EEBD8)),
                      if (answersCount > 0)
                        Tag(
                          text: answersCount == 1 ? '1 respuesta' : '$answersCount respuestas',
                          background: AppColors.background,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (canEdit)
              IconButton(
                // Aquí avisa a la Screen (llama la función que le pasaron).
                onPressed: () => onDelete(),
                icon: const Icon(Icons.delete_outline, color: AppColors.mutedText),
              ),
          ],
        ),
      ),
    );
  }
}
