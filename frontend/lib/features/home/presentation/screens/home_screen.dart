import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/gender.dart';
import '../../../salah/data/models/prayer_entry.dart';
import '../../../salah/data/models/prayer_status.dart';
import '../../../salah/data/models/prayer_type.dart';
import '../providers/home_state_provider.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/dua_of_the_day_card.dart';
import '../widgets/greeting_date_card.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_background.dart';
import '../widgets/home_sidebar.dart';
import '../widgets/ibadah_small_tile.dart';
import '../widgets/menstrual_calendar_bottom_sheet.dart';
import '../widgets/menstrual_mode_banner.dart';
import '../widgets/ramadan_progress_card.dart';
import '../widgets/salah_cards_row.dart';
import '../widgets/salah_completion_banner.dart';
import '../widgets/salah_row_widget.dart';
import '../widgets/section_header_widget.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../../core/widgets/sponsor_modal.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../salah/presentation/salah_labels.dart';
import '../../../settings/presentation/providers/profile_state_provider.dart';

/// Main Home Screen.
/// Assembles all home widgets over a mode-aware background with overlay.
/// Background image and overlay move along with scrolling.
/// Menstrual mode content expands inline for female users.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        SponsorModal.showIfScheduled(
          context,
          ref.read(preferenceServiceProvider),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeStateProvider);
    final notifier = ref.read(homeStateProvider.notifier);
    final currentLanguage = ref.watch(languageProvider);
    final s = LocalizedStrings.of(currentLanguage);
    final isRtl = currentLanguage.isRtl;

    final isFemale = state.gender == Gender.female;
    final isMenstrualActive = isFemale && state.isMenstrualModeActive;

    final authState = ref.watch(authStateNotifierProvider);
    final profileState = ref.watch(profileStateNotifierProvider);

    String userName = '';
    if (profileState is ProfileLoaded && profileState.profile.name.isNotEmpty) {
      userName = profileState.profile.name;
    } else if (authState is AuthAuthenticated && authState.user.name.isNotEmpty) {
      userName = authState.user.name;
    } else if (authState is AuthGuest && authState.name.isNotEmpty) {
      userName = authState.name;
    }

    final comma = isRtl ? '،' : ',';
    final greetingSmallText = userName.isNotEmpty
        ? '${s.homeGreetingSmall.replaceAll('🌿', '').trim()}$comma $userName 🌿'
        : s.homeGreetingSmall;

    // Today's real prayers and streak — the single source of truth that the
    // Salah detail screen also writes to.
    final salahState = ref.watch(salahStateNotifierProvider);
    final prayers = salahState.todayPrayers;
    final completedCount = prayers
        .where((p) => p.status == PrayerStatus.completed)
        .length;
    final qadhaCount = prayers
        .where((p) => p.status == PrayerStatus.qadha)
        .length;
    final isAllSalahPerformed =
        prayers.isNotEmpty && (completedCount + qadhaCount) == prayers.length;

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (state.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (isMenstrualActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: const HomeSidebar(),
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── App Bar ──
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 4.0,
                ),
                child: HomeAppBar(
                  // Always dark on the Dua background
                  isDark: true,
                ),
              ),
              const SizedBox(height: 8),

              // ── Greeting + Date ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Directionality(
                  textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
                  child: GreetingDateCard(
                    greetingSmall: greetingSmallText,
                    greetingLarge: state.isRamadanMode
                        ? s.homeRamadanGreetingLarge
                        : s.homeGreetingLarge,
                    greetingSubtext: state.isRamadanMode
                        ? s.homeRamadanGreetingSubtext
                        : s.homeGreetingSubtext,
                    hijriDate: state.hijriDate,
                    gregorianDate: state.gregorianDate,
                    isRamadanMode: state.isRamadanMode,
                    isMenstrualMode: isMenstrualActive,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        bodyContent: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Directionality(
            textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                16.0,
                20.0,
                16.0,
                AppSpacing.floatingNavBarContentPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Daily Progress Card ──
                  DailyProgressCard(
                    completedTasks: completedCount,
                    qadhaTasks: qadhaCount,
                    totalTasks: PrayerType.values.length,
                    streakDays: salahState.streakResult.currentStreak,
                    isRamadanMode: state.isRamadanMode,
                    isPeriodMode: isMenstrualActive,
                    completeLabel: s.homeComplete,
                    streakLabel: s.homeStreak,
                    daysLabel: s.homeStreakDays,
                    keepGoingLabel: state.isRamadanMode
                        ? s.homeRamadanKeepGoing
                        : s.homeKeepGoing,
                    dailyProgressLabel: s.homeDailyProgress,
                    mashaAllahLabel: s.homeMashaAllah,
                  ),

                  // ── Location notice (times fall back to the Kaaba) ──
                  if (!salahState.hasLocation) ...[
                    const SizedBox(height: 12),
                    _LocationNotice(s: s),
                  ],
                  const SizedBox(height: 20),

                  // ── Female-Only Menstrual Mode Banner (when not active) ──
                  if (isFemale && !isMenstrualActive) ...[
                    const MenstrualModeBanner(),
                    const SizedBox(height: 20),
                  ],

                  // ── Mode-aware main content ──
                  if (isMenstrualActive)
                    _MenstrualModeContent(
                      state: state,
                      notifier: notifier,
                      prayers: prayers,
                      hasLocation: salahState.hasLocation,
                      s: s,
                    )
                  else if (state.isRamadanMode)
                    _RamadanModeContent(
                      prayers: prayers,
                      isAllSalahPerformed: isAllSalahPerformed,
                      hasLocation: salahState.hasLocation,
                      s: s,
                    )
                  else
                    _DefaultModeContent(
                      prayers: prayers,
                      isAllSalahPerformed: isAllSalahPerformed,
                      hasLocation: salahState.hasLocation,
                      s: s,
                    ),

                  const SizedBox(height: 20),

                  // ── Dua of the Day ──
                  DuaOfTheDayCard(
                    dua: state.duaOfTheDay,
                    isLoading: state.isLoadingDua,
                  ),

                  // ── End Day Banner ──
                  const SizedBox(height: 20),
                  _EndDayBanner(s: s),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Location Notice
// ─────────────────────────────────────────────────────────────

/// Shown when the device position is unavailable, so the prayer times fall back
/// to the Kaaba. Offers a retry that re-requests the permission.
class _LocationNotice extends ConsumerWidget {
  final LocalizedStrings s;

  const _LocationNotice({required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceBorder, width: 1),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_off_rounded,
            color: AppColors.onSurfaceMuted,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              s.homeLocationNotice,
              style: const TextStyle(
                color: AppColors.onSurfaceMuted,
                fontSize: 11.5,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () =>
                ref.read(salahStateNotifierProvider.notifier).retryLocation(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.primaryMedium,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                s.homeEnableLocation,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Default Mode Content
// ─────────────────────────────────────────────────────────────

class _DefaultModeContent extends ConsumerWidget {
  final List<PrayerEntry> prayers;
  final bool isAllSalahPerformed;
  final bool hasLocation;
  final LocalizedStrings s;

  const _DefaultModeContent({
    required this.prayers,
    required this.isAllSalahPerformed,
    this.hasLocation = true,
    required this.s,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Today's Salah
        SalahRowWidget(
          prayers: prayers,
          strings: s,
          todaysSalahLabel: s.homeTodaysSalah,
          viewAllLabel: s.homeViewAll,
          hasLocation: hasLocation,
          onRadioTap: (entry) =>
              showFardQuickMarkBottomSheet(context, ref, entry, s),
        ),

        if (isAllSalahPerformed) ...[
          const SizedBox(height: 14),
          const SalahCompletionBanner(),
        ],

        const SizedBox(height: 20),

        // Today's Ibadah Header + 3-Column Grid (single clean ibadah section)
        SectionHeaderWidget(
          title: s.homeTodaysIbadah,
          titleColor: AppColors.onSurface,
        ),
        const SizedBox(height: 12),
        _IbadahQuickGrid(s: s, style: IbadahSmallTileStyle.defaultStyle),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Ramadan Mode Content
// ─────────────────────────────────────────────────────────────

class _RamadanModeContent extends ConsumerWidget {
  final List<PrayerEntry> prayers;
  final bool isAllSalahPerformed;
  final bool hasLocation;
  final LocalizedStrings s;

  const _RamadanModeContent({
    required this.prayers,
    required this.isAllSalahPerformed,
    this.hasLocation = true,
    required this.s,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Today's Salah
        SalahRowWidget(
          prayers: prayers,
          strings: s,
          todaysSalahLabel: s.homeTodaysSalah,
          viewAllLabel: s.homeViewAll,
          hasLocation: hasLocation,
          onRadioTap: (entry) =>
              showFardQuickMarkBottomSheet(context, ref, entry, s),
        ),

        if (isAllSalahPerformed) ...[
          const SizedBox(height: 14),
          const SalahCompletionBanner(),
        ],

        const SizedBox(height: 20),

        // Ramadan Progress Card
        const RamadanProgressCard(),
        const SizedBox(height: 20),

        // Other Ibadah (Active) Header + 3-Column Grid
        SectionHeaderWidget(
          title: s.homeOtherIbadahActive,
          titleColor: RamadanColors.primaryDark,
          badgeLabel: s.homeActive,
          badgeTextColor: RamadanColors.success,
          badgeBgColor: const Color(0xFFE8F5E9),
        ),
        const SizedBox(height: 12),
        _IbadahQuickGrid(s: s, style: IbadahSmallTileStyle.ramadan),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Menstrual Mode Content (inline — no navigation)
// ─────────────────────────────────────────────────────────────

class _MenstrualModeContent extends StatelessWidget {
  final HomeState state;
  final HomeNotifier notifier;
  final List<PrayerEntry> prayers;
  final bool hasLocation;
  final LocalizedStrings s;

  const _MenstrualModeContent({
    required this.state,
    required this.notifier,
    required this.prayers,
    this.hasLocation = true,
    required this.s,
  });

  @override
  Widget build(BuildContext context) {
    String startedOn = '—';
    String expectedEnd = '—';
    if (state.menstrualStartDate != null) {
      final d = state.menstrualStartDate!;
      startedOn = '${d.day} ${_monthName(d.month)} ${d.year}';
    }
    if (state.menstrualExpectedEndDate != null) {
      final d = state.menstrualExpectedEndDate!;
      expectedEnd = '${d.day} ${_monthName(d.month)} ${d.year}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── 1. Status Card ──
        _MenstrualStatusCard(
          state: state,
          notifier: notifier,
          s: s,
          startedOn: startedOn,
          expectedEnd: expectedEnd,
        ),
        const SizedBox(height: 16),

        // ── 2. Info Banner ──
        _MenstrualInfoBanner(s: s),
        const SizedBox(height: 20),

        // ── 3. Salah Paused Section ──
        SectionHeaderWidget(
          title: s.homeMenstrualSalahPaused,
          titleColor: MenstrualColors.menstrualTextPrimary,
          titlePrefixIcon: Icons.info_outline_rounded,
          prefixIconColor: MenstrualColors.menstrualDisabledText,
        ),
        const SizedBox(height: 12),
        SalahCardsRow(
          prayers: prayers,
          strings: s,
          isLocked: true,
          hasLocation: hasLocation,
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Text(
            s.homeMenstrualSalahWillResume,
            style: const TextStyle(
              color: MenstrualColors.menstrualDisabledText,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // ── 4. Other Ibadah (Active) ──
        SectionHeaderWidget(
          title: s.homeOtherIbadahActive,
          titleColor: MenstrualColors.menstrualTextPrimary,
          badgeLabel: s.homeActive,
          badgeTextColor: MenstrualColors.success,
          badgeBgColor: const Color(0xFFE8F5E9),
        ),
        const SizedBox(height: 12),
        _IbadahQuickGrid(s: s, style: IbadahSmallTileStyle.menstrual),
        const SizedBox(height: 20),

        // ── 5. Reassurance Card ──
        _MenstrualReassuranceCard(s: s),
        const SizedBox(height: 20),

        // ── 6. End Menstrual Mode Banner ──
        _EndMenstrualBanner(notifier: notifier, s: s),
      ],
    );
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[(month - 1).clamp(0, 11)];
  }
}

// ── Menstrual Status Card ──
class _MenstrualStatusCard extends StatelessWidget {
  final HomeState state;
  final HomeNotifier notifier;
  final LocalizedStrings s;
  final String startedOn;
  final String expectedEnd;

  const _MenstrualStatusCard({
    required this.state,
    required this.notifier,
    required this.s,
    required this.startedOn,
    required this.expectedEnd,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = state.isMenstrualModeActive;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: MenstrualColors.menstrualCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: MenstrualColors.menstrualBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: MenstrualColors.menstrual.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Heart icon
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: MenstrualColors.menstrualIconBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: MenstrualColors.menstrual,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),

          // Title & subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      s.homeMenstrualMode,
                      style: const TextStyle(
                        color: MenstrualColors.menstrualTextPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: MenstrualColors.menstrualIconBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          s.homeMenstrualActiveLabel,
                          style: const TextStyle(
                            color: MenstrualColors.menstrualDark,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  s.homeMenstrualModeSubtitle,
                  style: const TextStyle(
                    color: MenstrualColors.menstrualTextSecondary,
                    fontSize: 11.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 14),
                // View Period Calendar Button
                Consumer(
                  builder: (context, ref, _) {
                    return GestureDetector(
                      onTap: () {
                        MenstrualCalendarBottomSheet.show(
                          context,
                          storageService: ref.read(hiveStorageServiceProvider),
                          strings: s,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: MenstrualColors.menstrualCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: MenstrualColors.menstrualBorder,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_month_rounded,
                              color: MenstrualColors.menstrualDark,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              s.homeMenstrualViewCalendar,
                              style: const TextStyle(
                                color: MenstrualColors.menstrualTextPrimary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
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
          ),
          const SizedBox(width: 10),

          // Switch + dates
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Switch(
                value: isActive,
                onChanged: (val) => notifier.toggleMenstrualMode(val),
                activeThumbColor: MenstrualColors.menstrual,
                activeTrackColor: MenstrualColors.menstrualLight.withValues(
                  alpha: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.homeMenstrualStarted,
                style: const TextStyle(
                  color: MenstrualColors.menstrualDisabledText,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                startedOn,
                style: const TextStyle(
                  color: MenstrualColors.menstrualDark,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.homeMenstrualExpectedEnd,
                style: const TextStyle(
                  color: MenstrualColors.menstrualDisabledText,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                expectedEnd,
                style: const TextStyle(
                  color: MenstrualColors.menstrualDark,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: MenstrualColors.menstrualIconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '7 ${s.homeMenstrualDaysTotal}',
                  style: const TextStyle(
                    color: MenstrualColors.menstrualDark,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Menstrual Info Banner ──
class _MenstrualInfoBanner extends StatelessWidget {
  final LocalizedStrings s;
  const _MenstrualInfoBanner({required this.s});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MenstrualColors.menstrualCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MenstrualColors.menstrualBorder.withValues(alpha: 0.6),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: MenstrualColors.menstrualIconBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: MenstrualColors.menstrualTextPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.homeMenstrualSalahPaused,
                  style: const TextStyle(
                    color: MenstrualColors.menstrualTextPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s.homeMenstrualSalahPausedDetail,
                  style: const TextStyle(
                    color: MenstrualColors.menstrualTextSecondary,
                    fontSize: 11,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.person_pin_rounded,
            color: MenstrualColors.menstrualDisabledText,
            size: 32,
          ),
        ],
      ),
    );
  }
}

// ── Menstrual Reassurance Card ──
class _MenstrualReassuranceCard extends StatelessWidget {
  final LocalizedStrings s;
  const _MenstrualReassuranceCard({required this.s});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MenstrualColors.menstrualCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MenstrualColors.menstrualBorder.withValues(alpha: 0.6),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: MenstrualColors.menstrualIconBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              color: MenstrualColors.menstrual,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.homeMenstrualRemember,
                  style: const TextStyle(
                    color: MenstrualColors.menstrualTextPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s.homeMenstrualRememberText,
                  style: const TextStyle(
                    color: MenstrualColors.menstrualTextSecondary,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── End Menstrual Mode Banner ──
class _EndMenstrualBanner extends StatelessWidget {
  final HomeNotifier notifier;
  final LocalizedStrings s;

  const _EndMenstrualBanner({required this.notifier, required this.s});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RamadanColors.goldBorder, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.homeMenstrualPeriodEnded,
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s.homeMenstrualPeriodEndedSubtitle,
                  style: const TextStyle(
                    color: Color(0xFF53665D),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => notifier.endMenstrualMode(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: MenstrualColors.menstrualDark,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: MenstrualColors.menstrualDark.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                s.homeMenstrualEndMode,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 3-column Ibadah Quick Grid (single reusable ibadah section)
// ─────────────────────────────────────────────────────────────

class _IbadahQuickGrid extends StatelessWidget {
  final LocalizedStrings s;
  final IbadahSmallTileStyle style;

  const _IbadahQuickGrid({required this.s, required this.style});

  @override
  Widget build(BuildContext context) {
    final tiles = [
      IbadahSmallTile(
        icon: Icons.menu_book_rounded,
        title: s.homeQuran,
        subtitle: s.homeQuranSubtitle,
        route: RouteNames.quranPath,
        style: style,
      ),
      IbadahSmallTile(
        icon: Icons.auto_awesome,
        title: s.homeZikr,
        subtitle: s.homeZikrSubtitle,
        route: RouteNames.zikrPath,
        style: style,
      ),
      IbadahSmallTile(
        icon: Icons.record_voice_over_rounded,
        title: s.homeDua,
        subtitle: s.homeDuaSubtitle,
        route: RouteNames.duaPath,
        style: style,
      ),
      IbadahSmallTile(
        icon: Icons.checklist_rounded,
        title: s.homeDailyHabits,
        subtitle: s.homeDailyHabitsSubtitle,
        route: RouteNames.habitDashboardPath,
        style: style,
      ),
      IbadahSmallTile(
        icon: Icons.book_rounded,
        title: s.homeJournal,
        subtitle: s.homeJournalSubtitle,
        route: RouteNames.journalListPath,
        style: style,
      ),
      IbadahSmallTile(
        icon: Icons.person_rounded,
        title: s.homeProfile,
        subtitle: s.homeProfileSubtitle,
        route: RouteNames.profilePath,
        style: style,
      ),
    ];

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: tiles[0]),
            const SizedBox(width: 8),
            Expanded(child: tiles[1]),
            const SizedBox(width: 8),
            Expanded(child: tiles[2]),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: tiles[3]),
            const SizedBox(width: 8),
            Expanded(child: tiles[4]),
            const SizedBox(width: 8),
            Expanded(child: tiles[5]),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// End Day Banner
// ─────────────────────────────────────────────────────────────

class _EndDayBanner extends StatelessWidget {
  final LocalizedStrings s;
  const _EndDayBanner({required this.s});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              s.homeEndDay,
              style: const TextStyle(
                color: AppColors.onSurface,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => context.go(RouteNames.reportsPath),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primaryMedium,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.homeEndDaySummary,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Quick-Mark Fard Bottom Sheet Confirmation Dialog
// ─────────────────────────────────────────────────────────────

void showFardQuickMarkBottomSheet(
  BuildContext context,
  WidgetRef ref,
  PrayerEntry entry,
  LocalizedStrings s,
) {
  final homeState = ref.read(homeStateProvider);
  final displayName = prayerDisplayName(
    entry.prayerType,
    s,
    entry.date,
    homeState.gender,
  );

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (modalContext) {
      return Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Quick Mark - $displayName',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onSurface,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.onSurfaceMuted,
                    ),
                    onPressed: () => Navigator.of(modalContext).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Warning Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(
                    color: const Color(0xFFFDE68A),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: Color(0xFFD97706),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'This will only mark the Fard prayer. To mark Sunnah, Witr, or other components in detail, open the namaz and mark it there.',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF92400E),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Option 1: Mark as Completed
              ElevatedButton(
                onPressed: () {
                  ref
                      .read(salahStateNotifierProvider.notifier)
                      .updatePrayerStatus(entry.id, PrayerStatus.completed);
                  Navigator.of(modalContext).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_rounded, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      entry.status == PrayerStatus.completed
                          ? 'Keep as Completed (Fard Only)'
                          : 'Mark as Completed',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Option 2: Mark as Qadha
              OutlinedButton(
                onPressed: () {
                  ref
                      .read(salahStateNotifierProvider.notifier)
                      .updatePrayerStatus(entry.id, PrayerStatus.qadha);
                  Navigator.of(modalContext).pop();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2563EB),
                  side: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.history_rounded, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      entry.status == PrayerStatus.qadha
                          ? 'Keep as Qadha (Fard Only)'
                          : 'Mark as Qadha',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              // Option 3: Reset / Unmark if already marked
              if (entry.isPerformed) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    ref
                        .read(salahStateNotifierProvider.notifier)
                        .updatePrayerStatus(entry.id, PrayerStatus.notStarted);
                    Navigator.of(modalContext).pop();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                    minimumSize: const Size(double.infinity, 44),
                  ),
                  child: const Text(
                    'Reset / Unmark Fard',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ],

              const SizedBox(height: 6),

              // Cancel button
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(modalContext).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.onSurfaceMuted,
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
