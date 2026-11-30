import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/status_chip.dart';
import 'package:proyecto_seminario_alvaro/logic/dates.dart';
import 'package:proyecto_seminario_alvaro/models/edition.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A card displaying an edition summary in the series view.
class EditionCard extends StatelessWidget {
  final Edition edition;
  final int reusedPercent;
  final Function() onTap;

  const EditionCard({
    super.key,
    required this.edition,
    required this.reusedPercent,
    required this.onTap,
  });

  Widget _pill(BuildContext context, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => onTap(),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Edición ${edition.number}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  StatusChip(status: edition.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${formatDate(edition.dateTime)} · ${formatTime(edition.dateTime)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _pill(
                    context,
                    Icons.group_outlined,
                    '${edition.registrations.length} / ${edition.quota} inscritos',
                  ),
                  _pill(context, Icons.sync, '$reusedPercent% reutilizado'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
