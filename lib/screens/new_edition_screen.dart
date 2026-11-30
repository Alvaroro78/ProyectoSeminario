import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/centered_body.dart';
import 'package:proyecto_seminario_alvaro/components/labeled_field.dart';
import 'package:proyecto_seminario_alvaro/components/page_header.dart';
import 'package:proyecto_seminario_alvaro/components/profile_avatar.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/logic/cloning.dart';
import 'package:proyecto_seminario_alvaro/logic/dates.dart';
import 'package:proyecto_seminario_alvaro/logic/ids.dart';
import 'package:proyecto_seminario_alvaro/models/edition.dart';
import 'package:proyecto_seminario_alvaro/models/event_series.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// The screen for creating a new edition from scratch or by cloning the latest one.
// Ruta '/editions/new'. La abre SeriesScreen._newEdition; devuelve la edición nueva con pop. Spec F-03.
class NewEditionScreen extends StatefulWidget {
  const NewEditionScreen({super.key});

  @override
  State<NewEditionScreen> createState() => _NewEditionScreenState();
}

class _NewEditionScreenState extends State<NewEditionScreen> {
  late EventSeries _series;
  Edition? _base;
  bool _initialized = false;

  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _placeController = TextEditingController();
  final _capacityController = TextEditingController();
  final _quotaController = TextEditingController();
  String? _error;
  int? _cadenceDays;

  @override
  // Flutter lo llama al entrar a la pantalla; aquí ya se puede leer la ruta (en initState no).
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      // Lee lo que mandó quien abrió esta pantalla (arguments del pushNamed).
      _series = ModalRoute.of(context)!.settings.arguments as EventSeries;
      final sorted = [..._series.editions]
        ..sort((a, b) => a.number.compareTo(b.number));
      _base = sorted.lastOrNull;

      // proposeDate → logic/cloning.dart: fecha sugerida (misma distancia que entre las dos últimas).
      final proposedDate = proposeDate(_series, DateTime.now());
      final y = proposedDate.year.toString();
      final m = proposedDate.month.toString().padLeft(2, '0');
      final d = proposedDate.day.toString().padLeft(2, '0');
      _dateController.text = '$y-$m-$d';
      if (_base != null) {
        // daysBetween → logic/dates.dart.
        _cadenceDays = daysBetween(_base!.dateTime, proposedDate);
      }

      if (_base != null) {
        _timeController.text = formatTime(_base!.dateTime);
        _placeController.text = _base!.place;
        _capacityController.text = _base!.capacity.toString();
        _quotaController.text = _base!.quota.toString();
      } else {
        _timeController.text = '18:00';
      }

