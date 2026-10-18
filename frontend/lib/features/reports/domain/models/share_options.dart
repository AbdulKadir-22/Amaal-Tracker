import 'package:flutter/foundation.dart';
import 'report_period.dart';

/// User options selecting what elements to include on the shareable card.
@immutable
class ShareOptions {
  final ReportPeriod period;
  final bool includeSalah;
  final bool includeQuran;
  final bool includeDhikr;
  final bool includeHabits;
  final bool includeStreak;
  final bool includeAchievements;

  const ShareOptions({
    this.period = ReportPeriod.weekly,
    this.includeSalah = true,
    this.includeQuran = true,
    this.includeDhikr = true,
    this.includeHabits = true,
    this.includeStreak = true,
    this.includeAchievements = true,
  });

  /// At least one category or element must be selected.
  bool get hasAnySelected =>
      includeSalah ||
      includeQuran ||
      includeDhikr ||
      includeHabits ||
      includeStreak ||
      includeAchievements;

  /// Whether at least one ibadah stat (salah, quran, dhikr, habits) is selected.
  bool get hasAnyIbadahSelected =>
      includeSalah || includeQuran || includeDhikr || includeHabits;

  /// Count of selected stat items (salah, quran, dhikr, habits).
  int get selectedStatsCount =>
      (includeSalah ? 1 : 0) +
      (includeQuran ? 1 : 0) +
      (includeDhikr ? 1 : 0) +
      (includeHabits ? 1 : 0);

  ShareOptions copyWith({
    ReportPeriod? period,
    bool? includeSalah,
    bool? includeQuran,
    bool? includeDhikr,
    bool? includeHabits,
    bool? includeStreak,
    bool? includeAchievements,
  }) {
    return ShareOptions(
      period: period ?? this.period,
      includeSalah: includeSalah ?? this.includeSalah,
      includeQuran: includeQuran ?? this.includeQuran,
      includeDhikr: includeDhikr ?? this.includeDhikr,
      includeHabits: includeHabits ?? this.includeHabits,
      includeStreak: includeStreak ?? this.includeStreak,
      includeAchievements: includeAchievements ?? this.includeAchievements,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShareOptions &&
          runtimeType == other.runtimeType &&
          period == other.period &&
          includeSalah == other.includeSalah &&
          includeQuran == other.includeQuran &&
          includeDhikr == other.includeDhikr &&
          includeHabits == other.includeHabits &&
          includeStreak == other.includeStreak &&
          includeAchievements == other.includeAchievements;

  @override
  int get hashCode =>
      period.hashCode ^
      includeSalah.hashCode ^
      includeQuran.hashCode ^
      includeDhikr.hashCode ^
      includeHabits.hashCode ^
      includeStreak.hashCode ^
      includeAchievements.hashCode;
}
