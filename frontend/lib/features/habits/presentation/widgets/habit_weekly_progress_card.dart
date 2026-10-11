import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/enums/habit_log_status.dart';

class HabitWeeklyProgressCard extends StatelessWidget {
  final Map<DateTime, HabitLogStatus> statusByDate;
  final int weeklyCompleted;
  final int weeklyMissed;
  final int weeklyCompletionPercent;

  const HabitWeeklyProgressCard({
    super.key,
    required this.statusByDate,
    required this.weeklyCompleted,
    required this.weeklyMissed,
    required this.weeklyCompletionPercent,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));

    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: RamadanColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: "Progress" label + "This Week" subtitle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Row(
                children: [
                  Icon(
                    Icons.trending_up_rounded,
                    size: 18,
                    color: AppColors.habitPrimary,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Progress',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
              Text(
                'This Week',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // 7 Day Dots Row (Mon - Sun)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final day = monday.add(Duration(days: index));
              final dayLabel = weekdays[index];
              final isFuture = day.isAfter(today);
              final status = statusByDate[day];

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildStatusDot(status, isFuture),
                  const SizedBox(height: 6),
                  Text(
                    dayLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: day == today
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: day == today
                          ? AppColors.habitPrimary
                          : AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              );
            }),
          ),

          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.surfaceBorder),
          const SizedBox(height: AppSpacing.md),

          // Stats row below: Days Completed | Missed Days | Completion Rate
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                '$weeklyCompleted',
                'Days Completed',
                AppColors.habitPrimary,
              ),
              _buildDivider(),
              _buildStatItem('$weeklyMissed', 'Missed Days', AppColors.error),
              _buildDivider(),
              _buildStatItem(
                '$weeklyCompletionPercent%',
                'Completion Rate',
                AppColors.onSurface,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDot(HabitLogStatus? status, bool isFuture) {
    if (isFuture || status == null) {
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.surfaceBorder, width: 1.5),
          color: Colors.transparent,
        ),
        child: const Center(
          child: Text(
            '-',
            style: TextStyle(fontSize: 12, color: AppColors.onSurfaceMuted),
          ),
        ),
      );
    }

    switch (status) {
      case HabitLogStatus.completed:
        return Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.habitPrimary,
          ),
          child: const Center(
            child: Icon(Icons.check_rounded, color: Colors.white, size: 18),
          ),
        );
      case HabitLogStatus.skipped:
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surfaceBorder,
          ),
          child: const Center(
            child: Icon(
              Icons.remove_rounded,
              color: AppColors.onSurfaceMuted,
              size: 18,
            ),
          ),
        );
      case HabitLogStatus.missed:
        return Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.error,
          ),
          child: const Center(
            child: Icon(Icons.close_rounded, color: Colors.white, size: 18),
          ),
        );
    }
  }

  Widget _buildStatItem(String value, String label, Color valueColor) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.onSurfaceMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(height: 30, width: 1, color: AppColors.surfaceBorder);
  }
}
