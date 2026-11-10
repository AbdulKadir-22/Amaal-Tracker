import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/enums/app_language.dart';
import '../../core/location/location_service.dart';
import '../../core/network/api_client.dart';
import '../../core/network/connectivity_service.dart';
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../core/storage/hive_storage_service.dart';
import '../../core/storage/preference_service.dart';
import '../../core/storage/token_storage.dart';
import '../../core/sync/sync_service.dart';
import '../../core/time/day_rollover.dart';
import '../../core/permissions/permission_service.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/notifications/notification_scheduler.dart';
import '../../features/notifications/data/datasources/notification_local_datasource.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/auth/data/datasources/api_auth_remote_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/complete_profile_usecase.dart';
import '../../features/auth/domain/usecases/complete_guest_profile_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/request_password_reset_usecase.dart';
import '../../features/auth/domain/usecases/resend_verification_code_usecase.dart';
import '../../features/auth/domain/usecases/reset_password_usecase.dart';
import '../../features/auth/domain/usecases/save_guest_name_usecase.dart';
import '../../features/auth/domain/usecases/signup_usecase.dart';
import '../../features/auth/domain/usecases/social_login_usecase.dart';
import '../../features/auth/domain/usecases/verify_email_usecase.dart';
import '../../features/auth/presentation/providers/auth_state_provider.dart';
import '../../features/salah/data/models/prayer_entry.dart';
import '../../features/salah/data/repositories/salah_repository_impl.dart';
import '../../features/salah/domain/models/streak_result.dart';
import '../../features/salah/domain/repositories/salah_repository.dart';
import '../../features/salah/domain/usecases/calculate_streak_usecase.dart';
import '../../features/salah/domain/usecases/get_nafl_catalog_usecase.dart';
import '../../features/salah/domain/usecases/get_nafl_weekly_progress_usecase.dart';
import '../../features/salah/domain/usecases/log_nafl_prayer_usecase.dart';
import '../../features/salah/domain/usecases/remove_nafl_log_usecase.dart';
import '../../features/salah/domain/usecases/set_nafl_weekly_goal_usecase.dart';
import '../../features/salah/domain/usecases/toggle_nafl_favorite_usecase.dart';
import '../../features/salah/presentation/providers/salah_calendar_provider.dart';
import '../../features/salah/presentation/providers/salah_history_provider.dart';
import '../../features/salah/presentation/providers/salah_state_provider.dart';
import '../../features/home/presentation/providers/home_state_provider.dart';
import '../../features/dua/data/datasources/dua_asset_datasource.dart';
import '../../features/dua/data/datasources/dua_hive_datasource.dart';
import '../../features/dua/data/repositories/dua_repository_impl.dart';
import '../../features/dua/domain/repositories/dua_repository.dart';
import '../../features/zikr/data/datasources/zikr_local_datasource.dart';
import '../../features/zikr/data/repositories/zikr_repository_impl.dart';
import '../../features/zikr/domain/repositories/zikr_repository.dart';
import '../../features/zikr/presentation/providers/zikr_history_provider.dart';
import '../../features/zikr/presentation/providers/zikr_provider.dart';
import '../../features/zikr/presentation/providers/zikr_reminder_provider.dart';
import '../../features/journal/data/datasources/journal_local_datasource.dart';
import '../../features/journal/data/repositories/journal_repository_impl.dart';
import '../../features/journal/domain/repositories/journal_repository.dart';
import '../../features/journal/domain/usecases/create_journal_usecase.dart';
import '../../features/journal/domain/usecases/delete_journal_usecase.dart';
import '../../features/journal/domain/usecases/get_journals_usecase.dart';
import '../../features/journal/domain/usecases/search_journals_usecase.dart';
import '../../features/journal/domain/usecases/update_journal_usecase.dart';
import '../../features/journal/presentation/providers/journal_list_provider.dart';
import '../../features/journal/presentation/providers/journal_form_provider.dart';
import '../../features/quran/data/datasources/quran_database.dart';
import '../../features/quran/data/datasources/quran_local_datasource.dart';
import '../../features/quran/data/repositories/quran_repository_impl.dart';
import '../../features/quran/domain/repositories/quran_repository.dart';
import '../../features/quran/domain/usecases/add_bookmark_usecase.dart';
import '../../features/quran/domain/usecases/calculate_quran_completion_usecase.dart';
import '../../features/quran/domain/usecases/calculate_reading_streak_usecase.dart';
import '../../features/quran/domain/usecases/get_ayah_usecase.dart';
import '../../features/quran/domain/usecases/get_bookmarks_usecase.dart';
import '../../features/quran/domain/usecases/get_juz_usecase.dart';
import '../../features/quran/domain/usecases/get_page_ayahs_usecase.dart';
import '../../features/quran/domain/usecases/get_reading_history_usecase.dart';
import '../../features/quran/domain/usecases/get_reading_progress_usecase.dart';
import '../../features/quran/domain/usecases/get_reading_statistics_usecase.dart';
import '../../features/quran/domain/usecases/get_surah_ayahs_usecase.dart';
import '../../features/quran/domain/usecases/get_surahs_usecase.dart';
import '../../features/quran/domain/usecases/get_verse_of_the_day_usecase.dart';
import '../../features/quran/domain/usecases/record_reading_session_usecase.dart';
import '../../features/quran/domain/usecases/remove_bookmark_usecase.dart';
import '../../features/quran/domain/usecases/update_reading_progress_usecase.dart';
import '../../features/quran/presentation/providers/bookmark_provider.dart';
import '../../features/quran/presentation/providers/quran_home_provider.dart';
import '../../features/quran/presentation/providers/quran_reader_provider.dart';
import '../../features/quran/presentation/providers/reading_goal_provider.dart';
import '../../features/quran/presentation/providers/reading_progress_provider.dart';
import '../../features/quran/presentation/providers/surah_list_provider.dart';
import '../../features/habits/presentation/providers/habit_provider.dart';
import '../../features/reports/data/datasources/reports_local_datasource.dart';
import '../../features/reports/data/repositories/reports_repository_impl.dart';
import '../../features/reports/domain/repositories/reports_repository.dart';
import '../../features/reports/domain/usecases/get_completion_trend_usecase.dart';
import '../../features/reports/domain/usecases/get_daily_completion_stats_usecase.dart';
import '../../features/reports/domain/usecases/get_ibadah_progress_usecase.dart';
import '../../features/reports/domain/usecases/get_report_date_range_usecase.dart';
import '../../features/reports/domain/usecases/get_report_summary_usecase.dart';
import '../../features/reports/domain/repositories/quran_dhikr_report_repository.dart';
import '../../features/reports/data/repositories/quran_dhikr_report_repository_impl.dart';
import '../../features/reports/domain/usecases/calculate_dhikr_streak_usecase.dart';
import '../../features/reports/domain/usecases/get_quran_progress_summary_usecase.dart';
import '../../features/reports/domain/usecases/get_dhikr_progress_summary_usecase.dart';
import '../../features/reports/domain/usecases/calculate_overall_streak_usecase.dart';
import '../../features/reports/domain/usecases/get_overall_progress_summary_usecase.dart';
import '../../features/reports/domain/usecases/get_overall_streak_usecase.dart';
import '../../features/reports/domain/usecases/get_achievements_usecase.dart';
import '../../features/reports/domain/usecases/get_share_card_data_usecase.dart';
import '../../features/reports/domain/services/share_card_exporter.dart';


