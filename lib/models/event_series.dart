import 'package:proyecto_seminario_alvaro/models/edition.dart';

// Modelo inmutable (models/). Se cambia con copyWith, que devuelve una copia. mappers.dart lo arma desde su tabla.
/// A recurring event series owned by one organizer.
class EventSeries {
  final String id;  // id
  final String organizerId;  // organizador_id
  final String name;  // nombre
  final String description;  // descripcion
  final List<Edition> editions;  // filas de ediciones

  const EventSeries({
    required this.id,
    required this.organizerId,
    required this.name,
    required this.description,
    required this.editions,
  });

  // Devuelve una copia con solo lo que pases cambiado (el original no se toca).
  EventSeries copyWith({
    String? id,
    String? organizerId,
    String? name,
    String? description,
    List<Edition>? editions,
  }) {
    return EventSeries(
      id: id ?? this.id,
      organizerId: organizerId ?? this.organizerId,
      name: name ?? this.name,
      description: description ?? this.description,
      editions: editions ?? this.editions,
    );
  }
}
