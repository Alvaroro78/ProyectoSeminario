import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/centered_body.dart';
import 'package:proyecto_seminario_alvaro/components/edition_summary.dart';
import 'package:proyecto_seminario_alvaro/components/invitation_box.dart';
import 'package:proyecto_seminario_alvaro/components/page_header.dart';
import 'package:proyecto_seminario_alvaro/components/profile_avatar.dart';
import 'package:proyecto_seminario_alvaro/components/recommendation_card.dart';
import 'package:proyecto_seminario_alvaro/components/section_button.dart';
import 'package:proyecto_seminario_alvaro/components/status_chip.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/logic/cloning.dart';
import 'package:proyecto_seminario_alvaro/logic/dates.dart';
import 'package:proyecto_seminario_alvaro/logic/messages.dart';
import 'package:proyecto_seminario_alvaro/logic/recommendations.dart';
import 'package:proyecto_seminario_alvaro/logic/registrations.dart';
import 'package:proyecto_seminario_alvaro/logic/savings.dart';
import 'package:proyecto_seminario_alvaro/logic/tasks.dart';
import 'package:proyecto_seminario_alvaro/logic/templates.dart';
import 'package:proyecto_seminario_alvaro/models/edition.dart';
import 'package:proyecto_seminario_alvaro/models/event_series.dart';
import 'package:proyecto_seminario_alvaro/models/nav_args.dart';
import 'package:proyecto_seminario_alvaro/models/recommendation.dart';
import 'package:proyecto_seminario_alvaro/services/auth_service.dart';
import 'package:proyecto_seminario_alvaro/services/repository.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// The screen managing an edition with recommendations, lifecycle, and section buttons.
// Ruta '/editions'. La abre SeriesScreen._openEdition con EditionArgs. Specs F-07, F-08, F-09.
class EditionScreen extends StatefulWidget {
  const EditionScreen({super.key});

  @override
  State<EditionScreen> createState() => _EditionScreenState();
}

class _EditionScreenState extends State<EditionScreen> {
  late EventSeries _series;
  late Edition _edition;
  bool _initialized = false;
  String? _shownInvitation;
  List<String>? _shownEmails;
  String? _error;

