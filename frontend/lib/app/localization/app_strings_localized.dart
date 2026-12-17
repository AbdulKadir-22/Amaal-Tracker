import '../../constants/enums/app_language.dart';

class LocalizedStrings {
  final String welcomeTitle;
  final String welcomeSubtitle;
  final String feature1Title;
  final String feature1Sub;
  final String feature2Title;
  final String feature2Sub;
  final String feature3Title;
  final String feature3Sub;
  final String getStarted;
  final String alreadyHaveAccount;
  final String privacyNotice;
  final String skipSignup;
  final String guestNameModalTitle;
  final String guestNameModalSubtitle;
  final String guestNameLabel;
  final String guestNameHint;
  final String guestNameEmptyError;
  final String guestNameTooShortError;
  final String guestNameTooLongError;
  final String cancel;
  final String guestSignInOrCreateAccount;
  final String guestSignInSubtitle;
  final String guestModeBadge;
  final String guestNoEmail;

  // Auth Strings
  final String welcomeBack;
  final String loginSubTitle;
  final String createYourAccount;
  final String signUpSubTitle;
  final String emailLabel;
  final String emailHint;
  final String nameLabel;
  final String nameHint;
  final String passwordLabel;
  final String passwordHint;
  final String confirmPasswordLabel;
  final String confirmPasswordHint;
  final String forgotPassword;
  final String loginButton;
  final String createAccountButton;
  final String orDivider;
  final String continueWithGoogle;
  final String privacyBoxTitle;
  final String privacyBoxSub;
  final String dontHaveAccount;
  final String signUp;
  final String alreadyHaveAccountLink;
  final String loginLink;

  // Email Verification Strings
  final String verifyYourEmail;
  final String verificationCodeSentTo;
  final String enterDigitCode;
  final String resendCodeIn;
  final String verifyAndContinue;
  final String didntReceiveEmail;
  final String resendCode;
  final String codeMustBe6Digits;
  final String invalidVerificationCode;
  final String verificationCodeResent;

  // Forgot & Reset Password Strings
  final String forgotPasswordTitle;
  final String forgotPasswordSub;
  final String passwordResetInfoCard;
  final String rememberYourPassword;
  final String sendResetLink;
  final String backToLogin;

  final String resetYourPassword;
  final String resetPasswordSub;
  final String newPasswordLabel;
  final String newPasswordHint;
  final String confirmNewPasswordLabel;
  final String confirmNewPasswordHint;
  final String passwordStrengthLabel;
  final String passwordStrengthWeak;
  final String passwordStrengthFair;
  final String passwordStrengthGood;
  final String passwordStrengthStrong;
  final String passwordsMatch;
  final String passwordsDoNotMatch;
  final String resetPasswordButton;
  final String signedOutFromDevicesInfo;
  final String needHelp;
  final String contactSupport;
  final String passwordResetSuccess;
  final String passwordResetSuccessTitle;
  final String passwordResetSuccessSub;
  final String accountIsSecureTitle;
  final String loginWithNewPasswordSub;
  final String goToLogin;
  final String backToHome;
  final String emailNotFound;

  // Validation & States
  final String invalidEmail;
  final String invalidPassword;
  final String passwordMismatch;
  final String nameRequired;

  // Home Placeholder
  final String logout;

  // Gender Selection Strings
  final String chooseYourGenderTitlePrefix;
  final String chooseYourGenderTitleHighlight;
  final String chooseGenderSub;
  final String male;
  final String female;
  final String selectIfMale;
  final String selectIfFemale;
  final String continueButton;
  final String genderPrivacyTitle;
  final String genderPrivacySub;

  // Nav Bar Strings
  final String navHome;
  final String navNamaz;
  final String navDua;
  final String navProgress;
  final String navProfile;

  // Qibla Strings
  final String qiblaTitle;
  final String qiblaSubTitle;
  final String qiblaCardPrefix;
  final String qiblaCardSuffix;
  final String qiblaFacingStatus;
  final String yourLocation;
  final String currentLocationPlaceholder;
  final String tapToRefresh;
  final String accuracy;
  final String accuracyHigh;
  final String accuracyMedium;
  final String accuracyLow;
  final String locationPermissionDenied;
  final String sensorUnavailable;

  // Home Screen
  final String homeGreetingSmall;
  final String homeGreetingLarge;
  final String homeGreetingSubtext;
  final String homeRamadanGreetingLarge;
  final String homeRamadanGreetingSubtext;
  final String homeDailyProgress;
  final String homeKeepGoing;
  final String homeRamadanKeepGoing;
  final String homeComplete;
  final String homeStreak;
  final String homeStreakDays;
  final String homeEnableLocation;
  final String homeLocationNotice;
  final String homeMashaAllah;
  final String homeTodaysSalah;
  final String homeSalahPaused;
  final String homeSalahPausedInfo;
  final String prayerFajr;
  final String prayerDhuhr;
  final String prayerAsr;
  final String prayerMaghrib;
  final String prayerIsha;
  final String homeViewAll;
  final String homeTodaysIbadah;
  final String homeOtherIbadahActive;
  final String homeActive;
  final String homeRamadanProgress;
  final String homeFastingDay;
  final String homeSuhoorEnd;
  final String homeIftarTime;
  final String homeTimeLeft;
  final String homeQuran;
  final String homeQuranSubtitle;
  final String homeZikr;
  final String homeZikrSubtitle;
  final String homeDua;
  final String homeDuaSubtitle;
  final String homeDailyHabits;
  final String homeDailyHabitsSubtitle;
  final String homeIbadahLog;
  final String homeIbadahLogSubtitle;
  final String homeNotes;
  final String homeNotesSubtitle;
  final String homeProfile;
  final String homeProfileSubtitle;
  final String homeJournal;
  final String homeJournalSubtitle;
  final String homeDuaShareMessage;
  final String homeDuaEmpty;
  final String homeDuaEmptySub;
  final String homeMenstrualCalendarTitle;
  final String homeMenstrualNoDaysYet;
  final String homeMenstrualNoDaysSub;
  final String homeDownloadDuaSuccess;
  final String homeDownloadDuaError;
  final String homeDownloadDuaPermission;
  final String homeShareDuaError;
  final String homeShareDuaSubject;
  final String shareProgressMessage;
  final String shareProgressSubject;
  final String shareProgressDownloadSuccess;
  final String shareProgressDownloadError;
  final String shareProgressShareError;
  final String homeSalahNoLocationTitle;
  final String homeSalahNoLocationSub;
  final String homeSalahEnableLocationCta;
  final String homeSalahTimeUnknown;
  final String homeMenstrualMode;
  final String homeMenstrualModeSubtitle;
  final String homeMenstrualActiveLabel;
  final String homeMenstrualStarted;
  final String homeMenstrualExpectedEnd;
  final String homeMenstrualDaysTotal;
  final String homeMenstrualSalahPaused;
  final String homeMenstrualSalahPausedDetail;
  final String homeMenstrualSalahWillResume;
  final String homeMenstrualRemember;
  final String homeMenstrualRememberText;
  final String homeMenstrualPeriodEnded;
  final String homeMenstrualPeriodEndedSubtitle;
  final String homeMenstrualEndMode;
  final String homeMenstrualViewCalendar;
  final String homeRamadanMode;
  final String homeRamadanModeSubtitle;
  final String homeRamadanModeActive;
  final String homeEndDay;
  final String homeEndDaySummary;

  // Quran Strings
  final String quranTitle;
  final String quranHeaderGreeting;
  final String quranHeaderPraise;
  final String quranHeaderSubtitle;
  final String continueReading;
  final String startReading;
  final String startButton;
  final String lastReadPrefix;
  final String pagePrefix;
  final String juzPrefix;
  final String readQuranTitle;
  final String readQuranSubtitle;
  final String juzTitle;
  final String juzSubtitle;
  final String readingGoalTitle;
  final String readingGoalSubtitle;
  final String surahsTitle;
  final String surahsSubtitle;
  final String bookmarksTitle;
  final String bookmarksSubtitle;
  final String lastReadTitle;
  final String lastReadSubtitle;
  final String todaysProgress;
  final String viewAll;
  final String pagesRead;
  final String ayahsRead;
  final String surahCompleted;
  final String dayStreak;
  final String verseOfTheDay;
  final String readMore;
  final String quranRetry;
  final String quranComingSoon;
  final String quranSurahListTitle;
  final String quranSurahListSubtitle;
  final String quranSearchSurahHint;
  final String quranTabSurah;
  final String quranTabJuz;
  final String quranAllSurahs;
  final String quranAllJuz;
  final String quranSortNumberAsc;
  final String quranSortNumberDesc;
  final String quranAyahsUnit;
  final String quranAyahUnit;
  final String quranMeccan;
  final String quranMedinan;
  final String quranNoSurahsFound;
  final String quranNoJuzFound;
  final String quranLoadError;
  final String quranStartsAt;

  // Quran Reader Strings
  final String readingSessionTitle;
  final String mushafViewTitle;
  final String surahDropdownLabel;
  final String pageDropdownLabel;
  final String juzDropdownLabel;
  final String previousButtonLabel;
  final String goToButtonLabel;
  final String playButtonLabel;
  final String nextButtonLabel;
  final String settingsButtonLabel;
  final String audioComingSoon;
  final String viewModeSetting;
  final String viewModeAyahList;
  final String viewModeMushaf;
  final String fontSizeSetting;
  final String showTranslationSetting;
  final String resetDefaults;
  final String copyArabic;
  final String copyArabicAndTranslation;
  final String shareAyah;
  final String setAsLastRead;
  final String bookmarkAdded;
  final String bookmarkRemoved;
  final String lastReadSet;
  final String goToAyah;
  final String goToPage;
  final String goToJuz;
  final String invalidAyahNumber;
  final String invalidPageNumber;
  final String invalidJuzNumber;
  final String readerErrorTitle;
  final String switchViewMode;
  final String copyPosition;
  final String copiedToClipboard;

  // Bookmarks & Progress Strings (Phase 6)
  final String saveCurrentVerse;
  final String noBookmarksTitle;
  final String noBookmarksSubtitle;
  final String browseSurahs;
  final String undo;
  final String editNote;
  final String recentTabLabel;
  final String myProgressTitle;
  final String quranJourneySubtitle;
  final String youHaveRead;
  final String surahsRead;
  final String juzCompleted;
  final String surahProgress;
  final String readingHistory;
  final String completionProgress;
  final String noReadingSessions;
  final String recentSessions;
  final String keepGoingTitle;
  final String keepGoingSubtitle;
  final String loadMore;

  // Reports Module
  final String reportsTitle;
  final String reportsSubtitle;
  final String progressSectionTitle;
  final String progressSectionSubtitle;

  final String progressTabOverview;
  final String progressTabReports;
  final String progressTabPrayer;
  final String progressTabQuranDhikr;
  final String progressTabAchievements;
  final String progressTabShare;

  final String periodDaily;
  final String periodWeekly;
  final String periodMonthly;
  final String periodYearly;

  final String dailyOverview;
  final String weeklyOverview;
  final String monthlyOverview;
  final String yearlyOverview;
  final String completed;
  final String missed;
  final String skipped;
  final String pending;
  final String pendingToday;

  final String ibadahProgress;
  final String viewDetails;
  final String ibadahSalah;
  final String ibadahQuran;
  final String ibadahDhikr;
  final String ibadahDuas;
  final String ibadahHabits;
  final String noGoal;
  final String noData;

  final String completionTrend;
  final String last7Days;
  final String thisWeek;
  final String thisMonth;
  final String thisYear;

  final String reportQuote1;
  final String reportQuote2;
  final String reportQuote3;

  final String reportsEmptyTitle;
  final String reportsEmptyMessage;
  final String reportsErrorTitle;
  final String reportsErrorMessage;
  final String reportsRetry;
  final String comingSoon;
  final String reportDetailStubTitle;
  final String reportDetailStubMessage;

  // Report Detail Strings
  final String today;
  final String todayProgress;
  final String thisWeekProgress;
  final String thisMonthProgress;
  final String thisYearProgress;
  final String perfectDays;
  final String bestDay;
  final String goalMetDays;
  final String averagePerDay;
  final String activeDays;
  final String totalCount;
  final String prayersCompleted;
  final String habitsCompleted;
  final String targetGoal;
  final String activityHistory;
  final String showMore;
  final String showLess;
  final String noHistoryFound;
  final String noGoalSetBanner;
  final String activityTrend;
  final String prayersUnit;
  final String pagesUnit;
  final String countUnit;
  final String duasUnit;
  final String habitsUnit;
  final String quranDhikrSubtitle;
  final String quranProgress;
  final String dhikrProgress;
  final String pagesToday;
  final String currentStreak;
  final String recentReading;
  final String pgsUnit;
  final String todaysCount;
  final String dailyCountLast7Days;
  final String quranDhikrQuote;
  final String daysUnit;
  final String noGoalSet;

  // Master Notifications
  final String receiveNoNotifications;
  final String receiveNoNotificationsSubtitle;
  final String masterToggleDisabledHint;

  // Sponsor Modal Strings
  final String sponsorModalTitle;
  final String sponsorModalSubtitle;
  final String sponsorModalButton;

