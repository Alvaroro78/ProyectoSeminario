import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/status_chip.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A summary banner showing the key metrics and status of an edition.
class EditionSummary extends StatelessWidget {
  final int inscritos;
  final int cupo;
  final int capacidad;
  final int reusedPercent;
  final String estado;

  const EditionSummary({
    super.key,
    required this.inscritos,
    required this.cupo,
    required this.capacidad,
    required this.reusedPercent,
    required this.estado,
  });

  Widget _metric(TextTheme textTheme, String value, String label, Color color) {
    return Expanded(
      child: Column(
        spacing: 4,
        children: [
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(color: color),
          ),
          Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.text,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _separator() {
    return Container(width: 1, height: 44, color: AppColors.border);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          spacing: 16,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Resumen de la edición', style: textTheme.titleSmall),
                StatusChip(status: estado),
              ],
            ),
            Row(
              children: [
                _metric(textTheme, '$inscritos / $cupo', 'Inscritos', AppColors.primary),
                _separator(),
                _metric(textTheme, '$capacidad', 'Capacidad máx.', AppColors.text),
                _separator(),
                _metric(textTheme, '$reusedPercent%', 'Reutilizado', AppColors.published),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
