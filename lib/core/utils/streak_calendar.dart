/// Helpers for the Friday→Thursday daily-streak week used in the UI.
abstract final class StreakCalendar {
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String encode(DateTime d) {
    final x = dateOnly(d);
    final m = x.month.toString().padLeft(2, '0');
    final day = x.day.toString().padLeft(2, '0');
    return '${x.year}-$m-$day';
  }

  static DateTime? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split('-');
    if (parts.length != 3) return null;
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Week starts Friday (matches reference tracker).
  static DateTime weekStart(DateTime d) {
    final day = dateOnly(d);
    final fromFri = (day.weekday - DateTime.friday + 7) % 7;
    return day.subtract(Duration(days: fromFri));
  }

  static List<DateTime> weekDays(DateTime d) {
    final start = weekStart(d);
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  static const weekLabels = ['FRI', 'SAT', 'SUN', 'MON', 'TUE', 'WED', 'THU'];

  static bool isYesterday(DateTime last, DateTime today) =>
      dateOnly(today).difference(dateOnly(last)).inDays == 1;

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