/// SharedPreferences instance provider (overridden in main.dart)
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main.dart');
});

/// Preference Service Provider
final preferenceServiceProvider = Provider<PreferenceService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return PreferenceService(prefs);
});

/// Language Notifier for persisting language preference changes
class LanguageNotifier extends StateNotifier<AppLanguage> {
  final PreferenceService _preferenceService;

  LanguageNotifier(this._preferenceService)
      : super(_preferenceService.getLanguage());

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    await _preferenceService.setLanguage(language);
  }
}

final languageNotifierProvider =
    StateNotifierProvider<LanguageNotifier, AppLanguage>((ref) {
  final prefService = ref.watch(preferenceServiceProvider);
  return LanguageNotifier(prefService);
});

final languageProvider = Provider<AppLanguage>((ref) {
  return ref.watch(languageNotifierProvider);
});

/// Storage & Infrastructure Providers
final hiveStorageServiceProvider = Provider<HiveStorageService>((ref) {
  return HiveStorageService();
});

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  final storageService = ref.watch(hiveStorageServiceProvider);
  return HiveAuthLocalDataSource(storageService: storageService);
});

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return ApiClient(tokenStorage: tokenStorage);
});

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Device location — shared by the Qibla compass and the prayer-time
/// calculation so neither feature duplicates the permission flow.
final locationServiceProvider = Provider<LocationService>((ref) {
  return const LocationService();
});

