// Fechas: vence = día del evento + dias_offset; formatos para mostrar.
// Fecha real = día del evento + offset (negativo = antes).
DateTime dueDate(DateTime eventDate, int offsetDays) {
  return DateTime(
    eventDate.year,
    eventDate.month,
    eventDate.day + offsetDays,
  );
}

// Días entre dos fechas, sin contar horas.
int daysBetween(DateTime a, DateTime b) {
  final dateA = DateTime(a.year, a.month, a.day);
  final dateB = DateTime(b.year, b.month, b.day);
  return dateB.difference(dateA).inDays;
}

// «15 nov 2026».
String formatDate(DateTime d) {
  return '${d.day} ${_monthAbbr(d.month)} ${d.year}';
}

// «15 nov».
String formatShortDate(DateTime d) {
  return '${d.day} ${_monthAbbr(d.month)}';
}

// «18:00».
String formatTime(DateTime d) {
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

// -10 → «D-10», 2 → «D+2».
String formatOffset(int days) {
  if (days == 0) return 'Día del evento';
  if (days < 0) return 'D$days';
  return 'D+$days';
}

// «2026-12-20» → fecha; null si el texto no sirve.
DateTime? parseDate(String s) {
  try {
    final parts = s.split('-');
    if (parts.length != 3) return null;
    final y = int.parse(parts[0]);
    final mo = int.parse(parts[1]);
    final d = int.parse(parts[2]);
    return DateTime(y, mo, d);
  } catch (_) {
    return null;
  }
}

// «18:00» → hora; null si el texto no sirve.
DateTime? parseTime(String s) {
  try {
    final parts = s.split(':');
    if (parts.length != 2) return null;
    final h = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, h, m);
  } catch (_) {
    return null;
  }
}

String _monthAbbr(int month) {
  const abbrs = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];
  return abbrs[month - 1];
}
