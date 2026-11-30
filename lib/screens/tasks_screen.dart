import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/centered_body.dart';
import 'package:proyecto_seminario_alvaro/components/empty_message.dart';
import 'package:proyecto_seminario_alvaro/components/page_header.dart';
import 'package:proyecto_seminario_alvaro/components/profile_avatar.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/components/task_card.dart';
import 'package:proyecto_seminario_alvaro/components/task_form.dart';
import 'package:proyecto_seminario_alvaro/logic/tasks.dart';
import 'package:proyecto_seminario_alvaro/models/edition.dart';
import 'package:proyecto_seminario_alvaro/models/event_task.dart';
import 'package:proyecto_seminario_alvaro/models/nav_args.dart';
import 'package:proyecto_seminario_alvaro/services/auth_service.dart';
import 'package:proyecto_seminario_alvaro/services/repository.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Screen with the checklist of an edition and its relative due dates.
// Ruta '/editions/tasks'. La abre EditionScreen (SectionButton Tareas). Spec F-06.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late Edition _edition;
  bool _initialized = false;

  @override
  // Flutter lo llama al entrar a la pantalla; aquí ya se puede leer la ruta (en initState no).
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      // Lee lo que mandó quien abrió esta pantalla (arguments del pushNamed).
      final args = ModalRoute.of(context)!.settings.arguments as EditionArgs;
      _edition = args.edition;
      _initialized = true;
    }
  }

  bool get _canEdit => _edition.status != 'closed';

  // Lo llama: TaskCard.onToggleDone.
  void _toggleDone(EventTask task) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Cambia el estado y Flutter vuelve a ejecutar build.
    setState(() {
      _edition = _edition.copyWith(
        tasks: [
          for (final t in _edition.tasks)
            if (t.id != task.id)
              t
            else if (t.doneAt != null)
              t.copyWith(clearDoneAt: true)
            else
              t.copyWith(doneAt: today),
        ],
      );
    });
    // Guarda en Supabase: Repository.saveEdition (abajo, en _persist).
    _persist(_edition);
  }

  // Lo llama: TaskCard.onDelete.
  void _deleteTask(EventTask task) {
    setState(() {
      _edition = _edition.copyWith(
        tasks: _edition.tasks.where((t) => t.id != task.id).toList(),
      );
    });
    _persist(_edition);
  }

  void _addTask(EventTask task) {
    setState(() {
      _edition = _edition.copyWith(tasks: [..._edition.tasks, task]);
    });
    _persist(_edition);
  }

  // Guarda la edición completa; si falla, avisa con un SnackBar.
  Future<void> _persist(Edition edition) async {
    try {
      // Repository.saveEdition: Supabase: upsert de la edición y sus campos, mensajes, tareas, decisiones.
      await Repository.saveEdition(edition);
    } catch (e) {
      // Hubo await: si la pantalla ya no está, no sigue.
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se guardó: ${friendlyError(e)}')),
      );
    }
  }

  @override
  // Dibuja con el estado actual; se vuelve a ejecutar en cada setState.
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final today = DateTime.now();
    // sortedTasks → logic/tasks.dart: ordena por fecha.
    final tasks = sortedTasks(_edition.tasks);

    return Scaffold(
      appBar: AppBar(
        title: Text('Tareas · Edición ${_edition.number}'),
        leading: BackButton(
          // Cierra esta pantalla y devuelve el valor al await de quien la abrió.
          onPressed: () => Navigator.pop(context, _edition),
        ),
        actions: const [ProfileAvatar()],
      ),
      body: CenteredBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: 'Plan operativo y tareas',
              // tasksSummary → logic/tasks.dart: «2 de 7 hechas · 1 atrasada».
              badge: Tag(text: tasksSummary(_edition, today)),
              subtitle:
                  'Seguimiento de la preparación de la Edición ${_edition.number}.',
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: tasks.isEmpty
                    ? 0
                    : tasks.where((t) => t.doneAt != null).length / tasks.length,
                minHeight: 6,
                color: AppColors.primary,
                backgroundColor: AppColors.primarySoft,
              ),
            ),
            const SizedBox(height: 16),
            if (!_canEdit) ...[
              Text(
                'Edición cerrada: solo lectura.',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (tasks.isEmpty)
              const EmptyMessage(text: 'Esta edición no tiene tareas.')
            else
              for (final task in tasks)
                TaskCard(
                  task: task,
                  // taskDueText → logic/tasks.dart: fecha límite = evento + dias_offset.
                  dueText: taskDueText(task, _edition.dateTime),
                  // taskStatusText → logic/tasks.dart: Hecha / Pendiente / Atrasada N días.
                  statusText: taskStatusText(task, _edition.dateTime, today),
                  // overdueDays → logic/tasks.dart: días de atraso.
                  isOverdue: overdueDays(task, _edition.dateTime, today) > 0,
                  canEdit: _canEdit,
                  // Cuando el componente llama onToggleDone, corre _toggleDone de esta Screen.
                  onToggleDone: () => _toggleDone(task),
                  // Cuando el componente llama onDelete, corre _deleteTask de esta Screen.
                  onDelete: () => _deleteTask(task),
                ),
            if (_canEdit) ...[
              const SizedBox(height: 16),
              TaskForm(onAdd: (task) => _addTask(task)),
            ],
          ],
        ),
      ),
    );
  }
}
