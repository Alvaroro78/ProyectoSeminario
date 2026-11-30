import 'package:proyecto_seminario_alvaro/models/app_user.dart';
import 'package:proyecto_seminario_alvaro/models/decision.dart';
import 'package:proyecto_seminario_alvaro/models/edition.dart';
import 'package:proyecto_seminario_alvaro/models/event_message.dart';
import 'package:proyecto_seminario_alvaro/models/event_series.dart';
import 'package:proyecto_seminario_alvaro/models/event_task.dart';
import 'package:proyecto_seminario_alvaro/models/registration.dart';
import 'package:proyecto_seminario_alvaro/models/registration_field.dart';

// The database stores values in Spanish (see supabase/schema.sql);
// the app keeps the English values used by lib/logic.

// Traductor: fila de Supabase (español) ⇄ modelo de Dart (inglés). Solo lo usan los servicios.
const _roles = {'organizer': 'organizador', 'attendee': 'invitado'};
const _statuses = {'draft': 'borrador', 'published': 'publicada', 'closed': 'cerrada'};
const _fieldTypes = {'text': 'texto', 'number': 'numero', 'yesNo': 'si_no'};
const _messageTypes = {
  'invitation': 'invitacion',
  'reminder': 'recordatorio',
  'thanks': 'agradecimiento',
  'other': 'otro',
};

String _toDb(Map<String, String> map, String value, String fallback) =>
    map[value] ?? fallback;

String _fromDb(Map<String, String> map, String value, String fallback) =>
    map.entries.where((e) => e.value == value).firstOrNull?.key ?? fallback;

// Lo usa: AuthService.signUp.
String roleToDb(String role) => _toDb(_roles, role, 'invitado');

String _date(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime _parse(Object value) => DateTime.parse(value as String).toLocal();

// Lo usa: AuthService._loadProfile.
AppUser userFromRow(Map<String, dynamic> row) {
  return AppUser(
    id: row['id'] as String,
    name: row['nombre'] as String,
    email: row['correo'] as String,
    role: _fromDb(_roles, row['rol'] as String, 'attendee'),
    photoUrl: row['foto_url'] as String?,
  );
}

/// Columns embedded in one query to load series with everything below them.
// Lo usa: Repository.loadSeries (una sola petición con todo anidado).
const seriesSelect = '*, ediciones(*, campos(*), mensajes(*), tareas(*), '
    'decisiones(*), inscripciones(*, usuarios(nombre, correo), respuestas(*)))';

// Lo usa: Repository.loadSeries.
EventSeries seriesFromRow(Map<String, dynamic> row) {
  final editions = (row['ediciones'] as List? ?? [])
      .map((e) => editionFromRow(e as Map<String, dynamic>))
      .toList()
    ..sort((a, b) => a.number.compareTo(b.number));
  return EventSeries(
    id: row['id'] as String,
    organizerId: row['organizador_id'] as String,
    name: row['nombre'] as String,
    description: (row['descripcion'] as String?) ?? '',
    editions: editions,
  );
}

// Lo usa: seriesFromRow (una por cada edición anidada).
Edition editionFromRow(Map<String, dynamic> row) {
  List<Map<String, dynamic>> list(String key) =>
      (row[key] as List? ?? []).cast<Map<String, dynamic>>();

  return Edition(
    id: row['id'] as String,
    seriesId: row['serie_id'] as String,
    sourceEditionId: row['edicion_origen_id'] as String?,
    number: row['numero'] as int,
    dateTime: _parse(row['fecha_hora']),
    place: row['lugar'] as String,
    capacity: row['capacidad'] as int,
    quota: row['cupo'] as int,
    status: _fromDb(_statuses, row['estado'] as String, 'draft'),
    fields: list('campos')
        .map((f) => RegistrationField(
              id: f['id'] as String,
              label: f['etiqueta'] as String,
              type: _fromDb(_fieldTypes, f['tipo'] as String, 'text'),
              isRequired: f['obligatorio'] as bool,
              order: f['orden'] as int,
              inherited: f['heredado'] as bool,
            ))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order)),
    messages: list('mensajes')
        .map((m) => EventMessage(
              id: m['id'] as String,
              type: _fromDb(_messageTypes, m['tipo'] as String, 'other'),
              subject: m['asunto'] as String,
              body: m['cuerpo'] as String,
              offsetDays: m['dias_offset'] as int,
              sent: m['enviado'] as bool,
              inherited: m['heredado'] as bool,
            ))
        .toList(),
    tasks: list('tareas')
        .map((t) => EventTask(
              id: t['id'] as String,
              title: t['titulo'] as String,
              owner: t['responsable'] as String,
              offsetDays: t['dias_offset'] as int,
              doneAt: t['completada_en'] == null
                  ? null
                  : DateTime.parse(t['completada_en'] as String),
              inherited: t['heredada'] as bool,
            ))
        .toList(),
    registrations: list('inscripciones').map((r) {
      final user = r['usuarios'] as Map<String, dynamic>?;
      return Registration(
        id: r['id'] as String,
        userId: r['usuario_id'] as String,
        userName: (user?['nombre'] as String?) ?? '',
        userEmail: (user?['correo'] as String?) ?? '',
        code: r['codigo'] as String,
        registeredAt: _parse(r['inscrita_en']),
        attended: r['asistio'] as bool,
        answers: {
          for (final a in (r['respuestas'] as List? ?? []).cast<Map<String, dynamic>>())
            a['campo_id'] as String: a['valor'] as String,
        },
      );
    }).toList(),
    decisions: list('decisiones')
        .map((d) => Decision(
              rule: d['regla'] as String,
              reference: (d['referencia'] as String?) ?? '',
              accepted: d['aceptada'] as bool,
              decidedAt: _parse(d['decidida_en']),
            ))
        .toList(),
  );
}

