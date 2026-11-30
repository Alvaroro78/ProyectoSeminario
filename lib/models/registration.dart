// Modelo inmutable (models/). Se cambia con copyWith, que devuelve una copia. mappers.dart lo arma desde su tabla.
/// A registration for an edition.
class Registration {
  final String id;  // id
  final String userId;  // usuario_id
  final String userName;  // usuarios.nombre (join)
  final String userEmail;  // usuarios.correo (join)
  final String code;  // codigo
  final DateTime registeredAt;  // inscrita_en
  final bool attended;  // asistio
  final Map<String, String> answers;  // filas de respuestas {campo_id: valor}

  const Registration({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.code,
    required this.registeredAt,
    required this.attended,
    required this.answers,
  });

  // Devuelve una copia con solo lo que pases cambiado (el original no se toca).
  Registration copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userEmail,
    String? code,
    DateTime? registeredAt,
    bool? attended,
    Map<String, String>? answers,
  }) {
    return Registration(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      code: code ?? this.code,
      registeredAt: registeredAt ?? this.registeredAt,
      attended: attended ?? this.attended,
      answers: answers ?? this.answers,
    );
  }
}
