class JuzEntity {
  final int id;
  final int startSurahId;
  final int startAyahNumber;
  final int endSurahId;
  final int endAyahNumber;
  final int startPage;

  const JuzEntity({
    required this.id,
    required this.startSurahId,
    required this.startAyahNumber,
    required this.endSurahId,
    required this.endAyahNumber,
    required this.startPage,
  });
}
