import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/choice_buttons.dart';
import 'package:proyecto_seminario_alvaro/logic/ids.dart';
import 'package:proyecto_seminario_alvaro/models/event_message.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Form that builds a message and hands it to whoever uses it.
// Componente. Lo usa: MessagesScreen.
class MessageForm extends StatefulWidget {
  // Avisa hacia arriba: la Screen le pasa su propia función en onAdd.
  final Function(EventMessage) onAdd;

  const MessageForm({super.key, required this.onAdd});

  @override
  State<MessageForm> createState() => _MessageFormState();
}

class _MessageFormState extends State<MessageForm> {
  static const _types = ['invitation', 'reminder', 'thanks', 'other'];

  // Guarda lo que se escribe en el campo; se libera en dispose.
  final _daysController = TextEditingController();
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();
  int _typeIndex = 0;
  String? _error;

  // Valida lo escrito; si falla, muestra _error y no avisa.
  void _submit() {
    final subject = _subjectController.text.trim();
    final body = _bodyController.text.trim();
    if (subject.isEmpty || body.isEmpty) {
      // Cambia el estado y Flutter vuelve a ejecutar build.
      setState(() {
        _error = 'Escribe el asunto y el cuerpo';
      });
      return;
    }
    final days = int.tryParse(_daysController.text.trim());
    if (days == null || days < -60 || days > 30) {
      setState(() {
        _error = 'Los días deben estar entre −60 y 30';
      });
      return;
    }
    // Formulario válido: entrega el resultado a la Screen.
    widget.onAdd(EventMessage(
      // generateId → logic/ids.dart: UUID v4 para Supabase.
      id: generateId(),
      type: _types[_typeIndex],
      subject: subject,
      body: body,
      offsetDays: days,
      sent: false,
      inherited: false,
    ));
    _daysController.clear();
    _subjectController.clear();
    _bodyController.clear();
    setState(() {
      _error = null;
      _typeIndex = 0;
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
                Text('Agregar mensaje', style: textTheme.titleMedium),
              ],
            ),
            ChoiceButtons(
              labels: const ['Invitación', 'Recordatorio', 'Agradecimiento', 'Otro'],
              selected: _typeIndex,
              perRow: 2,
              onSelect: (i) => setState(() => _typeIndex = i),
            ),
            TextField(
              controller: _daysController,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              decoration: const InputDecoration(
                labelText: 'Días respecto al evento',
                hintText: '-12',
                helperText: 'Negativo: antes del evento. Positivo: después.',
              ),
            ),
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: 'Asunto',
              ),
            ),
            TextField(
              controller: _bodyController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Cuerpo',
                helperText: 'Variables: {evento} {fecha} {hora} {lugar} {nombre}',
              ),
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
                children: [Icon(Icons.add), Text('Agregar mensaje')],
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
    _daysController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }
}
