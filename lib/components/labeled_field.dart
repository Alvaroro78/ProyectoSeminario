import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A form field with its label above it, as in the Figma gallery.
// Componente. Lo usa: login, registro, nueva edición, RegistrationForm.
class LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  final Widget? trailing;

  const LabeledField({
    super.key,
    required this.label,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.text,
                    ),
              ),
            ),
            ?trailing,
          ],
        ),
        child,
      ],
    );
  }
}
