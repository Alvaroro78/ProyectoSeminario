import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/centered_body.dart';
import 'package:proyecto_seminario_alvaro/components/edition_card.dart';
import 'package:proyecto_seminario_alvaro/components/empty_message.dart';
import 'package:proyecto_seminario_alvaro/components/profile_avatar.dart';
import 'package:proyecto_seminario_alvaro/logic/savings.dart';
import 'package:proyecto_seminario_alvaro/models/edition.dart';
import 'package:proyecto_seminario_alvaro/models/event_series.dart';
import 'package:proyecto_seminario_alvaro/models/nav_args.dart';
import 'package:proyecto_seminario_alvaro/services/auth_service.dart';
import 'package:proyecto_seminario_alvaro/services/repository.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// The screen displaying a series and its editions from newest to oldest.
class SeriesScreen extends StatefulWidget {
  const SeriesScreen({super.key});

  @override
  State<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends State<SeriesScreen> {
  late EventSeries _series;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _series = ModalRoute.of(context)!.settings.arguments as EventSeries;
      _initialized = true;
    }
  }

  Future<void> _newEdition() async {
    final created = await Navigator.pushNamed(
      context,
      '/editions/new',
      arguments: _series,
    );

    if (created is Edition && mounted) {
      setState(() {
        _series = _series.copyWith(
          editions: [..._series.editions, created],
        );
      });
      try {
        await Repository.saveEdition(created);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se guardó: ${friendlyError(e)}')),
        );
      }
    }
  }

  Future<void> _openEdition(Edition edition) async {
    final updated = await Navigator.pushNamed(
      context,
      '/editions',
      arguments: EditionArgs(series: _series, edition: edition),
    );

    if (updated is Edition && mounted) {
      setState(() {
        final index = _series.editions.indexWhere((e) => e.id == updated.id);
        if (index >= 0) {
          final list = [..._series.editions];
          list[index] = updated;
          _series = _series.copyWith(editions: list);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final sortedEditions = [..._series.editions]
      ..sort((a, b) => b.number.compareTo(a.number));

    return Scaffold(
      appBar: AppBar(
        title: Text(_series.name),
        leading: BackButton(
          onPressed: () => Navigator.pop(context, _series),
        ),
        actions: const [ProfileAvatar()],
      ),
      body: CenteredBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_series.description.isNotEmpty) ...[
              Text(
                _series.description,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.mutedText,
                    ),
              ),
              const SizedBox(height: 16),
            ],
            FilledButton(
              onPressed: _newEdition,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Icon(Icons.add),
                  Text('Nueva edición'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (sortedEditions.isEmpty)
              const EmptyMessage(
                text: 'Esta serie no tiene ediciones. Crea la primera.',
              )
            else
              for (final ed in sortedEditions)
                EditionCard(
                  edition: ed,
                  reusedPercent: reusedPercent(ed),
                  onTap: () => _openEdition(ed),
                ),
          ],
        ),
      ),
    );
  }
}
