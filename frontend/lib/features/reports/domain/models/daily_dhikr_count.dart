import 'package:flutter/foundation.dart';

/// Single-day dhikr count point for the 7-day Dhikr bar chart.
@immutable
class DailyDhikrCount {
  final DateTime date;
  final int count;
  final bool isToday;
  final bool goalMet;

  const DailyDhikrCount({
    required this.date,
    required this.count,
    this.isToday = false,
    this.goalMet = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyDhikrCount &&
          runtimeType == other.runtimeType &&
          date.year == other.date.year &&
          date.month == other.date.month &&
          date.day == other.date.day &&
          count == other.count &&
          isToday == other.isToday &&
          goalMet == other.goalMet;

  @override
  int get hashCode =>
      date.year.hashCode ^
      date.month.hashCode ^
      date.day.hashCode ^
      count.hashCode ^
      isToday.hashCode ^
      goalMet.hashCode;
}
