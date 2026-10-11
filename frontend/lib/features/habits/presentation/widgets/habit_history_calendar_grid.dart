import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/enums/habit_log_status.dart';
import 'habit_history_day_cell.dart';

class HabitHistoryCalendarGrid extends StatelessWidget {
  final DateTime selectedMonth;
  final Map<int, HabitLogStatus> statusByDay;
  final ValueChanged<int> onDayTapped;

  const HabitHistoryCalendarGrid({
    super.key,
    required this.selectedMonth,
    required this.statusByDay,
    required this.onDayTapped,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysInMonth = DateTime(
      selectedMonth.year,
      selectedMonth.month + 1,
      0,
    ).day;
    final firstDayOfMonth = DateTime(
      selectedMonth.year,
      selectedMonth.month,
      1,
    );

    // Weekday: 1=Mon, 7=Sun
    final leadDaysCount = firstDayOfMonth.weekday - 1;
    final prevMonthLastDay = DateTime(
      selectedMonth.year,
      selectedMonth.month,
      0,
    ).day;

    final totalCells = leadDaysCount + daysInMonth;
    final trailCount = (7 - (totalCells % 7)) % 7;
    final gridItemCount = totalCells + trailCount;

    return Container(
      padding: const EdgeInsets.all(12.0),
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
        children: [
          // Mon - Sun Header Row
          Row(
            children: const [
              _HeaderDay('Mon'),
              _HeaderDay('Tue'),
              _HeaderDay('Wed'),
              _HeaderDay('Thu'),
              _HeaderDay('Fri'),
              _HeaderDay('Sat'),
              _HeaderDay('Sun'),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.surfaceBorder),
          const SizedBox(height: 8),

          // Calendar Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.0,
            ),
            itemCount: gridItemCount,
            itemBuilder: (context, index) {
              // 1. Lead Days
              if (index < leadDaysCount) {
                final leadDayNum =
                    prevMonthLastDay - (leadDaysCount - 1 - index);
                return HabitHistoryDayCell(
                  dayNumber: leadDayNum,
                  isOutsideMonth: true,
                );
              }

              // 2. Month Days
              final dayNum = index - leadDaysCount + 1;
              if (dayNum <= daysInMonth) {
                final cellDate = DateTime(
                  selectedMonth.year,
                  selectedMonth.month,
                  dayNum,
                );
                final isFuture = cellDate.isAfter(today);
                final isToday =
                    cellDate.year == today.year &&
                    cellDate.month == today.month &&
                    cellDate.day == today.day;
                final status = statusByDay[dayNum];

                return HabitHistoryDayCell(
                  dayNumber: dayNum,
                  status: status,
                  isFuture: isFuture,
                  isToday: isToday,
                  onTap: () => onDayTapped(dayNum),
                );
              }

              // 3. Trail Days
              final trailDayNum = dayNum - daysInMonth;
              return HabitHistoryDayCell(
                dayNumber: trailDayNum,
                isOutsideMonth: true,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HeaderDay extends StatelessWidget {
  final String label;
  const _HeaderDay(this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurfaceMuted,
          ),
        ),
      ),
    );
  }
}
