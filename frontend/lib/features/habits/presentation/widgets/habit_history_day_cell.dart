import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/enums/habit_log_status.dart';

class HabitHistoryDayCell extends StatelessWidget {
  final int dayNumber;
  final HabitLogStatus? status;
  final bool isFuture;
  final bool isOutsideMonth;
  final bool isToday;
  final VoidCallback? onTap;

  const HabitHistoryDayCell({
    super.key,
    required this.dayNumber,
    this.status,
    this.isFuture = false,
    this.isOutsideMonth = false,
    this.isToday = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isOutsideMonth) {
      return Container(
        margin: const EdgeInsets.all(2.0),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Center(
          child: Text(
            '$dayNumber',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFFD1D5DB),
            ),
          ),
        ),
      );
    }

    Color cellBg;
    Color numColor;

    if (isFuture || status == null) {
      cellBg = isToday ? AppColors.habitBannerIconBg : AppColors.surface;
      numColor = isToday ? AppColors.habitPrimary : AppColors.onSurface;
    } else {
      switch (status!) {
        case HabitLogStatus.completed:
          cellBg = AppColors.habitPrimary;
          numColor = Colors.white;
          break;
        case HabitLogStatus.missed:
          cellBg = AppColors.error;
          numColor = Colors.white;
          break;
        case HabitLogStatus.skipped:
          cellBg = const Color(0xFF6B7280); // Grey
          numColor = Colors.white;
          break;
      }
    }

    return GestureDetector(
      onTap: (!isFuture && status != null) ? onTap : null,
      child: Container(
        margin: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          color: cellBg,
          shape: BoxShape.circle,
          border: isToday && (status == null || isFuture)
              ? Border.all(color: AppColors.habitPrimary, width: 1.5)
              : null,
          boxShadow: (status != null && !isFuture)
              ? [
                  BoxShadow(
                    color: cellBg.withValues(alpha: 0.25),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            '$dayNumber',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: numColor,
            ),
          ),
        ),
      ),
    );
  }
}
