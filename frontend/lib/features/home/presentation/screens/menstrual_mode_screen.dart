import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/image_assets.dart';
import '../providers/home_state_provider.dart';
import '../widgets/salah_card.dart';

/// Real Menstrual Mode screen matching design specifications.
/// Fully wired to Hive via [HomeNotifier] and [HomeState].
class MenstrualModeScreen extends ConsumerWidget {
  const MenstrualModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeStateProvider);
    final notifier = ref.read(homeStateProvider.notifier);
    final isActive = state.isMenstrualModeActive;

    return Scaffold(
      backgroundColor: MenstrualColors.menstrualBackground,
      body: Stack(
        children: [
          // ── Background top header image ──
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 180,
            child: Image.asset(
              ImageAssets.menstrualBg,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: MenstrualColors.menstrualBackground),
            ),
          ),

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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── 1. Status Card ──
                        _buildStatusCard(context, state, notifier, isActive),
                        const SizedBox(height: 16),

                        // ── 2. Salah is paused Info Banner ──
                        _buildInfoBanner(),
                        const SizedBox(height: 20),

                        // ── 3. Salah Prayers (Paused) Section ──
                        _buildSalahPausedSection(state),
                        const SizedBox(height: 20),

                        // ── 4. Other Ibadah (Active) Section ──
                        _buildOtherIbadahSection(context),
                        const SizedBox(height: 20),

                        // ── 5. Reassurance Card ──
                        _buildReassuranceCard(),
                        const SizedBox(height: 20),

                        // ── 6. End Menstrual Mode Banner ──
                        _buildEndPeriodBanner(context, notifier),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 1. Main Status Card
  Widget _buildStatusCard(
    BuildContext context,
    HomeState state,
    HomeNotifier notifier,
    bool isActive,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: MenstrualColors.menstrualCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: MenstrualColors.menstrualBorder,
          width: 1,
        ),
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

                    // View Period Calendar Button (Stub)
                    GestureDetector(
                      onTap: () {
                        // TODO: Phase 4 — Period Calendar view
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
                          children: const [
                            Icon(
                              Icons.calendar_month_rounded,
                              color: MenstrualColors.menstrualDark,
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'View Period Calendar',
                              style: TextStyle(
                                color: MenstrualColors.menstrualTextPrimary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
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
                    activeTrackColor:
                        MenstrualColors.menstrualLight.withValues(alpha: 0.8),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Started on',
                    style: TextStyle(
                      color: MenstrualColors.menstrualDisabledText,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    '2 May 2025',
                    style: TextStyle(
                      color: MenstrualColors.menstrualDark,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Expected to end on',
                    style: TextStyle(
                      color: MenstrualColors.menstrualDisabledText,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    '8 May 2025',
                    style: TextStyle(
                      color: MenstrualColors.menstrualDark,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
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
                    child: const Text(
                      '7 Days Total',
                      style: TextStyle(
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
  Widget _buildSalahPausedSection(HomeState state) {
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: state.salahList
              .map(
                (salah) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3.0),
                    child: SalahCard(
                      name: salah.name,
                      time: salah.time,
                      icon: salah.icon,
                      isCompleted: salah.isCompleted,
                      isLocked: true,
                    ),
                  ),
                ),
              )
              .toList(),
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
  Widget _buildOtherIbadahSection(BuildContext context) {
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

        // 6 tiles in 2 rows x 3 columns
        Row(
          children: [
            Expanded(
              child: _buildSmallIbadahTile(
                context: context,
                icon: Icons.menu_book_rounded,
                title: "Qur'an",
                subtitle: 'Continue reading',
                route: RouteNames.quranPath,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildSmallIbadahTile(
                context: context,
                icon: Icons.auto_awesome,
                title: 'Zikr',
                subtitle: 'Continue your zikr',
                route: RouteNames.zikrPath,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildSmallIbadahTile(
                context: context,
                icon: Icons.record_voice_over_rounded,
                title: "Du'a",
                subtitle: "Keep making du'a",
                route: null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildSmallIbadahTile(
                context: context,
                icon: Icons.checklist_rounded,
                title: 'Daily Habits',
                subtitle: 'Build good habits',
                route: RouteNames.dailyHabitsPath,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildSmallIbadahTile(
                context: context,
                icon: Icons.assignment_rounded,
                title: 'Ibadah Log',
                subtitle: 'Track your ibadah',
                route: null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildSmallIbadahTile(
                context: context,
                icon: Icons.edit_note_rounded,
                title: 'Notes',
                subtitle: 'Write reflections',
                route: null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSmallIbadahTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required String? route,
  }) {
    return GestureDetector(
      onTap: () {
        if (route != null) {
          context.push(route);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: MenstrualColors.menstrualBorder.withValues(alpha: 0.4),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: MenstrualColors.menstrual,
                  size: 20,
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: MenstrualColors.menstrualDisabledText,
                  size: 14,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: MenstrualColors.menstrualTextPrimary,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: MenstrualColors.menstrualTextSecondary,
                fontSize: 9.5,
              ),
            ),
          ],
        ),
      ),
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
        border: Border.all(
          color: RamadanColors.goldBorder,
          width: 1,
        ),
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
                  style: TextStyle(
                    color: Color(0xFF53665D),
                    fontSize: 11,
                  ),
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
}
