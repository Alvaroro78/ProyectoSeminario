import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/centered_body.dart';
import 'package:proyecto_seminario_alvaro/components/empty_message.dart';
import 'package:proyecto_seminario_alvaro/components/field_card.dart';
import 'package:proyecto_seminario_alvaro/components/field_form.dart';
import 'package:proyecto_seminario_alvaro/components/page_header.dart';
import 'package:proyecto_seminario_alvaro/components/profile_avatar.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/logic/registrations.dart';
import 'package:proyecto_seminario_alvaro/logic/savings.dart';
import 'package:proyecto_seminario_alvaro/models/edition.dart';
import 'package:proyecto_seminario_alvaro/models/nav_args.dart';
import 'package:proyecto_seminario_alvaro/models/registration_field.dart';
import 'package:proyecto_seminario_alvaro/services/auth_service.dart';
import 'package:proyecto_seminario_alvaro/services/repository.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Screen to add and remove the questions of an edition's registration form.
// Ruta '/editions/form'. La abre EditionScreen (SectionButton Formulario). Spec F-04.
class FormBuilderScreen extends StatefulWidget {
  const FormBuilderScreen({super.key});

  @override
  State<FormBuilderScreen> createState() => _FormBuilderScreenState();
}

class _FormBuilderScreenState extends State<FormBuilderScreen> {
  late Edition _edition;
  bool _initialized = false;
  String? _error;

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

  // Lo llama: FieldForm.onAdd.
  void _addField(RegistrationField field) {
    // Cambia el estado y Flutter vuelve a ejecutar build.
    setState(() {
      _edition = _edition.copyWith(
        fields: [
          ..._edition.fields,
          field.copyWith(order: _edition.fields.length + 1),
        ],
      );
      _error = null;
    });
    // Guarda en Supabase: Repository.saveEdition (abajo, en _persist).
    _persist(_edition);
  }

  // Lo llama: FieldCard.onDelete.
  void _deleteField(RegistrationField field) {
    // answersCount → logic/registrations.dart: cuántos respondieron la pregunta.
    if (answersCount(_edition, field.id) > 0) {
      setState(() {
        _error = 'Esta pregunta ya tiene respuestas y no se puede quitar';
      });
      return;
    }
    final remaining = _edition.fields.where((f) => f.id != field.id).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    setState(() {
      _edition = _edition.copyWith(
        fields: [
          for (var i = 0; i < remaining.length; i++)
            remaining[i].copyWith(order: i + 1),
        ],
      );
      _error = null;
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
    final fields = [..._edition.fields]
      ..sort((a, b) => a.order.compareTo(b.order));

    return Scaffold(
      appBar: AppBar(
        title: Text('Formulario · Edición ${_edition.number}'),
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
              title: 'Preguntas de inscripción (${fields.length})',
              badge: Tag(
                text: '${fields.where((f) => f.inherited).length} heredadas · '
                    // reusedPercent → logic/savings.dart: heredados ÷ total × 100.
                    '${reusedPercent(_edition)}% reutilizado',
              ),
              subtitle:
                  'Personaliza los datos requeridos a los asistentes para esta edición.',
            ),
            if (!_canEdit) ...[
              Text(
                'Edición cerrada: solo lectura.',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (_error != null) ...[
              Text(
                _error!,
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (fields.isEmpty)
              const EmptyMessage(
                text:
                    'Este formulario no tiene preguntas: el invitado solo confirma su inscripción.',
              )
            else
              for (final field in fields)
                FieldCard(
                  field: field,
                  // answersCount → logic/registrations.dart: cuántos respondieron la pregunta.
                  answersCount: answersCount(_edition, field.id),
                  canEdit: _canEdit,
                  // Cuando el componente llama onDelete, corre _deleteField de esta Screen.
                  onDelete: () => _deleteField(field),
                ),
            if (_canEdit) ...[
              const SizedBox(height: 16),
              FieldForm(
                existingLabels: _edition.fields.map((f) => f.label).toList(),
                // Cuando el componente llama onAdd, corre _addField de esta Screen.
                onAdd: (field) => _addField(field),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
