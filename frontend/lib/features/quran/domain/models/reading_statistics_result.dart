class ReadingStatisticsResult {
  final int totalAyahsRead;
  final int totalSessions;
  final int totalDurationSeconds;
  final double averageAyahsPerDayLast7Days;
  final int? mostReadSurahId;

  const ReadingStatisticsResult({
    this.totalAyahsRead = 0,
    this.totalSessions = 0,
    this.totalDurationSeconds = 0,
    this.averageAyahsPerDayLast7Days = 0.0,
    this.mostReadSurahId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReadingStatisticsResult &&
          runtimeType == other.runtimeType &&
          totalAyahsRead == other.totalAyahsRead &&
          totalSessions == other.totalSessions &&
          totalDurationSeconds == other.totalDurationSeconds &&
          averageAyahsPerDayLast7Days == other.averageAyahsPerDayLast7Days &&
          mostReadSurahId == other.mostReadSurahId;

  @override
  int get hashCode =>
      totalAyahsRead.hashCode ^
      totalSessions.hashCode ^
      totalDurationSeconds.hashCode ^
      averageAyahsPerDayLast7Days.hashCode ^
      mostReadSurahId.hashCode;
}
