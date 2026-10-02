/// Shared date/time formatting for the whole app.
///
/// Single source of truth for the 12-hour clock format (`hh:mm AM/PM`) used by
/// the Salah screens and the Home dashboard. Do not re-implement this locally.
abstract class DateTimeFormatter {
  /// Formats [dateTime] as a 12-hour clock string, e.g. `04:35 AM`.
  static String time(DateTime dateTime) {
    final hour = dateTime.hour == 0
        ? 12
        : (dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour);
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }
}
