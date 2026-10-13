class ReadingSessionEntity {
  final String id;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int surahId;
  final int startAyah;
  final int endAyah;
  final int ayahsRead;
  final int durationSeconds;

  const ReadingSessionEntity({
    required this.id,
    required this.startedAt,
    this.endedAt,
    required this.surahId,
    required this.startAyah,
    required this.endAyah,
    required this.ayahsRead,
    required this.durationSeconds,
  });
}
