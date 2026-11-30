import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/logic/ids.dart';
import 'package:proyecto_seminario_alvaro/models/event_task.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Form that builds a task and hands it to whoever uses it.
// Componente. Lo usa: TasksScreen.
class TaskForm extends StatefulWidget {
  // Avisa hacia arriba: la Screen le pasa su propia función en onAdd.
  final Function(EventTask) onAdd;

  const TaskForm({super.key, required this.onAdd});

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  // Guarda lo que se escribe en el campo; se libera en dispose.
  final _titleController = TextEditingController();
  final _ownerController = TextEditingController();
  final _daysController = TextEditingController();
  String? _error;

  // Valida lo escrito; si falla, muestra _error y no avisa.
  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      // Cambia el estado y Flutter vuelve a ejecutar build.
      setState(() {
        _error = 'Escribe la tarea';
      });
      return;
    }
    final days = int.tryParse(_daysController.text.trim());
    if (days == null || days < -90 || days > 30) {
      setState(() {
        _error = 'Los días deben estar entre −90 y 30';
      });
      return;
    }
    final owner = _ownerController.text.trim();
    // Formulario válido: entrega el resultado a la Screen.
    widget.onAdd(EventTask(
      // generateId → logic/ids.dart: UUID v4 para Supabase.
      id: generateId(),
      title: title,
      owner: owner.isEmpty ? 'Sin responsable' : owner,
      offsetDays: days,
      inherited: false,
    ));
    _titleController.clear();
    _ownerController.clear();
    _daysController.clear();
    setState(() {
      _error = null;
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
                Text('Agregar tarea', style: textTheme.titleMedium),
              ],
            ),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Tarea',
              ),
            ),
            TextField(
              controller: _ownerController,
              decoration: const InputDecoration(
                labelText: 'Responsable',
              ),
            ),
            TextField(
              controller: _daysController,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              decoration: const InputDecoration(
                labelText: 'Días respecto al evento',
                hintText: '-7',
                helperText: 'Negativo: antes del evento. Positivo: después.',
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
                children: [Icon(Icons.add), Text('Agregar tarea')],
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
    _titleController.dispose();
    _ownerController.dispose();
    _daysController.dispose();
    super.dispose();
  }
}