/// The current local day. Every day-scoped provider watches this so the whole
/// app rolls over at 12 AM without a restart.
final dayRolloverProvider =
    StateNotifierProvider<DayRolloverNotifier, DateTime>((ref) {
  return DayRolloverNotifier();
});

final syncServiceProvider = Provider<SyncService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final localDataSource = ref.watch(authLocalDataSourceProvider);
  final connectivityService = ref.watch(connectivityServiceProvider);

  final syncService = SyncService(
    apiClient: apiClient,
    localDataSource: localDataSource,
    connectivityService: connectivityService,
  );
  ref.onDispose(() => syncService.dispose());
  return syncService;
});

/// Data Sources
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  return ApiAuthRemoteDataSource(
    apiClient: apiClient,
    tokenStorage: tokenStorage,
  );
});

/// Repository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  final localDataSource = ref.watch(authLocalDataSourceProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  final connectivityService = ref.watch(connectivityServiceProvider);
  final syncService = ref.watch(syncServiceProvider);

  return AuthRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
    tokenStorage: tokenStorage,
    connectivityService: connectivityService,
    syncService: syncService,
  );
});

/// Use Cases
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return LoginUseCase(repo);
});

final signUpUseCaseProvider = Provider<SignUpUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return SignUpUseCase(repo);
});

final socialLoginUseCaseProvider = Provider<SocialLoginUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return SocialLoginUseCase(repo);
});

final verifyEmailUseCaseProvider = Provider<VerifyEmailUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return VerifyEmailUseCase(repo);
});

final resendVerificationCodeUseCaseProvider = Provider<ResendVerificationCodeUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return ResendVerificationCodeUseCase(repo);
});

final requestPasswordResetUseCaseProvider = Provider<RequestPasswordResetUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return RequestPasswordResetUseCase(repo);
});

final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return ResetPasswordUseCase(repo);
});

final completeProfileUseCaseProvider = Provider<CompleteProfileUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return CompleteProfileUseCase(repo);
});

final saveGuestNameUseCaseProvider = Provider<SaveGuestNameUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return SaveGuestNameUseCase(repo);
});

final completeGuestProfileUseCaseProvider =
    Provider<CompleteGuestProfileUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return CompleteGuestProfileUseCase(repo);
});

/// Auth State Notifier Provider
final authStateNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  final connectivityService = ref.watch(connectivityServiceProvider);
  final syncService = ref.watch(syncServiceProvider);

  return AuthNotifier(
    authRepository: repo,
    loginUseCase: ref.watch(loginUseCaseProvider),
    signUpUseCase: ref.watch(signUpUseCaseProvider),
    socialLoginUseCase: ref.watch(socialLoginUseCaseProvider),
    verifyEmailUseCase: ref.watch(verifyEmailUseCaseProvider),
    resendVerificationCodeUseCase: ref.watch(resendVerificationCodeUseCaseProvider),
    requestPasswordResetUseCase: ref.watch(requestPasswordResetUseCaseProvider),
    resetPasswordUseCase: ref.watch(resetPasswordUseCaseProvider),
    completeProfileUseCase: ref.watch(completeProfileUseCaseProvider),
    saveGuestNameUseCase: ref.watch(saveGuestNameUseCaseProvider),
    completeGuestProfileUseCase: ref.watch(completeGuestProfileUseCaseProvider),
    connectivityService: connectivityService,
    syncService: syncService,
  );
});

/// ── Salah Providers ──
final calculateStreakUseCaseProvider = Provider<CalculateStreakUseCase>((ref) {
  return const CalculateStreakUseCase();
});