  const LocalizedStrings({
    required this.welcomeTitle,
    required this.welcomeSubtitle,
    required this.feature1Title,
    required this.feature1Sub,
    required this.feature2Title,
    required this.feature2Sub,
    required this.feature3Title,
    required this.feature3Sub,
    required this.getStarted,
    required this.alreadyHaveAccount,
    required this.privacyNotice,
    required this.skipSignup,
    required this.guestNameModalTitle,
    required this.guestNameModalSubtitle,
    required this.guestNameLabel,
    required this.guestNameHint,
    required this.guestNameEmptyError,
    required this.guestNameTooShortError,
    required this.guestNameTooLongError,
    required this.cancel,
    required this.guestSignInOrCreateAccount,
    required this.guestSignInSubtitle,
    required this.guestModeBadge,
    required this.guestNoEmail,
    required this.welcomeBack,
    required this.loginSubTitle,
    required this.createYourAccount,
    required this.signUpSubTitle,
    required this.emailLabel,
    required this.emailHint,
    required this.nameLabel,
    required this.nameHint,
    required this.passwordLabel,
    required this.passwordHint,
    required this.confirmPasswordLabel,
    required this.confirmPasswordHint,
    required this.forgotPassword,
    required this.loginButton,
    required this.createAccountButton,
    required this.orDivider,
    required this.continueWithGoogle,
    required this.privacyBoxTitle,
    required this.privacyBoxSub,
    required this.dontHaveAccount,
    required this.signUp,
    required this.alreadyHaveAccountLink,
    required this.loginLink,
    required this.verifyYourEmail,
    required this.verificationCodeSentTo,
    required this.enterDigitCode,
    required this.resendCodeIn,
    required this.verifyAndContinue,
    required this.didntReceiveEmail,
    required this.resendCode,
    required this.codeMustBe6Digits,
    required this.invalidVerificationCode,
    required this.verificationCodeResent,
    required this.forgotPasswordTitle,
    required this.forgotPasswordSub,
    required this.passwordResetInfoCard,
    required this.rememberYourPassword,
    required this.sendResetLink,
    required this.backToLogin,
    required this.resetYourPassword,
    required this.resetPasswordSub,
    required this.newPasswordLabel,
    required this.newPasswordHint,
    required this.confirmNewPasswordLabel,
    required this.confirmNewPasswordHint,
    required this.passwordStrengthLabel,
    required this.passwordStrengthWeak,
    required this.passwordStrengthFair,
    required this.passwordStrengthGood,
    required this.passwordStrengthStrong,
    required this.passwordsMatch,
    required this.passwordsDoNotMatch,
    required this.resetPasswordButton,
    required this.signedOutFromDevicesInfo,
    required this.needHelp,
    required this.contactSupport,
    required this.passwordResetSuccess,
    required this.passwordResetSuccessTitle,
    required this.passwordResetSuccessSub,
    required this.accountIsSecureTitle,
    required this.loginWithNewPasswordSub,
    required this.goToLogin,
    required this.backToHome,
    required this.emailNotFound,
    required this.invalidEmail,
    required this.invalidPassword,
    required this.passwordMismatch,
    required this.nameRequired,
    required this.logout,
    required this.chooseYourGenderTitlePrefix,
    required this.chooseYourGenderTitleHighlight,
    required this.chooseGenderSub,
    required this.male,
    required this.female,
    required this.selectIfMale,
    required this.selectIfFemale,
    required this.continueButton,
    required this.genderPrivacyTitle,
    required this.genderPrivacySub,
    required this.navHome,
    required this.navNamaz,
    required this.navDua,
    required this.navProgress,
    required this.navProfile,
    required this.qiblaTitle,
    required this.qiblaSubTitle,
    required this.qiblaCardPrefix,
    required this.qiblaCardSuffix,
    required this.qiblaFacingStatus,
    required this.yourLocation,
    required this.currentLocationPlaceholder,
    required this.tapToRefresh,
    required this.accuracy,
    required this.accuracyHigh,
    required this.accuracyMedium,
    required this.accuracyLow,
    required this.locationPermissionDenied,
    required this.sensorUnavailable,
    required this.homeGreetingSmall,
    required this.homeGreetingLarge,
    required this.homeGreetingSubtext,
    required this.homeRamadanGreetingLarge,
    required this.homeRamadanGreetingSubtext,
    required this.homeDailyProgress,
    required this.homeKeepGoing,
    required this.homeRamadanKeepGoing,
    required this.homeComplete,
    required this.homeStreak,
    required this.homeStreakDays,
    required this.homeEnableLocation,
    required this.homeLocationNotice,
    required this.homeMashaAllah,
    required this.homeTodaysSalah,
    required this.homeSalahPaused,
    required this.homeSalahPausedInfo,
    required this.prayerFajr,
    required this.prayerDhuhr,
    required this.prayerAsr,
    required this.prayerMaghrib,
    required this.prayerIsha,
    required this.homeViewAll,
    required this.homeTodaysIbadah,
    required this.homeOtherIbadahActive,
    required this.homeActive,
    required this.homeRamadanProgress,
    required this.homeFastingDay,
    required this.homeSuhoorEnd,
    required this.homeIftarTime,
    required this.homeTimeLeft,
    required this.homeQuran,
    required this.homeQuranSubtitle,
    required this.homeZikr,
    required this.homeZikrSubtitle,
    required this.homeDua,
    required this.homeDuaSubtitle,
    required this.homeDailyHabits,
    required this.homeDailyHabitsSubtitle,
    required this.homeIbadahLog,
    required this.homeIbadahLogSubtitle,
    required this.homeNotes,
    required this.homeNotesSubtitle,
    required this.homeProfile,
    required this.homeProfileSubtitle,
    required this.homeJournal,
    required this.homeJournalSubtitle,
    required this.homeDuaShareMessage,
    required this.homeDuaEmpty,
    required this.homeDuaEmptySub,
    required this.homeMenstrualCalendarTitle,
    required this.homeMenstrualNoDaysYet,
    required this.homeMenstrualNoDaysSub,
    required this.homeDownloadDuaSuccess,
    required this.homeDownloadDuaError,
    required this.homeDownloadDuaPermission,
    required this.homeShareDuaError,
    required this.homeShareDuaSubject,
    required this.shareProgressMessage,
    required this.shareProgressSubject,
    required this.shareProgressDownloadSuccess,
    required this.shareProgressDownloadError,
    required this.shareProgressShareError,
    required this.homeSalahNoLocationTitle,
    required this.homeSalahNoLocationSub,
    required this.homeSalahEnableLocationCta,
    required this.homeSalahTimeUnknown,
    required this.homeMenstrualMode,
    required this.homeMenstrualModeSubtitle,
    required this.homeMenstrualActiveLabel,
    required this.homeMenstrualStarted,
    required this.homeMenstrualExpectedEnd,
    required this.homeMenstrualDaysTotal,
    required this.homeMenstrualSalahPaused,
    required this.homeMenstrualSalahPausedDetail,
    required this.homeMenstrualSalahWillResume,
    required this.homeMenstrualRemember,
    required this.homeMenstrualRememberText,
    required this.homeMenstrualPeriodEnded,
    required this.homeMenstrualPeriodEndedSubtitle,
    required this.homeMenstrualEndMode,
    required this.homeMenstrualViewCalendar,
    required this.homeRamadanMode,
    required this.homeRamadanModeSubtitle,
    required this.homeRamadanModeActive,
    required this.homeEndDay,
    required this.homeEndDaySummary,
    required this.quranTitle,
    required this.quranHeaderGreeting,
    required this.quranHeaderPraise,
    required this.quranHeaderSubtitle,
    required this.continueReading,
    required this.startReading,
    required this.startButton,
    required this.lastReadPrefix,
    required this.pagePrefix,
    required this.juzPrefix,
    required this.readQuranTitle,
    required this.readQuranSubtitle,
    required this.juzTitle,
    required this.juzSubtitle,
    required this.readingGoalTitle,
    required this.readingGoalSubtitle,
    required this.surahsTitle,
    required this.surahsSubtitle,
    required this.bookmarksTitle,
    required this.bookmarksSubtitle,
    required this.lastReadTitle,
    required this.lastReadSubtitle,
    required this.todaysProgress,
    required this.viewAll,
    required this.pagesRead,
    required this.ayahsRead,
    required this.surahCompleted,
    required this.dayStreak,
    required this.verseOfTheDay,
    required this.readMore,
    required this.quranRetry,
    required this.quranComingSoon,
    required this.quranSurahListTitle,
    required this.quranSurahListSubtitle,
    required this.quranSearchSurahHint,
    required this.quranTabSurah,
    required this.quranTabJuz,
    required this.quranAllSurahs,
    required this.quranAllJuz,
    required this.quranSortNumberAsc,
    required this.quranSortNumberDesc,
    required this.quranAyahsUnit,
    required this.quranAyahUnit,
    required this.quranMeccan,
    required this.quranMedinan,
    required this.quranNoSurahsFound,
    required this.quranNoJuzFound,
    required this.quranLoadError,
    required this.quranStartsAt,
    required this.readingSessionTitle,
    required this.mushafViewTitle,
    required this.surahDropdownLabel,
    required this.pageDropdownLabel,
    required this.juzDropdownLabel,
    required this.previousButtonLabel,
    required this.goToButtonLabel,
    required this.playButtonLabel,
    required this.nextButtonLabel,
    required this.settingsButtonLabel,
    required this.audioComingSoon,
    required this.viewModeSetting,
    required this.viewModeAyahList,
    required this.viewModeMushaf,
    required this.fontSizeSetting,
    required this.showTranslationSetting,
    required this.resetDefaults,
    required this.copyArabic,
    required this.copyArabicAndTranslation,
    required this.shareAyah,
    required this.setAsLastRead,
    required this.bookmarkAdded,
    required this.bookmarkRemoved,
    required this.lastReadSet,
    required this.goToAyah,
    required this.goToPage,
    required this.goToJuz,
    required this.invalidAyahNumber,
    required this.invalidPageNumber,
    required this.invalidJuzNumber,
    required this.readerErrorTitle,
    required this.switchViewMode,
    required this.copyPosition,
    required this.copiedToClipboard,
    required this.saveCurrentVerse,
    required this.noBookmarksTitle,
    required this.noBookmarksSubtitle,
    required this.browseSurahs,
    required this.undo,
    required this.editNote,
    required this.recentTabLabel,
    required this.myProgressTitle,
    required this.quranJourneySubtitle,
    required this.youHaveRead,
    required this.surahsRead,
    required this.juzCompleted,
    required this.surahProgress,
    required this.readingHistory,
    required this.completionProgress,
    required this.noReadingSessions,
    required this.recentSessions,
    required this.keepGoingTitle,
    required this.keepGoingSubtitle,
    required this.loadMore,
    required this.reportsTitle,
    required this.reportsSubtitle,
    required this.progressSectionTitle,
    required this.progressSectionSubtitle,
    required this.progressTabOverview,
    required this.progressTabReports,
    required this.progressTabPrayer,
    required this.progressTabQuranDhikr,
    required this.progressTabAchievements,
    required this.progressTabShare,
    required this.periodDaily,
    required this.periodWeekly,
    required this.periodMonthly,
    required this.periodYearly,
    required this.dailyOverview,
    required this.weeklyOverview,
    required this.monthlyOverview,
    required this.yearlyOverview,
    required this.completed,
    required this.missed,
    required this.skipped,
    required this.pending,
    required this.pendingToday,
    required this.ibadahProgress,
    required this.viewDetails,
    required this.ibadahSalah,
    required this.ibadahQuran,
    required this.ibadahDhikr,
    required this.ibadahDuas,
    required this.ibadahHabits,
    required this.noGoal,
    required this.noData,
    required this.completionTrend,
    required this.last7Days,
    required this.thisWeek,
    required this.thisMonth,
    required this.thisYear,
    required this.reportQuote1,
    required this.reportQuote2,
    required this.reportQuote3,
    required this.reportsEmptyTitle,
    required this.reportsEmptyMessage,
    required this.reportsErrorTitle,
    required this.reportsErrorMessage,
    required this.reportsRetry,
    required this.comingSoon,
    required this.today,
    required this.reportDetailStubTitle,
    required this.reportDetailStubMessage,
    required this.todayProgress,
    required this.thisWeekProgress,
    required this.thisMonthProgress,
    required this.thisYearProgress,
    required this.perfectDays,
    required this.bestDay,
    required this.goalMetDays,
    required this.averagePerDay,
    required this.activeDays,
    required this.totalCount,
    required this.prayersCompleted,
    required this.habitsCompleted,
    required this.targetGoal,
    required this.activityHistory,
    required this.showMore,
    required this.showLess,
    required this.noHistoryFound,
    required this.noGoalSetBanner,
    required this.activityTrend,
    required this.prayersUnit,
    required this.pagesUnit,
    required this.countUnit,
    required this.duasUnit,
    required this.habitsUnit,
    required this.quranDhikrSubtitle,
    required this.quranProgress,
    required this.dhikrProgress,
    required this.pagesToday,
    required this.currentStreak,
    required this.recentReading,
    required this.pgsUnit,
    required this.todaysCount,
    required this.dailyCountLast7Days,
    required this.quranDhikrQuote,
    required this.daysUnit,
    required this.noGoalSet,
    required this.receiveNoNotifications,
    required this.receiveNoNotificationsSubtitle,
    required this.masterToggleDisabledHint,
    required this.sponsorModalTitle,
    required this.sponsorModalSubtitle,
    required this.sponsorModalButton,
  });


