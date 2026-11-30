import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/logic/dates.dart';
import 'package:proyecto_seminario_alvaro/models/edition.dart';
import 'package:proyecto_seminario_alvaro/models/event_series.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A card displaying a published event for attendees with an action on tap.
// Componente. Lo usa: EventsPage.
class EventCard extends StatelessWidget {
  final EventSeries series;
  final Edition edition;
  final String spotsText;
  // Avisa hacia arriba: la Screen le pasa su propia función en onTap.
  final Function() onTap;

  const EventCard({
    super.key,
    required this.series,
    required this.edition,
    required this.spotsText,
    required this.onTap,
  });

  Color _spotsColor() {
    if (spotsText.startsWith('Quedan')) return AppColors.published;
    if (spotsText.startsWith('Ya')) return AppColors.primary;
    return AppColors.mutedText;
  }

  Widget _infoRow(BuildContext context, IconData icon, String text) {
    return Row(
      spacing: 10,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final spotsColor = _spotsColor();
    final open = spotsText.startsWith('Quedan');
    final registered = spotsText.startsWith('Ya');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'EDICIÓN ${edition.number}',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Tag(
                  text: '● $spotsText',
                  background: spotsColor.withValues(alpha: 0.15),
                  foreground: spotsColor,
                ),
              ],
            ),
            Text(
              '${series.name} · Edición ${edition.number}',
              style: textTheme.titleMedium,
            ),
            if (series.description.isNotEmpty)
              Text(
                series.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
              ),
            _infoRow(
              context,
              Icons.calendar_today_outlined,
              '${formatDate(edition.dateTime)} · ${formatTime(edition.dateTime)}',
            ),
            _infoRow(context, Icons.place_outlined, edition.place),
            const SizedBox(height: 4),
            if (open)
              FilledButton.icon(
                // Aquí avisa a la Screen (llama la función que le pasaron).
                onPressed: () => onTap(),
                icon: const Icon(Icons.assignment_turned_in_outlined),
                label: const Text('Inscribirme'),
              )
            else
              FilledButton.icon(
                onPressed: () => onTap(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primarySoft,
                  foregroundColor: AppColors.text,
                ),
                icon: Icon(registered ? Icons.visibility_outlined : Icons.hourglass_empty),
                label: Text(registered ? 'Ver mi inscripción' : 'Ver detalle'),
              ),
          ],
        ),
      ),
    );
  }
}
