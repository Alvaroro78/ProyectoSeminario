import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/models/recommendation.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A card presenting a data-backed recommendation with accept and discard actions.
// Componente. Lo usa: EditionScreen.
class RecommendationCard extends StatelessWidget {
  final Recommendation recommendation;
  // Avisa hacia arriba: la Screen le pasa su propia función en onAccept.
  final Function() onAccept;
  // Avisa hacia arriba: la Screen le pasa su propia función en onDiscard.
  final Function() onDiscard;

  const RecommendationCard({
    super.key,
    required this.recommendation,
    required this.onAccept,
    required this.onDiscard,
  });

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.recommendationBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.recommendationBorder),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lightbulb_outline,
                color: Color(0xFFE09A12),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  recommendation.title,
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.text,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Text(
              recommendation.evidence,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.recommendationText,
              ),
            ),
          ),
          if (recommendation.people.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final person in recommendation.people)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person_outline,
                            size: 14,
                            color: AppColors.recommendationTitle,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(person, style: textTheme.bodySmall),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(color: AppColors.recommendationBorder),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                // Aquí avisa a la Screen (llama la función que le pasaron).
                onPressed: () => onDiscard(),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.recommendationText,
                ),
                child: const Text('Descartar'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => onAccept(),
                child: const Text('Aceptar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
