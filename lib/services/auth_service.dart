import 'package:proyecto_seminario_alvaro/models/app_user.dart';
import 'package:proyecto_seminario_alvaro/services/mappers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Servicio de cuentas (spec F-14). Única puerta a Supabase Auth. Lo usan StartScreen, LoginScreen, RegisterScreen y las Screens principales (signOut).
/// Turns any Supabase or network error into a message for the user.
// Convierte cualquier error en un texto para el usuario. La usan todas las Screens.
String friendlyError(Object error) {
  const offline = 'No se pudo conectar. Revisa tu internet e intenta de nuevo.';
  if (error is AuthException) {
    final msg = error.message.toLowerCase();
    // Sin internet, el SDK de Auth también lanza una AuthException
    // (AuthRetryableFetchException) con el error de red como mensaje.
    if (msg.contains('fetch') ||
        msg.contains('socket') ||
        msg.contains('network') ||
        msg.contains('clientexception')) {
      return offline;
    }
    if (msg.contains('invalid login')) return 'Correo o contraseña incorrectos';
    if (msg.contains('already')) return 'Ese correo ya tiene una cuenta';
    if (msg.contains('password')) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    return error.message;
  }
  if (error is PostgrestException) return 'Error de la base de datos: ${error.message}';
  if (error is StorageException) return 'Error al guardar el archivo: ${error.message}';
  return offline;
}

/// Sign up, sign in and sign out with Supabase Auth (spec F-14).
abstract final class AuthService {
  static SupabaseClient get _db => Supabase.instance.client;

  /// The user of the remembered session, or null if nobody is signed in.
  // Lee la sesión guardada (sin internet); si hay, trae su fila de usuarios.
  static Future<AppUser?> currentUser() async {
    final authUser = _db.auth.currentUser;
    if (authUser == null) return null;
    return _loadProfile(authUser.id);
  }

  // Valida la clave en Auth y lee la fila de usuarios.
  static Future<AppUser> signIn(String email, String password) async {
    final res = await _db.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return _loadProfile(res.user!.id);
  }

  /// Creates the Auth account; the `al_crear_cuenta` trigger creates the
  /// `usuarios` row from the name and role sent in [data].
  // Crea la cuenta con nombre y rol en metadatos; el trigger crea la fila en usuarios.
  static Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final res = await _db.auth.signUp(
      email: email,
      password: password,
      // mappers.roleToDb: attendee → invitado, para el trigger.
      data: {'nombre': name, 'rol': roleToDb(role)},
    );
    if (res.user == null || res.session == null) {
      throw AuthException(
        'Activa «Confirm email: off» en Supabase o confirma el correo.',
      );
    }
    return _loadProfile(res.user!.id);
  }

  static Future<void> signOut() => _db.auth.signOut();

  static Future<AppUser> _loadProfile(String id) async {
    final row = await _db.from('usuarios').select().eq('id', id).single();
    // mappers.userFromRow: fila de usuarios → AppUser (organizador → organizer).
    return userFromRow(row);
  }
}
