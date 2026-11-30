import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

// Servicio de archivos (spec F-16). Lo usan OrganizerMainScreen y AttendeeMainScreen en _changePhoto.
/// Profile photos in the `fotos` bucket of Supabase Storage (spec F-16).
abstract final class StorageService {
  static SupabaseClient get _db => Supabase.instance.client;

  static const maxBytes = 5 * 1024 * 1024;
  static const _types = {'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png', 'webp': 'image/webp'};

  /// Uploads (or replaces) the user's photo, saves its URL in
  /// `usuarios.foto_url` and returns that URL.
  // Valida tipo y tamaño, sube con upsert, arma la URL con ?v= y la guarda en usuarios.foto_url.
  static Future<String> uploadProfilePhoto(
    String userId,
    Uint8List bytes,
    String extension,
  ) async {
    final ext = extension.toLowerCase();
    final contentType = _types[ext];
    if (contentType == null) {
      throw StorageException('Solo se aceptan imágenes jpg, png o webp');
    }
    if (bytes.length > maxBytes) {
      throw StorageException('La imagen pesa más de 5 MB');
    }

    final path = '$userId/perfil.$ext';
    await _db.storage.from('fotos').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(upsert: true, contentType: contentType),
        );
    final url = '${_db.storage.from('fotos').getPublicUrl(path)}'
        '?v=${DateTime.now().millisecondsSinceEpoch}';
    await _db.from('usuarios').update({'foto_url': url}).eq('id', userId);
    return url;
  }
}
