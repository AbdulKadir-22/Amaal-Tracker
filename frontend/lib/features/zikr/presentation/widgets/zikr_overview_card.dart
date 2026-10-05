import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class ZikrOverviewCard extends StatelessWidget {
  final int todayTotal;
  final double dailyGoalPercentage;
  final int streakDays;
  final int allTimeTotal;

  const ZikrOverviewCard({
    super.key,
    required this.todayTotal,
    required this.dailyGoalPercentage,
    required this.streakDays,
    required this.allTimeTotal,
  });

  String _formatNumber(int number) {
    if (number < 1000) return number.toString();
    final str = number.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.surfaceBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header Row ──
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.surfaceBorderAccent.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.auto_awesome_motion_rounded,
                    color: AppColors.emeraldDeep,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Dhikr Overview',
                      style: TextStyle(
                        color: AppColors.onSurfaceStrong,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Track your daily dhikr and grow closer to Allah 💚',
                      style: TextStyle(
                        color: AppColors.onSurfaceMuted,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(height: 1, color: AppColors.surfaceDivider),
          const SizedBox(height: 16),

          // ── 4 Stats Row ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                icon: Icons.all_inclusive_rounded,
                value: _formatNumber(todayTotal),
                label: 'Total Dhikr\nToday',
              ),
              _StatItem(
                icon: Icons.track_changes_rounded,
                value: '${dailyGoalPercentage.toInt()}%',
                label: 'Daily Goal',
              ),
              _StatItem(
                icon: Icons.local_fire_department_rounded,
                value: '$streakDays',
                label: 'Days Streak',
              ),
              _StatItem(
                icon: Icons.workspace_premium_rounded,
                value: _formatNumber(allTimeTotal),
                label: 'Total Dhikr\nAll Time',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 18,
              color: AppColors.emeraldDeep,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.onSurfaceStrong,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.onSurfaceMuted,
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
