import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/home_state_provider.dart';
import 'salah_card.dart';

/// Section widget: "Today's Salah" header + horizontal row of 5 SalahCards.
/// Supports [isLocked] when Menstrual Mode is active.
class SalahRowWidget extends StatelessWidget {
  final List<SalahItem> salahList;
  final bool isLocked;

  const SalahRowWidget({
    super.key,
    required this.salahList,
    this.isLocked = false,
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
                isLocked ? "Salah Prayers (Paused)" : "Today's Salah",
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (!isLocked)
                GestureDetector(
                  onTap: () {
                    // TODO: Phase 3 navigation — navigate to full salah view
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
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
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.textMuted.withValues(alpha: 0.7),
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  'Salah is paused during your period.',
                  style: TextStyle(
                    color: AppColors.textMuted.withValues(alpha: 0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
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
