// Modelo inmutable (models/). Se cambia con copyWith, que devuelve una copia. mappers.dart lo arma desde su tabla.
/// A task associated with an edition.
class EventTask {
  final String id;  // id
  final String title;  // titulo
  final String owner;  // responsable
  final int offsetDays;  // dias_offset (días respecto al evento)
  final DateTime? doneAt;  // completada_en
  final bool inherited;  // heredado

  const EventTask({
    required this.id,
    required this.title,
    required this.owner,
    required this.offsetDays,
    this.doneAt,
    required this.inherited,
  });

  // Devuelve una copia con solo lo que pases cambiado (el original no se toca).
  EventTask copyWith({
    String? id,
    String? title,
    String? owner,
    int? offsetDays,
    DateTime? doneAt,
    bool clearDoneAt = false,
    bool? inherited,
  }) {
    return EventTask(
      id: id ?? this.id,
      title: title ?? this.title,
      owner: owner ?? this.owner,
      offsetDays: offsetDays ?? this.offsetDays,
      doneAt: clearDoneAt ? null : (doneAt ?? this.doneAt),
      inherited: inherited ?? this.inherited,
    );
  }
}
