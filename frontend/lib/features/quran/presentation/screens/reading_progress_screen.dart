import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../providers/reading_progress_provider.dart';
import '../utils/quran_formatters.dart';
import '../widgets/progress_continue_reading_card.dart';
import '../widgets/progress_motivational_card.dart';
import '../widgets/reading_progress_hero_card.dart';
import '../widgets/recent_session_timeline_item.dart';
import '../widgets/surah_progress_carousel.dart';
import 'quran_reader_args.dart';

/// Screen displaying reading statistics, surah progress, reading history, and completion stats.
///
/// Designed to match Image B closely, with dark top header, hero card, surah carousel,
/// tab switcher, continue reading card, recent sessions timeline, and motivational card.
class ReadingProgressScreen extends ConsumerStatefulWidget {
  const ReadingProgressScreen({super.key});

  @override
  ConsumerState<ReadingProgressScreen> createState() => _ReadingProgressScreenState();
}

class _ReadingProgressScreenState extends ConsumerState<ReadingProgressScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(readingProgressNotifierProvider.notifier).load();
    });
  }

  Future<void> _openReader(int surahId, int ayahNumber, {int? page, int? juz}) async {
    await context.pushNamed(
      RouteNames.quranReader,
      extra: QuranReaderArgs(
        surahId: surahId,
        ayahNumber: ayahNumber,
        page: page,
        juz: juz,
      ),
    );
    if (!mounted) return;
    ref.read(readingProgressNotifierProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(readingProgressNotifierProvider);
    final homeState = ref.watch(homeStateProvider);
    final s = LocalizedStrings.of(ref.watch(languageProvider));

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female && homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: _buildHeader(context, s),
        bodyContent: _buildBody(context, state, s),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, LocalizedStrings s) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Back Button
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Title & Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.myProgressTitle,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s.quranJourneySubtitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
              ],
            ),
          ),

          // Calendar Button
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${s.dayStreak}: ${ref.read(readingProgressNotifierProvider).streak.currentStreak}',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.calendar_today_outlined,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, ReadingProgressState state, LocalizedStrings s) {
    if (state.isLoading && state.progress == null && state.recentSessions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF16A34A),
        ),
      );
    }

    if (state.errorMessage != null && state.progress == null && state.recentSessions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 52,
                color: AppColors.error,
              ),
              const SizedBox(height: 12),
              Text(
                state.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  ref.read(readingProgressNotifierProvider.notifier).refresh();
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(s.quranRetry),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF16A34A),
      onRefresh: () async {
        await ref.read(readingProgressNotifierProvider.notifier).refresh();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── 1. Hero Card ──
            ReadingProgressHeroCard(
              completion: state.completion,
              totalAyahsRead: state.completion.uniqueAyahsRead,
            ),
            const SizedBox(height: 20),

            // ── 2. Surah Progress Section ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.surahProgress,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurfaceStrong,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    ref.read(readingProgressNotifierProvider.notifier).setTab(ProgressTab.completion);
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        s.viewAll,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: Color(0xFF16A34A),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (state.completion.surahProgress.isNotEmpty)
              SurahProgressCarousel(
                items: state.completion.surahProgress,
                onSurahTap: (item) {
                  _openReader(item.surahId, 1);
                },
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Center(
                  child: Text(
                    s.noReadingSessions,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),

            // ── 3. Tab Selector ──
            _buildTabSelector(context, state.selectedTab, s),
            const SizedBox(height: 18),

            // ── 4. Tab Content ──
            if (state.selectedTab == ProgressTab.history)
              _buildHistoryTabContent(context, state, s)
            else
              _buildCompletionTabContent(context, state, s),

            const SizedBox(height: 24),

            // ── 5. Motivational Card ──
            ProgressMotivationalCard(
              title: s.keepGoingTitle,
              message: s.keepGoingSubtitle,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabSelector(BuildContext context, ProgressTab currentTab, LocalizedStrings s) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(23),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              context: context,
              icon: Icons.history_rounded,
              title: s.readingHistory,
              isSelected: currentTab == ProgressTab.history,
              onTap: () {
                ref.read(readingProgressNotifierProvider.notifier).setTab(ProgressTab.history);
              },
            ),
          ),
          Expanded(
            child: _buildTabButton(
              context: context,
              icon: Icons.pie_chart_outline_rounded,
              title: s.completionProgress,
              isSelected: currentTab == ProgressTab.completion,
              onTap: () {
                ref.read(readingProgressNotifierProvider.notifier).setTab(ProgressTab.completion);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required BuildContext context,
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(23),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: isSelected ? const Color(0xFF16A34A) : AppColors.onSurfaceMuted,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? const Color(0xFF16A34A) : AppColors.onSurfaceMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTabContent(BuildContext context, ReadingProgressState state, LocalizedStrings s) {
    final progress = state.progress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Continue Reading Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              s.continueReading,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurfaceStrong,
              ),
            ),
            GestureDetector(
              onTap: () {
                context.pushNamed(RouteNames.quranSurahList);
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.viewAll,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: Color(0xFF16A34A),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Continue Reading Card
        if (progress != null && progress.lastSurahId > 0) ...[
          ProgressContinueReadingCard(
            surahName: state.lookupSurahName(progress.lastSurahId),
            locationText: '${s.pageDropdownLabel} ${progress.lastPage} • ${s.juzDropdownLabel} ${progress.lastJuz}',
            lastReadTime: QuranFormatters.formatSingleLineSessionDate(progress.updatedAt),
            lastReadLabel: s.lastReadTitle,
            onContinue: () {
              _openReader(
                progress.lastSurahId,
                progress.lastAyahNumber,
                page: progress.lastPage,
                juz: progress.lastJuz,
              );
            },
          ),
        ] else ...[
          ProgressContinueReadingCard(
            surahName: state.lookupSurahName(1),
            locationText: '${s.pageDropdownLabel} 1 • ${s.juzDropdownLabel} 1',
            lastReadTime: s.startReading,
            lastReadLabel: s.startReading,
            onContinue: () {
              _openReader(1, 1, page: 1, juz: 1);
            },
          ),
        ],
        const SizedBox(height: 20),

        // Recent Sessions Container
        _buildRecentSessionsBox(context, state, s),
      ],
    );
  }

  Widget _buildRecentSessionsBox(BuildContext context, ReadingProgressState state, LocalizedStrings s) {
    final sessions = state.recentSessions;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.surfaceBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.recentSessions,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurfaceStrong,
            ),
          ),
          const SizedBox(height: 16),

          if (sessions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  s.noReadingSessions,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ),
            )
          else ...[
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final session = sessions[index];
                final (dateLabel, timeLabel) =
                    QuranFormatters.formatSessionDateAndTime(session.startedAt);

                return RecentSessionTimelineItem(
                  session: session,
                  surahName: state.lookupSurahName(session.surahId),
                  dateLabel: dateLabel,
                  timeLabel: timeLabel,
                  pageLabel: s.pageDropdownLabel,
                  juzLabel: s.juzDropdownLabel,
                  ayahLabel: s.quranAyahsUnit,
                  isLast: index == sessions.length - 1 && !state.hasMoreSessions,
                  onTap: () {
                    _openReader(
                      session.surahId,
                      session.startAyah,
                    );
                  },
                );
              },
            ),

            if (state.hasMoreSessions)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextButton.icon(
                    onPressed: () {
                      ref.read(readingProgressNotifierProvider.notifier).loadMoreSessions();
                    },
                    icon: const Icon(Icons.expand_more, size: 18, color: Color(0xFF16A34A)),
                    label: Text(
                      s.loadMore,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompletionTabContent(BuildContext context, ReadingProgressState state, LocalizedStrings s) {
    final list = state.completion.surahProgress;

    if (list.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Center(
          child: Text(
            s.noReadingSessions,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceMuted,
            ),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.completionProgress,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurfaceStrong,
            ),
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (context, index) => const Divider(height: 16),
            itemBuilder: (context, index) {
              final item = list[index];
              return InkWell(
                onTap: () => _openReader(item.surahId, 1),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.surahNameEnglish,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurfaceStrong,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${s.juzDropdownLabel} ${item.juz} • ${s.pageDropdownLabel} ${item.startPage} – ${item.endPage}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: item.percentage,
                                minHeight: 4,
                                backgroundColor: const Color(0xFFF1F5F9),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF16A34A),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        '${(item.percentage * 100).round()}%',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