  static const Map<AppLanguage, LocalizedStrings> values = {
    AppLanguage.english: LocalizedStrings(
      welcomeTitle: 'Welcome to\nAmaal Tracker',
      welcomeSubtitle:
          'Track your ibadah, reflect on your journey\nand grow spiritually every single day.',
      feature1Title: 'Track Ibadah',
      feature1Sub: 'Build consistency in your worship',
      feature2Title: 'Read & Learn',
      feature2Sub: 'Quran, Health, Duas & more',
      feature3Title: 'Track Progress',
      feature3Sub: 'Track progress & become better everyday',
      getStarted: 'Get Started',
      alreadyHaveAccount: 'I Already Have an Account',
      privacyNotice: 'Your data is private and secure',
      skipSignup: 'Skip Signup',
      guestNameModalTitle: 'Welcome, Guest',
      guestNameModalSubtitle:
          'Please enter your name so we can personalize your experience.',
      guestNameLabel: 'Your Name',
      guestNameHint: 'e.g. Abdullah',
      guestNameEmptyError: 'Please enter your name',
      guestNameTooShortError: 'Name must be at least 2 characters',
      guestNameTooLongError: 'Name cannot exceed 40 characters',
      cancel: 'Cancel',
      guestSignInOrCreateAccount: 'Sign in / Create account',
      guestSignInSubtitle: 'Sync your data and access account features',
      guestModeBadge: 'Guest Mode',
      guestNoEmail: 'Not signed in (Guest)',
      welcomeBack: 'Welcome back',
      loginSubTitle: 'Login to continue your spiritual journey',
      createYourAccount: 'Create your account',
      signUpSubTitle: 'Join Amaal Tracker and start your spiritual journey today.',
      emailLabel: 'Email Address',
      emailHint: 'Enter your email address',
      nameLabel: 'Name',
      nameHint: 'Enter your name',
      passwordLabel: 'Password',
      passwordHint: 'Enter your password',
      confirmPasswordLabel: 'Confirm Password',
      confirmPasswordHint: 'Confirm your password',
      forgotPassword: 'Forgot Password?',
      loginButton: 'Login',
      createAccountButton: 'Create Account',
      orDivider: 'OR',
      continueWithGoogle: 'Continue with Google',
      privacyBoxTitle: 'Your data is private and secure',
      privacyBoxSub: 'We never share your information',
      dontHaveAccount: "Don't have an account?",
      signUp: 'Sign Up',
      alreadyHaveAccountLink: 'Already have an account?',
      loginLink: 'Login',
      verifyYourEmail: 'Verify your Email',
      verificationCodeSentTo: 'We have sent a 6-digit verification code to',
      enterDigitCode: 'Enter the 6-digit code',
      resendCodeIn: 'Resend code in',
      verifyAndContinue: 'Verify & Continue',
      didntReceiveEmail: "Didn't receive the email?",
      resendCode: 'Resend Code',
      codeMustBe6Digits: 'Please enter the complete 6-digit code',
      invalidVerificationCode: 'Invalid verification code. Please try again.',
      verificationCodeResent: 'Verification code sent successfully',
      forgotPasswordTitle: 'Forgot Password?',
      forgotPasswordSub:
          "No worries! Enter your email address and we'll send you a link to reset your password.",
      passwordResetInfoCard:
          "We'll send a password reset link to your registered email address.",
      rememberYourPassword: 'Remember your password?',
      sendResetLink: 'Send Reset Link',
      backToLogin: 'Back to Login',
      resetYourPassword: 'Reset Your Password',
      resetPasswordSub: 'Enter your new password below to reset your password.',
      newPasswordLabel: 'New Password',
      newPasswordHint: 'Enter your new password',
      confirmNewPasswordLabel: 'Confirm New Password',
      confirmNewPasswordHint: 'Re-enter your new password',
      passwordStrengthLabel: 'Password strength:',
      passwordStrengthWeak: 'Weak',
      passwordStrengthFair: 'Fair',
      passwordStrengthGood: 'Good',
      passwordStrengthStrong: 'Strong',
      passwordsMatch: 'Passwords match',
      passwordsDoNotMatch: 'Passwords do not match',
      resetPasswordButton: 'Reset Password',
      signedOutFromDevicesInfo:
          'You will be signed out from all devices after resetting your password.',
      needHelp: 'Need help?',
      contactSupport: 'Contact Support',
      passwordResetSuccess: 'Password reset successful!',
      passwordResetSuccessTitle: 'Password Reset\nSuccessful!',
      passwordResetSuccessSub: 'Your password has been reset successfully.',
      accountIsSecureTitle: 'Your account is secure',
      loginWithNewPasswordSub: 'You can now login with your new password.',
      goToLogin: 'Go to Login',
      backToHome: 'Back to Home',
      emailNotFound: 'Email address not found. Please check and try again.',
      invalidEmail: 'Please enter a valid email address',
      invalidPassword: 'Password must be at least 8 characters',
      passwordMismatch: 'Passwords do not match',
      nameRequired: 'Please enter your name',
      logout: 'Log Out',
      chooseYourGenderTitlePrefix: 'Choose Your ',
      chooseYourGenderTitleHighlight: 'Gender',
      chooseGenderSub: 'This helps us personalize your experience better.',
      male: 'Male',
      female: 'Female',
      selectIfMale: 'Select if you are male',
      selectIfFemale: 'Select if you are female',
      continueButton: 'Continue',
      genderPrivacyTitle: 'Your information is safe and secure',
      genderPrivacySub: 'We respect your privacy and keep your data confidential.',
      navHome: 'Home',
      navNamaz: 'Namaz',
      navDua: 'Dua',
      navProgress: 'Progress',
      navProfile: 'Profile',
      qiblaTitle: 'Qibla Direction',
      qiblaSubTitle: 'Find the direction of the Qibla from your location',
      qiblaCardPrefix: 'Qibla is',
      qiblaCardSuffix: 'from your location',
      qiblaFacingStatus: 'You are facing the Qibla direction',
      yourLocation: 'Your Location',
      currentLocationPlaceholder: 'Current Location',
      tapToRefresh: 'Tap to refresh',
      accuracy: 'Accuracy',
      accuracyHigh: 'High',
      accuracyMedium: 'Medium',
      accuracyLow: 'Low',
      locationPermissionDenied: 'Location permission is required to calculate Qibla direction.',
      sensorUnavailable: 'Compass sensor is not available on this device.',
      homeGreetingSmall: 'Assalamu Alaikum 🌿',
      homeGreetingLarge: 'Alhamdulillah!',
      homeGreetingSubtext: "Let's make today better than yesterday.",
      homeRamadanGreetingLarge: 'Ramadan Mubarak! 🌙',
      homeRamadanGreetingSubtext: 'May this Ramadan bring you barakah, peace and endless rewards. 💚',
      homeDailyProgress: 'Daily Progress',
      homeKeepGoing: 'Keep going',
      homeRamadanKeepGoing: "Let's make every moment count this Ramadan.",
      homeComplete: 'Complete',
      homeStreak: 'Streak',
      homeStreakDays: 'Days',
      homeEnableLocation: 'Enable',
      homeLocationNotice: 'Turn on location for accurate prayer times.',
      homeMashaAllah: 'MashaAllah!',
      homeTodaysSalah: "Today's Salah",
      homeSalahPaused: 'Salah Prayers (Paused)',
      homeSalahPausedInfo: 'Salah is paused during your period.',
      prayerFajr: 'Fajr',
      prayerDhuhr: 'Dhuhr',
      prayerAsr: 'Asr',
      prayerMaghrib: 'Maghrib',
      prayerIsha: 'Isha',
      homeViewAll: 'View All',
      homeTodaysIbadah: "Today's Ibadah",
      homeOtherIbadahActive: 'Other Ibadah (Active)',
      homeActive: 'Active',
      homeRamadanProgress: 'Ramadan Progress',
      homeFastingDay: 'Fasting Day',
      homeSuhoorEnd: 'Suhoor End',
      homeIftarTime: 'Iftar Time',
      homeTimeLeft: 'Time left',
      homeQuran: "Qur'an",
      homeQuranSubtitle: 'Continue reading',
      homeZikr: 'Zikr',
      homeZikrSubtitle: 'Continue your zikr',
      homeDua: "Du'a",
      homeDuaSubtitle: "Keep making du'a",
      homeDailyHabits: 'Daily Habits',
      homeDailyHabitsSubtitle: 'Build good habits',
      homeIbadahLog: 'Ibadah Log',
      homeIbadahLogSubtitle: 'Track your ibadah',
      homeNotes: 'Notes',
      homeNotesSubtitle: 'Write reflections',
      homeProfile: 'Profile',
      homeProfileSubtitle: 'View your profile',
      homeJournal: 'Journal',
      homeJournalSubtitle: 'My Reflections',
      homeDuaShareMessage:
          'Read, track and reflect on your daily duas and ibadah with Amaal Tracker. Download now: https://play.google.com/store/apps/details?id=in.amaaltracker.app',
      homeDuaEmpty: 'No Dua available for today.',
      homeDuaEmptySub: 'Check back soon for daily reflections.',
      homeMenstrualCalendarTitle: 'Menstrual History',
      homeMenstrualNoDaysYet: 'No menstrual days recorded yet.',
      homeMenstrualNoDaysSub:
          'When Menstrual Mode is active, your dates will be tracked here.',
      homeDownloadDuaSuccess: 'Dua card saved to gallery!',
      homeDownloadDuaError: 'Failed to save Dua card.',
      homeDownloadDuaPermission: 'Gallery permission denied.',
      homeShareDuaError: 'Failed to share Dua card.',
      homeShareDuaSubject: 'Dua of the Day - Amaal Tracker',
      shareProgressMessage:
          'Tracking my ibadah journey with Amaal Tracker! Track your prayers, Quran reading, and daily habits too. Download now: https://play.google.com/store/apps/details?id=in.amaaltracker.app',
      shareProgressSubject: 'My Ibadah Journey - Amaal Tracker',
      shareProgressDownloadSuccess: 'Card saved to your photos! 📸',
      shareProgressDownloadError: 'Failed to save card.',
      shareProgressShareError: 'Failed to share card.',
      homeSalahNoLocationTitle: 'Enable Location',
      homeSalahNoLocationSub:
          'Location is needed to calculate accurate prayer times for your city.',
      homeSalahEnableLocationCta: 'Enable Location',
      homeSalahTimeUnknown: '--:--',
      homeMenstrualMode: 'Menstrual Mode',
      homeMenstrualModeSubtitle: 'Salah tracking is paused. Other ibadah tracking will continue.',
      homeMenstrualActiveLabel: '♥ Active',
      homeMenstrualStarted: 'Started on',
      homeMenstrualExpectedEnd: 'Expected to end on',
      homeMenstrualDaysTotal: 'Days Total',
      homeMenstrualSalahPaused: 'Salah is paused',
      homeMenstrualSalahPausedDetail: 'During this time, Salah prayers are disabled and will not be counted in your streak or completion.',
      homeMenstrualSalahWillResume: 'Salah will be automatically enabled after your period ends.',
      homeMenstrualRemember: 'Remember',
      homeMenstrualRememberText: 'This is a natural process. Take care of yourself and focus on other acts of worship. Allah understands and rewards your intention.',
      homeMenstrualPeriodEnded: 'Period ended?',
      homeMenstrualPeriodEndedSubtitle: 'Enable Salah tracking and resume your streak.',
      homeMenstrualEndMode: 'End Menstrual Mode',
      homeMenstrualViewCalendar: 'View Calendar',
      homeRamadanMode: 'Ramadan Mode',
      homeRamadanModeSubtitle: 'Ramadan Mubarak! Track your fasting and ibadah.',
      homeRamadanModeActive: '🌙 Active',
      homeEndDay: 'End your day with gratitude',
      homeEndDaySummary: 'End Day & See Summary',
      quranTitle: "Qur'an",
      quranHeaderGreeting: 'Assalamu Alaikum 🌿',
      quranHeaderPraise: 'Alhamdulillah! 💚',
      quranHeaderSubtitle: 'The Qur\'an is the light that guides our hearts.',
      continueReading: 'Continue Reading',
      startReading: 'Start Reading',
      startButton: 'Start',
      lastReadPrefix: 'Last read:',
      pagePrefix: 'Page',
      juzPrefix: 'Juz',
      readQuranTitle: "Read Qur'an",
      readQuranSubtitle: 'Read the Holy Qur\'an with translation',
      juzTitle: 'Juz',
      juzSubtitle: 'Browse and read by Juz',
      readingGoalTitle: 'Reading Goal',
      readingGoalSubtitle: 'Set goals and track your progress',
      surahsTitle: 'Surahs',
      surahsSubtitle: 'View all Surahs of the Qur\'an',
      bookmarksTitle: 'Bookmarks',
      bookmarksSubtitle: 'View your bookmarked Verses',
      lastReadTitle: 'Last Read',
      lastReadSubtitle: 'Resume from where you left',
      todaysProgress: "Today's Progress",
      viewAll: 'View All',
      pagesRead: 'Pages Read',
      ayahsRead: 'Ayahs Read',
      surahCompleted: 'Surah Completed',
      dayStreak: 'Day Streak',
      verseOfTheDay: 'Verse of the Day',
      readMore: 'Read more',
      quranRetry: 'Retry',
      quranComingSoon: 'Coming Soon',
      quranSurahListTitle: 'Surah List',
      quranSurahListSubtitle: "Explore all Surahs of the Qur'an",
      quranSearchSurahHint: 'Search Surah...',
      quranTabSurah: 'Surah',
      quranTabJuz: 'Juz',
      quranAllSurahs: 'All Surahs',
      quranAllJuz: 'All Juz',
      quranSortNumberAsc: 'Number (1 - 114)',
      quranSortNumberDesc: 'Number (114 - 1)',
      quranAyahsUnit: 'Ayahs',
      quranAyahUnit: 'Ayah',
      quranMeccan: 'Meccan',
      quranMedinan: 'Medinan',
      quranNoSurahsFound: 'No Surahs found',
      quranNoJuzFound: 'No Juz found',
      quranLoadError: 'Failed to load Surahs',
      quranStartsAt: 'Starts at',
      readingSessionTitle: 'Reading Session',
      mushafViewTitle: 'Mushaf view',
      surahDropdownLabel: 'Surah',
      pageDropdownLabel: 'Page',
      juzDropdownLabel: 'Juz',
      previousButtonLabel: 'Previous',
      goToButtonLabel: 'Go to',
      playButtonLabel: 'Play',
      nextButtonLabel: 'Next',
      settingsButtonLabel: 'Settings',
      audioComingSoon: 'Audio playback coming soon',
      viewModeSetting: 'Reading Mode',
      viewModeAyahList: 'Ayah List',
      viewModeMushaf: 'Mushaf View',
      fontSizeSetting: 'Arabic Font Size',
      showTranslationSetting: 'Show Translation',
      resetDefaults: 'Reset to Defaults',
      copyArabic: 'Copy Arabic',
      copyArabicAndTranslation: 'Copy Arabic & Translation',
      shareAyah: 'Share Ayah',
      setAsLastRead: 'Set as last read',
      bookmarkAdded: 'Bookmark added',
      bookmarkRemoved: 'Bookmark removed',
      lastReadSet: 'Marked as last read',
      goToAyah: 'Go to Ayah',
      goToPage: 'Go to Page',
      goToJuz: 'Go to Juz',
      invalidAyahNumber: 'Invalid ayah number',
      invalidPageNumber: 'Invalid page number (1-604)',
      invalidJuzNumber: 'Invalid juz number (1-30)',
      readerErrorTitle: 'Unable to load Qur\'an',
      switchViewMode: 'Switch view mode',
      copyPosition: 'Copy position',
      copiedToClipboard: 'Copied to clipboard',
      saveCurrentVerse: 'Save the current verse',
      noBookmarksTitle: 'No bookmarks yet',
      noBookmarksSubtitle:
          'Save verses while reading to easily revisit them later.',
      browseSurahs: 'Browse Surahs',
      undo: 'Undo',
      editNote: 'Edit note',
      recentTabLabel: 'Recent',
      myProgressTitle: 'My Progress',
      quranJourneySubtitle: "Your journey with the Qur'an",
      youHaveRead: 'You have read',
      surahsRead: 'Surahs Read',
      juzCompleted: 'Juz Completed',
      surahProgress: 'Surah Progress',
      readingHistory: 'Reading History',
      completionProgress: 'Completion Progress',
      noReadingSessions: 'No reading sessions recorded yet',
      recentSessions: 'Recent Sessions',
      keepGoingTitle: 'Keep Going!',
      keepGoingSubtitle:
          "Consistency is the key to completing the Qur'an.",
      loadMore: 'Load more',
      reportsTitle: 'Reports',
      reportsSubtitle: 'See your progress and reflect on your ibadah journey.',
      progressSectionTitle: 'Progress',
      progressSectionSubtitle: 'Your journey, one step at a time.',
      progressTabOverview: 'Overview',
      progressTabReports: 'Reports',
      progressTabPrayer: 'Prayer',
      progressTabQuranDhikr: 'Quran & Dhikr',
      progressTabAchievements: 'Achievements',
      progressTabShare: 'Share',
      periodDaily: 'Daily',
      periodWeekly: 'Weekly',
      periodMonthly: 'Monthly',
      periodYearly: 'Yearly',
      dailyOverview: 'Daily Overview',
      weeklyOverview: 'Weekly Overview',
      monthlyOverview: 'Monthly Overview',
      yearlyOverview: 'Yearly Overview',
      completed: 'Completed',
      missed: 'Missed',
      skipped: 'Skipped',
      pending: 'Pending',
      pendingToday: 'pending today',
      ibadahProgress: 'Ibadah Progress',
      viewDetails: 'View Details',
      ibadahSalah: 'Salah',
      ibadahQuran: 'Quran',
      ibadahDhikr: 'Dhikr',
      ibadahDuas: 'Duas',
      ibadahHabits: 'Habits',
      noGoal: 'No goal',
      noData: 'No data',
      completionTrend: 'Completion Trend',
      last7Days: 'Last 7 Days',
      thisWeek: 'This Week',
      thisMonth: 'This Month',
      thisYear: 'This Year',
      reportQuote1: 'Every consistent step brings you closer to Allah.',
      reportQuote2: 'Small steps lead to lasting change.',
      reportQuote3: 'The most beloved deeds to Allah are those that are consistent, even if they are small.',
      reportsEmptyTitle: 'No activity tracked yet',
      reportsEmptyMessage: 'Keep tracking your daily ibadah to see your progress and trends here.',
      reportsErrorTitle: 'Unable to load reports',
      reportsErrorMessage: 'An error occurred while loading your reports data. Please try again.',
      reportsRetry: 'Retry',
      comingSoon: 'Coming soon',
      today: 'Today',
      reportDetailStubTitle: 'Report Details',
      reportDetailStubMessage: 'Detailed history and deep dive statistics will be available here.',
      todayProgress: "Today's Progress",
      thisWeekProgress: "This Week's Progress",
      thisMonthProgress: "This Month's Progress",
      thisYearProgress: "This Year's Progress",
      perfectDays: 'Perfect Days',
      bestDay: 'Best Day',
      goalMetDays: 'Days Goal Met',
      averagePerDay: 'Daily Average',
      activeDays: 'Active Days',
      totalCount: 'Total Count',
      prayersCompleted: 'Prayers Completed',
      habitsCompleted: 'Habits Completed',
      targetGoal: 'Target Goal',
      activityHistory: 'Activity History',
      showMore: 'Show More',
      showLess: 'Show Less',
      noHistoryFound: 'No activity recorded in this period',
      noGoalSetBanner: 'No target goal defined for this category',
      activityTrend: 'Activity Trend',
      prayersUnit: 'prayers',
      pagesUnit: 'pages',
      countUnit: 'count',
      duasUnit: 'duas',
      habitsUnit: 'habits',
      quranDhikrSubtitle:
          'Track your recitation and remembrance and stay connected with Allah.',
      quranProgress: 'Quran Progress',
      dhikrProgress: 'Dhikr Progress',
      pagesToday: 'Pages Today',
      currentStreak: 'Current Streak',
      recentReading: 'Recent Reading',
      pgsUnit: 'pgs',
      todaysCount: "Today's Count",
      dailyCountLast7Days: 'Daily Count (Last 7 Days)',
      quranDhikrQuote:
          'The more you remember Allah, the more peace you will find.',
      daysUnit: 'Days',
      noGoalSet: 'No goal set',
      receiveNoNotifications: 'Receive no notifications',
      receiveNoNotificationsSubtitle:
          'When turned on, all scheduled prayer, dhikr, and report notifications are paused.',
      masterToggleDisabledHint:
          'Turn off "Receive no notifications" to manage individual categories.',
      sponsorModalTitle: 'Support Amaal Tracker',
      sponsorModalSubtitle:
          'Help us keep Amaal Tracker free, ad-free, and growing for the Ummah. Every contribution makes a difference!',
      sponsorModalButton: 'Become a Sponsor',
    ),
    AppLanguage.arabic: LocalizedStrings(
      welcomeTitle: 'مرحباً بك في\nتتبع الأعمال',
      welcomeSubtitle:
          'تتبع عبادتك، وتأمل في رحلتك\nوانمُ روحياً كل يوم.',
      feature1Title: 'تتبع العبادات',
      feature1Sub: 'ابنِ الاستمرارية في عباداتك',
      feature2Title: 'اقرأ وتعلّم',
      feature2Sub: 'القرآن، الصحة، والأدعية',
      feature3Title: 'تتبع التقدم',
      feature3Sub: 'تتبع تقدمك وكن أفضل كل يوم',
      getStarted: 'ابدأ الآن',
      alreadyHaveAccount: 'لدي حساب بالفعل',
      privacyNotice: 'بياناتك خاصة وآمنة',
      skipSignup: 'تخطي التسجيل',
      guestNameModalTitle: 'مرحباً بالضيف',
      guestNameModalSubtitle:
          'يرجى إدخال اسمك لنتمكن من تخصيص تجربتك.',
      guestNameLabel: 'اسمك',
      guestNameHint: 'مثال: عبد الله',
      guestNameEmptyError: 'يرجى إدخال اسمك',
      guestNameTooShortError: 'يجب ألا يقل الاسم عن حرفين',
      guestNameTooLongError: 'لا يمكن أن يتجاوز الاسم 40 حرفاً',
      cancel: 'إلغاء',
      guestSignInOrCreateAccount: 'تسجيل الدخول / إنشاء حساب',
      guestSignInSubtitle: 'مزامنة بياناتك والوصول إلى ميزات الحساب',
      guestModeBadge: 'وضع الضيف',
      guestNoEmail: 'لم يتم تسجيل الدخول (ضيف)',
      welcomeBack: 'مرحباً بعودتك',
      loginSubTitle: 'سجل الدخول لمتابعة رحلتك الروحية',
      createYourAccount: 'أنشئ حسابك',
      signUpSubTitle: 'انضم إلى تتبع الأعمال وابدأ رحلتك الروحية اليوم.',
      emailLabel: 'البريد الإلكتروني',
      emailHint: 'أدخل بريدك الإلكتروني',
      nameLabel: 'الاسم',
      nameHint: 'أدخل اسمك',
      passwordLabel: 'كلمة المرور',
      passwordHint: 'أدخل كلمة المرور',
      confirmPasswordLabel: 'تأكيد كلمة المرور',
      confirmPasswordHint: 'تأكيد كلمة المرور الخاصة بك',
      forgotPassword: 'هل نسيت كلمة المرور؟',
      loginButton: 'تسجيل الدخول',
      createAccountButton: 'إنشاء حساب',
      orDivider: 'أو',
      continueWithGoogle: 'المتابعة باستخدام جوجل',
      privacyBoxTitle: 'بياناتك خاصة وآمنة',
      privacyBoxSub: 'نحن لا نشارك معلوماتك أبدًا',
      dontHaveAccount: 'ليس لديك حساب؟',
      signUp: 'إنشاء حساب',
      alreadyHaveAccountLink: 'لديك حساب بالفعل؟',
      loginLink: 'تسجيل الدخول',
      verifyYourEmail: 'تأكيد البريد الإلكتروني',
      verificationCodeSentTo: 'لقد أرسلنا رمز التحقق المكون من 6 أرقام إلى',
      enterDigitCode: 'أدخل الرمز المكون من 6 أرقام',
      resendCodeIn: 'إعادة إرسال الرمز خلال',
      verifyAndContinue: 'التحقق والمتابعة',
      didntReceiveEmail: 'لم تصلك الرسالة الإلكترونية؟',
      resendCode: 'إعادة إرسال الرمز',
      codeMustBe6Digits: 'يرجى إدخال الرمز المكون من 6 أرقام كاملاً',
      invalidVerificationCode: 'رمز التحقق غير صحيح. يرجى المحاولة مرة أخرى.',
      verificationCodeResent: 'تم إرسال رمز التحقق بنجاح',
      forgotPasswordTitle: 'هل نسيت كلمة المرور؟',
      forgotPasswordSub:
          'لا تقلق! أدخل بريدك الإلكتروني وسنرسل لك رابطاً لإعادة ضبط كلمة المرور.',
      passwordResetInfoCard:
          'سنرسل رابط إعادة ضبط كلمة المرور إلى بريدك الإلكتروني المسجل.',
      rememberYourPassword: 'تذكرت كلمة المرور؟',
      sendResetLink: 'إرسال رابط الإعادة',
      backToLogin: 'العودة لتسجيل الدخول',
      resetYourPassword: 'إعادة ضبط كلمة المرور',
      resetPasswordSub: 'أدخل كلمة المرور الجديدة أدناه لإعادة الضبط.',
      newPasswordLabel: 'كلمة المرور الجديدة',
      newPasswordHint: 'أدخل كلمة المرور الجديدة',
      confirmNewPasswordLabel: 'تأكيد كلمة المرور الجديدة',
      confirmNewPasswordHint: 'أعد إدخال كلمة المرور الجديدة',
      passwordStrengthLabel: 'قوة كلمة المرور:',
      passwordStrengthWeak: 'ضعيفة',
      passwordStrengthFair: 'مقبولة',
      passwordStrengthGood: 'جيدة',
      passwordStrengthStrong: 'قوية',
      passwordsMatch: 'كلمات المرور متطابقة',
      passwordsDoNotMatch: 'كلمات المرور غير متطابقة',
      resetPasswordButton: 'إعادة ضبط كلمة المرور',
      signedOutFromDevicesInfo:
          'سيتم تسجيل خروجك من جميع الأجهزة بعد إعادة ضبط كلمة المرور.',
      needHelp: 'تحتاج إلى مساعدة؟',
      contactSupport: 'الاتصال بالدعم',
      passwordResetSuccess: 'تم إعادة ضبط كلمة المرور بنجاح!',
      passwordResetSuccessTitle: 'تم إعادة ضبط كلمة المرور\nبنجاح!',
      passwordResetSuccessSub: 'تم إعادة ضبط كلمة المرور الخاصة بك بنجاح.',
      accountIsSecureTitle: 'حسابك آمن',
      loginWithNewPasswordSub: 'يمكنك الآن تسجيل الدخول باستخدام كلمة المرور الجديدة.',
      goToLogin: 'الانتقال إلى تسجيل الدخول',
      backToHome: 'العودة إلى الرئيسية',
      emailNotFound: 'البريد الإلكتروني غير موجود. يرجى التحقق والمحاولة مرة أخرى.',
      invalidEmail: 'يرجى إدخال بريد إلكتروني صحيح',
      invalidPassword: 'يجب أن لا تقل كلمة المرور عن 8 أحرف',
      passwordMismatch: 'كلمات المرور غير متطابقة',
      nameRequired: 'يرجى إدخال الاسم',
      logout: 'تسجيل الخروج',
      chooseYourGenderTitlePrefix: 'اختر ',
      chooseYourGenderTitleHighlight: 'جنسك',
      chooseGenderSub: 'هذا يساعدنا في تخصيص تجربتك بشكل أفضل.',
      male: 'ذكر',
      female: 'أنثى',
      selectIfMale: 'اختر إذا كنت ذكراً',
      selectIfFemale: 'اختر إذا كنت أنثى',
      continueButton: 'متابعة',
      genderPrivacyTitle: 'معلوماتك آمنة ومحمية',
      genderPrivacySub: 'نحن نحترم خصوصيتك ونحافظ على سرية بياناتك.',
      navHome: 'الرئيسية',
      navNamaz: 'الصلاة',
      navDua: 'الدعاء',
      navProgress: 'التقدم',
      navProfile: 'الملف الشخصي',
      qiblaTitle: 'اتجاه القبلة',
      qiblaSubTitle: 'ابحث عن اتجاه القبلة من موقعك',
      qiblaCardPrefix: 'القبلة تبعد',
      qiblaCardSuffix: 'من موقعك',
      qiblaFacingStatus: 'أنت تواجه اتجاه القبلة',
      yourLocation: 'موقعك',
      currentLocationPlaceholder: 'الموقع الحالي',
      tapToRefresh: 'انقر لتحديث الموقع',
      accuracy: 'الدقة',
      accuracyHigh: 'عالية',
      accuracyMedium: 'متوسطة',
      accuracyLow: 'منخفضة',
      locationPermissionDenied: 'إذن الموقع مطلوب لحساب اتجاه القبلة.',
      sensorUnavailable: 'مستشعر البوصلة غير متوفر على هذا الجهاز.',
      homeGreetingSmall: 'السلام عليكم 🌿',
      homeGreetingLarge: 'الحمد لله!',
      homeGreetingSubtext: 'لنجعل اليوم أفضل من الأمس.',
      homeRamadanGreetingLarge: 'رمضان مبارك! 🌙',
      homeRamadanGreetingSubtext: 'أسأل الله أن يجعل رمضانك مليئاً بالبركة والسلام والثواب. 💚',
      homeDailyProgress: 'التقدم اليومي',
      homeKeepGoing: 'استمر',
      homeRamadanKeepGoing: 'لنجعل كل لحظة تستحق في رمضان.',
      homeComplete: 'مكتمل',
      homeStreak: 'سلسلة',
      homeStreakDays: 'أيام',
      homeEnableLocation: 'تفعيل',
      homeLocationNotice: 'فعّل الموقع للحصول على أوقات صلاة دقيقة.',
      homeMashaAllah: 'ماشاء الله!',
      homeTodaysSalah: 'صلاة اليوم',
      homeSalahPaused: 'الصلاة (موقوفة)',
      homeSalahPausedInfo: 'الصلاة موقوفة خلال الدورة الشهرية.',
      prayerFajr: 'الفجر',
      prayerDhuhr: 'الظهر',
      prayerAsr: 'العصر',
      prayerMaghrib: 'المغرب',
      prayerIsha: 'العشاء',
      homeViewAll: 'عرض الكل',
      homeTodaysIbadah: 'عبادات اليوم',
      homeOtherIbadahActive: 'عبادات أخرى (نشطة)',
      homeActive: 'نشط',
      homeRamadanProgress: 'تقدم رمضان',
      homeFastingDay: 'يوم الصيام',
      homeSuhoorEnd: 'انتهاء السحور',
      homeIftarTime: 'وقت الإفطار',
      homeTimeLeft: 'الوقت المتبقي',
      homeQuran: 'القرآن',
      homeQuranSubtitle: 'تابع القراءة',
      homeZikr: 'الذكر',
      homeZikrSubtitle: 'تابع ذكرك',
      homeDua: 'الدعاء',
      homeDuaSubtitle: 'استمر في الدعاء',
      homeDailyHabits: 'العادات اليومية',
      homeDailyHabitsSubtitle: 'ابنِ عادات جيدة',
      homeIbadahLog: 'سجل العبادات',
      homeIbadahLogSubtitle: 'تتبع عبادتك',
      homeNotes: 'الملاحظات',
      homeNotesSubtitle: 'اكتب تأملاتك',
      homeProfile: 'الملف الشخصي',
      homeProfileSubtitle: 'عرض ملفك الشخصي',
      homeJournal: 'اليوميات',
      homeJournalSubtitle: 'تأملاتي',
      homeDuaShareMessage:
          'اقرأ وتتبع وتأمل في أدعيتك وعباداتك اليومية مع تطبيق أمال. حمله الآن: https://play.google.com/store/apps/details?id=in.amaaltracker.app',
      homeDuaEmpty: 'لا يوجد دعاء متاح لليوم.',
      homeDuaEmptySub: 'عد قريباً لمزيد من التأملات اليومية.',
      homeMenstrualCalendarTitle: 'سجل الحيض',
      homeMenstrualNoDaysYet: 'لا توجد أيام مسجلة بعد.',
      homeMenstrualNoDaysSub:
          'عند تفعيل وضع الحيض، سيتم تتبع تواريخك هنا.',
      homeDownloadDuaSuccess: 'تم حفظ بطاقة الدعاء في المعرض!',
      homeDownloadDuaError: 'فشل حفظ بطاقة الدعاء.',
      homeDownloadDuaPermission: 'تم رفض إذن المعرض.',
      homeShareDuaError: 'فشلت مشاركة بطاقة الدعاء.',
      homeShareDuaSubject: 'دعاء اليوم - أمال',
      shareProgressMessage:
          'أتتبع رحلتي في العبادة مع تطبيق أمال! تتبع صلواتك وقراءة القرآن وعاداتك اليومية أيضًا. حمله الآن: https://play.google.com/store/apps/details?id=in.amaaltracker.app',
      shareProgressSubject: 'رحلتي في العبادة - تطبيق أمال',
      shareProgressDownloadSuccess: 'تم حفظ البطاقة في صورك! 📸',
      shareProgressDownloadError: 'فشل حفظ البطاقة.',
      shareProgressShareError: 'فشلت مشاركة البطاقة.',
      homeSalahNoLocationTitle: 'تفعيل الموقع',
      homeSalahNoLocationSub:
          'يلزم تحديد الموقع لحساب أوقات الصلاة الدقيقة لمدينتك.',
      homeSalahEnableLocationCta: 'تفعيل الموقع',
      homeSalahTimeUnknown: '--:--',
      homeMenstrualMode: 'وضع الحيض',
      homeMenstrualModeSubtitle: 'تتبع الصلاة موقوف. سيستمر تتبع العبادات الأخرى.',
      homeMenstrualActiveLabel: '♥ نشط',
      homeMenstrualStarted: 'بدأ في',
      homeMenstrualExpectedEnd: 'ينتهي متوقعاً في',
      homeMenstrualDaysTotal: 'أيام إجمالاً',
      homeMenstrualSalahPaused: 'الصلاة موقوفة',
      homeMenstrualSalahPausedDetail: 'خلال هذه الفترة، تكون صلاة الفريضة معطلة ولن تحتسب في سلسلتك أو اكتمالك.',
      homeMenstrualSalahWillResume: 'ستُفعَّل الصلاة تلقائياً بعد انتهاء الدورة الشهرية.',
      homeMenstrualRemember: 'تذكري',
      homeMenstrualRememberText: 'هذه عملية طبيعية. اعتني بنفسك وركزي على أعمال العبادة الأخرى. الله يفهم ويكافئ نيتك.',
      homeMenstrualPeriodEnded: 'انتهت الدورة؟',
      homeMenstrualPeriodEndedSubtitle: 'فعّلي تتبع الصلاة واستأنفي سلسلتك.',
      homeMenstrualEndMode: 'إنهاء وضع الحيض',
      homeMenstrualViewCalendar: 'عرض تقويم الدورة',
      homeRamadanMode: 'وضع رمضان',
      homeRamadanModeSubtitle: 'رمضان مبارك! تتبع صيامك وعباداتك.',
      homeRamadanModeActive: '🌙 نشط',
      homeEndDay: 'أنهِ يومك بالامتنان',
      homeEndDaySummary: 'إنهاء اليوم ورؤية الملخص',
      quranTitle: 'القرآن الكريم',
      quranHeaderGreeting: 'السلام عليكم 🌿',
      quranHeaderPraise: 'الحمد لله! 💚',
      quranHeaderSubtitle: 'القرآن هو النور الذي يهدي قلوبنا.',
      continueReading: 'متابعة القراءة',
      startReading: 'ابدأ القراءة',
      startButton: 'ابدأ',
      lastReadPrefix: 'آخر قراءة:',
      pagePrefix: 'صفحة',
      juzPrefix: 'جزء',
      readQuranTitle: 'قراءة القرآن',
      readQuranSubtitle: 'اقرأ القرآن الكريم مع الترجمة',
      juzTitle: 'الأجزاء',
      juzSubtitle: 'تصفح واقرأ حسب الأجزاء',
      readingGoalTitle: 'هدف القراءة',
      readingGoalSubtitle: 'حدد أهدافك وتتبع تقدمك',
      surahsTitle: 'السور',
      surahsSubtitle: 'عرض جميع سور القرآن الكريم',
      bookmarksTitle: 'الإشارات المرجعية',
      bookmarksSubtitle: 'عرض الآيات المحفوظة لديك',
      lastReadTitle: 'آخر قراءة',
      lastReadSubtitle: 'تابع من حيث توقفت',
      todaysProgress: 'تقدم اليوم',
      viewAll: 'عرض الكل',
      pagesRead: 'صفحات مقروءة',
      ayahsRead: 'آيات مقروءة',
      surahCompleted: 'سور مكتملة',
      dayStreak: 'أيام متتالية',
      verseOfTheDay: 'آية اليوم',
      readMore: 'اقرأ المزيد',
      quranRetry: 'إعادة المحاولة',
      quranComingSoon: 'قريباً',
      quranSurahListTitle: 'قائمة السور',
      quranSurahListSubtitle: 'استكشف جميع سور القرآن الكريم',
      quranSearchSurahHint: 'ابحث عن سورة...',
      quranTabSurah: 'سورة',
      quranTabJuz: 'جزء',
      quranAllSurahs: 'جميع السور',
      quranAllJuz: 'جميع الأجزاء',
      quranSortNumberAsc: 'الرقم (1 - 114)',
      quranSortNumberDesc: 'الرقم (114 - 1)',
      quranAyahsUnit: 'آيات',
      quranAyahUnit: 'آية',
      quranMeccan: 'مكية',
      quranMedinan: 'مدنية',
      quranNoSurahsFound: 'لم يتم العثور على سور',
      quranNoJuzFound: 'لم يتم العثور على أجزاء',
      quranLoadError: 'فشل تحميل السور',
      quranStartsAt: 'يبدأ من',
      readingSessionTitle: 'جلسة القراءة',
      mushafViewTitle: 'عرض المصحف',
      surahDropdownLabel: 'سورة',
      pageDropdownLabel: 'صفحة',
      juzDropdownLabel: 'جزء',
      previousButtonLabel: 'السابق',
      goToButtonLabel: 'انتقال إلى',
      playButtonLabel: 'تشغيل',
      nextButtonLabel: 'التالي',
      settingsButtonLabel: 'الإعدادات',
      audioComingSoon: 'التشغيل الصوتي قريباً',
      viewModeSetting: 'وضع القراءة',
      viewModeAyahList: 'قائمة الآيات',
      viewModeMushaf: 'عرض المصحف',
      fontSizeSetting: 'حجم الخط العربي',
      showTranslationSetting: 'عرض الترجمة',
      resetDefaults: 'استعادة الإعدادات الافتراضية',
      copyArabic: 'نسخ النص العربي',
      copyArabicAndTranslation: 'نسخ العربي والترجمة',
      shareAyah: 'مشاركة الآية',
      setAsLastRead: 'تعيين كآخر قراءة',
      bookmarkAdded: 'تمت إضافة الإشارة المرجعية',
      bookmarkRemoved: 'تمت إزالة الإشارة المرجعية',
      lastReadSet: 'تم التعيين كآخر قراءة',
      goToAyah: 'انتقال إلى آية',
      goToPage: 'انتقال إلى صفحة',
      goToJuz: 'انتقال إلى جزء',
      invalidAyahNumber: 'رقم آية غير صحيح',
      invalidPageNumber: 'رقم صفحة غير صحيح (1-604)',
      invalidJuzNumber: 'رقم جزء غير صحيح (1-30)',
      readerErrorTitle: 'تعذر تحميل القرآن',
      switchViewMode: 'تبديل وضع القراءة',
      copyPosition: 'نسخ الموضع الحالي',
      copiedToClipboard: 'تم النسخ إلى الحافظة',
      saveCurrentVerse: 'احفظ الآية الحالية',
      noBookmarksTitle: 'لا توجد إشارات مرجعية حتى الآن',
      noBookmarksSubtitle: 'احفظ الآيات أثناء القراءة للرجوع إليها لاحقاً بسهولة.',
      browseSurahs: 'تصفح السور',
      undo: 'تراجع',
      editNote: 'تعديل الملاحظة',
      recentTabLabel: 'الأحدث',
      myProgressTitle: 'تقدمي',
      quranJourneySubtitle: 'رحلتك مع القرآن الكريم',
      youHaveRead: 'لقد قرأت',
      surahsRead: 'السور المقروءة',
      juzCompleted: 'الأجزاء المكتملة',
      surahProgress: 'تقدم السور',
      readingHistory: 'سجل القراءة',
      completionProgress: 'نسبة الإتمام',
      noReadingSessions: 'لم يتم تسجيل أي جلسات قراءة بعد',
      recentSessions: 'الجلسات الأخيرة',
      keepGoingTitle: 'استمر!',
      keepGoingSubtitle: 'الاستمرار هو مفتاح ختم القرآن الكريم.',
      loadMore: 'تحميل المزيد',
      reportsTitle: 'التقارير',
      reportsSubtitle: 'شاهد تقدمك وتأمّل في رحلتك مع العبادة.',
      progressSectionTitle: 'التقدم',
      progressSectionSubtitle: 'رحلتك، خطوة بخطوة.',
      progressTabOverview: 'نظرة عامة',
      progressTabReports: 'التقارير',
      progressTabPrayer: 'الصلاة',
      progressTabQuranDhikr: 'القرآن والذكر',
      progressTabAchievements: 'الإنجازات',
      progressTabShare: 'مشاركة',
      periodDaily: 'يومي',
      periodWeekly: 'أسبوعي',
      periodMonthly: 'شهري',
      periodYearly: 'سنوي',
      dailyOverview: 'نظرة عامة يومية',
      weeklyOverview: 'نظرة عامة أسبوعية',
      monthlyOverview: 'نظرة عامة شهرية',
      yearlyOverview: 'نظرة عامة سنوية',
      completed: 'مكتمل',
      missed: 'فائت',
      skipped: 'معذور',
      pending: 'قيد الانتظار',
      pendingToday: 'متبقٍ اليوم',
      ibadahProgress: 'تقدم العبادات',
      viewDetails: 'عرض التفاصيل',
      ibadahSalah: 'الصلاة',
      ibadahQuran: 'القرآن',
      ibadahDhikr: 'الذكر',
      ibadahDuas: 'الأدعية',
      ibadahHabits: 'العادات',
      noGoal: 'لا يوجد هدف',
      noData: 'لا توجد بيانات',
      completionTrend: 'مؤشر الإتمام',
      last7Days: 'آخر 7 أيام',
      thisWeek: 'هذا الأسبوع',
      thisMonth: 'هذا الشهر',
      thisYear: 'هذا العام',
      reportQuote1: 'كل خطوة مستمرة تقربك أكثر إلى الله.',
      reportQuote2: 'الخطوات الصغيرة تقود إلى تغيير دائم.',
      reportQuote3: 'أحب الأعمال إلى الله أدومها وإن قل.',
      reportsEmptyTitle: 'لم يتم تسجيل أي نشاط بعد',
      reportsEmptyMessage: 'استمر في تتبع عباداتك اليومية لترى تقدمك ومؤشراتك هنا.',
      reportsErrorTitle: 'تعذر تحميل التقارير',
      reportsErrorMessage: 'حدث خطأ أثناء تحميل بيانات التقارير. يرجى المحاولة مرة أخرى.',
      reportsRetry: 'إعادة المحاولة',
      comingSoon: 'قريباً',
      today: 'اليوم',
      reportDetailStubTitle: 'تفاصيل التقرير',
      reportDetailStubMessage: 'السجل المفصل والإحصائيات العميقة ستكون متاحة هنا.',
      todayProgress: 'تقدم اليوم',
      thisWeekProgress: 'تقدم هذا الأسبوع',
      thisMonthProgress: 'تقدم هذا الشهر',
      thisYearProgress: 'تقدم هذا العام',
      perfectDays: 'أيام مثالية',
      bestDay: 'أفضل يوم',
      goalMetDays: 'أيام تحقيق الهدف',
      averagePerDay: 'المعدل اليومي',
      activeDays: 'الأيام النشطة',
      totalCount: 'العدد الإجمالي',
      prayersCompleted: 'الصلوات المكتملة',
      habitsCompleted: 'العادات المكتملة',
      targetGoal: 'الهدف المحدد',
      activityHistory: 'سجل النشاط',
      showMore: 'عرض المزيد',
      showLess: 'عرض أقل',
      noHistoryFound: 'لم يتم تسجيل أي نشاط في هذه الفترة',
      noGoalSetBanner: 'لم يتم تحديد هدف لهذه الفئة',
      activityTrend: 'مؤشر النشاط',
      prayersUnit: 'صلوات',
      pagesUnit: 'صفحات',
      countUnit: 'تسبيحة',
      duasUnit: 'أدعية',
      habitsUnit: 'عادات',
      quranDhikrSubtitle:
          'تتبع تلاوتك وذكرك وابقَ على اتصال دائم مع الله.',
      quranProgress: 'تقدم القرآن',
      dhikrProgress: 'تقدم الذكر',
      pagesToday: 'صفحات اليوم',
      currentStreak: 'السلسلة الحالية',
      recentReading: 'القراءة الحديثة',
      pgsUnit: 'ص',
      todaysCount: 'عدد اليوم',
      dailyCountLast7Days: 'العدد اليومي (آخر ٧ أيام)',
      quranDhikrQuote:
          'كلما أكثرت من ذكر الله، وجدت المزيد من الطمأنينة والسلام.',
      daysUnit: 'أيام',
      noGoalSet: 'لم يتم تحديد هدف',
      receiveNoNotifications: 'عدم تلقي أي إشعارات',
      receiveNoNotificationsSubtitle:
          'عند التفعيل، سيتم إيقاف جميع إشعارات الصلاة والذكر والتقارير المجدولة.',
      masterToggleDisabledHint:
          'أوقف تفعيل "عدم تلقي أي إشعارات" لتعديل إعدادات التنبيهات الفردية.',
      sponsorModalTitle: 'ادعم متتبع الأعمال',
      sponsorModalSubtitle:
          'ساعدنا في إبقاء متتبع الأعمال مجانيًا وخاليًا من الإعلانات ومتناميًا للأمة. كل مساهمة تصنع فرقًا!',
      sponsorModalButton: 'كن راعيًا',
    ),
    AppLanguage.urdu: LocalizedStrings(
      welcomeTitle: 'اعمال ٹریکر میں\nخوش آمدید',
      welcomeSubtitle:
          'اپنی عبادات کا ٹریک رکھیں، اپنے سفر پر غور کریں\nاور ہر دن روحانی طور پر ترقی کریں۔',
      feature1Title: 'عبادات کا ٹریک',
      feature1Sub: 'اپنی عبادت میں تسلسل بنائیں',
      feature2Title: 'پڑھیں اور سیکھیں',
      feature2Sub: 'قرآن، صحت، دعائیں اور مزید',
      feature3Title: 'ترقی کا ٹریک',
      feature3Sub: 'پیش رفت دیکھیں اور روز بہتر بنیں',
      getStarted: 'شروع کریں',
      alreadyHaveAccount: 'میرا پہلے سے اکاؤنٹ ہے',
      privacyNotice: 'آپ کا ڈیٹا نجی اور محفوظ ہے',
      skipSignup: 'سائن اپ چھوڑیں',
      guestNameModalTitle: 'خوش آمدید، مہمان',
      guestNameModalSubtitle:
          'براہ کرم اپنا نام درج کریں تاکہ ہم آپ کے تجربے کو ذاتی بنا سکیں۔',
      guestNameLabel: 'آپ کا نام',
      guestNameHint: 'مثلاً عبداللہ',
      guestNameEmptyError: 'براہ کرم اپنا نام درج کریں',
      guestNameTooShortError: 'نام کم از کم 2 حروف پر مشتمل ہونا چاہیے',
      guestNameTooLongError: 'نام 40 حروف سے زیادہ نہیں ہو سکتا',
      cancel: 'منسوخ کریں',
      guestSignInOrCreateAccount: 'سائن ان کریں / اکاؤنٹ بنائیں',
      guestSignInSubtitle: 'اپنا ڈیٹا محفوظ اور اکاؤنٹ فیچرز حاصل کریں',
      guestModeBadge: 'مہمان موڈ',
      guestNoEmail: 'سائن ان نہیں ہیں (مہمان)',
      welcomeBack: 'خوش آمدید',
      loginSubTitle: 'اپنے روحانی سفر کو جاری رکھنے کے لیے لاگ ان کریں',
      createYourAccount: 'اپنا اکاؤنٹ بنائیں',
      signUpSubTitle: 'اعمال ٹریکر میں شامل ہوں اور آج ہی اپنا روحانی سفر شروع کریں۔',
      emailLabel: 'ای میل ایڈریس',
      emailHint: 'اپنا ای میل ایڈریس درج کریں',
      nameLabel: 'نام',
      nameHint: 'اپنا نام درج کریں',
      passwordLabel: 'پاس ورڈ',
      passwordHint: 'اپنا پاس ورڈ درج کریں',
      confirmPasswordLabel: 'پاس ورڈ کی تصدیق کریں',
      confirmPasswordHint: 'اپنے پاس ورڈ کی تصدیق کریں',
      forgotPassword: 'پاس ورڈ بھول گئے؟',
      loginButton: 'لاگ ان کریں',
      createAccountButton: 'اکاؤنٹ بنائیں',
      orDivider: 'یا',
      continueWithGoogle: 'گوگل کے ساتھ جاری رکھیں',
      privacyBoxTitle: 'آپ کا ڈیٹا نجی اور محفوظ ہے',
      privacyBoxSub: 'ہم آپ کی معلومات کو کبھی شیئر نہیں کرتے',
      dontHaveAccount: 'اکاؤنٹ نہیں ہے؟',
      signUp: 'سائن اپ کریں',
      alreadyHaveAccountLink: 'پہلے سے اکاؤنٹ ہے؟',
      loginLink: 'لاگ ان کریں',
      verifyYourEmail: 'ای میل کی تصدیق کریں',
      verificationCodeSentTo: 'ہم نے 6 ہندسوں کا تصدیقی کوڈ بھیجا ہے',
      enterDigitCode: '6 ہندسوں کا کوڈ درج کریں',
      resendCodeIn: 'کوڈ دوبارہ بھیجیں',
      verifyAndContinue: 'تصدیق کریں اور جاری رکھیں',
      didntReceiveEmail: 'ای میل موصول نہیں ہوئی؟',
      resendCode: 'کوڈ دوبارہ بھیجیں',
      codeMustBe6Digits: 'برائے مہربانی مکمل 6 ہندسوں کا کوڈ درج کریں',
      invalidVerificationCode: 'تصدیقی کوڈ غلط ہے۔ دوبارہ کوشش کریں۔',
      verificationCodeResent: 'تصدیقی کوڈ کامیابی سے بھیج دیا گیا',
      forgotPasswordTitle: 'پاس ورڈ بھول گئے؟',
      forgotPasswordSub:
          'فکر نہ کریں! اپنا ای میل درج کریں اور ہم آپ کو پاس ورڈ ری سیٹ لنک بھیجیں گے۔',
      passwordResetInfoCard:
          'ہم آپ کے رجسٹرڈ ای میل ایڈریس پر پاس ورڈ ری سیٹ لنک بھیجیں گے۔',
      rememberYourPassword: 'پاس ورڈ یاد آ گیا؟',
      sendResetLink: 'ری سیٹ لنک بھیجیں',
      backToLogin: 'لاگ ان پر واپس جائیں',
      resetYourPassword: 'پاس ورڈ ری سیٹ کریں',
      resetPasswordSub: 'پاس ورڈ ری سیٹ کرنے کے لیے نیچے نیا پاس ورڈ درج کریں۔',
      newPasswordLabel: 'نیا پاس ورڈ',
      newPasswordHint: 'اپنا نیا پاس ورڈ درج کریں',
      confirmNewPasswordLabel: 'نئے پاس ورڈ کی تصدیق کریں',
      confirmNewPasswordHint: 'اپنا نیا پاس ورڈ دوبارہ درج کریں',
      passwordStrengthLabel: 'پاس ورڈ کی طاقت:',
      passwordStrengthWeak: 'کمزور',
      passwordStrengthFair: 'مناسب',
      passwordStrengthGood: 'اچھا',
      passwordStrengthStrong: 'مضبوط',
      passwordsMatch: 'پاس ورڈ مطابقت رکھتے ہیں',
      passwordsDoNotMatch: 'پاس ورڈ مطابقت نہیں رکھتے',
      resetPasswordButton: 'پاس ورڈ ری سیٹ کریں',
      signedOutFromDevicesInfo:
          'پاس ورڈ ری سیٹ کرنے کے بعد آپ کو تمام ڈیوائسز سے سائن آؤٹ کر دیا جائے گا۔',
      needHelp: 'مدد چاہیے؟',
      contactSupport: 'سپورٹ سے رابطہ کریں',
      passwordResetSuccess: 'پاس ورڈ کامیابی سے ری سیٹ ہو گیا!',
      passwordResetSuccessTitle: 'پاس ورڈ کامیابی سے\nری سیٹ ہو گیا!',
      passwordResetSuccessSub: 'آپ کا پاس ورڈ کامیابی سے ری سیٹ کر دیا گیا ہے۔',
      accountIsSecureTitle: 'آپ کا اکاؤنٹ محفوظ ہے',
      loginWithNewPasswordSub: 'اب آپ اپنے نئے پاس ورڈ کے ساتھ لاگ ان کر سکتے ہیں۔',
      goToLogin: 'لاگ ان پر جائیں',
      backToHome: 'ہوم پر واپس جائیں',
      emailNotFound: 'ای میل ایڈریس نہیں ملا۔ برائے مہربانی چیک کریں اور دوبارہ کوشش کریں۔',
      invalidEmail: 'برائے مہربانی درست ای میل ایڈریس درج کریں',
      invalidPassword: 'پاس ورڈ کم از کم 8 حروف کا ہونا چاہیے',
      passwordMismatch: 'پاس ورڈ مختلف ہیں',
      nameRequired: 'برائے مہربانی اپنا نام درج کریں',
      logout: 'لاگ آؤٹ',
      chooseYourGenderTitlePrefix: 'اپنا جینڈر ',
      chooseYourGenderTitleHighlight: 'منتخب کریں',
      chooseGenderSub: 'یہ آپ کے تجربے کو بہتر بنانے میں ہماری مدد کرتا ہے۔',
      male: 'مرد',
      female: 'عورت',
      selectIfMale: 'اگر آپ مرد ہیں تو منتخب کریں',
      selectIfFemale: 'اگر آپ عورت ہیں تو منتخب کریں',
      continueButton: 'جاری رکھیں',
      genderPrivacyTitle: 'آپ کی معلومات محفوظ ہے',
      genderPrivacySub: 'ہم آپ کی پرائیویسی کا احترام کرتے ہیں اور آپ کا ڈیٹا راز میں رکھتے ہیں۔',
      navHome: 'ہوم',
      navNamaz: 'نماز',
      navDua: 'دعا',
      navProgress: 'ترقی',
      navProfile: 'پروفائل',
      qiblaTitle: 'قبلہ کی سمت',
      qiblaSubTitle: 'اپنے مقام سے قبلہ کی سمت معلوم کریں',
      qiblaCardPrefix: 'قبلہ',
      qiblaCardSuffix: 'کے فاصلے پر ہے',
      qiblaFacingStatus: 'آپ قبلہ کی سمت کا سامنا کر رہے ہیں',
      yourLocation: 'آپ کا مقام',
      currentLocationPlaceholder: 'موجودہ مقام',
      tapToRefresh: 'مقام کو دوبارہ تازہ کرنے کے لیے ٹیپ کریں',
      accuracy: 'درستگی',
      accuracyHigh: 'زیادہ',
      accuracyMedium: 'درمیانی',
      accuracyLow: 'کم',
      locationPermissionDenied: 'قبلہ کی سمت معلوم کرنے کے لیے مقام کی اجازت ضروری ہے۔',
      sensorUnavailable: 'اس ڈیوائس پر قطب نما سنسر دستیاب نہیں ہے۔',
      homeGreetingSmall: 'السلام علیکم 🌿',
      homeGreetingLarge: 'الحمدللہ!',
      homeGreetingSubtext: 'آئیں آج کو کل سے بہتر بنائیں۔',
      homeRamadanGreetingLarge: 'رمضان مبارک! 🌙',
      homeRamadanGreetingSubtext: 'اللہ کرے یہ رمضان برکت، سکون اور لامتناہی اجر لائے۔ 💚',
      homeDailyProgress: 'روزانہ کی پیش رفت',
      homeKeepGoing: 'جاری رکھیں',
      homeRamadanKeepGoing: 'آئیں اس رمضان کا ہر لمحہ قیمتی بنائیں۔',
      homeComplete: 'مکمل',
      homeStreak: 'سلسلہ',
      homeStreakDays: 'دن',
      homeEnableLocation: 'فعال کریں',
      homeLocationNotice: 'درست نماز کے اوقات کے لیے لوکیشن آن کریں۔',
      homeMashaAllah: 'ماشاء اللہ!',
      homeTodaysSalah: 'آج کی نماز',
      homeSalahPaused: 'نماز (معطل)',
      homeSalahPausedInfo: 'حیض کے دوران نماز معطل ہے۔',
      prayerFajr: 'فجر',
      prayerDhuhr: 'ظہر',
      prayerAsr: 'عصر',
      prayerMaghrib: 'مغرب',
      prayerIsha: 'عشاء',
      homeViewAll: 'سب دیکھیں',
      homeTodaysIbadah: 'آج کی عبادت',
      homeOtherIbadahActive: 'دیگر عبادات (فعال)',
      homeActive: 'فعال',
      homeRamadanProgress: 'رمضان کی پیش رفت',
      homeFastingDay: 'روزے کا دن',
      homeSuhoorEnd: 'سحری ختم',
      homeIftarTime: 'افطار کا وقت',
      homeTimeLeft: 'باقی وقت',
      homeQuran: 'قرآن',
      homeQuranSubtitle: 'پڑھنا جاری رکھیں',
      homeZikr: 'ذکر',
      homeZikrSubtitle: 'ذکر جاری رکھیں',
      homeDua: 'دعا',
      homeDuaSubtitle: 'دعا کرتے رہیں',
      homeDailyHabits: 'روزانہ کی عادات',
      homeDailyHabitsSubtitle: 'اچھی عادات بنائیں',
      homeIbadahLog: 'عبادت کا ریکارڈ',
      homeIbadahLogSubtitle: 'اپنی عبادت ریکارڈ کریں',
      homeNotes: 'نوٹس',
      homeNotesSubtitle: 'تأملات لکھیں',
      homeProfile: 'پروفائل',
      homeProfileSubtitle: 'اپنا پروفائل دیکھیں',
      homeJournal: 'روزنامچہ',
      homeJournalSubtitle: 'میرے تأملات',
      homeDuaShareMessage:
          'اعمال ٹریکر کے ساتھ اپنی روزمرہ کی دعائیں اور عبادات پڑھیں، ٹریک کریں اور غور کریں۔ ابھی ڈاؤن لوڈ کریں: https://play.google.com/store/apps/details?id=in.amaaltracker.app',
      homeDuaEmpty: 'آج کے لیے کوئی دعا دستیاب نہیں ہے۔',
      homeDuaEmptySub: 'روزانہ کے تأملات کے لیے جلد دوبارہ دیکھیں۔',
      homeMenstrualCalendarTitle: 'حیض کی تاریخ',
      homeMenstrualNoDaysYet: 'ابھی تک کوئی دن ریکارڈ نہیں ہوا۔',
      homeMenstrualNoDaysSub:
          'حیض موڈ فعال ہونے پر، آپ کی تاریخیں یہاں ریکارڈ ہوں گی۔',
      homeDownloadDuaSuccess: 'دعا کارڈ گیلری میں محفوظ ہو گیا!',
      homeDownloadDuaError: 'دعا کارڈ محفوظ کرنے میں ناکامی۔',
      homeDownloadDuaPermission: 'گیلری کی اجازت مسترد کر دی گئی۔',
      homeShareDuaError: 'دعا کارڈ شیئر کرنے میں ناکامی۔',
      homeShareDuaSubject: 'آج کی دعا - اعمال ٹریکر',
      shareProgressMessage:
          'اعمال ٹریکر کے ساتھ میری عبادت کا سفر! اپنی نمازیں، تلاوتِ قرآن اور روزمرہ کی عادات کو بھی ٹریک کریں۔ ابھی ڈاؤن لوڈ کریں: https://play.google.com/store/apps/details?id=in.amaaltracker.app',
      shareProgressSubject: 'میری عبادت کا سفر - اعمال ٹریکر',
      shareProgressDownloadSuccess: 'کارڈ آپ کی تصاویر میں محفوظ ہو گیا! 📸',
      shareProgressDownloadError: 'کارڈ محفوظ کرنے میں ناکامی۔',
      shareProgressShareError: 'کارڈ شیئر کرنے میں ناکامی۔',
      homeSalahNoLocationTitle: 'مقام فعال کریں',
      homeSalahNoLocationSub:
          'آپ کے شہر کے لیے نماز کے درست اوقات معلوم کرنے کے لیے مقام کی ضرورت ہے۔',
      homeSalahEnableLocationCta: 'مقام فعال کریں',
      homeSalahTimeUnknown: '--:--',
      homeMenstrualMode: 'حیض موڈ',
      homeMenstrualModeSubtitle: 'نماز کا ریکارڈ معطل ہے۔ دیگر عبادات کا ریکارڈ جاری رہے گا۔',
      homeMenstrualActiveLabel: '♥ فعال',
      homeMenstrualStarted: 'شروع ہوا',
      homeMenstrualExpectedEnd: 'متوقع اختتام',
      homeMenstrualDaysTotal: 'کل دن',
      homeMenstrualSalahPaused: 'نماز معطل ہے',
      homeMenstrualSalahPausedDetail: 'اس دوران فرض نمازیں معطل رہیں گی اور سلسلے یا تکمیل میں نہیں گنی جائیں گی۔',
      homeMenstrualSalahWillResume: 'حیض ختم ہونے کے بعد نماز خودبخود فعال ہو جائے گی۔',
      homeMenstrualRemember: 'یاد رکھیں',
      homeMenstrualRememberText: 'یہ ایک فطری عمل ہے۔ اپنا خیال رکھیں اور دیگر عبادات پر توجہ دیں۔ اللہ آپ کی نیت کو سمجھتا اور اجر دیتا ہے۔',
      homeMenstrualPeriodEnded: 'حیض ختم ہوگیا؟',
      homeMenstrualPeriodEndedSubtitle: 'نماز کا ریکارڈ فعال کریں اور اپنا سلسلہ دوبارہ شروع کریں۔',
      homeMenstrualEndMode: 'حیض موڈ ختم کریں',
      homeMenstrualViewCalendar: 'حیض کیلنڈر دیکھیں',
      homeRamadanMode: 'رمضان موڈ',
      homeRamadanModeSubtitle: 'رمضان مبارک! اپنے روزے اور عبادات ریکارڈ کریں۔',
      homeRamadanModeActive: '🌙 فعال',
      homeEndDay: 'شکرگزاری کے ساتھ دن ختم کریں',
      homeEndDaySummary: 'دن ختم کریں اور خلاصہ دیکھیں',
      quranTitle: 'قرآن مجید',
      quranHeaderGreeting: 'السلام علیکم 🌿',
      quranHeaderPraise: 'الحمد للہ! 💚',
      quranHeaderSubtitle: 'قرآن وہ نور ہے جو ہمارے دلوں کو ہدایت دیتا ہے۔',
      continueReading: 'پڑھنا جاری رکھیں',
      startReading: 'پڑھنا شروع کریں',
      startButton: 'شروع کریں',
      lastReadPrefix: 'آخری بار پڑھا:',
      pagePrefix: 'صفحہ',
      juzPrefix: 'پارہ',
      readQuranTitle: 'قرآن پڑھیں',
      readQuranSubtitle: 'ترجمہ کے ساتھ قرآن پاک پڑھیں',
      juzTitle: 'پارے',
      juzSubtitle: 'پاروں کے حساب سے پڑھیں',
      readingGoalTitle: 'تلاوت کا ہدف',
      readingGoalSubtitle: 'اہداف طے کریں اور پیش رفت دیکھیں',
      surahsTitle: 'سورتیں',
      surahsSubtitle: 'قرآن پاک کی تمام سورتیں دیکھیں',
      bookmarksTitle: 'بک مارکس',
      bookmarksSubtitle: 'اپنی محفوظ کردہ آیات دیکھیں',
      lastReadTitle: 'آخری بار پڑھا',
      lastReadSubtitle: 'وہیں سے شروع کریں جہاں چھوڑا تھا',
      todaysProgress: 'آج کی پیش رفت',
      viewAll: 'سب دیکھیں',
      pagesRead: 'پڑھے گئے صفحات',
      ayahsRead: 'پڑھی گئی آیات',
      surahCompleted: 'مکمل سورتیں',
      dayStreak: 'مسلسل دن',
      verseOfTheDay: 'آج کی آیت',
      readMore: 'مزید پڑھیں',
      quranRetry: 'دوبارہ کوشش کریں',
      quranComingSoon: 'جلد آ رہا ہے',
      quranSurahListTitle: 'سورتوں کی فہرست',
      quranSurahListSubtitle: 'قرآن پاک کی تمام سورتیں دیکھیں',
      quranSearchSurahHint: 'سورہ تلاش کریں...',
      quranTabSurah: 'سورہ',
      quranTabJuz: 'پارہ',
      quranAllSurahs: 'تمام سورتیں',
      quranAllJuz: 'تمام پارے',
      quranSortNumberAsc: 'نمبر (1 - 114)',
      quranSortNumberDesc: 'نمبر (114 - 1)',
      quranAyahsUnit: 'آیات',
      quranAyahUnit: 'آیت',
      quranMeccan: 'مکی',
      quranMedinan: 'مدنی',
      quranNoSurahsFound: 'کوئی سورہ نہیں ملی',
      quranNoJuzFound: 'کوئی پارہ نہیں ملا',
      quranLoadError: 'سورتیں لوڈ کرنے میں ناکامی',
      quranStartsAt: 'شروع ہوتا ہے',
      readingSessionTitle: 'تلاوت سیشن',
      mushafViewTitle: 'مصحف منظر',
      surahDropdownLabel: 'سورہ',
      pageDropdownLabel: 'صفحہ',
      juzDropdownLabel: 'پارہ',
      previousButtonLabel: 'پچھلا',
      goToButtonLabel: 'جائیں',
      playButtonLabel: 'چلائیں',
      nextButtonLabel: 'اگلا',
      settingsButtonLabel: 'ترتیبات',
      audioComingSoon: 'آڈیو جلد دستیاب ہوگی',
      viewModeSetting: 'پڑھنے کا انداز',
      viewModeAyahList: 'آیات کی فہرست',
      viewModeMushaf: 'مصحف منظر',
      fontSizeSetting: 'عربی فونٹ کا سائز',
      showTranslationSetting: 'ترجمہ دکھائیں',
      resetDefaults: 'پہلے جیسا کریں',
      copyArabic: 'عربی کاپی کریں',
      copyArabicAndTranslation: 'عربی اور ترجمہ کاپی کریں',
      shareAyah: 'آیت شیئر کریں',
      setAsLastRead: 'آخری پڑھی گئی کے طور پر محفوظ کریں',
      bookmarkAdded: 'بک مارک محفوظ ہوگیا',
      bookmarkRemoved: 'بک مارک ہٹا دیا گیا',
      lastReadSet: 'آخری پڑھی گئی نشان زد کر دیا گیا',
      goToAyah: 'آیت پر جائیں',
      goToPage: 'صفحے پر جائیں',
      goToJuz: 'پارے پر جائیں',
      invalidAyahNumber: 'غلط آیت نمبر',
      invalidPageNumber: 'غلط صفحہ نمبر (1-604)',
      invalidJuzNumber: 'غلط پارہ نمبر (1-30)',
      readerErrorTitle: 'قرآن لوڈ کرنے میں ناکامی',
      switchViewMode: 'پڑھنے کا انداز تبدیل کریں',
      copyPosition: 'موجودہ مقام کاپی کریں',
      copiedToClipboard: 'کاپی کر لیا گیا',
      saveCurrentVerse: 'موجودہ آیت محفوظ کریں',
      noBookmarksTitle: 'ابھی کوئی بک مارک نہیں ہے',
      noBookmarksSubtitle: 'پڑھتے وقت آیات کو بعد میں آسانی سے دیکھنے کے لیے محفوظ کریں۔',
      browseSurahs: 'سورتیں دیکھیں',
      undo: 'واپس لیں',
      editNote: 'نوٹ میں ترمیم کریں',
      recentTabLabel: 'حالیہ',
      myProgressTitle: 'میری پیش رفت',
      quranJourneySubtitle: 'قرآن پاک کے ساتھ آپ کا سفر',
      youHaveRead: 'آپ نے پڑھا ہے',
      surahsRead: 'پڑھی گئی سورتیں',
      juzCompleted: 'مکمل پارے',
      surahProgress: 'سورتوں کی پیش رفت',
      readingHistory: 'پڑھنے کی تاریخ',
      completionProgress: 'تکمیل کی پیش رفت',
      noReadingSessions: 'ابھی تک پڑھنے کا کوئی سیشن ریکارڈ نہیں ہوا',
      recentSessions: 'حالیہ سیشن',
      keepGoingTitle: 'جاری رکھیں!',
      keepGoingSubtitle: 'قرآن پاک کو مکمل کرنے کی کلید استقامت ہے۔',
      loadMore: 'مزید لوڈ کریں',
      reportsTitle: 'رپورٹس',
      reportsSubtitle: 'اپنی پیش رفت دیکھیں اور اپنے عبادتی سفر پر غور کریں۔',
      progressSectionTitle: 'پیش رفت',
      progressSectionSubtitle: 'آپ کا سفر، ایک وقت میں ایک قدم۔',
      progressTabOverview: 'جائزہ',
      progressTabReports: 'رپورٹس',
      progressTabPrayer: 'نماز',
      progressTabQuranDhikr: 'قرآن و اذکار',
      progressTabAchievements: 'کامیابیاں',
      progressTabShare: 'شیئر',
      periodDaily: 'روزانہ',
      periodWeekly: 'ہفتہ وار',
      periodMonthly: 'ماہانہ',
      periodYearly: 'سالانہ',
      dailyOverview: 'روزانہ جائزہ',
      weeklyOverview: 'ہفتہ وار جائزہ',
      monthlyOverview: 'ماہانہ جائزہ',
      yearlyOverview: 'سالانہ جائزہ',
      completed: 'مکمل',
      missed: 'چھوٹی ہوئی',
      skipped: 'چھوڑی گئی',
      pending: 'باقی',
      pendingToday: 'آج باقی ہیں',
      ibadahProgress: 'عبادات کی پیش رفت',
      viewDetails: 'تفصیلات دیکھیں',
      ibadahSalah: 'نماز',
      ibadahQuran: 'قرآن',
      ibadahDhikr: 'اذکار',
      ibadahDuas: 'دعائیں',
      ibadahHabits: 'عادات',
      noGoal: 'کوئی ہدف نہیں',
      noData: 'کوئی ڈیٹا نہیں',
      completionTrend: 'تکمیل کا رجحان',
      last7Days: 'پچھلے 7 دن',
      thisWeek: 'اس ہفتے',
      thisMonth: 'اس ماہ',
      thisYear: 'اس سال',
      reportQuote1: 'ہر مستقل قدم آپ کو اللہ کے قریب کرتا ہے۔',
      reportQuote2: 'چھوٹے قدم دیرپا تبدیلی لاتے ہیں۔',
      reportQuote3: 'اللہ کے نزدیک سب سے محبوب عمل وہ ہے جو مستقل ہو، اگرچہ تھوڑا ہی ہو۔',
      reportsEmptyTitle: 'ابھی تک کوئی سرگرمی ریکارڈ نہیں ہوئی',
      reportsEmptyMessage: 'اپنی پیش رفت اور رجحانات دیکھنے کے لیے اپنی روزانہ کی عبادات ٹریک کرتے رہیں۔',
      reportsErrorTitle: 'رپورٹس لوڈ کرنے میں ناکامی',
      reportsErrorMessage: 'رپورٹس کا ڈیٹا لوڈ کرتے وقت ایک خرابی پیش آگئی۔ براہ کرم دوبارہ کوشش کریں۔',
      reportsRetry: 'دوبارہ کوشش کریں',
      comingSoon: 'جلد آ رہا ہے',
      today: 'آج',
      reportDetailStubTitle: 'رپورٹ کی تفصیلات',
      reportDetailStubMessage: 'تفصیلی ہسٹری اور گہرے اعداد و شمار یہاں دستیاب ہوں گے۔',
      todayProgress: 'آج کی پیش رفت',
      thisWeekProgress: 'اس ہفتے کی پیش رفت',
      thisMonthProgress: 'اس مہینے کی پیش رفت',
      thisYearProgress: 'اس سال کی پیش رفت',
      perfectDays: 'مکمل دن',
      bestDay: 'بہترین دن',
      goalMetDays: 'ہدف پورا کرنے کے دن',
      averagePerDay: 'روزانہ کی اوسط',
      activeDays: 'فعال دن',
      totalCount: 'کل تعداد',
      prayersCompleted: 'مکمل نمازیں',
      habitsCompleted: 'مکمل عادات',
      targetGoal: 'مقررہ ہدف',
      activityHistory: 'سرگرمی کی تاریخ',
      showMore: 'مزید دکھائیں',
      showLess: 'کم دکھائیں',
      noHistoryFound: 'اس مدت میں کوئی سرگرمی ریکارڈ نہیں ہوئی',
      noGoalSetBanner: 'اس زمرے کے لیے کوئی ہدف مقرر نہیں',
      activityTrend: 'سرگرمی کا رجحان',
      prayersUnit: 'نمازیں',
      pagesUnit: 'صفحات',
      countUnit: 'تعداد',
      duasUnit: 'دعائیں',
      habitsUnit: 'عادات',
      quranDhikrSubtitle:
          'اپنی تلاوت اور ذکر کا سراغ لگائیں اور اللہ سے جڑے رہیں۔',
      quranProgress: 'قرآن کی پیش رفت',
      dhikrProgress: 'ذکر کی پیش رفت',
      pagesToday: 'آج کے صفحات',
      currentStreak: 'موجودہ سلسلہ',
      recentReading: 'حالیہ تلاوت',
      pgsUnit: 'صفحات',
      todaysCount: 'آج کی گنتی',
      dailyCountLast7Days: 'روزانہ گنتی (گزشتہ 7 دن)',
      quranDhikrQuote:
          'جتنا زیادہ آپ اللہ کو یاد کریں گے، اتنا ہی زیادہ سکون پائیں گے۔',
      daysUnit: 'دن',
      noGoalSet: 'کوئی ہدف مقرر نہیں',
      receiveNoNotifications: 'کوئی اطلاع موصول نہ کریں',
      receiveNoNotificationsSubtitle:
          'آن ہونے پر، نماز، ذکر اور رپورٹس کی تمام اطلاعات موقوف ہو جائیں گی۔',
      masterToggleDisabledHint:
          'انفرادی زمروں کا نظم کرنے کے لیے "کوئی اطلاع موصول نہ کریں" کو بند کریں۔',
      sponsorModalTitle: 'اعمال ٹریکر کی مدد کریں',
      sponsorModalSubtitle:
          'اعمال ٹریکر کو امت کے لیے مفت، اشتہارات سے پاک اور ترقی پذیر رکھنے میں ہماری مدد کریں۔ ہر تعاون اہم ہے!',
      sponsorModalButton: 'اسپانسر بنیں',
    ),
    AppLanguage.hindi: LocalizedStrings(
      welcomeTitle: 'अमाल ट्रैकर में\nआपका स्वागत है',
      welcomeSubtitle:
          'अपनी इबादत का ध्यान रखें, अपनी यात्रा पर विचार करें\nऔर हर दिन आध्यात्मिक रूप से आगे बढ़ें।',
      feature1Title: 'इबादत ट्रैक करें',
      feature1Sub: 'अपनी पूजा में निरंतरता बनाएं',
      feature2Title: 'पढ़ें और सीखें',
      feature2Sub: 'कुरान, स्वास्थ्य, दुआएं और अधिक',
      feature3Title: 'प्रगति ट्रैक करें',
      feature3Sub: 'प्रगति देखें और हर दिन बेहतर बनें',
      getStarted: 'शुरू करें',
      alreadyHaveAccount: 'मेरा पहले से एक खाता है',
      privacyNotice: 'आपका डेटा निजी और सुरक्षित है',
      skipSignup: 'साइन अप छोड़ें',
      guestNameModalTitle: 'स्वागत है, अतिथि',
      guestNameModalSubtitle:
          'कृपया अपना नाम दर्ज करें ताकि हम आपके अनुभव को बेहतर बना सकें।',
      guestNameLabel: 'आपका नाम',
      guestNameHint: 'उदा. अब्दुल्लाह',
      guestNameEmptyError: 'कृपया अपना नाम दर्ज करें',
      guestNameTooShortError: 'नाम कम से कम 2 अक्षरों का होना चाहिए',
      guestNameTooLongError: 'नाम 40 अक्षरों से अधिक नहीं हो सकता',
      cancel: 'रद्द करें',
      guestSignInOrCreateAccount: 'साइन इन करें / खाता बनाएं',
      guestSignInSubtitle: 'अपना डेटा सिंक करें और खाते की सुविधाएं पाएं',
      guestModeBadge: 'अतिथि मोड',
      guestNoEmail: 'साइन इन नहीं हैं (अतिथि)',
      welcomeBack: 'वापसी पर आपका स्वागत है',
      loginSubTitle: 'अपनी आध्यात्मिक यात्रा जारी रखने के लिए लॉगिन करें',
      createYourAccount: 'अपना खाता बनाएं',
      signUpSubTitle: 'अमाल ट्रैकर से जुड़ें और आज ही अपनी आध्यात्मिक यात्रा शुरू करें।',
      emailLabel: 'ईमेल पता',
      emailHint: 'अपना ईमेल पता दर्ज करें',
      nameLabel: 'नाम',
      nameHint: 'अपना नाम दर्ज करें',
      passwordLabel: 'पासवर्ड',
      passwordHint: 'अपना पासवर्ड दर्ज करें',
      confirmPasswordLabel: 'पासवर्ड की पुष्टि करें',
      confirmPasswordHint: 'अपने पासवर्ड की पुष्टि करें',
      forgotPassword: 'पासवर्ड भूल गए?',
      loginButton: 'लॉगिन',
      createAccountButton: 'खाता बनाएं',
      orDivider: 'या',
      continueWithGoogle: 'गूगल के साथ जारी रखें',
      privacyBoxTitle: 'आपका डेटा निजी और सुरक्षित है',
      privacyBoxSub: 'हम आपकी जानकारी कभी साझा नहीं करते',
      dontHaveAccount: 'क्या आपके पास खाता नहीं है?',
      signUp: 'साइन अप',
      alreadyHaveAccountLink: 'पहले से ही एक खाता है?',
      loginLink: 'लॉगिन',
      verifyYourEmail: 'अपना ईमेल सत्यापित करें',
      verificationCodeSentTo: 'हमने 6 अंकों का सत्यापन कोड भेजा है',
      enterDigitCode: '6 अंकों का कोड दर्ज करें',
      resendCodeIn: 'कोड पुनः भेजें',
      verifyAndContinue: 'सत्यापित करें और आगे बढ़ें',
      didntReceiveEmail: 'ईमेल प्राप्त नहीं हुआ?',
      resendCode: 'कोड दोबारा भेजें',
      codeMustBe6Digits: 'कृपया पूरा 6 अंकों का कोड दर्ज करें',
      invalidVerificationCode: 'अमान्य सत्यापन कोड। कृपया पुनः प्रयास करें।',
      verificationCodeResent: 'सत्यापन कोड सफलतापूर्वक भेजा गया',
      forgotPasswordTitle: 'पासवर्ड भूल गए?',
      forgotPasswordSub:
          'चिंता न करें! अपना ईमेल पता दर्ज करें और हम आपको पासवर्ड रीसेट लिंक भेजेंगे।',
      passwordResetInfoCard:
          'हम आपके पंजीकृत ईमेल पते पर एक पासवर्ड रीसेट लिंक भेजेंगे।',
      rememberYourPassword: 'अपना पासवर्ड याद है?',
      sendResetLink: 'रीसेट लिंक भेजें',
      backToLogin: 'लॉगिन पर वापस जाएं',
      resetYourPassword: 'अपना पासवर्ड रीसेट करें',
      resetPasswordSub: 'अपना पासवर्ड रीसेट करने के लिए नीचे नया पासवर्ड दर्ज करें।',
      newPasswordLabel: 'नया पासवर्ड',
      newPasswordHint: 'अपना नया पासवर्ड दर्ज करें',
      confirmNewPasswordLabel: 'नया पासवर्ड पुष्टि करें',
      confirmNewPasswordHint: 'अपना नया पासवर्ड पुनः दर्ज करें',
      passwordStrengthLabel: 'पासवर्ड की ताकत:',
      passwordStrengthWeak: 'कमजोर',
      passwordStrengthFair: 'समान्य',
      passwordStrengthGood: 'अच्छा',
      passwordStrengthStrong: 'मजबूत',
      passwordsMatch: 'पासवर्ड मेल खाते हैं',
      passwordsDoNotMatch: 'पासवर्ड मेल नहीं खाते',
      resetPasswordButton: 'पासवर्ड रीसेट करें',
      signedOutFromDevicesInfo:
          'पासवर्ड रीसेट करने के बाद आप सभी उपकरणों से साइन आउट हो जाएंगे।',
      needHelp: 'सहायता चाहिए?',
      contactSupport: 'सहायता से संपर्क करें',
      passwordResetSuccess: 'पासवर्ड सफलतापूर्वक रीसेट हो गया!',
      passwordResetSuccessTitle: 'पासवर्ड सफलता पूर्वक\nरीसेट हो गया!',
      passwordResetSuccessSub: 'आपका पासवर्ड सफलता पूर्वक रीसेट कर दिया गया है।',
      accountIsSecureTitle: 'आपका खाता सुरक्षित है',
      loginWithNewPasswordSub: 'अब आप अपने नए पासवर्ड के साथ लॉगिन कर सकते हैं।',
      goToLogin: 'लॉगिन पर जाएं',
      backToHome: 'होम पर वापस जाएं',
      emailNotFound: 'ईमेल पता नहीं मिला। कृपया जांचें और पुनः प्रयास करें।',
      invalidEmail: 'कृपया एक मान्य ईमेल पता दर्ज करें',
      invalidPassword: 'पासवर्ड कम से कम 8 अक्षरों का होना चाहिए',
      passwordMismatch: 'पासवर्ड मेल नहीं खाते',
      nameRequired: 'कृपया अपना नाम दर्ज करें',
      logout: 'लॉग आउट',
      chooseYourGenderTitlePrefix: 'अपना लिंग ',
      chooseYourGenderTitleHighlight: 'चुनें',
      chooseGenderSub: 'यह आपके अनुभव को बेहतर बनाने में मदद करता है।',
      male: 'पुरुष',
      female: 'महिला',
      selectIfMale: 'यदि आप पुरुष हैं तो चुनें',
      selectIfFemale: 'यदि आप महिला हैं तो चुनें',
      continueButton: 'जारी रखें',
      genderPrivacyTitle: 'आपकी जानकारी सुरक्षित है',
      genderPrivacySub: 'हम आपकी गोपनीयता का सम्मान करते हैं और आपके डेटा को गोपनीय रखते हैं।',
      navHome: 'होम',
      navNamaz: 'नमाज़',
      navDua: 'दुआ',
      navProgress: 'प्रगति',
      navProfile: 'प्रोफ़ाइल',
      qiblaTitle: 'क़िबला दिशा',
      qiblaSubTitle: 'अपने स्थान से क़िबला की दिशा ज्ञात करें',
      qiblaCardPrefix: 'क़िबला',
      qiblaCardSuffix: 'पर है',
      qiblaFacingStatus: 'आप क़िबला दिशा की ओर हैं',
      yourLocation: 'आपका स्थान',
      currentLocationPlaceholder: 'वर्तमान स्थान',
      tapToRefresh: 'स्थान ताज़ा करने के लिए टैप करें',
      accuracy: 'सटीकता',
      accuracyHigh: 'उच्च',
      accuracyMedium: 'मध्यम',
      accuracyLow: 'कम',
      locationPermissionDenied: 'क़िबला दिशा की गणना के लिए स्थान अनुमति आवश्यक है।',
      sensorUnavailable: 'इस उपकरण पर कंपास सेंसर उपलब्ध नहीं है।',
      homeGreetingSmall: 'अस्सलामु अलैकुम 🌿',
      homeGreetingLarge: 'अलहम्दुलिल्लाह!',
      homeGreetingSubtext: 'आइए आज को कल से बेहतर बनाएं।',
      homeRamadanGreetingLarge: 'रमज़ान मुबारक! 🌙',
      homeRamadanGreetingSubtext: 'अल्लाह करे यह रमज़ान बरकत, शांति और अनंत सवाब लाए। 💚',
      homeDailyProgress: 'दैनिक प्रगति',
      homeKeepGoing: 'जारी रखें',
      homeRamadanKeepGoing: 'इस रमज़ान का हर पल कीमती बनाएं।',
      homeComplete: 'पूर्ण',
      homeStreak: 'स्ट्रीक',
      homeStreakDays: 'दिन',
      homeEnableLocation: 'चालू करें',
      homeLocationNotice: 'सटीक नमाज़ समय के लिए लोकेशन चालू करें।',
      homeMashaAllah: 'माशाअल्लाह!',
      homeTodaysSalah: 'आज की नमाज़',
      homeSalahPaused: 'नमाज़ (रुकी हुई)',
      homeSalahPausedInfo: 'माहवारी के दौरान नमाज़ रुकी हुई है।',
      prayerFajr: 'फ़ज्र',
      prayerDhuhr: 'ज़ुहर',
      prayerAsr: 'अस्र',
      prayerMaghrib: 'मग़रिब',
      prayerIsha: 'ईशा',
      homeViewAll: 'सभी देखें',
      homeTodaysIbadah: 'आज की इबादत',
      homeOtherIbadahActive: 'अन्य इबादत (सक्रिय)',
      homeActive: 'सक्रिय',
      homeRamadanProgress: 'रमज़ान प्रगति',
      homeFastingDay: 'रोज़े का दिन',
      homeSuhoorEnd: 'सहरी समाप्ति',
      homeIftarTime: 'इफ्तार का समय',
      homeTimeLeft: 'बचा समय',
      homeQuran: 'क़ुरान',
      homeQuranSubtitle: 'पढ़ना जारी रखें',
      homeZikr: 'ज़िक्र',
      homeZikrSubtitle: 'ज़िक्र जारी रखें',
      homeDua: 'दुआ',
      homeDuaSubtitle: 'दुआ करते रहें',
      homeDailyHabits: 'दैनिक आदतें',
      homeDailyHabitsSubtitle: 'अच्छी आदतें बनाएं',
      homeIbadahLog: 'इबादत लॉग',
      homeIbadahLogSubtitle: 'अपनी इबादत रिकॉर्ड करें',
      homeNotes: 'नोट्स',
      homeNotesSubtitle: 'विचार लिखें',
      homeProfile: 'प्रोफ़ाइल',
      homeProfileSubtitle: 'अपनी प्रोफ़ाइल देखें',
      homeJournal: 'डायरी',
      homeJournalSubtitle: 'मेरे विचार',
      homeDuaShareMessage:
          'अमाल ट्रैकर के साथ अपनी दैनिक दुआओं और इबादत को पढ़ें, ट्रैक करें और मनन करें। अभी डाउनलोड करें: https://play.google.com/store/apps/details?id=in.amaaltracker.app',
      homeDuaEmpty: 'आज के लिए कोई दुआ उपलब्ध नहीं है।',
      homeDuaEmptySub: 'दैनिक चिंतन के लिए जल्द ही दोबारा देखें।',
      homeMenstrualCalendarTitle: 'माहवारी इतिहास',
      homeMenstrualNoDaysYet: 'अभी तक कोई दिन दर्ज नहीं हुआ।',
      homeMenstrualNoDaysSub:
          'जब माहवारी मोड सक्रिय होगा, तो आपकी तारीखें यहां ट्रैक होंगी।',
      homeDownloadDuaSuccess: 'दुआ कार्ड गैलरी में सहेजा गया!',
      homeDownloadDuaError: 'दुआ कार्ड सहेजने में विफल।',
      homeDownloadDuaPermission: 'गैलरी अनुमति अस्वीकृत।',
      homeShareDuaError: 'दुआ कार्ड साझा करने में विफल।',
      homeShareDuaSubject: 'आज की दुआ - अमाल ट्रैकर',
      shareProgressMessage:
          'अमाल ट्रैकर के साथ मेरी इबादत का सफर! अपनी नमाज़, कुरान पढ़ना और दैनिक आदतें भी ट्रैक करें। अभी डाउनलोड करें: https://play.google.com/store/apps/details?id=in.amaaltracker.app',
      shareProgressSubject: 'मेरी इबादत का सफर - अमाल ट्रैकर',
      shareProgressDownloadSuccess: 'कार्ड आपकी तस्वीरों में सहेज लिया गया! 📸',
      shareProgressDownloadError: 'कार्ड सहेजने में विफल।',
      shareProgressShareError: 'कार्ड साझा करने में विफल।',
      homeSalahNoLocationTitle: 'स्थान सक्षम करें',
      homeSalahNoLocationSub:
          'आपके शहर के लिए नमाज़ का सही समय जानने के लिए स्थान की आवश्यकता है।',
      homeSalahEnableLocationCta: 'स्थान सक्षम करें',
      homeSalahTimeUnknown: '--:--',
      homeMenstrualMode: 'माहवारी मोड',
      homeMenstrualModeSubtitle: 'नमाज़ ट्रैकिंग रुकी हुई है। अन्य इबादत ट्रैकिंग जारी रहेगी।',
      homeMenstrualActiveLabel: '♥ सक्रिय',
      homeMenstrualStarted: 'शुरू हुई',
      homeMenstrualExpectedEnd: 'अपेक्षित समाप्ति',
      homeMenstrualDaysTotal: 'कुल दिन',
      homeMenstrualSalahPaused: 'नमाज़ रुकी हुई है',
      homeMenstrualSalahPausedDetail: 'इस दौरान फर्ज़ नमाज़ें अक्षम हैं और आपकी स्ट्रीक में नहीं गिनी जाएंगी।',
      homeMenstrualSalahWillResume: 'माहवारी समाप्त होने के बाद नमाज़ स्वतः सक्रिय हो जाएगी।',
      homeMenstrualRemember: 'याद रखें',
      homeMenstrualRememberText: 'यह एक प्राकृतिक प्रक्रिया है। अपना ख्याल रखें और अन्य इबादत पर ध्यान दें। अल्लाह आपकी नीयत को समझता और सवाब देता है।',
      homeMenstrualPeriodEnded: 'माहवारी खत्म?',
      homeMenstrualPeriodEndedSubtitle: 'नमाज़ ट्रैकिंग सक्रिय करें और अपनी स्ट्रीक फिर शुरू करें।',
      homeMenstrualEndMode: 'माहवारी मोड समाप्त करें',
      homeMenstrualViewCalendar: 'माहवारी कैलेंडर देखें',
      homeRamadanMode: 'रमज़ान मोड',
      homeRamadanModeSubtitle: 'रमज़ान मुबारक! अपना रोज़ा और इबादत ट्रैक करें।',
      homeRamadanModeActive: '🌙 सक्रिय',
      homeEndDay: 'शुक्रगुज़ारी के साथ दिन समाप्त करें',
      homeEndDaySummary: 'दिन समाप्त करें और सारांश देखें',
      quranTitle: 'क़ुरआन मजीद',
      quranHeaderGreeting: 'अस्सलाम अलैकुम 🌿',
      quranHeaderPraise: 'अलहम्दुलिल्लाह! 💚',
      quranHeaderSubtitle: 'क़ुरआन वह नूर है जो हमारे दिलों को राह दिखाता है।',
      continueReading: 'पढ़ना जारी रखें',
      startReading: 'पढ़ना शुरू करें',
      startButton: 'शुरू करें',
      lastReadPrefix: 'अंतिम बार पढ़ा:',
      pagePrefix: 'पृष्ठ',
      juzPrefix: 'पारा',
      readQuranTitle: 'क़ुरआन पढ़ें',
      readQuranSubtitle: 'अनुवाद के साथ पवित्र क़ुरआन पढ़ें',
      juzTitle: 'पारा',
      juzSubtitle: 'पारे के अनुसार ब्राउज़ करें और पढ़ें',
      readingGoalTitle: 'पढ़ने का लक्ष्य',
      readingGoalSubtitle: 'लक्ष्य निर्धारित करें और प्रगति ट्रैक करें',
      surahsTitle: 'सूरह',
      surahsSubtitle: 'क़ुरआन की सभी सूरह देखें',
      bookmarksTitle: 'बुकमार्क',
      bookmarksSubtitle: 'अपनी सहेजी गई आयतें देखें',
      lastReadTitle: 'अंतिम पढ़ा हुआ',
      lastReadSubtitle: 'जहाँ छोड़ा था वहीं से जारी रखें',
      todaysProgress: 'आज की प्रगति',
      viewAll: 'सभी देखें',
      pagesRead: 'पढ़े गए पृष्ठ',
      ayahsRead: 'पढ़ी गई आयतें',
      surahCompleted: 'पूर्ण सूरह',
      dayStreak: 'दिन की स्ट्रीक',
      verseOfTheDay: 'आज की आयत',
      readMore: 'और पढ़ें',
      quranRetry: 'पुनः प्रयास करें',
      quranComingSoon: 'जल्द आ रहा है',
      quranSurahListTitle: 'सूरह सूची',
      quranSurahListSubtitle: 'क़ुरआन की सभी सूरह देखें',
      quranSearchSurahHint: 'सूरह खोजें...',
      quranTabSurah: 'सूरह',
      quranTabJuz: 'पारा',
      quranAllSurahs: 'सभी सूरह',
      quranAllJuz: 'सभी पारे',
      quranSortNumberAsc: 'संख्या (1 - 114)',
      quranSortNumberDesc: 'संख्या (114 - 1)',
      quranAyahsUnit: 'आयतें',
      quranAyahUnit: 'आयत',
      quranMeccan: 'मक्की',
      quranMedinan: 'मदनी',
      quranNoSurahsFound: 'कोई सूरह नहीं मिली',
      quranNoJuzFound: 'कोई पारा नहीं मिला',
      quranLoadError: 'सूरह लोड करने में विफल',
      quranStartsAt: 'शुरू होता है',
      readingSessionTitle: 'क़ुरआन पठन',
      mushafViewTitle: 'मुस़हफ़ दृश्य',
      surahDropdownLabel: 'सूरह',
      pageDropdownLabel: 'पृष्ठ',
      juzDropdownLabel: 'पारा',
      previousButtonLabel: 'पिछला',
      goToButtonLabel: 'जाएं',
      playButtonLabel: 'चलाएं',
      nextButtonLabel: 'अगला',
      settingsButtonLabel: 'सेटिंग्स',
      audioComingSoon: 'ऑडियो जल्द आ रहा है',
      viewModeSetting: 'पठन मोड',
      viewModeAyahList: 'आयात सूची',
      viewModeMushaf: 'मुस़हफ़ दृश्य',
      fontSizeSetting: 'अरबी फ़ॉन्ट आकार',
      showTranslationSetting: 'अनुवाद दिखाएं',
      resetDefaults: 'डिफ़ॉल्ट पर रीसेट करें',
      copyArabic: 'अरबी कॉपी करें',
      copyArabicAndTranslation: 'अरबी और अनुवाद कॉपी करें',
      shareAyah: 'आयत साझा करें',
      setAsLastRead: 'अंतिम पढ़ा के रूप में सेट करें',
      bookmarkAdded: 'बुकमार्क जोड़ा गया',
      bookmarkRemoved: 'बुकमार्क हटाया गया',
      lastReadSet: 'अंतिम पढ़ा के रूप में चिह्नित किया गया',
      goToAyah: 'आयत पर जाएं',
      goToPage: 'पृष्ठ पर जाएं',
      goToJuz: 'पारे पर जाएं',
      invalidAyahNumber: 'अमान्य आयत संख्या',
      invalidPageNumber: 'अमान्य पृष्ठ संख्या (1-604)',
      invalidJuzNumber: 'अमान्य पारा संख्या (1-30)',
      readerErrorTitle: 'क़ुरआन लोड करने में असमर्थ',
      switchViewMode: 'रीडिंग मोड बदलें',
      copyPosition: 'स्थान कॉपी करें',
      copiedToClipboard: 'क्लिपबोर्ड पर कॉपी किया गया',
      saveCurrentVerse: 'वर्तमान आयत सहेजें',
      noBookmarksTitle: 'अभी कोई बुकमार्क नहीं है',
      noBookmarksSubtitle: 'पढ़ते समय बाद में आसानी से देखने के लिए आयतों को सहेजें।',
      browseSurahs: 'सूरह ब्राउज़ करें',
      undo: 'पूर्ववत करें',
      editNote: 'नोट संपादित करें',
      recentTabLabel: 'हाल ही में',
      myProgressTitle: 'मेरी प्रगति',
      quranJourneySubtitle: 'क़ुरआन के साथ आपकी यात्रा',
      youHaveRead: 'आपने पढ़ा है',
      surahsRead: 'पढ़ी गई सूरह',
      juzCompleted: 'पूरे किए गए पारे',
      surahProgress: 'सूरह प्रगति',
      readingHistory: 'पठन इतिहास',
      completionProgress: 'समाप्ति प्रगति',
      noReadingSessions: 'अभी तक कोई पठन सत्र रिकॉर्ड नहीं हुआ',
      recentSessions: 'हाल के सत्र',
      keepGoingTitle: 'जारी रखें!',
      keepGoingSubtitle: 'क़ुरआन को पूरा करने की कुंजी निरंतरता है।',
      loadMore: 'और लोड करें',
      reportsTitle: 'रिपोर्ट्स',
      reportsSubtitle: 'अपनी प्रगति देखें और अपनी इबादत यात्रा पर विचार करें।',
      progressSectionTitle: 'प्रगति',
      progressSectionSubtitle: 'आपकी यात्रा, एक समय में एक कदम।',
      progressTabOverview: 'अवलोकन',
      progressTabReports: 'रिपोर्ट्स',
      progressTabPrayer: 'नमाज़',
      progressTabQuranDhikr: 'क़ुरआन और ज़िक्र',
      progressTabAchievements: 'उपलब्धियां',
      progressTabShare: 'साझा करें',
      periodDaily: 'दैनिक',
      periodWeekly: 'साप्ताहिक',
      periodMonthly: 'मासिक',
      periodYearly: 'वार्षिक',
      dailyOverview: 'दैनिक अवलोकन',
      weeklyOverview: 'साप्ताहिक अवलोकन',
      monthlyOverview: 'मासिक अवलोकन',
      yearlyOverview: 'वार्षिक अवलोकन',
      completed: 'पूर्ण',
      missed: 'छूटा हुआ',
      skipped: 'छोड़ा गया',
      pending: 'लंबित',
      pendingToday: 'आज लंबित हैं',
      ibadahProgress: 'इबादत प्रगति',
      viewDetails: 'विवरण देखें',
      ibadahSalah: 'नमाज़',
      ibadahQuran: 'क़ुरआन',
      ibadahDhikr: 'ज़िक्र',
      ibadahDuas: 'दुआएं',
      ibadahHabits: 'आदतें',
      noGoal: 'कोई लक्ष्य नहीं',
      noData: 'कोई डेटा नहीं',
      completionTrend: 'पूर्णता रुझान',
      last7Days: 'पिछले 7 दिन',
      thisWeek: 'इस सप्ताह',
      thisMonth: 'इस महीने',
      thisYear: 'इस वर्ष',
      reportQuote1: 'हर निरंतर कदम आपको अल्लाह के करीब लाता है।',
      reportQuote2: 'छोटे कदम स्थायी बदलाव लाते हैं।',
      reportQuote3: 'अल्लाह को सबसे प्रिय कार्य वह है जो निरंतर हो, भले ही वह छोटा हो।',
      reportsEmptyTitle: 'अभी तक कोई गतिविधि ट्रैक नहीं हुई',
      reportsEmptyMessage: 'अपनी प्रगति और रुझान देखने के लिए अपनी दैनिक इबादत को ट्रैक करते रहें।',
      reportsErrorTitle: 'रिपोर्ट लोड करने में असमर्थ',
      reportsErrorMessage: 'आपकी रिपोर्ट डेटा लोड करते समय एक त्रुटि हुई। कृपया पुन: प्रयास करें।',
      reportsRetry: 'पुन: प्रयास करें',
      comingSoon: 'जल्द आ रहा है',
      today: 'आज',
      reportDetailStubTitle: 'रिपोर्ट विवरण',
      reportDetailStubMessage: 'विस्तृत इतिहास और गहन आंकड़े यहां उपलब्ध होंगे।',
      todayProgress: 'आज की प्रगति',
      thisWeekProgress: 'इस सप्ताह की प्रगति',
      thisMonthProgress: 'इस महीने की प्रगति',
      thisYearProgress: 'इस वर्ष की प्रगति',
      perfectDays: 'उत्कृष्ट दिन',
      bestDay: 'सर्वश्रेष्ठ दिन',
      goalMetDays: 'लक्ष्य प्राप्ति के दिन',
      averagePerDay: 'दैनिक औसत',
      activeDays: 'सक्रिय दिन',
      totalCount: 'कुल संख्या',
      prayersCompleted: 'पूर्ण नमाज़ें',
      habitsCompleted: 'पूर्ण आदतें',
      targetGoal: 'निर्धारित लक्ष्य',
      activityHistory: 'गतिविधि इतिहास',
      showMore: 'और देखें',
      showLess: 'कम देखें',
      noHistoryFound: 'इस अवधि में कोई गतिविधि दर्ज नहीं है',
      noGoalSetBanner: 'इस श्रेणी के लिए कोई लक्ष्य निर्धारित नहीं है',
      activityTrend: 'गतिविधि का रुझान',
      prayersUnit: 'नमाज़ें',
      pagesUnit: 'पृष्ठ',
      countUnit: 'गिनती',
      duasUnit: 'दुआएं',
      habitsUnit: 'आदतें',
      quranDhikrSubtitle:
          'अपने पाठ और धिक्र को ट्रैक करें और अल्लाह से जुड़े रहें।',
      quranProgress: 'क़ुरआन प्रगति',
      dhikrProgress: 'धिक्र प्रगति',
      pagesToday: 'आज के पृष्ठ',
      currentStreak: 'वर्तमान स्ट्रीक',
      recentReading: 'हाल का पाठ',
      pgsUnit: 'पृष्ठ',
      todaysCount: 'आज की गिनती',
      dailyCountLast7Days: 'दैनिक गिनती (पिछले 7 दिन)',
      quranDhikrQuote:
          'जितना अधिक आप अल्लाह को याद करेंगे, उतनी ही अधिक शांति आपको मिलेगी।',
      daysUnit: 'दिन',
      noGoalSet: 'कोई लक्ष्य निर्धारित नहीं',
      receiveNoNotifications: 'कोई सूचनाएं प्राप्त न करें',
      receiveNoNotificationsSubtitle:
          'चालू होने पर, सभी नमाज़, धिक्र और रिपोर्ट सूचनाएं रोक दी जाएंगी।',
      masterToggleDisabledHint:
          'व्यक्तिगत श्रेणियों को प्रबंधित करने के लिए "कोई सूचनाएं प्राप्त न करें" बंद करें।',
      sponsorModalTitle: 'अमाल ट्रैकर का समर्थन करें',
      sponsorModalSubtitle:
          'उम्मत के लिए अमाल ट्रैकर को मुफ़्त, विज्ञापन-मुक्त और आगे बढ़ाने में हमारी मदद करें। हर योगदान मायने रखता है!',
      sponsorModalButton: 'प्रायोजक बनें',
    ),

  };

  static LocalizedStrings of(AppLanguage language) {
    return values[language] ?? values[AppLanguage.english]!;
  }
}
