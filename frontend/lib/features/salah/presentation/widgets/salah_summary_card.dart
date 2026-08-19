import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Card displaying today's prayer statistics (Completed, In Progress, Missed),
/// circular completion progress ring, and an inspirational ibadah quote.
class SalahSummaryCard extends StatelessWidget {
  final int completedCount;
  final int inProgressCount;
  final int missedCount;
  final int totalCount;
  final bool isPeriodMode;

  const SalahSummaryCard({
    super.key,
    required this.completedCount,
    required this.inProgressCount,
    required this.missedCount,
    this.totalCount = 5,
    this.isPeriodMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final double percent = totalCount > 0 ? (completedCount / totalCount).clamp(0.0, 1.0) : 0.0;
    final int percentInt = (percent * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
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
          // Title
          const Text(
            "Today's Summary",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 14),

          // Metrics Row
          Row(
            children: [
              // 1. Completed
              Expanded(
                child: _MetricTile(
                  icon: Icons.check_circle_rounded,
                  iconColor: const Color(0xFF16A34A),
                  value: isPeriodMode ? '—' : '$completedCount / $totalCount',
                  label: 'Completed',
                ),
              ),
              _buildDivider(),

              // 2. In Progress
              Expanded(
                child: _MetricTile(
                  icon: Icons.access_time_filled_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  value: isPeriodMode ? '0' : '$inProgressCount',
                  label: 'In Progress',
                ),
              ),
              _buildDivider(),

              // 3. Missed
              Expanded(
                child: _MetricTile(
                  icon: Icons.cancel_rounded,
                  iconColor: const Color(0xFFEF4444),
                  value: isPeriodMode ? '0' : '$missedCount',
                  label: 'Missed',
                ),
              ),
              _buildDivider(),

              // 4. Progress Ring
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      width: 56,
                      height: 56,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 54,
                            height: 54,
                            child: CircularProgressIndicator(
                              value: isPeriodMode ? 1.0 : percent,
                              strokeWidth: 5.5,
                              backgroundColor: const Color(0xFFE5E7EB),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isPeriodMode
                                    ? const Color(0xFFEC4899)
                                    : const Color(0xFF16A34A),
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isPeriodMode ? '🌸' : '$percentInt%',
                                style: TextStyle(
                                  fontSize: isPeriodMode ? 14 : 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              if (!isPeriodMode)
                                const Text(
                                  'Completed',
                                  style: TextStyle(
                                    fontSize: 7.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          const SizedBox(height: 10),

          // Bottom Quote / Period Indicator
          Row(
            children: [
              Icon(
                isPeriodMode ? Icons.favorite_rounded : Icons.eco_rounded,
                color: isPeriodMode ? const Color(0xFFEC4899) : const Color(0xFF16A34A),
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isPeriodMode
                      ? "Period Mode Active — You are rewarded for obeying Allah's command."
                      : "A small step in ibadah is a big step towards Jannah.",
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: isPeriodMode ? const Color(0xFFDB2777) : const Color(0xFF4B5563),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 36,
      width: 1,
      color: const Color(0xFFF3F4F6),
      margin: const EdgeInsets.symmetric(horizontal: 2),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _MetricTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 18),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF6B7280),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