final salahRepositoryProvider = Provider<SalahRepository>((ref) {
  final hiveStorageService = ref.watch(hiveStorageServiceProvider);
  final calculateStreakUseCase = ref.watch(calculateStreakUseCaseProvider);
  return SalahRepositoryImpl(
    storageService: hiveStorageService,
    calculateStreakUseCase: calculateStreakUseCase,
  );
});

final getNaflCatalogUseCaseProvider = Provider<GetNaflCatalogUseCase>((ref) {
  final repo = ref.watch(salahRepositoryProvider);
  return GetNaflCatalogUseCase(repo);
});

final logNaflPrayerUseCaseProvider = Provider<LogNaflPrayerUseCase>((ref) {
  final repo = ref.watch(salahRepositoryProvider);
  return LogNaflPrayerUseCase(repo);
});

final removeNaflLogUseCaseProvider = Provider<RemoveNaflLogUseCase>((ref) {
  final repo = ref.watch(salahRepositoryProvider);
  return RemoveNaflLogUseCase(repo);
});

final toggleNaflFavoriteUseCaseProvider = Provider<ToggleNaflFavoriteUseCase>((ref) {
  final repo = ref.watch(salahRepositoryProvider);
  return ToggleNaflFavoriteUseCase(repo);
});

final setNaflWeeklyGoalUseCaseProvider = Provider<SetNaflWeeklyGoalUseCase>((ref) {
  final repo = ref.watch(salahRepositoryProvider);
  return SetNaflWeeklyGoalUseCase(repo);
});

final getNaflWeeklyProgressUseCaseProvider = Provider<GetNaflWeeklyProgressUseCase>((ref) {
  final repo = ref.watch(salahRepositoryProvider);
  return GetNaflWeeklyProgressUseCase(repo);
});

final salahStateNotifierProvider =
    StateNotifierProvider<SalahNotifier, SalahState>((ref) {
  // Rebuilt when the local day changes, so today's prayers, times and streak
  // roll over at 12 AM.
  ref.watch(dayRolloverProvider);
  
  final repo = ref.watch(salahRepositoryProvider);
  final locationService = ref.watch(locationServiceProvider);
  final notifier = SalahNotifier(repo, locationService);

  // Listen to homeStateProvider to immediately react to menstrual mode changes
  ref.listen(homeStateProvider, (previous, current) {
    if (previous?.isMenstrualModeActive != current.isMenstrualModeActive) {
      notifier.loadTodayData();
    }
  });

  return notifier;
});

final salahTodayPrayersProvider = Provider<List<PrayerEntry>>((ref) {
  return ref.watch(salahStateNotifierProvider).todayPrayers;
});

final salahStreakStateProvider = Provider<StreakResult>((ref) {
  return ref.watch(salahStateNotifierProvider).streakResult;
});

final salahCalendarNotifierProvider =
    StateNotifierProvider<SalahCalendarNotifier, SalahCalendarState>((ref) {
  final repo = ref.watch(salahRepositoryProvider);
  return SalahCalendarNotifier(repo);
});

final salahHistoryNotifierProvider =
    StateNotifierProvider<SalahHistoryNotifier, SalahHistoryState>((ref) {
  final repo = ref.watch(salahRepositoryProvider);
  return SalahHistoryNotifier(repo);
});

/// ── Dua Providers ──
final duaAssetDatasourceProvider = Provider<DuaAssetDatasource>((ref) {
  return DuaAssetDatasourceImpl();
});

final duaHiveDatasourceProvider = Provider<DuaHiveDatasource>((ref) {
  final ds = DuaHiveDatasourceImpl();
  ds.checkAndMigrateFromSqlite();
  return ds;
});

final duaRepositoryProvider = Provider<DuaRepository>((ref) {
  final assetDatasource = ref.watch(duaAssetDatasourceProvider);
  final hiveDatasource = ref.watch(duaHiveDatasourceProvider);
  return DuaRepositoryImpl(
    assetDatasource: assetDatasource,
    hiveDatasource: hiveDatasource,
  );
});

/// ── Zikr Providers ──
final zikrLocalDatasourceProvider = Provider<ZikrLocalDatasource>((ref) {
  return ZikrLocalDatasourceImpl();
});

final zikrRepositoryProvider = Provider<ZikrRepository>((ref) {
  final localDatasource = ref.watch(zikrLocalDatasourceProvider);
  return ZikrRepositoryImpl(localDatasource: localDatasource);
});

