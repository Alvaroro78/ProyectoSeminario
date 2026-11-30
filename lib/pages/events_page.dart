import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/empty_message.dart';
import 'package:proyecto_seminario_alvaro/components/event_card.dart';
import 'package:proyecto_seminario_alvaro/components/info_banner.dart';
import 'package:proyecto_seminario_alvaro/components/page_header.dart';
import 'package:proyecto_seminario_alvaro/logic/registrations.dart';
import 'package:proyecto_seminario_alvaro/models/edition.dart';
import 'package:proyecto_seminario_alvaro/models/event_series.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A tab page listing published events open for registration.
// Pestaña 0 de AttendeeMainScreen. Sin estado: muestra ediciones publicadas futuras y avisa con onOpen.
class EventsPage extends StatelessWidget {
  final String userName;
  final List<EventSeries> series;
  final String userId;
  // Avisa hacia arriba: la Screen le pasa su propia función en onOpen.
  final Function(EventSeries, Edition) onOpen;

  const EventsPage({
    super.key,
    required this.userName,
    required this.series,
    required this.userId,
    required this.onOpen,
  });

  String _spotsText(Edition edition) {
    // isRegistered → logic/registrations.dart: ¿ya está inscrito?.
    if (isRegistered(edition, userId)) return 'Ya estás inscrito';
    // freeSpots → logic/registrations.dart: cupo − inscritos.
    final spots = freeSpots(edition);
    if (spots <= 0) return 'Sin cupos';
    return 'Quedan $spots cupos';
  }

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final todayDay = DateTime(now.year, now.month, now.day);

    final items = <(EventSeries, Edition)>[];
    for (final s in series) {
      for (final e in s.editions) {
        if (e.status != 'published') continue;
        final eventDay =
            DateTime(e.dateTime.year, e.dateTime.month, e.dateTime.day);
        if (!eventDay.isAfter(todayDay)) continue;
        items.add((s, e));
      }
    }

    items.sort((a, b) => a.$2.dateTime.compareTo(b.$2.dateTime));

    final firstName = userName.split(' ').first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          eyebrow: 'Comunidad universitaria',
          eyebrowIcon: Icons.verified_user_outlined,
          title: 'Hola, $firstName',
          subtitle: 'Explora los próximos eventos disponibles para tu inscripción.',
        ),
        const InfoBanner(
          icon: Icons.info_outline,
          title: 'Acreditación con código',
          text: 'El ingreso se valida con el código de tu inscripción en la puerta del evento.',
        ),
        Row(
          children: [
            Expanded(
              child: Text('Eventos destacados', style: textTheme.titleMedium),
            ),
            Text(
              items.length == 1 ? '1 abierto' : '${items.length} abiertos',
              style: textTheme.labelMedium?.copyWith(color: AppColors.mutedText),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          const EmptyMessage(text: 'No hay eventos abiertos por ahora.')
        else
          for (final item in items)
            EventCard(
              series: item.$1,
              edition: item.$2,
              spotsText: _spotsText(item.$2),
              onTap: () => onOpen(item.$1, item.$2),
            ),
      ],
    );
  }
}
