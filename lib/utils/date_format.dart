/// Formats a date as `dd-MM-yyyy` (local time) for display.
String formatDate(DateTime? date) {
  if (date == null) {
    return '-';
  }
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day-$month-${local.year}';
}

/// Formats an education period, treating a missing end date as ongoing.
String formatDateRange(DateTime start, DateTime? end) {
  final endLabel = end == null ? 'Sekarang' : formatDate(end);
  return '${formatDate(start)} - $endLabel';
}
