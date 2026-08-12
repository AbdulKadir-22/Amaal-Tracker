import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/image_assets.dart';
import '../../../../constants/enums/gender.dart';
import '../providers/home_state_provider.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/dua_of_the_day_card.dart';
import '../widgets/greeting_date_card.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_sidebar.dart';
import '../widgets/menstrual_mode_banner.dart';
import '../widgets/ramadan_progress_card.dart';
import '../widgets/salah_completion_banner.dart';
import '../widgets/salah_row_widget.dart';
import '../widgets/today_ibadah_grid.dart';

/// Main Home Screen — assembles all home widgets into a scrollable layout
/// over a dark green background with mode-aware background image.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeStateProvider);

    // Select background image based on active mode
    String bgAsset = ImageAssets.mainBg;
    if (state.isRamadanMode) {
      bgAsset = ImageAssets.ramadanBg;
    } else if (state.gender == Gender.female && state.isMenstrualModeActive) {
      bgAsset = ImageAssets.menstrualBg;
    }

    final isSalahLocked =
        state.gender == Gender.female && state.isMenstrualModeActive;

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: const HomeSidebar(),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Background image (with consistent error fallback) ──
          Positioned.fill(
            child: Image.asset(
              bgAsset,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('Home bg image ($bgAsset) failed to load: $error');
                if (state.isRamadanMode) {
                  return Container(color: RamadanColors.background);
                }
                if (state.gender == Gender.female && state.isMenstrualModeActive) {
                  return Container(color: MenstrualColors.menstrualBackground);
                }
                return Container(color: AppColors.primaryDark);
              },
            ),
          ),

          // ── 2. Content ──
          SafeArea(
            child: Column(
              children: [
                // App bar (not scrollable)
                const Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  child: HomeAppBar(),
                ),

                // Scrollable body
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
                        const SizedBox(height: 4),

                        // Greeting + Date
                        GreetingDateCard(
                          greetingSmall: state.greetingSmall,
                          greetingLarge: state.greetingLarge,
                          greetingSubtext: state.greetingSubtext,
                          hijriDate: state.hijriDate,
                          gregorianDate: state.gregorianDate,
                          isRamadanMode: state.isRamadanMode,
                          isMenstrualMode: isSalahLocked,
                        ),
                        const SizedBox(height: 16),

                        // Daily Progress Card
                        DailyProgressCard(
                          completedTasks: state.completedTasks,
                          totalTasks: state.totalTasks,
                          streakDays: state.streakDays,
                          isRamadanMode: state.isRamadanMode,
                        ),

                        // Menstrual Mode Banner (Female gender only)
                        if (state.gender == Gender.female) ...[
                          const SizedBox(height: 16),
                          const MenstrualModeBanner(),
                        ],

                        const SizedBox(height: 20),

                        // Today's Salah
                        SalahRowWidget(
                          salahList: state.salahList,
                          isLocked: isSalahLocked,
                        ),

                        // Salah Completion Banner (Shown when all 5 Salah are complete & not locked)
                        if (state.isAllSalahCompleted && !isSalahLocked) ...[
                          const SizedBox(height: 14),
                          const SalahCompletionBanner(),
                        ],

                        // Ramadan Progress Card (Shown in Ramadan mode)
                        if (state.isRamadanMode) ...[
                          const SizedBox(height: 20),
                          const RamadanProgressCard(),
                        ],

                        const SizedBox(height: 20),

                        // Today's Ibadah Grid
                        TodayIbadahGrid(
                          ibadahList: state.ibadahList,
                          isRamadanMode: state.isRamadanMode,
                          isMenstrualMode: isSalahLocked,
                        ),
                        const SizedBox(height: 20),

                        // Dua of the Day
                        DuaOfTheDayCard(
                          dua: state.duaOfTheDay,
                          isLoading: state.isLoadingDua,
                        ),

                        // Bottom padding for safe area / nav bar
                        const SizedBox(height: 80),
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
}