final zikrStateNotifierProvider =
    StateNotifierProvider<ZikrNotifier, ZikrState>((ref) {
  final repo = ref.watch(zikrRepositoryProvider);
  final notifier = ZikrNotifier(repo);
  ref.listen<DateTime>(dayRolloverProvider, (previous, next) {
    if (previous != next) {
      notifier.onDayRollover();
    }
  });
  return notifier;
});

final zikrHistoryStateNotifierProvider =
    StateNotifierProvider<ZikrHistoryNotifier, ZikrHistoryState>((ref) {
  final repo = ref.watch(zikrRepositoryProvider);
  final notifier = ZikrHistoryNotifier(repo);
  ref.listen(zikrStateNotifierProvider, (previous, next) => notifier.loadHistory());
  return notifier;
});

final zikrReminderStateNotifierProvider =
    StateNotifierProvider<ZikrReminderNotifier, ZikrReminderState>((ref) {
  final repo = ref.watch(zikrRepositoryProvider);
  final scheduler = ref.watch(notificationSchedulerProvider);
  final notifier = ZikrReminderNotifier(repo, scheduler);
  ref.listen(zikrStateNotifierProvider, (previous, next) {
    if (previous?.allZikrs.length != next.allZikrs.length) {
      notifier.loadReminders();
    }
  });
  return notifier;
});

/// ── Journal Providers ──
final journalLocalDataSourceProvider = Provider<JournalLocalDataSource>((ref) {
  return JournalLocalDataSourceImpl();
});

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  final localDataSource = ref.watch(journalLocalDataSourceProvider);
  return JournalRepositoryImpl(localDataSource);
});

final getJournalsUseCaseProvider = Provider<GetJournalsUseCase>((ref) {
  return GetJournalsUseCase(ref.watch(journalRepositoryProvider));
});

final searchJournalsUseCaseProvider = Provider<SearchJournalsUseCase>((ref) {
  return SearchJournalsUseCase(ref.watch(journalRepositoryProvider));
});

final deleteJournalUseCaseProvider = Provider<DeleteJournalUseCase>((ref) {
  return DeleteJournalUseCase(ref.watch(journalRepositoryProvider));
});

final createJournalUseCaseProvider = Provider<CreateJournalUseCase>((ref) {
  return CreateJournalUseCase(ref.watch(journalRepositoryProvider));
});

final updateJournalUseCaseProvider = Provider<UpdateJournalUseCase>((ref) {
  return UpdateJournalUseCase(ref.watch(journalRepositoryProvider));
});

final journalListNotifierProvider =
    StateNotifierProvider<JournalListNotifier, JournalListState>((ref) {
  return JournalListNotifier(
    ref.watch(getJournalsUseCaseProvider),
    ref.watch(searchJournalsUseCaseProvider),
    ref.watch(deleteJournalUseCaseProvider),
  );
});

final journalFormNotifierProvider =
    StateNotifierProvider<JournalFormNotifier, JournalFormState>((ref) {
  return JournalFormNotifier(
    ref.watch(createJournalUseCaseProvider),
    ref.watch(updateJournalUseCaseProvider),
  );
});

/// ── Quran Providers ──

// Datasources & Repository
final quranDatabaseProvider = Provider<QuranDatabase>((ref) {
  return QuranDatabase.instance;
});

final quranLocalDataSourceProvider = Provider<QuranLocalDatasource>((ref) {
  final db = ref.watch(quranDatabaseProvider);
  return QuranLocalDatasourceImpl(database: db);
});

final quranRepositoryProvider = Provider<QuranRepository>((ref) {
  final localDataSource = ref.watch(quranLocalDataSourceProvider);
  return QuranRepositoryImpl(localDatasource: localDataSource);
});

// Usecases
final getSurahsUsecaseProvider = Provider<GetSurahsUsecase>((ref) {
  return GetSurahsUsecase(ref.watch(quranRepositoryProvider));
});

final getSurahAyahsUsecaseProvider = Provider<GetSurahAyahsUsecase>((ref) {
  return GetSurahAyahsUsecase(ref.watch(quranRepositoryProvider));
});

