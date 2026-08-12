import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/image_assets.dart';
import '../providers/home_state_provider.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_sidebar.dart';
import '../widgets/greeting_date_card.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/salah_row_widget.dart';
import '../widgets/today_ibadah_grid.dart';
import '../widgets/dua_of_the_day_card.dart';

/// Main Home Screen — assembles all home widgets into a scrollable layout
/// over a dark green background with an optional background image.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeStateProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: const HomeSidebar(),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Background image ──
          Positioned.fill(
            child: Image.asset(
              ImageAssets.mainBg,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('Home bg image failed to load: $error');
                return Container(color: AppColors.primaryDark);
              },
            ),
          ),

          // ── 2. Gradient overlay — transparent at top to show bg image
          //    (mosque, crescent, stars), fading to solid dark green below ──
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0x00000000), // fully transparent at top
                    Color(0x44011C13), // very light tint
                    Color(0xCC02291B), // mostly opaque
                    Color(0xFF02291B), // fully opaque
                  ],
                  stops: [0.0, 0.22, 0.40, 0.55],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // ── 3. Content ──
          SafeArea(
            child: Column(
              children: [
                // App bar (not scrollable)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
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
                        ),
                        const SizedBox(height: 16),

                        // Daily Progress
                        DailyProgressCard(
                          completedTasks: state.completedTasks,
                          totalTasks: state.totalTasks,
                          streakDays: state.streakDays,
                        ),
                        const SizedBox(height: 20),

                        // Today's Salah
                        SalahRowWidget(salahList: state.salahList),
                        const SizedBox(height: 20),

                        // Today's Ibadah
                        TodayIbadahGrid(ibadahList: state.ibadahList),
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
