import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/choice_buttons.dart';
import 'package:proyecto_seminario_alvaro/components/labeled_field.dart';
import 'package:proyecto_seminario_alvaro/logic/registrations.dart';
import 'package:proyecto_seminario_alvaro/models/registration_field.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Form with the edition's questions; hands the answers to whoever uses it.
// Componente. Lo usa: EventDetailScreen.
class RegistrationForm extends StatefulWidget {
  final List<RegistrationField> fields;
  // Avisa hacia arriba: la Screen le pasa su propia función en onSubmit.
  final Function(Map<String, String>) onSubmit;

  const RegistrationForm({
    super.key,
    required this.fields,
    required this.onSubmit,
  });

  @override
  State<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String> _yesNoAnswers = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final field in widget.fields) {
      if (field.type != 'yesNo') {
        // Guarda lo que se escribe en el campo; se libera en dispose.
        _controllers[field.id] = TextEditingController();
      }
    }
  }

  Map<String, String> _answers() {
    final answers = <String, String>{};
    for (final field in widget.fields) {
      final value = field.type == 'yesNo'
          ? (_yesNoAnswers[field.id] ?? '')
          : _controllers[field.id]!.text.trim();
      if (value.isNotEmpty) answers[field.id] = value;
    }
    return answers;
  }

  // Valida lo escrito; si falla, muestra _error y no avisa.
  void _submit() {
    final answers = _answers();
    // missingRequiredLabels → logic/registrations.dart: obligatorias sin responder.
    if (missingRequiredLabels(widget.fields, answers).isNotEmpty) {
      // Cambia el estado y Flutter vuelve a ejecutar build.
      setState(() {
        _error = 'Responde las preguntas marcadas con *';
      });
      return;
    }
    // invalidNumberLabel → logic/registrations.dart: respuesta numérica inválida.
    final badNumber = invalidNumberLabel(widget.fields, answers);
    if (badNumber != null) {
      setState(() {
        _error = 'La respuesta de «$badNumber» debe ser un número';
      });
      return;
    }
    setState(() {
      _error = null;
    });
    // Formulario válido: entrega el resultado a la Screen.
    widget.onSubmit(answers);
  }

  Widget _input(RegistrationField field) {
    final label = field.isRequired ? '${field.label} *' : field.label;
    if (field.type == 'yesNo') {
      final current = _yesNoAnswers[field.id];
      final selected = current == 'Sí' ? 0 : (current == 'No' ? 1 : -1);
      return LabeledField(
        label: label,
        child: ChoiceButtons(
            labels: const ['Sí', 'No'],
            selected: selected,
          onSelect: (i) => setState(() {
            _yesNoAnswers[field.id] = i == 0 ? 'Sí' : 'No';
          }),
        ),
      );
    }
    return LabeledField(
      label: label,
      trailing: field.isRequired
          ? null
          : Text(
              'Opcional',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.mutedText,
                  ),
            ),
      child: TextField(
        controller: _controllers[field.id],
        keyboardType:
            field.type == 'number' ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          hintText: field.type == 'number' ? 'Escribe un número' : 'Tu respuesta',
          fillColor: AppColors.surface,
        ),
      ),
    );
  }

  @override
  // Dibuja el formulario con su estado (lo que se lleva escrito).
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final fields = [...widget.fields]
      ..sort((a, b) => a.order.compareTo(b.order));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final field in fields) _input(field),
        if (_error != null)
          Row(
            spacing: 6,
            children: [
              const Icon(Icons.error_outline, size: 18, color: AppColors.late),
              Expanded(
                child: Text(
                  _error!,
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.late),
                ),
              ),
            ],
          ),
        FilledButton.icon(
          onPressed: () => _submit(),
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Confirmar inscripción'),
        ),
        Text(
          'Al inscribirte aceptas el registro oficial de asistencia del evento.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
        ),
      ],
    );
  }

  @override
  // Libera los controllers cuando el formulario desaparece.
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
