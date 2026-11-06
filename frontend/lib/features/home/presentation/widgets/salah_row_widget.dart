import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../salah/data/models/prayer_entry.dart';
import 'salah_cards_row.dart';

/// Section widget: "Today's Salah" header + horizontal row of 5 SalahCards
/// built from today's real [prayers].
///
/// The paused/period presentation lives in the Menstrual Mode screens, which
/// pair [SalahCardsRow] with their own header.
class SalahRowWidget extends StatelessWidget {
  final List<PrayerEntry> prayers;
  final LocalizedStrings strings;
  final String todaysSalahLabel;
  final String viewAllLabel;
  final bool hasLocation;
  final VoidCallback? onEnableLocation;
  final void Function(PrayerEntry entry)? onRadioTap;

  const SalahRowWidget({
    super.key,
    required this.prayers,
    required this.strings,
    this.todaysSalahLabel = "Today's Salah",
    this.viewAllLabel = 'View All',
    this.hasLocation = true,
    this.onEnableLocation,
    this.onRadioTap,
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
                todaysSalahLabel,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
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

        const SizedBox(height: 12),

        // ── Salah cards row ──
        SalahCardsRow(
          prayers: prayers,
          strings: strings,
          hasLocation: hasLocation,
          onRadioTap: onRadioTap,
        ),
      ],
    );
  }
}
