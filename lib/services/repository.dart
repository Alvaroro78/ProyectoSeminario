import 'package:proyecto_seminario_alvaro/models/edition.dart';
import 'package:proyecto_seminario_alvaro/models/event_series.dart';
import 'package:proyecto_seminario_alvaro/models/registration.dart';
import 'package:proyecto_seminario_alvaro/services/mappers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Servicio de datos (spec F-15). Única puerta a las tablas. Lo usan las Screens; nunca las Pages ni los componentes.
/// Reads and writes the app data in the Supabase tables (spec F-15).
abstract final class Repository {
  static SupabaseClient get _db => Supabase.instance.client;

  /// Series with all their editions. With [organizerId], only that
  /// organizer's series; without it, every series (attendee view).
  static Future<List<EventSeries>> loadSeries({String? organizerId}) async {
    // mappers.seriesSelect: qué columnas y tablas anidadas pedir.
    var query = _db.from('series').select(seriesSelect);
    if (organizerId != null) {
      query = query.eq('organizador_id', organizerId);
    }
    final rows = await query.order('creada_en');
    // mappers.seriesFromRow: cada fila de series (con todo adentro) → EventSeries.
    return rows.map(seriesFromRow).toList();
  }

  /// True when the database has no series yet (offers the demo data).
  static Future<bool> isEmpty() async {
    final rows = await _db.from('series').select('id').limit(1);
    return rows.isEmpty;
  }

  /// Map from email to user id, used to link the demo data to real accounts.
  static Future<Map<String, String>> userIdsByEmail() async {
    final rows = await _db.from('usuarios').select('id, correo');
    return {for (final r in rows) r['correo'] as String: r['id'] as String};
  }

  static Future<void> insertSeries(EventSeries series) async {
    // mappers.seriesToRow: EventSeries → fila de series.
    await _db.from('series').insert(seriesToRow(series));
    for (final edition in series.editions) {
      await saveEdition(edition);
    }
  }

  /// Saves an edition and what hangs from it: upserts the edition, its
  /// questions, messages, tasks and registrations, deletes the questions,
  /// messages and tasks that were removed, and rewrites its decisions.
  // upsert de la edición; _sync de campos, mensajes y tareas; reescribe decisiones; upsert de inscripciones.
  static Future<void> saveEdition(Edition e) async {
    // mappers.editionToRow: Edition → fila de ediciones (draft → borrador).
    await _db.from('ediciones').upsert(editionToRow(e));

    // mappers.fieldToRow: cada RegistrationField → fila de campos.
    await _sync('campos', e.id, [for (final f in e.fields) fieldToRow(e.id, f)]);
    // mappers.messageToRow: cada EventMessage → fila de mensajes.
    await _sync('mensajes', e.id, [for (final m in e.messages) messageToRow(e.id, m)]);
    // mappers.taskToRow: cada EventTask → fila de tareas.
    await _sync('tareas', e.id, [for (final t in e.tasks) taskToRow(e.id, t)]);

    if (e.registrations.isNotEmpty) {
      await _db.from('inscripciones').upsert(
            // mappers.registrationToRow: cada Registration → fila de inscripciones.
            [for (final r in e.registrations) registrationToRow(e.id, r)],
          );
    }

    await _db.from('decisiones').delete().eq('edicion_id', e.id);
    if (e.decisions.isNotEmpty) {
      await _db.from('decisiones').insert(
            // mappers.decisionToRow: cada Decision → fila de decisiones.
            [for (final d in e.decisions) decisionToRow(e.id, d)],
          );
    }
  }

  /// Inserts new registrations with their answers.
  // Inserta inscripciones y luego sus respuestas.
  static Future<void> insertRegistrations(
    String editionId,
    List<Registration> registrations,
  ) async {
    if (registrations.isEmpty) return;
    await _db.from('inscripciones').insert(
          [for (final r in registrations) registrationToRow(editionId, r)],
        );
    final answers = [
      for (final r in registrations)
        for (final entry in r.answers.entries)
          {'inscripcion_id': r.id, 'campo_id': entry.key, 'valor': entry.value},
    ];
    if (answers.isNotEmpty) {
      await _db.from('respuestas').insert(answers);
    }
  }

  // Borra las filas de esta edición que ya no están en la lista y hace upsert de las que sí.
  static Future<void> _sync(
    String table,
    String editionId,
    List<Map<String, dynamic>> rows,
  ) async {
    final ids = rows.map((r) => r['id'] as String).toList();
    var delete = _db.from(table).delete().eq('edicion_id', editionId);
    if (ids.isNotEmpty) {
      delete = delete.not('id', 'in', '(${ids.join(',')})');
    }
    await delete;
    if (rows.isNotEmpty) {
      await _db.from(table).upsert(rows);
    }
  }
}
