import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// "Today's Progress" statistics row matching the design.
///
/// Displays:
/// - Pages Read
/// - Ayahs Read
/// - Surah Completed
/// - Day Streak
class QuranStatsRow extends StatelessWidget {
  final int pagesRead;
  final int ayahsRead;
  final int surahsCompleted;
  final int dayStreak;
  final VoidCallback onViewAllTap;

  final String title;
  final String viewAllLabel;
  final String pagesReadLabel;
  final String ayahsReadLabel;
  final String surahCompletedLabel;
  final String dayStreakLabel;

  const QuranStatsRow({
    super.key,
    required this.pagesRead,
    required this.ayahsRead,
    required this.surahsCompleted,
    required this.dayStreak,
    required this.onViewAllTap,
    required this.title,
    required this.viewAllLabel,
    required this.pagesReadLabel,
    required this.ayahsReadLabel,
    required this.surahCompletedLabel,
    required this.dayStreakLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section Header ──
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(
                    Icons.bar_chart_rounded,
                    color: Color(0xFF16A34A),
                    size: 22,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurfaceStrong,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: onViewAllTap,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(
                  '$viewAllLabel >',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF16A34A),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // ── 4-Column Metric Card ──
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.surfaceBorder,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _StatColumn(
                  icon: Icons.menu_book_outlined,
                  iconColor: const Color(0xFF16A34A),
                  count: pagesRead,
                  label: pagesReadLabel,
                ),
              ),
              _verticalDivider(),
              Expanded(
                child: _StatColumn(
                  icon: Icons.adjust_rounded,
                  iconColor: const Color(0xFF16A34A),
                  count: ayahsRead,
                  label: ayahsReadLabel,
                ),
              ),
              _verticalDivider(),
              Expanded(
                child: _StatColumn(
                  icon: Icons.check_circle_rounded,
                  iconColor: const Color(0xFF16A34A),
                  count: surahsCompleted,
                  label: surahCompletedLabel,
                ),
              ),
              _verticalDivider(),
              Expanded(
                child: _StatColumn(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: const Color(0xFFF97316),
                  count: dayStreak,
                  label: dayStreakLabel,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 38,
      color: const Color(0xFFE2E8F0),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final int count;
  final String label;

  const _StatColumn({
    required this.icon,
    required this.iconColor,
    required this.count,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          icon,
          color: iconColor,
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          '$count',
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.onSurfaceStrong,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.onSurfaceMuted,
          ),
        ),
      ],
    );
  }
}
