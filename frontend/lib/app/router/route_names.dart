abstract class RouteNames {
  static const String splash = 'splash';
  static const String splashPath = '/';

  static const String welcome = 'welcome';
  static const String welcomePath = '/welcome';

  static const String login = 'login';
  static const String loginPath = '/login';

  static const String signup = 'signup';
  static const String signupPath = '/signup';

  static const String verifyEmail = 'verifyEmail';
  static const String verifyEmailPath = '/verify-email';

  static const String forgotPassword = 'forgotPassword';
  static const String forgotPasswordPath = '/forgot-password';

  static const String resetPassword = 'resetPassword';
  static const String resetPasswordPath = '/reset-password';

  static const String resetPasswordSuccess = 'resetPasswordSuccess';
  static const String resetPasswordSuccessPath = '/reset-password-success';

  static const String chooseGender = 'chooseGender';
  static const String chooseGenderPath = '/choose-gender';

  static const String home = 'home';
  static const String homePath = '/home';

  // Bottom Nav Tab Routes & Paths
  static const String namaz = 'namaz';
  static const String namazPath = '/namaz';

  static const String dua = 'dua';
  static const String duaPath = '/dua';

  static const String duaCategories = 'duaCategories';
  static const String duaCategoriesPath = '/dua';

  static const String duaList = 'duaList';
  static const String duaListPath = '/dua/list';

  static const String duaDetail = 'duaDetail';
  static const String duaDetailPath = '/dua/detail';

  static const String myDuas = 'myDuas';
  static const String myDuasPath = '/dua/my-duas';

  static const String addCustomDua = 'addCustomDua';
  static const String addCustomDuaPath = '/dua/my-duas/add';

  static const String progress = 'progress';
  static const String progressPath = '/progress';

  // Reports Module Routes
  static const String reports = 'reports';
  static const String reportsPath = '/reports';
  static const String reportDetail = 'reportDetail';
  static const String reportDetailPath = '/reports/detail/:type';
  static const String quranDhikr = 'quranDhikr';
  static const String quranDhikrPath = '/progress/quran-dhikr';
  static const String achievements = 'achievements';
  static const String achievementsPath = '/progress/achievements';
  static const String shareProgress = 'shareProgress';
  static const String shareProgressPath = '/progress/share';
  static const String overview = 'overview';
  static const String overviewPath = '/progress/overview';
  static const String prayer = 'prayer';
  static const String prayerPath = '/progress/prayer';

  static const String profile = 'profile';
  static const String profilePath = '/profile';
  static const String editProfile = 'editProfile';
  static const String editProfilePath = '/profile/edit';

  // Tab Labels
  static const String tabHomeLabel = 'Home';
  static const String tabNamazLabel = 'Namaz';
  static const String tabDuaLabel = 'Dua';
  static const String tabProgressLabel = 'Progress';
  static const String tabProfileLabel = 'Profile';

  // Phase 3 Routes
  static const String settings = 'settings';
  static const String settingsPath = '/settings';

  static const String qibla = 'qibla';
  static const String qiblaPath = '/qibla';

  static const String notifications = 'notifications';
  static const String notificationsPath = '/notifications';

  static const String notificationSettings = 'notificationSettings';
  static const String notificationSettingsPath = '/settings/notifications';

  static const String contributors = 'contributors';
  static const String contributorsPath = '/contributors';

  static const String shareSuggestion = 'shareSuggestion';
  static const String shareSuggestionPath = '/settings/suggestion';

  static const String contributorDetails = 'contributorDetails';
  static const String contributorDetailsPath = '/contributors/:id';

  static const String permissionOnboarding = 'permissionOnboarding';
  static const String permissionOnboardingPath = '/permission-onboarding';

  static const String salah = 'salah';
  static const String salahPath = '/salah';

  static const String salahDetail = 'salahDetail';
  static const String salahDetailPath = '/salah/:salahName';

  static const String salahCalendar = 'salahCalendar';
  static const String salahCalendarPath = '/salah-calendar';

  static const String salahHistory = 'salahHistory';
  static const String salahHistoryPath = '/salah-history';

  static const String naflPrayers = 'naflPrayers';
  static const String naflPrayersPath = '/salah/nafl';

  static const String naflPrayerDetails = 'naflPrayerDetails';
  static const String naflPrayerDetailsPath = '/salah/nafl/:prayerId';

  // Quran Module Routes
  static const String quran = 'quran';
  static const String quranPath = '/quran';
  static const String quranHome = 'quranHome';
  static const String quranHomePath = '/quran';
  static const String quranSurahList = 'quranSurahList';
  static const String quranSurahListPath = '/quran/surahs';
  static const String quranReader = 'quranReader';
  static const String quranReaderPath = '/quran/reader';
  static const String quranBookmarks = 'quranBookmarks';
  static const String quranBookmarksPath = '/quran/bookmarks';
  static const String quranProgress = 'quranProgress';
  static const String quranProgressPath = '/quran/progress';
  static const String quranGoals = 'quranGoals';
  static const String quranGoalsPath = '/quran/goals';
  static const String quranCreateGoal = 'quranCreateGoal';
  static const String quranCreateGoalPath = '/quran/goals/create';

  static const String zikr = 'zikr';
  static const String zikrPath = '/zikr';

  static const String myZikr = 'myZikr';
  static const String myZikrPath = '/zikr/my-zikr';

  static const String zikrCounter = 'zikrCounter';
  static const String zikrCounterPath = '/zikr/counter';

  static const String zikrHistory = 'zikrHistory';
  static const String zikrHistoryPath = '/zikr/history';

  static const String zikrReminders = 'zikrReminders';
  static const String zikrRemindersPath = '/zikr/reminders';

  static const String nawafil = 'nawafil';
  static const String nawafilPath = '/nawafil';

  static const String dailyHabits = 'dailyHabits';
  static const String dailyHabitsPath = '/daily-habits';

  static const String habitDashboard = 'habitDashboard';
  static const String habitDashboardPath = '/habits';

  static const String habitDetails = 'habitDetails';
  static const String habitDetailsPath = '/habits/detail/:id';

  static const String habitHistory = 'habitHistory';
  static const String habitHistoryPath = '/habits/history/:id';

  static const String habitStreakInsights = 'habitStreakInsights';
  static const String habitStreakInsightsPath = '/habits/streak-insights';
  static const String habitStreakInsightsDetailPath =
      '/habits/streak-insights/:id';

  static const String addHabit = 'addHabit';
  static const String addHabitPath = '/habits/add';

  static const String editHabit = 'editHabit';
  static const String editHabitPath = '/habits/edit/:id';

  static const String selfReflection = 'selfReflection';
  static const String selfReflectionPath = '/self-reflection';

  static const String fasting = 'fasting';
  static const String fastingPath = '/fasting';

  static const String journalList = 'journalList';
  static const String journalListPath = '/journal';

  static const String journalNew = 'journalNew';
  static const String journalNewPath = '/journal/new';

  static const String journalView = 'journalView';
  static const String journalViewPath = '/journal/view/:id';

  static const String journalEdit = 'journalEdit';
  static const String journalEditPath = '/journal/edit/:id';

  static const String menstrualMode = 'menstrualMode';
  static const String menstrualModePath = '/menstrual-mode';
}
