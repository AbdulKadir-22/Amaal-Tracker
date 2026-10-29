import 'package:flutter/material.dart';
import 'package:amaal_tracker/app/theme/app_colors.dart';
import 'package:amaal_tracker/constants/app/app_strings.dart';
import 'nafl_goal_sheet.dart';

class NaflWeeklyProgressRow extends StatelessWidget {
  final String prayerId;
  final String prayerName;
  final List<bool> weeklyProgress;
  final int? weeklyGoal;

  const NaflWeeklyProgressRow({
    super.key,
    required this.prayerId,
    required this.prayerName,
    required this.weeklyProgress,
    this.weeklyGoal,
  });

  static const List<String> _dayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    // Current day of week (Monday = 1, Sunday = 7)
    final currentDayIndex = DateTime.now().weekday - 1;
    final int completedDays = weeklyProgress.where((d) => d).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Row(
                children: [
                  Text(
                    '🌙',
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      AppStrings.naflYourProgress,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurfaceStrong,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Set Goal link
            InkWell(
              onTap: () => NaflGoalSheet.show(
                context,
                prayerId: prayerId,
                prayerName: prayerName,
                currentGoal: weeklyGoal,
              ),
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  children: [
                    Text(
                      AppStrings.naflSetDailyGoal,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F5A38),
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: Color(0xFF0F5A38),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        // Near the circles: Goal indicator badge if set
        if (weeklyGoal != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Goal: $completedDays/$weeklyGoal days',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF15803D),
              ),
            ),
          ),
        ],

        const SizedBox(height: 14),

        // Mon - Sun circles row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (index) {
            final isCompleted =
                index < weeklyProgress.length && weeklyProgress[index];
            final isToday = index == currentDayIndex;

            return Column(
              children: [
                // Day Status Circle
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted
                        ? const Color(0xFF0F3823)
                        : Colors.white,
                    border: Border.all(
                      color: isCompleted
                          ? const Color(0xFF0F3823)
                          : isToday
                              ? const Color(0xFF10B981)
                              : const Color(0xFFCBD5E1),
                      width: isToday ? 1.5 : 1.0,
                    ),
                    boxShadow: [
                      if (isCompleted)
                        BoxShadow(
                          color: const Color(0xFF0F3823).withValues(alpha: 0.25),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                    ],
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Colors.white,
                          )
                        : (isToday
                            ? Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                              )
                            : null),
                  ),
                ),

                const SizedBox(height: 6),

                // Day Label
                Text(
                  _dayLabels[index],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                    color: isToday
                        ? const Color(0xFF0F3823)
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}
