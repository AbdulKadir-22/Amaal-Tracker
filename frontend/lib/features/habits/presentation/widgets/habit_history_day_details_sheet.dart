import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_time_formatter.dart';
import '../../domain/enums/habit_log_status.dart';

class HabitHistoryDayDetailsSheet extends StatelessWidget {
  final DateTime date;
  final HabitLogStatus status;
  final DateTime? timestamp;

  const HabitHistoryDayDetailsSheet({
    super.key,
    required this.date,
    required this.status,
    this.timestamp,
  });

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    final monthName = _months[date.month - 1];
    final formattedDate = '${date.day} $monthName ${date.year}';
    final formattedTime = timestamp != null
        ? DateTimeFormatter.time(timestamp!)
        : 'Logged';

    final (icon, color, label) = switch (status) {
      HabitLogStatus.completed => (
        Icons.check_circle_rounded,
        AppColors.habitPrimary,
        'Completed',
      ),
      HabitLogStatus.missed => (
        Icons.cancel_rounded,
        AppColors.error,
        'Missed',
      ),
      HabitLogStatus.skipped => (
        Icons.remove_circle_rounded,
        const Color(0xFF6B7280),
        'Skipped',
      ),
    };

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.surfaceBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: AppSpacing.sm + 2),
                Text(
                  formattedDate,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Status: $label · $formattedTime',
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.onSurfaceMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
