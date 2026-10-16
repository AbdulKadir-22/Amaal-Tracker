import 'package:flutter/foundation.dart';

/// Single weekday data point for the Quran Recent Reading strip.
@immutable
class RecentReadingDay {
  final DateTime date;
  final int pages;
  final bool isToday;
  final bool isFuture;
  final bool goalMet;

  const RecentReadingDay({
    required this.date,
    required this.pages,
    this.isToday = false,
    this.isFuture = false,
    this.goalMet = false,
  });

  /// Factory creating a [RecentReadingDay] with [isToday] and [isFuture] derived from [today].
  factory RecentReadingDay.fromToday({
    required DateTime date,
    required int pages,
    required bool goalMet,
    required DateTime today,
  }) {
    final d = DateTime(date.year, date.month, date.day);
    final t = DateTime(today.year, today.month, today.day);
    return RecentReadingDay(
      date: date,
      pages: pages,
      goalMet: goalMet,
      isToday: d == t,
      isFuture: d.isAfter(t),
    );
  }

  bool get isPast => !isToday && !isFuture;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecentReadingDay &&
          runtimeType == other.runtimeType &&
          date.year == other.date.year &&
          date.month == other.date.month &&
          date.day == other.date.day &&
          pages == other.pages &&
          isToday == other.isToday &&
          isFuture == other.isFuture &&
          goalMet == other.goalMet;

  @override
  int get hashCode =>
      date.year.hashCode ^
      date.month.hashCode ^
      date.day.hashCode ^
      pages.hashCode ^
      isToday.hashCode ^
      isFuture.hashCode ^
      goalMet.hashCode;
}
