import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Card displaying Monthly Summary metrics and Current/Longest streak footer.
class MonthlySummaryCard extends StatelessWidget {
  final DateTime selectedMonth;
  final int daysCompleted;
  final int daysPartial;
  final int daysMissed;
  final int periodModeDays;
  final int noDataDays;
  final int totalDaysInMonth;
  final int currentStreak;
  final int longestStreak;

  const MonthlySummaryCard({
    super.key,
    required this.selectedMonth,
    required this.daysCompleted,
    required this.daysPartial,
    required this.daysMissed,
    required this.periodModeDays,
    required this.noDataDays,
    required this.totalDaysInMonth,
    required this.currentStreak,
    required this.longestStreak,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasPeriodDays = periodModeDays > 0;

    final int completedPct = totalDaysInMonth > 0 ? ((daysCompleted / totalDaysInMonth) * 100).round() : 0;
    final int partialPct = totalDaysInMonth > 0 ? ((daysPartial / totalDaysInMonth) * 100).round() : 0;
    final int missedPct = totalDaysInMonth > 0 ? ((daysMissed / totalDaysInMonth) * 100).round() : 0;
    final int periodPct = totalDaysInMonth > 0 ? ((periodModeDays / totalDaysInMonth) * 100).round() : 0;
    final int noDataPct = totalDaysInMonth > 0 ? ((noDataDays / totalDaysInMonth) * 100).round() : 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14.0),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Monthly Summary',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
              Text(
                _formatMonthYear(selectedMonth),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF16A34A),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Summary Metric Tiles (4 or 5 tiles)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _SummaryTile(
                  icon: Icons.check_circle_outline_rounded,
                  iconColor: const Color(0xFF16A34A),
                  bg: const Color(0xFFF0FDF4),
                  count: '$daysCompleted',
                  label: 'Days Completed',
                  pct: '$completedPct%',
                ),
                const SizedBox(width: 8),
                _SummaryTile(
                  icon: Icons.error_outline_rounded,
                  iconColor: const Color(0xFFD97706),
                  bg: const Color(0xFFFFFBEB),
                  count: '$daysPartial',
                  label: 'Days Partial',
                  pct: '$partialPct%',
                ),
                const SizedBox(width: 8),
                _SummaryTile(
                  icon: Icons.cancel_outlined,
                  iconColor: const Color(0xFFDC2626),
                  bg: const Color(0xFFFEF2F2),
                  count: '$daysMissed',
                  label: 'Days Missed',
                  pct: '$missedPct%',
                ),
                if (hasPeriodDays) ...[
                  const SizedBox(width: 8),
                  _SummaryTile(
                    icon: Icons.favorite_outline_rounded,
                    iconColor: const Color(0xFF9333EA),
                    bg: const Color(0xFFFDF4FF),
                    count: '$periodModeDays',
                    label: 'Period Mode Days',
                    pct: '$periodPct%',
                  ),
                ],
                const SizedBox(width: 8),
                _SummaryTile(
                  icon: Icons.remove_circle_outline_rounded,
                  iconColor: const Color(0xFF6B7280),
                  bg: const Color(0xFFF9FAFB),
                  count: '$noDataDays',
                  label: 'No Data',
                  pct: '$noDataPct%',
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Current & Longest Streak Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDCFCE7)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        color: Color(0xFF16A34A),
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Current Streak',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF15803D),
                            ),
                          ),
                          Text(
                            '$currentStreak Days',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Container(
                  height: 28,
                  width: 1,
                  color: const Color(0xFFDCFCE7),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Longest Streak',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF15803D),
                          ),
                        ),
                        Text(
                          '$longestStreak Days',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatMonthYear(DateTime dt) {
    const monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${monthNames[dt.month - 1]} ${dt.year}';
  }
}

class _SummaryTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bg;
  final String count;
  final String label;
  final String pct;

  const _SummaryTile({
    required this.icon,
    required this.iconColor,
    required this.bg,
    required this.count,
    required this.label,
    required this.pct,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 95,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(height: 4),
          Text(
            count,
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
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4B5563),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            pct,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: iconColor,
            ),
          ),
        ],
      ),
    );
  }
}
