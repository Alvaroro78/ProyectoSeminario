import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Buttons where one option is selected; reports the chosen index.
// Componente. Lo usa: FieldForm, MessageForm, RegistrationForm.
class ChoiceButtons extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final int perRow;
  // Avisa hacia arriba: la Screen le pasa su propia función en onSelect.
  final Function(int) onSelect;

  const ChoiceButtons({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.perRow = 3,
  });

  Widget _button(int index) {
    final child = Text(
      labels[index],
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (index == selected) {
      return FilledButton(
        onPressed: () => onSelect(index),
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: child,
      );
    }
    return OutlinedButton(
      onPressed: () => onSelect(index),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        foregroundColor: AppColors.text,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: child,
    );
  }

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var start = 0; start < labels.length; start += perRow) {
      final end =
          start + perRow < labels.length ? start + perRow : labels.length;
      rows.add(
        Row(
          spacing: 8,
          children: [
            for (var i = start; i < end; i++) Expanded(child: _button(i)),
          ],
        ),
      );
    }
    return Column(spacing: 8, children: rows);
  }
}
