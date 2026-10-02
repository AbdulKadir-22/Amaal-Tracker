import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../home/presentation/widgets/home_app_bar.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../widgets/custom_zikr_list.dart';
import '../widgets/quick_zikr_grid.dart';
import '../widgets/zikr_overview_card.dart';

class ZikrOverviewScreen extends ConsumerWidget {
  const ZikrOverviewScreen({super.key});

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zikrState = ref.watch(zikrStateNotifierProvider);

    return Scaffold(
      drawer: const Drawer(),
      body: HomeBackground(
        mode: HomeBackgroundMode.defaultMode,
        isScrollable: false,
        child: SafeArea(
          child: Column(
            children: [
              // ── App Bar ──
              const HomeAppBar(isDark: true),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),

                      // ── Greeting Header + Date Pill Row ──
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Left column: Greeting text
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Assalamu Alaikum 🌿',
                                  style: TextStyle(
                                    color: AppColors.onSurfaceMuted,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Alhamdulillah! 💚',
                                  style: TextStyle(
                                    color: AppColors.onSurfaceStrong,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Keep your tongue moist\nwith the remembrance of Allah.',
                                  style: TextStyle(
                                    color: AppColors.onSurfaceMuted,
                                    fontSize: 12.5,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Right column: Date Pill
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCream,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.goldBorder,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_month_rounded,
                                  color: AppColors.goldDark,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _computeHijriDate(),
                                      style: const TextStyle(
                                        color: AppColors.goldDark,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _computeGregorianDate(),
                                      style: const TextStyle(
                                        color: AppColors.onSurfaceMuted,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ── Dhikr Overview Card (Stats) ──
                      ZikrOverviewCard(
                        todayTotal: zikrState.todayTotal,
                        dailyGoalPercentage: zikrState.dailyGoalPercentage,
                        streakDays: zikrState.streakDays,
                        allTimeTotal: zikrState.allTimeTotal,
                      ),
                      const SizedBox(height: 20),

                      // ── Quick Dhikr Grid ──
                      const QuickZikrGrid(),
                      const SizedBox(height: 20),

                      // ── My Custom Dhikr Section ──
                      CustomZikrList(
                        zikrs: zikrState.customZikrs,
                      ),
                      const SizedBox(height: 100), // Extra space for bottom nav bar
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
