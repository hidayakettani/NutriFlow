import '../constants/app_strings.dart';

/// Dynamic calendar and Argentine Spanish date formatting helpers.
abstract final class DateFormatter {
  /// Strips time components so date comparisons are calendar-day based.
  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Returns a stable `yyyy-MM-dd` key for storing meal plans by date.
  static String toDateKey(DateTime date) {
    final normalized = dateOnly(date);
    final month = normalized.month.toString().padLeft(2, '0');
    final day = normalized.day.toString().padLeft(2, '0');
    return '${normalized.year}-$month-$day';
  }

  /// Returns the Monday of the week containing [date].
  static DateTime startOfWeek(DateTime date) {
    final normalized = dateOnly(date);
    return normalized.subtract(Duration(days: normalized.weekday - DateTime.monday));
  }

  /// Returns the 7 calendar days from Monday to Sunday for the week of [date].
  static List<DateTime> weekDays(DateTime date) {
    final monday = startOfWeek(date);
    return List.generate(7, (index) => monday.add(Duration(days: index)));
  }

  /// Formats a date as `"Lunes 8 de marzo"` in Argentine Spanish.
  static String formatFullDate(DateTime date) {
    final normalized = dateOnly(date);
    final weekday = AppStrings.weekdaysFull[normalized.weekday - 1];
    final month = AppStrings.monthsFull[normalized.month - 1];
    return '$weekday ${normalized.day} de $month';
  }

  /// Returns the lowercase Spanish weekday name (e.g., `"lunes"`).
  static String weekdayLower(DateTime date) {
    return AppStrings.weekdaysFull[dateOnly(date).weekday - 1].toLowerCase();
  }

  /// Returns the short Spanish weekday label (e.g., `"Lun"`).
  static String weekdayShort(DateTime date) {
    return AppStrings.weekdaysShort[dateOnly(date).weekday - 1];
  }

  /// Returns a compact week range label such as `"22 – 28 de diciembre"`.
  static String formatWeekRange(DateTime weekStart) {
    final monday = startOfWeek(weekStart);
    final sunday = monday.add(const Duration(days: 6));
    final monMonth = AppStrings.monthsFull[monday.month - 1];
    final sunMonth = AppStrings.monthsFull[sunday.month - 1];
    if (monday.month == sunday.month) {
      return '${monday.day} – ${sunday.day} de $monMonth';
    }
    return '${monday.day} de $monMonth – ${sunday.day} de $sunMonth';
  }

  /// Returns true when [a] and [b] fall on the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
