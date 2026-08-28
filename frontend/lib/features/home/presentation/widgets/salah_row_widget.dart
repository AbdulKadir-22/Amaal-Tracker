import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/home_state_provider.dart';
import 'salah_card.dart';

/// Section widget: "Today's Salah" header + horizontal row of 5 SalahCards.
/// Supports [isLocked] when Menstrual Mode is active using [MenstrualColors].
class SalahRowWidget extends StatelessWidget {
  final List<SalahItem> salahList;
  final bool isLocked;
  final String todaysSalahLabel;
  final String viewAllLabel;

  const SalahRowWidget({
    super.key,
    required this.salahList,
    this.isLocked = false,
    this.todaysSalahLabel = "Today's Salah",
    this.viewAllLabel = 'View All',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section header ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isLocked ? 'Salah Prayers (Paused)' : todaysSalahLabel,
                style: TextStyle(
                  color: isLocked
                      ? MenstrualColors.menstrualTextPrimary
                      : const Color(0xFF17352B),
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (!isLocked)
                GestureDetector(
                  onTap: () => context.go(RouteNames.namazPath),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        viewAllLabel,
                        style: TextStyle(
                          color: AppColors.textMuted.withValues(alpha: 0.8),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textMuted.withValues(alpha: 0.8),
                        size: 18,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // Info strip when paused during menstrual mode
        if (isLocked) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Row(
              children: const [
                Icon(
                  Icons.info_outline_rounded,
                  color: MenstrualColors.menstrual,
                  size: 14,
                ),
                SizedBox(width: 6),
                Text(
                  'Salah is paused during your period.',
                  style: TextStyle(
                    color: MenstrualColors.menstrualTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 12),

        // ── Salah cards row ──
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: salahList
              .map(
                (salah) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3.0),
                    child: SalahCard(
                      name: salah.name,
                      time: salah.time,
                      icon: salah.icon,
                      isCompleted: salah.isCompleted,
                      isLocked: isLocked,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
