import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Stat tiles card displaying Days Tracked, Prayers Completed, Qadha Prayers, and Best Streak.
class HistorySummaryStatsRow extends StatelessWidget {
  final int daysTracked;
  final int prayersCompleted;
  final int qadhaCount;
  final int bestStreakDays;

  const HistorySummaryStatsRow({
    super.key,
    required this.daysTracked,
    required this.prayersCompleted,
    required this.qadhaCount,
    required this.bestStreakDays,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: const Color(0x0F02291B),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // 1. Days Tracked
          Expanded(
            child: _StatColumn(
              icon: Icons.calendar_today_rounded,
              iconColor: const Color(0xFF16A34A),
              value: '$daysTracked',
              label: 'Days Tracked',
            ),
          ),
          _buildDivider(),

          // 2. Prayers Completed
          Expanded(
            child: _StatColumn(
              icon: Icons.check_circle_rounded,
              iconColor: const Color(0xFF059669),
              value: '$prayersCompleted',
              label: 'Prayers Completed',
            ),
          ),
          _buildDivider(),

          // 3. Qadha Prayers
          Expanded(
            child: _StatColumn(
              icon: Icons.access_time_filled_rounded,
              iconColor: const Color(0xFFEA580C),
              value: '$qadhaCount',
              label: 'Qadha Prayers',
            ),
          ),
          _buildDivider(),

          // 4. Best Streak
          Expanded(
            child: _StatColumn(
              icon: Icons.local_fire_department_rounded,
              iconColor: const Color(0xFFF59E0B),
              value: '$bestStreakDays',
              label: 'Best Streak (Days)',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 34,
      width: 1,
      color: const Color(0xFFF3F4F6),
      margin: const EdgeInsets.symmetric(horizontal: 2),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatColumn({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF6B7280),
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
