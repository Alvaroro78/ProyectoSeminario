/// A user account, read from the `usuarios` table.
class AppUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? photoUrl;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
  });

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
