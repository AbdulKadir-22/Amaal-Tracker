class DuaEntity {
  final int id;
  final int categoryId;
  final String title;
  final String arabicText;
  final String? transliteration;
  final String translation;
  final String? reference;
  final String? arabicAudioUrl;
  final String? translationAudioUrl;
  final bool isCustom;

  const DuaEntity({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.arabicText,
    this.transliteration,
    required this.translation,
    this.reference,
    this.arabicAudioUrl,
    this.translationAudioUrl,
    this.isCustom = false,
  });

  /// Compatibility getter for legacy callers.
  String get arabic => arabicText;
}