final getJuzUsecaseProvider = Provider<GetJuzUsecase>((ref) {
  return GetJuzUsecase(ref.watch(quranRepositoryProvider));
});

final getPageAyahsUsecaseProvider = Provider<GetPageAyahsUsecase>((ref) {
  return GetPageAyahsUsecase(ref.watch(quranRepositoryProvider));
});

final getBookmarksUsecaseProvider = Provider<GetBookmarksUsecase>((ref) {
  return GetBookmarksUsecase(ref.watch(quranRepositoryProvider));
});

final addBookmarkUsecaseProvider = Provider<AddBookmarkUsecase>((ref) {
  return AddBookmarkUsecase(ref.watch(quranRepositoryProvider));
});

final removeBookmarkUsecaseProvider = Provider<RemoveBookmarkUsecase>((ref) {
  return RemoveBookmarkUsecase(ref.watch(quranRepositoryProvider));
});

final getReadingProgressUsecaseProvider = Provider<GetReadingProgressUsecase>((ref) {
  return GetReadingProgressUsecase(ref.watch(quranRepositoryProvider));
});

final updateReadingProgressUsecaseProvider = Provider<UpdateReadingProgressUsecase>((ref) {
  return UpdateReadingProgressUsecase(ref.watch(quranRepositoryProvider));
});

final getReadingHistoryUsecaseProvider = Provider<GetReadingHistoryUsecase>((ref) {
  return GetReadingHistoryUsecase(ref.watch(quranRepositoryProvider));
});

final recordReadingSessionUsecaseProvider = Provider<RecordReadingSessionUsecase>((ref) {
  return RecordReadingSessionUsecase(
    repository: ref.watch(quranRepositoryProvider),
    updateReadingProgressUsecase: ref.watch(updateReadingProgressUsecaseProvider),
  );
});

final getVerseOfTheDayUsecaseProvider = Provider<GetVerseOfTheDayUsecase>((ref) {
  return GetVerseOfTheDayUsecase(ref.watch(quranRepositoryProvider));
});

final calculateReadingStreakUsecaseProvider = Provider<CalculateReadingStreakUsecase>((ref) {
  return CalculateReadingStreakUsecase(ref.watch(quranRepositoryProvider));
});

final getReadingStatisticsUsecaseProvider = Provider<GetReadingStatisticsUsecase>((ref) {
  return GetReadingStatisticsUsecase(ref.watch(quranRepositoryProvider));
});

final getAyahUsecaseProvider = Provider<GetAyahUsecase>((ref) {
  return GetAyahUsecase(ref.watch(quranRepositoryProvider));
});

final calculateQuranCompletionUsecaseProvider = Provider<CalculateQuranCompletionUsecase>((ref) {
  return CalculateQuranCompletionUsecase(ref.watch(quranRepositoryProvider));
});

// Presentation Notifier Providers
final quranHomeNotifierProvider =
    StateNotifierProvider<QuranHomeNotifier, QuranHomeState>((ref) {
  return QuranHomeNotifier(
    getProgressUsecase: ref.watch(getReadingProgressUsecaseProvider),
    getVerseOfTheDayUsecase: ref.watch(getVerseOfTheDayUsecaseProvider),
    getReadingHistoryUsecase: ref.watch(getReadingHistoryUsecaseProvider),
    calculateStreakUsecase: ref.watch(calculateReadingStreakUsecaseProvider),
    getBookmarksUsecase: ref.watch(getBookmarksUsecaseProvider),
  );
});

final surahListNotifierProvider =
    StateNotifierProvider<SurahListNotifier, SurahListState>((ref) {
  return SurahListNotifier(
    getSurahsUsecase: ref.watch(getSurahsUsecaseProvider),
    getJuzUsecase: ref.watch(getJuzUsecaseProvider),
  );
});

