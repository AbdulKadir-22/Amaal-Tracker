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

  // --- Notification & Permission Preferences ---

  /// Whether user has completed the one-time permission onboarding
  bool getPermissionOnboardingCompleted() =>
      _prefs.getBool(StorageKeys.permissionOnboardingCompleted) ?? false;

  Future<bool> setPermissionOnboardingCompleted(bool completed) =>
      _prefs.setBool(StorageKeys.permissionOnboardingCompleted, completed);

  /// Whether user has explicitly selected their gender (onboarding/first-time setup)
  bool getHasExplicitlySelectedGender() =>
      _prefs.getBool(StorageKeys.hasExplicitlySelectedGender) ?? false;

  Future<bool> setHasExplicitlySelectedGender(bool selected) =>
      _prefs.setBool(StorageKeys.hasExplicitlySelectedGender, selected);

  /// Master notification silence toggle.
  /// When true, ALL scheduled and background notifications are suppressed.
  /// Defaults to false (notifications follow individual category preferences).
  bool getMasterNotificationsDisabled() =>
      _prefs.getBool(StorageKeys.notificationMasterDisabled) ?? false;

  Future<bool> setMasterNotificationsDisabled(bool disabled) =>
      _prefs.setBool(StorageKeys.notificationMasterDisabled, disabled);

  /// Central helper to check whether notifications are allowed to be scheduled / dispatched.
  bool areNotificationsAllowed() => !getMasterNotificationsDisabled();

  /// Salah prayer notifications master toggle (defaults to true)
  bool getSalahNotificationEnabled() =>
      _prefs.getBool(StorageKeys.notificationSettingsSalah) ??
      _prefs.getBool(StorageKeys.notificationSettingsMaghrib) ??
      true;

  Future<bool> setSalahNotificationEnabled(bool enabled) async {
    await _prefs.setBool(StorageKeys.notificationSettingsMaghrib, enabled);
    return _prefs.setBool(StorageKeys.notificationSettingsSalah, enabled);
  }

  /// Backward-compatible Maghrib getter & setter
  bool getMaghribNotificationEnabled() => getSalahNotificationEnabled();

  Future<bool> setMaghribNotificationEnabled(bool enabled) =>
      setSalahNotificationEnabled(enabled);

  /// Zikr reminder notifications master toggle (defaults to true)
  bool getZikrNotificationEnabled() =>
      _prefs.getBool(StorageKeys.notificationSettingsZikr) ?? true;

  Future<bool> setZikrNotificationEnabled(bool enabled) =>
      _prefs.setBool(StorageKeys.notificationSettingsZikr, enabled);

  /// Daily report 9 PM notification toggle (defaults to true)
  bool getDailyReportNotificationEnabled() =>
      _prefs.getBool(StorageKeys.notificationSettingsDailyReport) ?? true;

  Future<bool> setDailyReportNotificationEnabled(bool enabled) =>
      _prefs.setBool(StorageKeys.notificationSettingsDailyReport, enabled);

  /// Cached device coordinates
  ({double latitude, double longitude})? getCachedLocation() {
    final lat = _prefs.getDouble(StorageKeys.lastKnownLatitude);
    final lng = _prefs.getDouble(StorageKeys.lastKnownLongitude);
    if (lat != null && lng != null) {
      return (latitude: lat, longitude: lng);
    }
    return null;
  }

  Future<void> setCachedLocation(double lat, double lng) async {
    await _prefs.setDouble(StorageKeys.lastKnownLatitude, lat);
    await _prefs.setDouble(StorageKeys.lastKnownLongitude, lng);
  }

  /// Cached device timezone name
  String? getLastTimezone() => _prefs.getString(StorageKeys.lastKnownTimezone);

  Future<bool> setLastTimezone(String tz) =>
      _prefs.setString(StorageKeys.lastKnownTimezone, tz);

  /// Nafl catalog seeded version
  int getNaflCatalogVersion() =>
      _prefs.getInt(StorageKeys.naflCatalogVersion) ?? 0;

  Future<bool> setNaflCatalogVersion(int version) =>
      _prefs.setInt(StorageKeys.naflCatalogVersion, version);

  // --- Sponsor Modal Preferences ---

  String? getSponsorFirstLaunchDate() =>
      _prefs.getString(StorageKeys.sponsorFirstLaunchDate);

  Future<bool> setSponsorFirstLaunchDate(String isoDate) =>
      _prefs.setString(StorageKeys.sponsorFirstLaunchDate, isoDate);

  int? getSponsorLastShownDay() =>
      _prefs.getInt(StorageKeys.sponsorLastShownDay);

  Future<bool> setSponsorLastShownDay(int day) =>
      _prefs.setInt(StorageKeys.sponsorLastShownDay, day);
}
