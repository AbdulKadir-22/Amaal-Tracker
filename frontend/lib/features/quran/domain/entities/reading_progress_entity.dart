class ReadingProgressEntity {
  final int lastSurahId;
  final int lastAyahNumber;
  final int lastPage;
  final int lastJuz;
  final int totalAyahsRead;
  final DateTime updatedAt;

  const ReadingProgressEntity({
    required this.lastSurahId,
    required this.lastAyahNumber,
    required this.lastPage,
    required this.lastJuz,
    required this.totalAyahsRead,
    required this.updatedAt,
  });
}
