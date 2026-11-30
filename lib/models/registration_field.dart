// Modelo inmutable (models/). Se cambia con copyWith, que devuelve una copia. mappers.dart lo arma desde su tabla.
/// A question in an edition's registration form.
class RegistrationField {
  final String id;  // id
  final String label;  // etiqueta
  final String type;  // tipo
  final bool isRequired;  // obligatorio
  final int order;  // orden
  final bool inherited;  // heredado

  const RegistrationField({
    required this.id,
    required this.label,
    required this.type,
    required this.isRequired,
    required this.order,
    required this.inherited,
  });

  // Devuelve una copia con solo lo que pases cambiado (el original no se toca).
  RegistrationField copyWith({
    String? id,
    String? label,
    String? type,
    bool? isRequired,
    int? order,
    bool? inherited,
  }) {
    return RegistrationField(
      id: id ?? this.id,
      label: label ?? this.label,
      type: type ?? this.type,
      isRequired: isRequired ?? this.isRequired,
      order: order ?? this.order,
      inherited: inherited ?? this.inherited,
    );
  }
}
