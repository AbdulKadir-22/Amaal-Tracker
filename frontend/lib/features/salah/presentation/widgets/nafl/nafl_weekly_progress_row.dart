import 'package:flutter/material.dart';
import 'package:amaal_tracker/app/theme/app_colors.dart';
import 'package:amaal_tracker/constants/app/app_strings.dart';

class NaflWeeklyProgressRow extends StatelessWidget {
  final List<bool> weeklyProgress;

  const NaflWeeklyProgressRow({
    super.key,
    required this.weeklyProgress,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header Row
        const Row(
          children: [
            Text(
              '🌙',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(width: 8),
            Text(
              AppStrings.naflYourProgress,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceStrong,
              ),
            ),
          ],
        ),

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
