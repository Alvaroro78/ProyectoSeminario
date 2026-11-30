import 'package:proyecto_seminario_alvaro/data/mock_data.dart';
import 'package:proyecto_seminario_alvaro/logic/ids.dart';
import 'package:proyecto_seminario_alvaro/services/repository.dart';

// Carga los datos de práctica (mock_data) a Supabase una sola vez, si la base está vacía. Lo llama OrganizerMainScreen._seed.
/// Loads the example series of the prototype into Supabase (spec F-15, point 6).
///
/// The example ids ('seriesA', 'edA1', 'fA1'…) become UUIDs, and people are
/// linked by email to the demo accounts of supabase/03_cuentas_demo.sql.
/// Returns how many series were inserted.
// Cambia los ids de práctica por UUID y enlaza a las personas por correo con las cuentas demo.
Future<int> seedDemoData() async {
  final emailOf = {for (final u in buildMockUsers()) u.id: u.email};
  final idByEmail = await Repository.userIdsByEmail();
  String userId(String mockId) {
    final id = idByEmail[emailOf[mockId]];
    if (id == null) {
      throw StateError('Falta la cuenta demo de ${emailOf[mockId] ?? mockId}');
    }
    return id;
  }

  final allSeries = buildMockSeries(DateTime.now());
  for (final series in allSeries) {
    final seriesId = generateId();
    final editionIds = {for (final e in series.editions) e.id: generateId()};
    final editions = [...series.editions]
      ..sort((a, b) => a.number.compareTo(b.number));

    await Repository.insertSeries(series.copyWith(
      id: seriesId,
      organizerId: userId(series.organizerId),
      editions: const [],
    ));

    for (final edition in editions) {
      final editionId = editionIds[edition.id]!;
      final fieldIds = {for (final f in edition.fields) f.id: generateId()};

      final converted = edition.copyWith(
        id: editionId,
        seriesId: seriesId,
        sourceEditionId: edition.sourceEditionId == null
            ? null
            : editionIds[edition.sourceEditionId],
        fields: [
          for (final f in edition.fields) f.copyWith(id: fieldIds[f.id]),
        ],
        messages: [
          for (final m in edition.messages) m.copyWith(id: generateId()),
        ],
        tasks: [
          for (final t in edition.tasks) t.copyWith(id: generateId()),
        ],
        registrations: const [],
      );
      await Repository.saveEdition(converted);

      await Repository.insertRegistrations(editionId, [
        for (final r in edition.registrations)
          r.copyWith(
            id: generateId(),
            userId: userId(r.userId),
            answers: {
              for (final a in r.answers.entries)
                if (fieldIds[a.key] != null) fieldIds[a.key]!: a.value,
            },
          ),
      ]);
    }
  }
  return allSeries.length;
}
