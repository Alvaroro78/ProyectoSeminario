import 'package:material_ui/material_ui.dart';

/// An empty state indicator with a message.
// Componente. Lo usa: listas vacías.
class EmptyMessage extends StatelessWidget {
  final String text;

  const EmptyMessage({super.key, required this.text});

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}
