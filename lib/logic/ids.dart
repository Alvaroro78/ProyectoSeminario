import 'dart:math';


// Ids UUID creados en la app para poder hacer upsert en Supabase (Clarify C-3).
final _random = Random.secure();

/// Returns a random UUID v4, the id format used by the Supabase tables.
// 16 bytes aleatorios con las marcas de versión 4.
String generateId() {
  final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
