DateTime? upcomingReleaseReminderDate(String? value, {DateTime? now}) {
  if (value == null || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
    return null;
  }

  final date = DateTime.parse('${value}T00:00:00Z');
  final current = now ?? DateTime.now();
  final today = DateTime.utc(current.year, current.month, current.day);

  // DateTime.parse normalizes invalid dates such as February 30.
  return date.toIso8601String().startsWith('${value}T') && date.isAfter(today)
      ? date
      : null;
}
