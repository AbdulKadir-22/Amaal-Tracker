import 'package:flutter/material.dart';

enum CalendarDayStatus {
  completed,
  partial,
  missed,
  noData,
  periodMode,
}

/// Single day cell inside [CalendarGrid].
class CalendarDayCell extends StatelessWidget {
  final int dayNumber;
  final DateTime date;
  final CalendarDayStatus status;
  final String fractionText;
  final bool isToday;
  final bool isSelected;
  final bool isOutsideMonth;
  final VoidCallback? onTap;

  const CalendarDayCell({
    super.key,
    required this.dayNumber,
    required this.date,
    required this.status,
    required this.fractionText,
    this.isToday = false,
    this.isSelected = false,
    this.isOutsideMonth = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isOutsideMonth) {
      return Container(
        margin: const EdgeInsets.all(1.5),
        padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 1.0),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$dayNumber',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFFD1D5DB),
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFE5E7EB),
              ),
              child: const Icon(
                Icons.remove_rounded,
                size: 10,
                color: Color(0xFF9CA3AF),
              ),
            ),
            const SizedBox(height: 1),
            const Text(
              '-',
              style: TextStyle(
                fontSize: 8.0,
                color: Color(0xFFD1D5DB),
              ),
            ),
          ],
        ),
      );
    }

    Color cellBg;
    Color numColor;

    if (isToday) {
      cellBg = const Color(0xFF0F3D2E); // Dark green container for today
      numColor = Colors.white;
    } else if (isSelected) {
      cellBg = const Color(0xFFF0FDF4); // Soft highlight for selected day
      numColor = const Color(0xFF0F3D2E);
    } else {
      cellBg = Colors.white;
      numColor = const Color(0xFF1F2937);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(1.5),
        padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 1.0),
        decoration: BoxDecoration(
          color: cellBg,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF16A34A)
                : (isToday ? const Color(0xFF0F3D2E) : const Color(0xFFF3F4F6)),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$dayNumber',
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w800,
                color: numColor,
              ),
            ),
            const SizedBox(height: 2),
            _buildStatusIcon(),
            const SizedBox(height: 1),
            Text(
              fractionText,
              style: TextStyle(
                fontSize: 8.0,
                fontWeight: FontWeight.w600,
                color: isToday ? Colors.white.withValues(alpha: 0.9) : _getStatusColor(),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon() {
    IconData iconData;
    Color iconColor;
    Color circleBg;

    switch (status) {
      case CalendarDayStatus.completed:
        iconData = Icons.check_rounded;
        iconColor = const Color(0xFF16A34A);
        circleBg = const Color(0xFFDCFCE7);
        break;
      case CalendarDayStatus.partial:
        iconData = Icons.priority_high_rounded;
        iconColor = const Color(0xFFD97706);
        circleBg = const Color(0xFFFEF3C7);
        break;
      case CalendarDayStatus.missed:
        iconData = Icons.close_rounded;
        iconColor = const Color(0xFFDC2626);
        circleBg = const Color(0xFFFEE2E2);
        break;
      case CalendarDayStatus.noData:
        iconData = Icons.remove_rounded;
        iconColor = const Color(0xFF9CA3AF);
        circleBg = const Color(0xFFF3F4F6);
        break;
      case CalendarDayStatus.periodMode:
        iconData = Icons.favorite_rounded;
        iconColor = const Color(0xFF9333EA);
        circleBg = const Color(0xFFF3E8FF);
        break;
    }

    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: circleBg,
      ),
      child: Icon(iconData, size: 11, color: iconColor),
    );
  }

  Color _getStatusColor() {
    switch (status) {
      case CalendarDayStatus.completed:
        return const Color(0xFF16A34A);
      case CalendarDayStatus.partial:
        return const Color(0xFFD97706);
      case CalendarDayStatus.missed:
        return const Color(0xFFDC2626);
      case CalendarDayStatus.noData:
        return const Color(0xFF9CA3AF);
      case CalendarDayStatus.periodMode:
        return const Color(0xFF9333EA);
    }
  }
}
