import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/choice_buttons.dart';
import 'package:proyecto_seminario_alvaro/logic/ids.dart';
import 'package:proyecto_seminario_alvaro/models/registration_field.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Form that builds a registration question and hands it to whoever uses it.
// Componente. Lo usa: FormBuilderScreen.
class FieldForm extends StatefulWidget {
  final List<String> existingLabels;
  // Avisa hacia arriba: la Screen le pasa su propia función en onAdd.
  final Function(RegistrationField) onAdd;

  const FieldForm({
    super.key,
    required this.existingLabels,
    required this.onAdd,
  });

  @override
  State<FieldForm> createState() => _FieldFormState();
}

class _FieldFormState extends State<FieldForm> {
  static const _types = ['text', 'number', 'yesNo'];

  // Guarda lo que se escribe en el campo; se libera en dispose.
  final _labelController = TextEditingController();
  int _typeIndex = 0;
  bool _isRequired = false;
  String? _error;

  // Valida lo escrito; si falla, muestra _error y no avisa.
  void _submit() {
    final label = _labelController.text.trim();
    if (label.isEmpty) {
      // Cambia el estado y Flutter vuelve a ejecutar build.
      setState(() {
        _error = 'Escribe la pregunta';
      });
      return;
    }
    final exists = widget.existingLabels
        .any((l) => l.toLowerCase() == label.toLowerCase());
    if (exists) {
      setState(() {
        _error = 'Esa pregunta ya existe';
      });
      return;
    }
    // Formulario válido: entrega el resultado a la Screen.
    widget.onAdd(RegistrationField(
      // generateId → logic/ids.dart: UUID v4 para Supabase.
      id: generateId(),
      label: label,
      type: _types[_typeIndex],
      isRequired: _isRequired,
      order: 0,
      inherited: false,
    ));
    _labelController.clear();
    setState(() {
      _error = null;
      _typeIndex = 0;
      _isRequired = false;
    });
  }

  @override
  // Dibuja el formulario con su estado (lo que se lleva escrito).
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 8,
              children: [
                const Icon(Icons.add_circle_outline, color: AppColors.primary),
                Text('Agregar pregunta', style: textTheme.titleMedium),
              ],
            ),
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Etiqueta de la pregunta',
                hintText: 'Ej. Teléfono de emergencia o Alergias',
              ),
            ),
            Text('Tipo de campo', style: textTheme.titleSmall),
            ChoiceButtons(
              labels: const ['Texto', 'Número', 'Sí/No'],
              selected: _typeIndex,
              onSelect: (i) => setState(() => _typeIndex = i),
            ),
            Text('Obligatoriedad', style: textTheme.titleSmall),
            ChoiceButtons(
              labels: const ['Opcional', 'Obligatoria'],
              selected: _isRequired ? 1 : 0,
              onSelect: (i) => setState(() => _isRequired = i == 1),
            ),
            if (_error != null)
              Text(
                _error!,
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            FilledButton(
              onPressed: () => _submit(),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [Icon(Icons.add), Text('Agregar pregunta')],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  // Libera los controllers cuando el formulario desaparece.
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }
}
