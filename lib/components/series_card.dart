import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/status_chip.dart';
import 'package:proyecto_seminario_alvaro/logic/dates.dart';
import 'package:proyecto_seminario_alvaro/models/event_series.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A card displaying a series summary with an action on tap.
// Componente. Lo usa: SeriesPage.
class SeriesCard extends StatelessWidget {
  final EventSeries series;
  // Avisa hacia arriba: la Screen le pasa su propia función en onTap.
  final Function() onTap;

  const SeriesCard({
    super.key,
    required this.series,
    required this.onTap,
  });

  String _nextEditionText(DateTime today) {
    final todayStart = DateTime(today.year, today.month, today.day);
    final upcoming = series.editions.where((e) {
      if (e.status != 'draft' && e.status != 'published') return false;
      final eDay = DateTime(e.dateTime.year, e.dateTime.month, e.dateTime.day);
      return !eDay.isBefore(todayStart);
    }).toList();

    if (upcoming.isEmpty) return 'Sin próximas ediciones';
    upcoming.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return 'Próxima: ${formatDate(upcoming.first.dateTime)}';
  }

  String _latestStatus() {
    if (series.editions.isEmpty) return 'draft';
    final sorted = [...series.editions]
      ..sort((a, b) => a.number.compareTo(b.number));
    return sorted.last.status;
  }

  double _progress() {
    if (series.editions.isEmpty) return 0;
    final closed = series.editions.where((e) => e.status == 'closed').length;
    return closed / series.editions.length;
  }

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final count = series.editions.length;
    final countText = count == 1 ? '1 edición' : '$count ediciones';
    final nextText = _nextEditionText(DateTime.now());
    final recurring = count > 1;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        // Aquí avisa a la Screen (llama la función que le pasaron).
        onTap: () => onTap(),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Row(
                children: [
                  Icon(
                    recurring ? Icons.sync : Icons.schedule,
                    size: 16,
                    color: recurring ? AppColors.primary : AppColors.mutedText,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      recurring ? 'SERIE RECURRENTE' : 'SERIE NUEVA',
                      style: textTheme.labelSmall?.copyWith(
                        color: recurring ? AppColors.primary : AppColors.mutedText,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  StatusChip(status: _latestStatus()),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(series.name, style: textTheme.titleLarge),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.text),
                ],
              ),
              Row(
                spacing: 6,
                children: [
                  const Icon(Icons.layers_outlined, size: 16, color: AppColors.mutedText),
                  Text(
                    countText,
                    style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                  ),
                  Text('·', style: textTheme.bodySmall),
                  const Icon(Icons.event_available, size: 16, color: AppColors.mutedText),
                  Flexible(
                    child: Text(
                      nextText,
                      style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                    ),
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _progress(),
                  minHeight: 6,
                  color: AppColors.primary,
                  backgroundColor: AppColors.primarySoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
