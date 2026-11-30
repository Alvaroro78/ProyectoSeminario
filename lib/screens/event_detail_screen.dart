import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/centered_body.dart';
import 'package:proyecto_seminario_alvaro/components/profile_avatar.dart';
import 'package:proyecto_seminario_alvaro/components/registration_form.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/logic/dates.dart';
import 'package:proyecto_seminario_alvaro/logic/registrations.dart';
import 'package:proyecto_seminario_alvaro/models/nav_args.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Screen with an event's details and its registration form.
// Ruta '/events/detail'. La abre AttendeeMainScreen con EventArgs; devuelve las respuestas con pop. Spec F-11.
class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key});

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      spacing: 12,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(color: AppColors.mutedText),
              ),
              Text(value, style: textTheme.titleSmall),
            ],
          ),
        ),
      ],
    );
  }

  @override
  // Dibuja con el estado actual; se vuelve a ejecutar en cada setState.
  Widget build(BuildContext context) {
    // Lee lo que mandó quien abrió esta pantalla (arguments del pushNamed).
    final args = ModalRoute.of(context)!.settings.arguments as EventArgs;
    final series = args.series;
    final edition = args.edition;
    final user = args.user;
    final textTheme = Theme.of(context).textTheme;
    final registration = edition.registrations
        .where((r) => r.userId == user.id)
        .firstOrNull;
    // freeSpots → logic/registrations.dart: cupo − inscritos.
    final spots = freeSpots(edition);
    final spotsColor = spots > 0 ? AppColors.published : AppColors.mutedText;

    Widget action;
    if (registration != null) {
      action = Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            spacing: 10,
            children: [
              const Icon(Icons.check_circle, color: AppColors.published),
              Expanded(
                child: Text(
                  'Ya estás inscrito · ${registration.code}',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.published,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else if (spots <= 0) {
      action = const FilledButton(
        onPressed: null,
        child: Text('Sin cupos'),
      );
    } else {
      action = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 8,
            children: [
              const Icon(Icons.how_to_reg_outlined, color: AppColors.primary),
              Text('Inscríbete', style: textTheme.titleLarge),
            ],
          ),
          Text(
            'Completa tus datos para reservar tu plaza.',
            style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              spacing: 12,
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: Color(0xFFC9CEF5),
                  child: Icon(
                    Icons.verified_user_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'IDENTIDAD VERIFICADA',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      Text(user.name, style: textTheme.titleSmall),
                      Text(user.email, style: textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
          RegistrationForm(
            fields: edition.fields,
            // Cierra esta pantalla y devuelve el valor al await de quien la abrió.
            onSubmit: (answers) => Navigator.pop(context, answers),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Edición ${edition.number}'),
        actions: const [ProfileAvatar()],
      ),
      body: CenteredBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Tag(
                  text: series.name.toUpperCase(),
                  foreground: AppColors.primary,
                ),
                Tag(
                  text: spots > 0 ? '● Quedan $spots cupos' : '● Sin cupos',
                  background: spotsColor.withValues(alpha: 0.15),
                  foreground: spotsColor,
                ),
              ],
            ),
            Text(
              '${series.name} · Edición ${edition.number}',
              style: textTheme.headlineSmall,
            ),
            if (series.description.isNotEmpty)
              Text(
                series.description,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
              ),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  spacing: 14,
                  children: [
                    _infoRow(
                      context,
                      Icons.calendar_today_outlined,
                      'Fecha y horario',
                      '${formatDate(edition.dateTime)} · ${formatTime(edition.dateTime)}',
                    ),
                    _infoRow(
                      context,
                      Icons.place_outlined,
                      'Lugar',
                      edition.place,
                    ),
                    _infoRow(
                      context,
                      Icons.group_outlined,
                      'Cupos',
                      '${edition.registrations.length} de ${edition.quota} inscritos',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            action,
          ],
        ),
      ),
    );
  }
}
