import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// Message shown when data could not be loaded, with a retry button.
// Componente. Lo usa: OrganizerMainScreen y AttendeeMainScreen.
class LoadError extends StatelessWidget {
  final String message;
  // Avisa hacia arriba: la Screen le pasa su propia función en onRetry.
  final Function() onRetry;

  const LoadError({super.key, required this.message, required this.onRetry});

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 40, color: AppColors.mutedText),
            Text(message, textAlign: TextAlign.center),
            FilledButton.icon(
              // Aquí avisa a la Screen (llama la función que le pasaron).
              onPressed: () => onRetry(),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
