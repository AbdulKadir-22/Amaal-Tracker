import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hijri/hijri_calendar.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../../home/presentation/widgets/home_sidebar.dart';
import '../../domain/entities/surah_entity.dart';
import '../widgets/continue_reading_card.dart';
import '../widgets/quran_header.dart';
import '../widgets/quran_quick_actions.dart';
import '../widgets/quran_stats_row.dart';
import '../widgets/verse_of_the_day_card.dart';
import 'quran_reader_args.dart';

class QuranHomeScreen extends ConsumerStatefulWidget {
  const QuranHomeScreen({super.key});

  @override
  ConsumerState<QuranHomeScreen> createState() => _QuranHomeScreenState();
}

class _QuranHomeScreenState extends ConsumerState<QuranHomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load Quran home data once on initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(quranHomeNotifierProvider.notifier).load();
      if (ref.read(surahListNotifierProvider).allSurahs.isEmpty) {
        ref.read(surahListNotifierProvider.notifier).load();
      }
    });
  }

  Future<void> _navigateTo(String path, {Object? extra}) async {
    await context.push(path, extra: extra);
    if (!mounted) return;
    ref.read(quranHomeNotifierProvider.notifier).refresh();
  }

  String _computeHijriDate() {
    try {
      final hijri = HijriCalendar.now();
      final monthNames = [
        'Muharram', 'Safar', "Rabi' al-Awwal", "Rabi' al-Thani",
        'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', "Sha'ban",
        'Ramadan', 'Shawwal', "Dhu al-Qi'dah", 'Dhu al-Hijjah',
      ];
      final month = hijri.hMonth >= 1 && hijri.hMonth <= 12
          ? monthNames[hijri.hMonth - 1]
          : 'Month';
      return '${hijri.hDay} $month ${hijri.hYear} AH';
    } catch (_) {
      return '24 Shawwal 1446 AH';
    }
  }

  String _computeGregorianDate() {
    final now = DateTime.now();
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final dayName = days[(now.weekday - 1) % 7];
    final monthName = months[now.month - 1];
    return '$dayName, ${now.day} $monthName ${now.year}';
  }

  String _formatLastReadTime(DateTime time) {
    final now = DateTime.now();
    final isToday = now.year == time.year &&
        now.month == time.month &&
        now.day == time.day;

    final hour = time.hour > 12
        ? time.hour - 12
        : (time.hour == 0 ? 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final amPm = time.hour >= 12 ? 'PM' : 'AM';
    final timeStr = '$hour:$minute $amPm';

    if (isToday) {
      return 'Today, $timeStr';
    } else {
      return '${time.day}/${time.month}, $timeStr';
    }
  }

  String _lookupSurahName(int surahId, List<SurahEntity> surahs) {
    if (surahs.isNotEmpty) {
      for (final s in surahs) {
        if (s.id == surahId) return s.nameTransliteration;
      }
    }
    // Standard names for initial surahs fallback
    if (surahId == 1) return 'Surah Al-Fatihah';
    if (surahId == 2) return 'Surah Al-Baqarah';
    if (surahId == 94) return 'Surah Ash-Sharh';
    return 'Surah $surahId';
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeStateProvider);
    final quranState = ref.watch(quranHomeNotifierProvider);
    final surahState = ref.watch(surahListNotifierProvider);
    final s = LocalizedStrings.of(ref.watch(languageProvider));

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final progress = quranState.progress;
    final hasProgress = progress != null && progress.lastSurahId > 0;
    final activeSurahId = hasProgress ? progress.lastSurahId : 1;
    final activeAyahNumber = hasProgress ? progress.lastAyahNumber : 1;
    final activePage = hasProgress ? progress.lastPage : 1;
    final activeJuz = hasProgress ? progress.lastJuz : 1;
    final surahName = _lookupSurahName(activeSurahId, surahState.allSurahs);

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: const HomeSidebar(),
      body: ModuleBackground(
        mode: bgMode,
        headerContent: QuranHeader(
          greeting: s.quranHeaderGreeting,
          praise: s.quranHeaderPraise,
          subtitle: s.quranHeaderSubtitle,
          hijriDate: _computeHijriDate(),
          gregorianDate: _computeGregorianDate(),
        ),
        bodyContent: RefreshIndicator(
          color: const Color(0xFF16A34A),
          onRefresh: () async {
            await ref.read(quranHomeNotifierProvider.notifier).refresh();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Error State Banner ──
                if (quranState.errorMessage != null && !quranState.isLoading)
                  _buildErrorBanner(quranState.errorMessage!, s),

                // ── Loading Skeleton / Indicator ──
                if (quranState.isLoading && progress == null)
                  _buildLoadingSkeleton()
                else ...[
                  // ── 1. Continue / Start Reading Card ──
                  ContinueReadingCard(
                    title: hasProgress ? s.continueReading : s.startReading,
                    surahName: surahName,
                    ayahNumber: activeAyahNumber,
                    page: activePage,
                    juz: activeJuz,
                    lastReadTime: hasProgress
                        ? _formatLastReadTime(progress.updatedAt)
                        : null,
                    progressFraction: hasProgress
                        ? (activeAyahNumber / 286.0).clamp(0.05, 1.0)
                        : 0.05,
                    isEmptyState: !hasProgress,
                    buttonLabel: hasProgress ? s.continueButton : s.startButton,
                    pageLabel: s.pagePrefix,
                    juzLabel: s.juzPrefix,
                    lastReadPrefix: s.lastReadPrefix,
                    onContinue: () {
                      _navigateTo(
                        RouteNames.quranReaderPath,
                        extra: QuranReaderArgs(
                          surahId: activeSurahId,
                          ayahNumber: activeAyahNumber,
                          page: activePage,
                          juz: activeJuz,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // ── 2. Quick Actions Grid ──
                  QuranQuickActions(
                    readQuranTitle: s.readQuranTitle,
                    readQuranSubtitle: s.readQuranSubtitle,
                    juzTitle: s.juzTitle,
                    juzSubtitle: s.juzSubtitle,
                    readingGoalTitle: s.readingGoalTitle,
                    readingGoalSubtitle: s.readingGoalSubtitle,
                    surahsTitle: s.surahsTitle,
                    surahsSubtitle: s.surahsSubtitle,
                    bookmarksTitle: s.bookmarksTitle,
                    bookmarksSubtitle: s.bookmarksSubtitle,
                    lastReadTitle: s.lastReadTitle,
                    lastReadSubtitle: s.lastReadSubtitle,
                    onReadQuranTap: () {
                      _navigateTo(
                        RouteNames.quranReaderPath,
                        extra: QuranReaderArgs(
                          surahId: activeSurahId,
                          ayahNumber: activeAyahNumber,
                          page: activePage,
                          juz: activeJuz,
                        ),
                      );
                    },
                    onJuzTap: () {
                      _navigateTo(RouteNames.quranSurahListPath);
                    },
                    onReadingGoalsTap: () {
                      _navigateTo(RouteNames.quranGoalsPath);
                    },
                    onSurahsTap: () {
                      _navigateTo(RouteNames.quranSurahListPath);
                    },
                    onBookmarksTap: () {
                      _navigateTo(RouteNames.quranBookmarksPath);
                    },
                    onLastReadTap: () {
                      _navigateTo(
                        RouteNames.quranReaderPath,
                        extra: QuranReaderArgs(
                          surahId: activeSurahId,
                          ayahNumber: activeAyahNumber,
                          page: activePage,
                          juz: activeJuz,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // ── 3. Today's Progress Statistics ──
                  QuranStatsRow(
                    pagesRead: (quranState.todayAyahsCount / 15).ceil(),
                    ayahsRead: quranState.todayAyahsCount,
                    surahsCompleted: quranState.todayAyahsCount >= 20 ? 1 : 0,
                    dayStreak: quranState.streak.currentStreak,
                    title: s.todaysProgress,
                    viewAllLabel: s.viewAll,
                    pagesReadLabel: s.pagesRead,
                    ayahsReadLabel: s.ayahsRead,
                    surahCompletedLabel: s.surahCompleted,
                    dayStreakLabel: s.dayStreak,
                    onViewAllTap: () {
                      _navigateTo(RouteNames.quranProgressPath);
                    },
                  ),

                  const SizedBox(height: 20),

                  // ── 4. Verse of the Day Card ──
                  if (quranState.verseOfTheDay != null)
                    VerseOfTheDayCard(
                      verse: quranState.verseOfTheDay,
                      surahName: _lookupSurahName(
                        quranState.verseOfTheDay!.surahId,
                        surahState.allSurahs,
                      ),
                      title: s.verseOfTheDay,
                      readMoreLabel: s.readMore,
                      onTap: () {
                        _navigateTo(
                          RouteNames.quranReaderPath,
                          extra: QuranReaderArgs(
                            surahId: quranState.verseOfTheDay!.surahId,
                            ayahNumber: quranState.verseOfTheDay!.ayahNumber,
                          ),
                        );
                      },
                      onShare: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${quranState.verseOfTheDay!.textArabic}\n"${quranState.verseOfTheDay!.translation}"',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    ),

                  // Bottom padding for navigation shell bar
                  const SizedBox(height: 80),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message, LocalizedStrings s) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFDC2626),
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFF991B1B),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () {
              ref.read(quranHomeNotifierProvider.notifier).load();
            },
            child: Text(
              s.quranRetry,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: const [
            CircularProgressIndicator(
              color: Color(0xFF16A34A),
              strokeWidth: 2.5,
            ),
            SizedBox(height: 16),
            Text(
              'Loading Quran...',
              style: TextStyle(
                color: AppColors.onSurfaceMuted,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
