// Modelo inmutable (models/). Se cambia con copyWith, que devuelve una copia. mappers.dart lo arma desde su tabla.
/// A user account, read from the `usuarios` table.
class AppUser {
  final String id;  // id
  final String name;  // nombre
  final String email;  // correo
  final String role;  // rol (organizer/attendee ⇄ organizador/invitado)
  final String? photoUrl;  // foto_url

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
  });

  // Devuelve una copia con solo lo que pases cambiado (el original no se toca).
  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? photoUrl,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
