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
}
