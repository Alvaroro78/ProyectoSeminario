import 'package:proyecto_seminario_alvaro/models/decision.dart';
import 'package:proyecto_seminario_alvaro/models/event_message.dart';
import 'package:proyecto_seminario_alvaro/models/event_task.dart';
import 'package:proyecto_seminario_alvaro/models/registration.dart';
import 'package:proyecto_seminario_alvaro/models/registration_field.dart';

// Modelo inmutable (models/). Se cambia con copyWith, que devuelve una copia. mappers.dart lo arma desde su tabla.
/// One occurrence of a recurring event series.
class Edition {
  final String id;  // id
  final String seriesId;  // serie_id
  final String? sourceEditionId;  // edicion_origen_id
  final int number;  // numero
  final DateTime dateTime;  // fecha_hora
  final String place;  // lugar
  final int capacity;  // capacidad
  final int quota;  // cupo
  final String status;  // estado (draft/published/closed ⇄ borrador/publicada/cerrada)
  final List<RegistrationField> fields;  // filas de campos
  final List<EventMessage> messages;  // filas de mensajes
  final List<EventTask> tasks;  // filas de tareas
  final List<Registration> registrations;  // filas de inscripciones
  final List<Decision> decisions;  // filas de decisiones

  const Edition({
    required this.id,
    required this.seriesId,
    this.sourceEditionId,
    required this.number,
    required this.dateTime,
    required this.place,
    required this.capacity,
    required this.quota,
    required this.status,
    required this.fields,
    required this.messages,
    required this.tasks,
    required this.registrations,
    required this.decisions,
  });

  // Devuelve una copia con solo lo que pases cambiado (el original no se toca).
  Edition copyWith({
    String? id,
    String? seriesId,
    String? sourceEditionId,
    bool clearSourceEditionId = false,
    int? number,
    DateTime? dateTime,
    String? place,
    int? capacity,
    int? quota,
    String? status,
    List<RegistrationField>? fields,
    List<EventMessage>? messages,
    List<EventTask>? tasks,
    List<Registration>? registrations,
    List<Decision>? decisions,
  }) {
    return Edition(
      id: id ?? this.id,
      seriesId: seriesId ?? this.seriesId,
      sourceEditionId: clearSourceEditionId
          ? null
          : (sourceEditionId ?? this.sourceEditionId),
      number: number ?? this.number,
      dateTime: dateTime ?? this.dateTime,
      place: place ?? this.place,
      capacity: capacity ?? this.capacity,
      quota: quota ?? this.quota,
      status: status ?? this.status,
      fields: fields ?? this.fields,
      messages: messages ?? this.messages,
      tasks: tasks ?? this.tasks,
      registrations: registrations ?? this.registrations,
      decisions: decisions ?? this.decisions,
    );
  }
}
