import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class HabitStreakMonthSelector extends StatelessWidget {
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onMonthSelected;

  const HabitStreakMonthSelector({
    super.key,
    required this.selectedMonth,
    required this.onMonthSelected,
  });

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
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month, 1);
    final prevMonth = DateTime(selectedMonth.year, selectedMonth.month - 1, 1);

    final isSelectedPrev =
        selectedMonth.month == prevMonth.month &&
        selectedMonth.year == prevMonth.year;
    final isSelectedCurrent =
        selectedMonth.month == currentMonth.month &&
        selectedMonth.year == currentMonth.year;

    final prevLabel = '${_months[prevMonth.month - 1]} ${prevMonth.year}';
    final currentLabel =
        '${_months[currentMonth.month - 1]} ${currentMonth.year}';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.habitSegmentBg,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildPillTab(
            label: prevLabel,
            isSelected: isSelectedPrev,
            onTap: () => onMonthSelected(prevMonth),
          ),
          _buildPillTab(
            label: currentLabel,
            isSelected: isSelectedCurrent,
            onTap: () => onMonthSelected(currentMonth),
          ),
        ],
      ),
    );
  }

  Widget _buildPillTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? AppColors.habitPrimary
                : AppColors.habitSegmentInactiveText,
          ),
        ),
      ),
    );
  }
}
