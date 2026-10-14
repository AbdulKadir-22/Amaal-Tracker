import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/enums/app_language.dart';
import '../../constants/storage/storage_keys.dart';

class PreferenceService {
  final SharedPreferences _prefs;

  PreferenceService(this._prefs);

  /// Get stored language or default to English
  AppLanguage getLanguage() {
    final code = _prefs.getString(StorageKeys.selectedLanguage);
    if (code == null) return AppLanguage.english;
    return AppLanguage.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => AppLanguage.english,
    );
  }

  /// Save selected language
  Future<bool> setLanguage(AppLanguage language) async {
    return await _prefs.setString(StorageKeys.selectedLanguage, language.code);
  }

  /// Get stored Quran reader view mode ('ayahList' or 'mushafPage')
  String? getQuranReaderViewMode() =>
      _prefs.getString(StorageKeys.quranReaderViewMode);

  /// Save Quran reader view mode
  Future<bool> setQuranReaderViewMode(String mode) =>
      _prefs.setString(StorageKeys.quranReaderViewMode, mode);

  /// Get stored Quran reader font size
  double? getQuranReaderFontSize() =>
      _prefs.getDouble(StorageKeys.quranReaderFontSize);

  /// Save Quran reader font size
  Future<bool> setQuranReaderFontSize(double size) =>
      _prefs.setDouble(StorageKeys.quranReaderFontSize, size);

  /// Get stored Quran reader show translation
  bool? getQuranReaderShowTranslation() =>
      _prefs.getBool(StorageKeys.quranReaderShowTranslation);

  /// Save Quran reader show translation
  Future<bool> setQuranReaderShowTranslation(bool show) =>
      _prefs.setBool(StorageKeys.quranReaderShowTranslation, show);
}
