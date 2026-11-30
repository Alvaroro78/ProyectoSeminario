import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A chip displaying the status of an edition (draft, published, or closed).
// Componente. Lo usa: SeriesCard, EditionCard, EditionScreen.
class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  Color _color() {
    switch (status) {
      case 'published':
        return AppColors.published;
      case 'closed':
        return AppColors.closed;
      case 'draft':
      default:
        return AppColors.draft;
    }
  }

  String _label() {
    switch (status) {
      case 'published':
        return 'Publicada';
      case 'closed':
        return 'Cerrada';
      case 'draft':
      default:
        return 'Borrador';
    }
  }

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final color = _color();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
            ),
      ),
    );
  }
}
