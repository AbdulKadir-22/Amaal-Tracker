import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Greeting area showing "Assalamu Alaikum", headline, subtext,
/// and a date pill with Hijri + Gregorian dates.
/// This widget is TRANSPARENT — the background image shows through behind it.
class GreetingDateCard extends StatelessWidget {
  final String greetingSmall;
  final String greetingLarge;
  final String greetingSubtext;
  final String hijriDate;
  final String gregorianDate;

  const GreetingDateCard({
    super.key,
    required this.greetingSmall,
    required this.greetingLarge,
    required this.greetingSubtext,
    required this.hijriDate,
    required this.gregorianDate,
  });

  @override
  Widget build(BuildContext context) {
    // No container/card background — text sits directly on the bg image
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greetingSmall,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            greetingLarge,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            greetingSubtext,
            style: TextStyle(
              color: AppColors.textPrimary.withValues(alpha: 0.75),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),

          // ── Date pill ──
          Align(
            alignment: Alignment.centerRight,
            child: _DatePill(
              hijriDate: hijriDate,
              gregorianDate: gregorianDate,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact date pill showing Hijri + Gregorian dates.
class _DatePill extends StatelessWidget {
  final String hijriDate;
  final String gregorianDate;

  const _DatePill({required this.hijriDate, required this.gregorianDate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.accentGold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.accentGold.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                hijriDate,
                style: const TextStyle(
                  color: AppColors.accentGold,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                gregorianDate,
                style: TextStyle(
                  color: AppColors.textPrimary.withValues(alpha: 0.7),
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.calendar_today_rounded,
            color: AppColors.accentGold.withValues(alpha: 0.8),
            size: 16,
          ),
        ],
      ),
    );
  }
}
