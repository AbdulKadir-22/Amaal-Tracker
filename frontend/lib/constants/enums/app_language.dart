enum AppLanguage {
  english(
    code: 'en',
    displayName: 'English',
    nativeName: 'English',
    flag: '🇬🇧',
    isRtl: false,
  ),
  arabic(
    code: 'ar',
    displayName: 'Arabic',
    nativeName: 'العربية',
    flag: '🇸🇦',
    isRtl: true,
  ),
  urdu(
    code: 'ur',
    displayName: 'Urdu',
    nativeName: 'اردو',
    flag: '🇵🇰',
    isRtl: true,
  ),
  hindi(
    code: 'hi',
    displayName: 'Hindi',
    nativeName: 'हिंदी',
    flag: '🇮🇳',
    isRtl: false,
  );

  final String code;
  final String displayName;
  final String nativeName;
  final String flag;
  final bool isRtl;

  const AppLanguage({
    required this.code,
    required this.displayName,
    required this.nativeName,
    required this.flag,
    required this.isRtl,
  });
}
