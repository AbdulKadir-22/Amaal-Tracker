import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_time_formatter.dart';
import '../../domain/entities/habit_log_entity.dart';
import '../../domain/enums/habit_log_status.dart';

class HabitHistoryActivityRow extends StatelessWidget {
  final HabitLogEntity log;
  final VoidCallback? onTap;

  const HabitHistoryActivityRow({super.key, required this.log, this.onTap});

  static const List<String> _months = [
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

  @override
  Widget build(BuildContext context) {
    final monthName = _months[log.date.month - 1];
    final dateStr = '${log.date.day} $monthName ${log.date.year}';
    final timeStr = DateTimeFormatter.time(log.timestamp);

    final (
      statusIcon,
      statusColor,
      statusLabel,
      statusBg,
    ) = switch (log.status) {
      HabitLogStatus.completed => (
        Icons.check_circle_rounded,
        AppColors.habitPrimary,
        'Completed',
        AppColors.habitBannerIconBg,
      ),
      HabitLogStatus.missed => (
        Icons.cancel_rounded,
        AppColors.error,
        'Missed',
        const Color(0xFFFEE2E2),
      ),
      HabitLogStatus.skipped => (
        Icons.remove_circle_rounded,
        const Color(0xFF6B7280),
        'Skipped',
        AppColors.surfaceBorder,
      ),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: RamadanColors.border, width: 1),
        ),
        child: Row(
          children: [
            // Status Icon & Date
            Icon(statusIcon, color: statusColor, size: 20),
            const SizedBox(width: AppSpacing.sm + 4),
            Expanded(
              child: Text(
                dateStr,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
            ),

            // Status Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                statusLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
            ),

            const SizedBox(width: AppSpacing.sm + 4),

            // Timestamp (HH:mm)
            Text(
              timeStr,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurfaceMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
