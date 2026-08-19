import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Single stat item inside the Prayer Detail stats row.
class PrayerStatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const PrayerStatTile({
    super.key,
    required this.icon,
    this.iconColor = const Color(0xFF16A34A),
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 16),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}

/// Stats Container housing 3 [PrayerStatTile] metrics with vertical dividers.
class PrayerStatsRow extends StatelessWidget {
  final int completedRakats;
  final int totalRakats;
  final int streakDays;

  const PrayerStatsRow({
    super.key,
    required this.completedRakats,
    required this.totalRakats,
    required this.streakDays,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(
          color: const Color(0x0F02291B),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // 1. Total Rakats
          Expanded(
            child: PrayerStatTile(
              icon: Icons.access_time_rounded,
              iconColor: const Color(0xFF16A34A),
              label: 'Total Rakats',
              value: '$completedRakats / $totalRakats',
            ),
          ),
          _buildDivider(),

          // 2. Completed
          Expanded(
            child: PrayerStatTile(
              icon: Icons.menu_book_rounded,
              iconColor: const Color(0xFF059669),
              label: 'Completed',
              value: '$completedRakats',
            ),
          ),
          _buildDivider(),

          // 3. Daily Streak
          Expanded(
            child: PrayerStatTile(
              icon: Icons.local_fire_department_rounded,
              iconColor: const Color(0xFFEA580C),
              label: 'Daily Streak',
              value: '$streakDays Days',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 32,
      width: 1,
      color: const Color(0xFFF3F4F6),
      margin: const EdgeInsets.symmetric(horizontal: 2),
    );
  }
}
