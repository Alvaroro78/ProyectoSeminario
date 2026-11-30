import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/empty_message.dart';
import 'package:proyecto_seminario_alvaro/components/info_banner.dart';
import 'package:proyecto_seminario_alvaro/components/page_header.dart';
import 'package:proyecto_seminario_alvaro/components/series_card.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/models/event_series.dart';

/// A tab page listing an organizer's series.
class SeriesPage extends StatelessWidget {
  final String userName;
  final List<EventSeries> series;
  final Function(EventSeries) onOpen;

  const SeriesPage({
    super.key,
    required this.userName,
    required this.series,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final firstName = userName.split(' ').first;
    final countText =
        series.length == 1 ? '1 serie registrada' : '${series.length} series registradas';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          eyebrow: 'Hola, $firstName',
          title: 'Gestión de ciclos',
          subtitle: '$countText en el período activo',
          badge: const Tag(text: 'ACTIVAS'),
        ),
        const InfoBanner(
          icon: Icons.lightbulb,
          title: 'Recomendación de planificación',
          text:
              'Cada nueva edición copia formulario, mensajes y tareas de la anterior. Ábrela para ver qué ajustar.',
        ),
        if (series.isEmpty)
          const EmptyMessage(
            text: 'Todavía no tienes series. Crea la primera.',
          )
        else
          for (final s in series)
            SeriesCard(
              series: s,
              onTap: () => onOpen(s),
            ),
        const SizedBox(height: 72),
      ],
    );
  }
}
