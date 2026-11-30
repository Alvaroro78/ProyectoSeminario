import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/empty_message.dart';
import 'package:proyecto_seminario_alvaro/components/info_banner.dart';
import 'package:proyecto_seminario_alvaro/components/page_header.dart';
import 'package:proyecto_seminario_alvaro/components/series_card.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/models/event_series.dart';

/// A tab page listing an organizer's series.
// Pestaña 0 de OrganizerMainScreen. Sin estado: pinta la lista y avisa con onOpen / onSeed.
class SeriesPage extends StatelessWidget {
  final String userName;
  final List<EventSeries> series;
  // Avisa hacia arriba: la Screen le pasa su propia función en onOpen.
  final Function(EventSeries) onOpen;

  /// When not null, the database is empty and the demo data can be loaded.
  // Avisa hacia arriba: la Screen le pasa su propia función en onSeed.
  final Function()? onSeed;
  final bool seeding;

  const SeriesPage({
    super.key,
    required this.userName,
    required this.series,
    required this.onOpen,
    this.onSeed,
    this.seeding = false,
  });

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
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
        if (series.isEmpty) ...[
          const EmptyMessage(
            text: 'Todavía no tienes series. Crea la primera.',
          ),
          if (onSeed != null)
            OutlinedButton.icon(
              onPressed: seeding ? null : () => onSeed!(),
              icon: seeding
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.dataset_outlined),
              label: Text(
                seeding ? 'Cargando datos…' : 'Cargar datos de demostración',
              ),
            ),
        ]
        else
          for (final s in series)
            SeriesCard(
              series: s,
              // Aquí avisa a la Screen (llama la función que le pasaron).
              onTap: () => onOpen(s),
            ),
        const SizedBox(height: 72),
      ],
    );
  }
}