  @override
  // Flutter lo llama al entrar a la pantalla; aquí ya se puede leer la ruta (en initState no).
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      // Lee lo que mandó quien abrió esta pantalla (arguments del pushNamed).
      final args = ModalRoute.of(context)!.settings.arguments as EditionArgs;
      _series = args.series;
      _edition = args.edition;
      _initialized = true;
    }
  }

  // Lo llama: un botón.
  void _publish() {
    // canPublish → logic/cloning.dart: solo con fecha futura.
    if (!canPublish(_edition, DateTime.now())) {
      // Cambia el estado y Flutter vuelve a ejecutar build.
      setState(() {
        _error = 'Para publicar, la fecha debe ser posterior a hoy';
      });
      return;
    }

    setState(() {
      _edition = _edition.copyWith(status: 'published');
      _error = null;
    });
    // Guarda en Supabase: Repository.saveEdition (abajo, en _persist).
    _persist(_edition);
  }

  // Lo llama: un botón.
  void _close() {
    setState(() {
      _edition = _edition.copyWith(status: 'closed');
      _error = null;
    });
    _persist(_edition);
  }

  // Lo llama: RecommendationCard.onAccept.
  void _acceptRecommendation(Recommendation rec) {
    if (rec.rule == 'R4') {
      final inv = _edition.messages
          .where((m) => m.type == 'invitation')
          .firstOrNull;
      if (inv != null) {
        // messageValues → logic/templates.dart: valores de las variables.
        final values = messageValues(_series, _edition);
        // fillTemplate → logic/templates.dart: reemplaza {nombre}, {fecha}….
        _shownInvitation = fillTemplate(inv.body, values);
      } else {
        _shownInvitation =
            'Esta edición no tiene mensaje de invitación. Agrégalo en Mensajes.';
      }
      _shownEmails = rec.people.map((p) => p.split(' · ').last).toList();
    }

    setState(() {
      // acceptRecommendation → logic/recommendations.dart: aplica el cambio + Decision aceptada.
      _edition = acceptRecommendation(_edition, rec, DateTime.now());
    });
    _persist(_edition);
  }

  // Lo llama: RecommendationCard.onDiscard.
  void _discardRecommendation(Recommendation rec) {
    setState(() {
      // discardRecommendation → logic/recommendations.dart: solo Decision descartada.
      _edition = discardRecommendation(_edition, rec, DateTime.now());
    });
    _persist(_edition);
  }

  // Lo llama: InvitationBox.onClose.
  void _hideInvitation() {
    setState(() {
      _shownInvitation = null;
      _shownEmails = null;
    });
  }

  // Lo llama: SectionButton.onTap.
  Future<void> _openSection(String route) async {
    // Abre ? ('?') encima; el await espera lo que devuelva con pop.
    final updated = await Navigator.pushNamed(
      context,
      route,
      arguments: EditionArgs(series: _series, edition: _edition),
    );

    if (updated is Edition && mounted) {
      setState(() {
        _edition = updated;
      });
    }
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
    // historyFor → logic/recommendations.dart: hasta 3 ediciones cerradas anteriores.
    final history = historyFor(_series, _edition);
    final recs = _edition.status == 'closed'
        ? <Recommendation>[]
        // buildRecommendations → logic/recommendations.dart: reglas R1…R5.
        : buildRecommendations(_series, _edition);

    return Scaffold(
      appBar: AppBar(
        title: Text('Edición ${_edition.number}'),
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
              title: 'Edición ${_edition.number} · ${formatDate(_edition.dateTime)}',
              badge: StatusChip(status: _edition.status),
              subtitle: _series.name,
            ),
            EditionSummary(
              inscritos: _edition.registrations.length,
              cupo: _edition.quota,
              capacidad: _edition.capacity,
              // reusedPercent → logic/savings.dart: heredados ÷ total × 100.
              reusedPercent: reusedPercent(_edition),
            ),
            const SizedBox(height: 24),
            if (_shownInvitation != null) ...[
              InvitationBox(
                text: _shownInvitation!,
                emails: _shownEmails ?? [],
                // onClose → _hideInvitation de esta Screen.
                onClose: _hideInvitation,
              ),
              const SizedBox(height: 16),
            ],
            if (_edition.status != 'closed') ...[
              Row(
                spacing: 8,
                children: [
                  Text('Recomendaciones', style: textTheme.titleMedium),
                  if (recs.isNotEmpty)
                    Tag(
                      text: recs.length == 1 ? '1 activa' : '${recs.length} activas',
                      background: AppColors.recommendationBorder,
                    ),
                  const Spacer(),
                  const Icon(Icons.lightbulb_outline, size: 20, color: AppColors.mutedText),
                ],
              ),
              const SizedBox(height: 12),
              if (history.length < 2)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Se necesitan 2 ediciones cerradas para recomendar. Esta serie tiene ${history.length}.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                  ),
                )
              else if (recs.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Sin recomendaciones: esta edición ya recoge lo aprendido.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                  ),
                )
              else
                for (final r in recs)
                  RecommendationCard(
                    recommendation: r,
                    // Cuando el componente llama onAccept, corre _acceptRecommendation de esta Screen.
                    onAccept: () => _acceptRecommendation(r),
                    // Cuando el componente llama onDiscard, corre _discardRecommendation de esta Screen.
                    onDiscard: () => _discardRecommendation(r),
                  ),
              const SizedBox(height: 20),
            ],
            Text('Gestión operativa', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            SectionButton(
              icon: Icons.description_outlined,
              title: 'Formulario',
              detail: '${_edition.fields.length} preguntas',
              // Cuando el componente llama onTap, corre _openSection de esta Screen.
              onTap: () => _openSection('/editions/form'),
            ),
            SectionButton(
              icon: Icons.mail_outline,
              title: 'Mensajes',
              detail:
                  // sentCount → logic/messages.dart: cuántos enviados.
                  '${sentCount(_edition)} de ${_edition.messages.length} enviados',
              // Cuando el componente llama onTap, corre _openSection de esta Screen.
              onTap: () => _openSection('/editions/messages'),
            ),
            SectionButton(
              icon: Icons.checklist_outlined,
              title: 'Tareas',
              // tasksSummary → logic/tasks.dart: «2 de 7 hechas · 1 atrasada».
              detail: tasksSummary(_edition, today),
              // Cuando el componente llama onTap, corre _openSection de esta Screen.
              onTap: () => _openSection('/editions/tasks'),
            ),
            SectionButton(
              icon: Icons.how_to_reg_outlined,
              title: 'Asistencia',
              detail:
                  // attendedCount → logic/registrations.dart: cuántos asistieron.
                  '${attendedCount(_edition)} de ${_edition.registrations.length} asistieron',
              // Cuando el componente llama onTap, corre _openSection de esta Screen.
              onTap: () => _openSection('/editions/attendance'),
            ),
            const SizedBox(height: 24),
            if (_edition.status == 'draft') ...[
              FilledButton.icon(
                // onPressed → _publish de esta Screen.
                onPressed: _publish,
                icon: const Icon(Icons.publish),
                label: const Text('Publicar edición'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
            ] else if (_edition.status == 'published') ...[
              FilledButton.icon(
                // onPressed → _close de esta Screen.
                onPressed: _close,
                icon: const Icon(Icons.lock_outline),
                label: const Text('Cerrar edición'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primarySoft,
                  foregroundColor: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Finaliza la captación y archiva las respuestas operativas.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
              ),
              const SizedBox(height: 16),
            ] else ...[
              Text(
                'Edición cerrada: solo lectura. Cuenta como historial para las recomendaciones.',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}