final quranReaderNotifierProvider =
    StateNotifierProvider<QuranReaderNotifier, QuranReaderState>((ref) {
  PreferenceService? preferenceService;
  try {
    preferenceService = ref.watch(preferenceServiceProvider);
  } catch (_) {}
  return QuranReaderNotifier(
    repository: ref.watch(quranRepositoryProvider),
    getSurahAyahsUsecase: ref.watch(getSurahAyahsUsecaseProvider),
    getPageAyahsUsecase: ref.watch(getPageAyahsUsecaseProvider),
    getJuzUsecase: ref.watch(getJuzUsecaseProvider),
    addBookmarkUsecase: ref.watch(addBookmarkUsecaseProvider),
    removeBookmarkUsecase: ref.watch(removeBookmarkUsecaseProvider),
    recordReadingSessionUsecase: ref.watch(recordReadingSessionUsecaseProvider),
    preferenceService: preferenceService,
  );
});

final bookmarkNotifierProvider =
    StateNotifierProvider<BookmarkNotifier, BookmarkState>((ref) {
  return BookmarkNotifier(
    getBookmarksUsecase: ref.watch(getBookmarksUsecaseProvider),
    addBookmarkUsecase: ref.watch(addBookmarkUsecaseProvider),
    removeBookmarkUsecase: ref.watch(removeBookmarkUsecaseProvider),
    getSurahsUsecase: ref.watch(getSurahsUsecaseProvider),
    getAyahUsecase: ref.watch(getAyahUsecaseProvider),
  );
});

final readingProgressNotifierProvider =
    StateNotifierProvider<ReadingProgressNotifier, ReadingProgressState>((ref) {
  return ReadingProgressNotifier(
    getProgressUsecase: ref.watch(getReadingProgressUsecaseProvider),
    getHistoryUsecase: ref.watch(getReadingHistoryUsecaseProvider),
    calculateStreakUsecase: ref.watch(calculateReadingStreakUsecaseProvider),
    getStatisticsUsecase: ref.watch(getReadingStatisticsUsecaseProvider),
    calculateCompletionUsecase: ref.watch(calculateQuranCompletionUsecaseProvider),
    getSurahsUsecase: ref.watch(getSurahsUsecaseProvider),
  );
});

final readingGoalNotifierProvider =
    StateNotifierProvider<ReadingGoalNotifier, ReadingGoalState>((ref) {
  return ReadingGoalNotifier();
});

/// ── Reports Providers ──

/// Reports overridable clock / today provider
final reportsClockProvider = Provider<DateTime Function()>((ref) {
  return () => ref.read(dayRolloverProvider);
});

final reportsLocalDataSourceProvider = Provider<ReportsLocalDataSource>((ref) {
  final salahRepo = ref.watch(salahRepositoryProvider);
  final quranRepo = ref.watch(quranRepositoryProvider);
  final zikrRepo = ref.watch(zikrRepositoryProvider);
  final duaRepo = ref.watch(duaRepositoryProvider);
  final habitRepo = ref.watch(habitRepositoryProvider);
  final clock = ref.watch(reportsClockProvider);

  return ReportsLocalDataSourceImpl(
    salahRepository: salahRepo,
    quranRepository: quranRepo,
    zikrRepository: zikrRepo,
    duaRepository: duaRepo,
    habitRepository: habitRepo,
    clock: clock,
  );
});

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  final localDataSource = ref.watch(reportsLocalDataSourceProvider);
  return ReportsRepositoryImpl(localDataSource: localDataSource);
});

final getReportDateRangeUseCaseProvider = Provider<GetReportDateRangeUseCase>((ref) {
  return const GetReportDateRangeUseCase();
});

final getReportSummaryUseCaseProvider = Provider<GetReportSummaryUseCase>((ref) {
  final repo = ref.watch(reportsRepositoryProvider);
  return GetReportSummaryUseCase(repo);
});

final getIbadahProgressUseCaseProvider = Provider<GetIbadahProgressUseCase>((ref) {
  final repo = ref.watch(reportsRepositoryProvider);
  return GetIbadahProgressUseCase(repo);
});

final getDailyCompletionStatsUseCaseProvider = Provider<GetDailyCompletionStatsUseCase>((ref) {
  final repo = ref.watch(reportsRepositoryProvider);
  return GetDailyCompletionStatsUseCase(repo);
});

final getCompletionTrendUseCaseProvider = Provider<GetCompletionTrendUseCase>((ref) {
  final repo = ref.watch(reportsRepositoryProvider);
  return GetCompletionTrendUseCase(repo);
});