      _initialized = true;
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    _placeController.dispose();
    _capacityController.dispose();
    _quotaController.dispose();
    super.dispose();
  }

  // Lo llama: un botón.
  void _save() {
    // parseDate → logic/dates.dart: texto → fecha.
    final parsedDate = parseDate(_dateController.text.trim());
    if (parsedDate == null) {
      // Cambia el estado y Flutter vuelve a ejecutar build.
      setState(() {
        _error = 'La fecha debe ser posterior a hoy';
      });
      return;
    }

    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    if (!parsedDate.isAfter(todayStart)) {
      setState(() {
        _error = 'La fecha debe ser posterior a hoy';
      });
      return;
    }

    // parseTime → logic/dates.dart: texto → hora.
    final parsedTime = parseTime(_timeController.text.trim());
    final hour = parsedTime?.hour ?? 18;
    final minute = parsedTime?.minute ?? 0;
    final eventDateTime = DateTime(
      parsedDate.year,
      parsedDate.month,
      parsedDate.day,
      hour,
      minute,
    );

    final place = _placeController.text.trim();
    if (place.isEmpty) {
      setState(() {
        _error = 'Escribe el lugar del evento';
      });
      return;
    }

    final capacity = int.tryParse(_capacityController.text.trim()) ?? 0;
    final quota = int.tryParse(_quotaController.text.trim()) ?? 0;
    if (capacity <= 0 || quota <= 0) {
      setState(() {
        _error = 'Capacidad y cupo deben ser números mayores que 0';
      });
      return;
    }

    // generateId → logic/ids.dart: UUID v4 para Supabase.
    final newId = generateId();
    Edition newEdition;
    if (_base != null) {
      // cloneEdition → logic/cloning.dart: copia campos, mensajes y tareas como heredados.
      newEdition = cloneEdition(
        _base!,
        newId,
        eventDateTime,
        place,
        capacity,
        quota,
      );
    } else {
      // firstEdition → logic/cloning.dart: edición 1 vacía.
      newEdition = firstEdition(
        _series.id,
        newId,
        eventDateTime,
        place,
        capacity,
        quota,
      );
    }

    // Cierra esta pantalla y devuelve el valor al await de quien la abrió.
    Navigator.pop(context, newEdition);
  }

  Widget _inheritedRow(IconData icon, String label, String count) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        spacing: 10,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          Expanded(child: Text(label, style: textTheme.bodyMedium)),
          Tag(text: count),
        ],
      ),
    );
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
    final number = _base == null ? 1 : _base!.number + 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(_series.name),
        actions: const [ProfileAvatar()],
      ),
      body: CenteredBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            PageHeader(
              title: 'Nueva edición',
              badge: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Tag(text: 'Edición $number'),
                  const Tag(
                    text: 'Borrador automático',
                    background: Color(0xFF8EEBD8),
                  ),
                ],
              ),
              subtitle:
                  'Configura los parámetros clave para programar la próxima sesión.',
            ),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.copy_outlined, color: AppColors.primary),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            _base == null ? 'Primera edición' : 'Duplicación inteligente',
                            style: textTheme.titleSmall,
                          ),
                          Text(
                            _base == null
                                ? 'Esta será la primera edición de la serie. Ingresa los datos iniciales.'
                                : 'Basada en la Edición ${_base!.number}. Se copian automáticamente '
                                    '${_base!.fields.length} preguntas, ${_base!.messages.length} mensajes '
                                    'y ${_base!.tasks.length} tareas.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    LabeledField(
                      label: 'Fecha de inicio (AAAA-MM-DD)',
                      trailing: _base == null
                          ? null
                          : Text(
                              'Sugerencia activa',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                      child: TextField(
                        controller: _dateController,
                        decoration: const InputDecoration(
                          hintText: '2026-12-20',
                        ),
                      ),
                    ),
                    if (_cadenceDays != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          spacing: 6,
                          children: [
                            const Icon(
                              Icons.lightbulb_outline,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            Text(
                              'Propuesta: tus ediciones van cada $_cadenceDays días',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    LabeledField(
                      label: 'Hora de inicio (HH:MM)',
                      child: TextField(
                        controller: _timeController,
                        decoration: const InputDecoration(hintText: '18:00'),
                      ),
                    ),
                    LabeledField(
                      label: 'Lugar / Ubicación',
                      child: TextField(
                        controller: _placeController,
                        decoration: const InputDecoration(
                          hintText: 'Auditorio principal',
                          suffixIcon: Icon(Icons.place_outlined),
                        ),
                      ),
                    ),
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: LabeledField(
                            label: 'Capacidad',
                            child: TextField(
                              controller: _capacityController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(suffixText: 'máx'),
                            ),
                          ),
                        ),
                        Expanded(
                          child: LabeledField(
                            label: 'Cupo',
                            child: TextField(
                              controller: _quotaController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(suffixText: 'disp'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_base != null)
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Elementos que se heredarán',
                              style: textTheme.titleSmall,
                            ),
                          ),
                          Text(
                            'Listos para usar',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                      _inheritedRow(
                        Icons.assignment_outlined,
                        'Preguntas del formulario',
                        '${_base!.fields.length} campos',
                      ),
                      _inheritedRow(
                        Icons.forward_to_inbox_outlined,
                        'Mensajes automáticos',
                        '${_base!.messages.length} envíos',
                      ),
                      _inheritedRow(
                        Icons.checklist,
                        'Tareas preconfiguradas',
                        '${_base!.tasks.length} pasos',
                      ),
                    ],
                  ),
                ),
              ),
            if (_error != null)
              Row(
                spacing: 6,
                children: [
                  const Icon(Icons.error_outline, size: 18, color: AppColors.late),
                  Expanded(
                    child: Text(
                      _error!,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.late,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            FilledButton.icon(
              // onPressed → _save de esta Screen.
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Crear edición'),
            ),
          ],
        ),
      ),
    );
  }
}
