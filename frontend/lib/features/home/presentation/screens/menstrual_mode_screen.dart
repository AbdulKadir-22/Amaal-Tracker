import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../salah/data/models/prayer_entry.dart';
import '../providers/home_state_provider.dart';
import '../widgets/home_background.dart';
import '../widgets/ibadah_small_tile.dart';
import '../widgets/menstrual_calendar_bottom_sheet.dart';
import '../widgets/salah_cards_row.dart';

/// Real Menstrual Mode screen matching design specifications.
/// Fully wired to Hive via [HomeNotifier] and [HomeState].
class MenstrualModeScreen extends ConsumerWidget {
  const MenstrualModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeStateProvider);
    final notifier = ref.read(homeStateProvider.notifier);
    final isActive = state.isMenstrualModeActive;
    final salahState = ref.watch(salahStateNotifierProvider);
    final prayers = salahState.todayPrayers;
    final s = LocalizedStrings.of(ref.watch(languageProvider));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: HomeBackground(
        // Only an active cycle paints the screen; the management view for a
        // dormant cycle stays on the default light background.
        mode: isActive
            ? HomeBackgroundMode.menstrual
            : HomeBackgroundMode.defaultMode,
        isScrollable: false,
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  // ── App bar header ──
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 12.0,
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.8),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: MenstrualColors.menstrualTextPrimary,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Menstrual Mode',
                              style: TextStyle(
                                color: MenstrualColors.menstrualTextPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Manage your Menstrual Period Mode',
                              style: TextStyle(
                                color: MenstrualColors.menstrualTextSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ── Main Scrollable Body ──
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        16.0,
                        8.0,
                        16.0,
                        AppSpacing.floatingNavBarContentPadding,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── 1. Status Card ──
                          _buildStatusCard(context, state, notifier, isActive, s),
                          const SizedBox(height: 16),

                          // ── 2. Salah is paused Info Banner ──
                          _buildInfoBanner(),
                          const SizedBox(height: 20),

                          // ── 3. Salah Prayers (Paused) Section ──
                          _buildSalahPausedSection(prayers, s, hasLocation: salahState.hasLocation),
                          const SizedBox(height: 20),

                          // ── 4. Other Ibadah (Active) Section ──
                          _buildOtherIbadahSection(context, s),
                          const SizedBox(height: 20),

                          // ── 5. Reassurance Card ──
                          _buildReassuranceCard(),
                          const SizedBox(height: 20),

                          // ── 6. End Menstrual Mode Banner ──
                          _buildEndPeriodBanner(context, notifier),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 1. Main Status Card
  Widget _buildStatusCard(
    BuildContext context,
    HomeState state,
    HomeNotifier notifier,
    bool isActive,
    LocalizedStrings s,
  ) {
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
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Heart Circle Icon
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

              // Title & Subtitle Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        const Text(
                          'Menstrual Mode',
                          style: TextStyle(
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
                            child: const Text(
                              '♥ Active',
                              style: TextStyle(
                                color: MenstrualColors.menstrualDark,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Salah tracking is paused during your menstrual period. You can continue tracking other ibadah.',
                      style: TextStyle(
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

              // Right Switch & Dates Column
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
                  if (state.menstrualStartDate != null) ...[
                    const Text(
                      'Started on',
                      style: TextStyle(
                        color: MenstrualColors.menstrualDisabledText,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDate(state.menstrualStartDate!),
                      style: const TextStyle(
                        color: MenstrualColors.menstrualDark,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (state.menstrualExpectedEndDate != null) ...[
                    const SizedBox(height: 6),
                    const Text(
                      'Expected to end on',
                      style: TextStyle(
                        color: MenstrualColors.menstrualDisabledText,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDate(state.menstrualExpectedEndDate!),
                      style: const TextStyle(
                        color: MenstrualColors.menstrualDark,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: MenstrualColors.menstrualIconBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${state.menstrualStartDate != null && state.menstrualExpectedEndDate != null ? state.menstrualExpectedEndDate!.difference(state.menstrualStartDate!).inDays : 7} Days Total',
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
        ],
      ),
    );
  }

  /// 2. Info Banner: "Salah is paused"
  Widget _buildInfoBanner() {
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
              children: const [
                Text(
                  'Salah is paused',
                  style: TextStyle(
                    color: MenstrualColors.menstrualTextPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'During this time, Salah prayers are disabled and will not be counted in your streak or completion.',
                  style: TextStyle(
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

  /// 3. Salah Prayers (Paused) Section
  Widget _buildSalahPausedSection(
    List<PrayerEntry> prayers,
    LocalizedStrings s, {
    bool hasLocation = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Text(
              'Salah Prayers (Paused)',
              style: TextStyle(
                color: MenstrualColors.menstrualTextPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 6),
            Icon(
              Icons.info_outline_rounded,
              color: MenstrualColors.menstrualDisabledText,
              size: 14,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Row of 5 locked Salah cards
        SalahCardsRow(
          prayers: prayers,
          strings: s,
          isLocked: true,
          hasLocation: hasLocation,
        ),
        const SizedBox(height: 8),
        const Text(
          'Salah will be automatically enabled after your period ends.',
          style: TextStyle(
            color: MenstrualColors.menstrualDisabledText,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  /// 4. Other Ibadah (Active) Section
  Widget _buildOtherIbadahSection(BuildContext context, LocalizedStrings s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Other Ibadah (Active)',
              style: TextStyle(
                color: MenstrualColors.menstrualTextPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Active',
                style: TextStyle(
                  color: MenstrualColors.success,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: IbadahSmallTile(
                icon: Icons.menu_book_rounded,
                title: "Qur'an",
                subtitle: 'Continue reading',
                route: RouteNames.quranPath,
                style: IbadahSmallTileStyle.menstrual,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: IbadahSmallTile(
                icon: Icons.auto_awesome,
                title: 'Zikr',
                subtitle: 'Continue your zikr',
                route: RouteNames.zikrPath,
                style: IbadahSmallTileStyle.menstrual,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: IbadahSmallTile(
                icon: Icons.record_voice_over_rounded,
                title: s.homeDua,
                subtitle: s.homeDuaSubtitle,
                route: RouteNames.duaPath,
                style: IbadahSmallTileStyle.menstrual,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: IbadahSmallTile(
                icon: Icons.checklist_rounded,
                title: s.homeDailyHabits,
                subtitle: s.homeDailyHabitsSubtitle,
                route: RouteNames.habitDashboardPath,
                style: IbadahSmallTileStyle.menstrual,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: IbadahSmallTile(
                icon: Icons.book_rounded,
                title: s.homeJournal,
                subtitle: s.homeJournalSubtitle,
                route: RouteNames.journalListPath,
                style: IbadahSmallTileStyle.menstrual,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: IbadahSmallTile(
                icon: Icons.person_rounded,
                title: s.homeProfile,
                subtitle: s.homeProfileSubtitle,
                route: RouteNames.profilePath,
                style: IbadahSmallTileStyle.menstrual,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 5. Reassurance Card
  Widget _buildReassuranceCard() {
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
              children: const [
                Text(
                  'Remember',
                  style: TextStyle(
                    color: MenstrualColors.menstrualTextPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'This is a natural process. Take care of yourself and focus on other acts of worship. Allah understands and rewards your intention.',
                  style: TextStyle(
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

  /// 6. End Period Banner
  Widget _buildEndPeriodBanner(BuildContext context, HomeNotifier notifier) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RamadanColors.goldBorder, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Period ended?',
                  style: TextStyle(
                    color: Color(0xFF17352B),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Enable Salah tracking and resume your streak.',
                  style: TextStyle(color: Color(0xFF53665D), fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              notifier.endMenstrualMode();
              context.pop();
            },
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
              child: const Text(
                'End Menstrual Mode',
                style: TextStyle(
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

  String _formatDate(DateTime dt) {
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
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}
