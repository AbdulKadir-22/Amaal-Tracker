import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/home_state_provider.dart';
import 'salah_card.dart';

/// Section widget: "Today's Salah" header + horizontal row of 5 SalahCards.
class SalahRowWidget extends StatelessWidget {
  final List<SalahItem> salahList;

  const SalahRowWidget({super.key, required this.salahList});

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
              const Text(
                "Today's Salah",
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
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