// Lo usa: Repository.insertSeries.
Map<String, dynamic> seriesToRow(EventSeries s) => {
      'id': s.id,
      'organizador_id': s.organizerId,
      'nombre': s.name,
      'descripcion': s.description,
    };

// Lo usa: Repository.saveEdition.
Map<String, dynamic> editionToRow(Edition e) => {
      'id': e.id,
      'serie_id': e.seriesId,
      'edicion_origen_id': e.sourceEditionId,
      'numero': e.number,
      'fecha_hora': e.dateTime.toUtc().toIso8601String(),
      'lugar': e.place,
      'capacidad': e.capacity,
      'cupo': e.quota,
      'estado': _toDb(_statuses, e.status, 'borrador'),
    };

// Lo usa: Repository.saveEdition.
Map<String, dynamic> fieldToRow(String editionId, RegistrationField f) => {
      'id': f.id,
      'edicion_id': editionId,
      'etiqueta': f.label,
      'tipo': _toDb(_fieldTypes, f.type, 'texto'),
      'obligatorio': f.isRequired,
      'orden': f.order,
      'heredado': f.inherited,
    };

// Lo usa: Repository.saveEdition.
Map<String, dynamic> messageToRow(String editionId, EventMessage m) => {
      'id': m.id,
      'edicion_id': editionId,
      'tipo': _toDb(_messageTypes, m.type, 'otro'),
      'asunto': m.subject,
      'cuerpo': m.body,
      'dias_offset': m.offsetDays,
      'enviado': m.sent,
      'heredado': m.inherited,
    };

// Lo usa: Repository.saveEdition.
Map<String, dynamic> taskToRow(String editionId, EventTask t) => {
      'id': t.id,
      'edicion_id': editionId,
      'titulo': t.title,
      'responsable': t.owner,
      'dias_offset': t.offsetDays,
      'completada_en': t.doneAt == null ? null : _date(t.doneAt!),
      'heredada': t.inherited,
    };

// Lo usa: Repository.saveEdition e insertRegistrations.
Map<String, dynamic> registrationToRow(String editionId, Registration r) => {
      'id': r.id,
      'edicion_id': editionId,
      'usuario_id': r.userId,
      'codigo': r.code,
      'inscrita_en': r.registeredAt.toUtc().toIso8601String(),
      'asistio': r.attended,
    };

// Lo usa: Repository.saveEdition.
Map<String, dynamic> decisionToRow(String editionId, Decision d) => {
      'edicion_id': editionId,
      'regla': d.rule,
      'referencia': d.reference,
      'aceptada': d.accepted,
      'decidida_en': d.decidedAt.toUtc().toIso8601String(),
    };
