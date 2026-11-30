// Modelo inmutable (models/). Se cambia con copyWith, que devuelve una copia. mappers.dart lo arma desde su tabla.
/// A decision on a recommendation for an edition.
class Decision {
  final String rule;  // regla
  final String reference;  // referencia
  final bool accepted;  // aceptada
  final DateTime decidedAt;  // decidida_en

  const Decision({
    required this.rule,
    required this.reference,
    required this.accepted,
    required this.decidedAt,
  });

  // Devuelve una copia con solo lo que pases cambiado (el original no se toca).
  Decision copyWith({
    String? rule,
    String? reference,
    bool? accepted,
    DateTime? decidedAt,
  }) {
    return Decision(
      rule: rule ?? this.rule,
      reference: reference ?? this.reference,
      accepted: accepted ?? this.accepted,
      decidedAt: decidedAt ?? this.decidedAt,
    );
  }
}
