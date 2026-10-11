import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/models/habit_heatmap_level.dart';
import 'habit_streak_heatmap_cell.dart';
import 'habit_streak_heatmap_day_sheet.dart';

class HabitStreakHeatmap extends StatelessWidget {
  final DateTime selectedMonth;
  final Map<DateTime, HabitHeatmapLevel> heatmapData;

  const HabitStreakHeatmap({
    super.key,
    required this.selectedMonth,
    required this.heatmapData,
  });

  static const List<String> _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final year = selectedMonth.year;
    final month = selectedMonth.month;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final firstDay = DateTime(year, month, 1);

    // Compute column of weeks (Monday = 1, Sunday = 7)
    // 7 rows (weekday index 1..7) x number of weeks columns
    // We determine start offset of month
    final startWeekday = firstDay.weekday; // 1 = Mon, 7 = Sun
    final totalCells = (startWeekday - 1) + daysInMonth;
    final numCols = (totalCells / 7).ceil();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Weekday label column
          Column(
            children: List.generate(7, (i) {
              return Container(
                height: 18,
                margin: const EdgeInsets.all(2.5),
                alignment: Alignment.center,
                child: Text(
                  _weekdays[i],
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              );
            }),
          ),

          const SizedBox(width: 4),

          // Grid of weeks columns
          ...List.generate(numCols, (colIndex) {
            return Column(
              children: List.generate(7, (rowIndex) {
                final cellIndex = colIndex * 7 + rowIndex;
                final dayNum = cellIndex - (startWeekday - 1) + 1;

                if (dayNum < 1 || dayNum > daysInMonth) {
                  return Container(
                    width: 18,
                    height: 18,
                    margin: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }

                final date = DateTime(year, month, dayNum);
                final level = heatmapData[date] ?? HabitHeatmapLevel.none;

                return HabitStreakHeatmapCell(
                  date: date,
                  level: level,
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (ctx) =>
                          HabitStreakHeatmapDaySheet(date: date, level: level),
                    );
                  },
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}