final calculateDhikrStreakUseCaseProvider = Provider<CalculateDhikrStreakUseCase>((ref) {
  return const CalculateDhikrStreakUseCase();
});

final quranDhikrReportRepositoryProvider = Provider<QuranDhikrReportRepository>((ref) {
  return QuranDhikrReportRepositoryImpl(
    quranRepository: ref.watch(quranRepositoryProvider),
    zikrRepository: ref.watch(zikrRepositoryProvider),
    quranStreakUsecase: ref.watch(calculateReadingStreakUsecaseProvider),
    quranCompletionUsecase: ref.watch(calculateQuranCompletionUsecaseProvider),
    dhikrStreakUsecase: ref.watch(calculateDhikrStreakUseCaseProvider),
    clock: ref.watch(reportsClockProvider),
  );
});

final getQuranProgressSummaryUseCaseProvider = Provider<GetQuranProgressSummaryUseCase>((ref) {
  final repo = ref.watch(quranDhikrReportRepositoryProvider);
  return GetQuranProgressSummaryUseCase(repo);
});

final getDhikrProgressSummaryUseCaseProvider = Provider<GetDhikrProgressSummaryUseCase>((ref) {
  final repo = ref.watch(quranDhikrReportRepositoryProvider);
  return GetDhikrProgressSummaryUseCase(repo);
});

final calculateOverallStreakUseCaseProvider = Provider<CalculateOverallStreakUseCase>((ref) {
  return const CalculateOverallStreakUseCase();
});

final getOverallStreakUseCaseProvider = Provider<GetOverallStreakUseCase>((ref) {
  return GetOverallStreakUseCase(
    repository: ref.watch(reportsRepositoryProvider),
    calculateStreakUseCase: ref.watch(calculateOverallStreakUseCaseProvider),
  );
});

final getOverallProgressSummaryUseCaseProvider = Provider<GetOverallProgressSummaryUseCase>((ref) {
  return GetOverallProgressSummaryUseCase(
    repository: ref.watch(reportsRepositoryProvider),
    calculateStreakUseCase: ref.watch(calculateOverallStreakUseCaseProvider),
  );
});

final getAchievementsUseCaseProvider = Provider<GetAchievementsUseCase>((ref) {
  return GetAchievementsUseCase(
    repository: ref.watch(reportsRepositoryProvider),
    calculateStreakUseCase: ref.watch(calculateOverallStreakUseCaseProvider),
  );
});

final getShareCardDataUseCaseProvider = Provider<GetShareCardDataUseCase>((ref) {
  return GetShareCardDataUseCase(
    repository: ref.watch(reportsRepositoryProvider),
    calculateStreakUseCase: ref.watch(calculateOverallStreakUseCaseProvider),
  );
});

final shareCardExporterProvider = Provider<ShareCardExporter>((ref) {
  return const DefaultShareCardExporter();
});

/// Notifications Module Providers
final permissionServiceProvider = Provider<PermissionService>((ref) {
  return PermissionServiceImpl();
});

final notificationLocalDataSourceProvider =
    Provider<NotificationLocalDataSource>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return NotificationLocalDataSourceImpl(prefs);
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final localDataSource = ref.watch(notificationLocalDataSourceProvider);
  return NotificationRepositoryImpl(localDataSource);
});

final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) {
  final gateway = NotificationService().gateway;
  final permissions = ref.watch(permissionServiceProvider);
  final prefs = ref.watch(preferenceServiceProvider);
  final location = ref.watch(locationServiceProvider);
  final zikrRepo = ref.watch(zikrRepositoryProvider);
  final notifRepo = ref.watch(notificationRepositoryProvider);
  final dailyStats = ref.watch(getDailyCompletionStatsUseCaseProvider);
  final overallStreak = ref.watch(getOverallStreakUseCaseProvider);
  final dhikrSummary = ref.watch(getDhikrProgressSummaryUseCaseProvider);

  return NotificationScheduler(
    gateway: gateway,
    permissionService: permissions,
    preferenceService: prefs,
    locationService: location,
    zikrRepository: zikrRepo,
    notificationRepository: notifRepo,
    dailyStatsUseCase: dailyStats,
    overallStreakUseCase: overallStreak,
    dhikrSummaryUseCase: dhikrSummary,
  );
});



