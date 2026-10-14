import '../../../../core/utils/date_time_formatter.dart';

abstract class QuranFormatters {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// Formats time in 12-hour format e.g. "10:30 AM"
  static String formatTime(DateTime dateTime) {
    return DateTimeFormatter.time(dateTime);
  }

  /// Returns (dateLabel, timeLabel) for session timestamps
  static (String, String) formatSessionDateAndTime(DateTime dateTime, {DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    final isToday = now.year == dateTime.year && now.month == dateTime.month && now.day == dateTime.day;
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = yesterday.year == dateTime.year && yesterday.month == dateTime.month && yesterday.day == dateTime.day;

    final timeStr = formatTime(dateTime);
    if (isToday) {
      return ('Today', timeStr);
    } else if (isYesterday) {
      return ('Yesterday', timeStr);
    } else {
      final month = _months[dateTime.month - 1];
      return ('$month ${dateTime.day}, ${dateTime.year}', timeStr);
    }
  }


  /// Single line session time e.g. "Today, 10:30 AM"
  static String formatSingleLineSessionDate(DateTime dateTime, {DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    final isToday = now.year == dateTime.year && now.month == dateTime.month && now.day == dateTime.day;
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = yesterday.year == dateTime.year && yesterday.month == dateTime.month && yesterday.day == dateTime.day;

    final timeStr = formatTime(dateTime);
    if (isToday) {
      return 'Today, $timeStr';
    } else if (isYesterday) {
      return 'Yesterday, $timeStr';
    } else {
      final month = _months[dateTime.month - 1];
      return '$month ${dateTime.day}, $timeStr';
    }
  }

  /// Formats ayah range string e.g. "Ayah 1 – 25"
  static String formatAyahRange(int startAyah, int endAyah) {
    if (startAyah == endAyah) {
      return 'Ayah $startAyah';
    }
    return 'Ayah $startAyah – $endAyah';
  }

  /// Formats duration seconds into readable string e.g. "12m", "1h 15m"
  static String formatDuration(int seconds) {
    if (seconds < 60) {
      return '${seconds}s';
    }
    final minutes = seconds ~/ 60;
    if (minutes < 60) {
      return '${minutes}m';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (remainingMinutes == 0) {
      return '${hours}h';
    }
    return '${hours}h ${remainingMinutes}m';
  }

  static final RegExp _bismillahPrefixRegex = RegExp(
    r'^(?:بِسْمِ|بِّسْمِ|بِسۡمِ|بِسمِ)\s+.*?(?:الرَّحِيمِ|ٱلرَّحِيمِ|الرَّحِيم|ٱلرَّحيم)\s*',
    unicode: true,
  );

  /// Strips leading Bismillah from Ayah 1 of Surahs (except Surah 1 Al-Fatihah,
  /// where Bismillah is ayah 1, and Surah 9 At-Tawbah, which has no Bismillah).
  static String formatAyahArabic(
    String textArabic, {
    required int surahId,
    required int ayahNumber,
  }) {
    if (surahId != 1 && surahId != 9 && ayahNumber == 1) {
      final match = _bismillahPrefixRegex.firstMatch(textArabic);
      if (match != null) {
        return textArabic.substring(match.end).trim();
      }
    }
    return textArabic;
  }
}
