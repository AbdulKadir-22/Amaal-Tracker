import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Greeting area showing "Assalamu Alaikum", headline, subtext,
/// date pill with Hijri + Gregorian dates, and optional Ramadan Mode indicator pill.
/// This widget is TRANSPARENT — the background image shows through behind it.
class GreetingDateCard extends StatelessWidget {
  final String greetingSmall;
  final String greetingLarge;
  final String greetingSubtext;
  final String hijriDate;
  final String gregorianDate;
  final bool isRamadanMode;

  const GreetingDateCard({
    super.key,
    required this.greetingSmall,
    required this.greetingLarge,
    required this.greetingSubtext,
    required this.hijriDate,
    required this.gregorianDate,
    this.isRamadanMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Stack(
        children: [
          Column(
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
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: Text(
                  greetingSubtext,
                  style: TextStyle(
                    color: AppColors.textPrimary.withValues(alpha: 0.85),
                    fontSize: 13,
                    height: 1.4,
                  ),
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

          // ── Ramadan Mode indicator pill (Top Right) ──
          if (isRamadanMode)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.accentGold.withValues(alpha: 0.4),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      '🏮',
                      style: TextStyle(fontSize: 12),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Ramadan Mode',
                      style: TextStyle(
                        color: Color(0xFF112016),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF112016),
                      size: 16,
                    ),
                  ],
                ),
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
