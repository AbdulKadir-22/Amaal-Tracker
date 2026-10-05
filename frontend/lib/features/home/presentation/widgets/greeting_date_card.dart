import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Greeting area showing "Assalamu Alaikum", headline, subtext,
/// date pill with Hijri + Gregorian dates, and optional Ramadan Mode indicator pill.
/// Supports dark mode, Ramadan mode, and Menstrual mode text contrast styling.
class GreetingDateCard extends StatelessWidget {
  final String greetingSmall;
  final String greetingLarge;
  final String greetingSubtext;
  final String hijriDate;
  final String gregorianDate;
  final bool isRamadanMode;
  final bool isMenstrualMode;

  const GreetingDateCard({
    super.key,
    required this.greetingSmall,
    required this.greetingLarge,
    required this.greetingSubtext,
    required this.hijriDate,
    required this.gregorianDate,
    this.isRamadanMode = false,
    this.isMenstrualMode = false,
  });

  @override
  Widget build(BuildContext context) {
    // Default mode sits on the light background behind a light scrim, so the
    // text is dark emerald — the light-theme counterpart of the gold-on-dark
    // Ramadan and menstrual palettes.
    Color smallColor = const Color(0xFFD1FAE5); // Light green
    Color largeColor = Colors.white;
    Color subtextColor = const Color(0xFFD1FAE5);

    if (isMenstrualMode) {
      smallColor = MenstrualColors.menstrualTextSecondary;
      largeColor = MenstrualColors.menstrualTextPrimary;
      subtextColor = MenstrualColors.menstrualTextPrimary;
    } else if (isRamadanMode) {
      smallColor = RamadanColors.textSecondary;
      largeColor = RamadanColors.primaryDark;
      subtextColor = RamadanColors.textPrimary;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greetingSmall,
                style: TextStyle(
                  color: smallColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                greetingLarge,
                style: TextStyle(
                  color: largeColor,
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
                    color: subtextColor,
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
                  isRamadanMode: isRamadanMode,
                  isMenstrualMode: isMenstrualMode,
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
                  color: RamadanColors.cream,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: RamadanColors.goldBorder,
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
                        color: RamadanColors.primaryDark,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: RamadanColors.primaryDark,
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
  final bool isRamadanMode;
  final bool isMenstrualMode;

  const _DatePill({
    required this.hijriDate,
    required this.gregorianDate,
    this.isRamadanMode = false,
    this.isMenstrualMode = false,
  });

  @override
  Widget build(BuildContext context) {
    // Solid cream card with a gold border and dark text when no mode is active.
    Color bg = AppColors.surfaceCream;
    Color border = AppColors.goldBorder;
    Color hijriColor = AppColors.goldDark;
    Color gregColor = AppColors.onSurfaceMuted;
    Color iconColor = AppColors.goldDark;

    if (isMenstrualMode) {
      bg = MenstrualColors.menstrualCard;
      border = MenstrualColors.menstrualBorder;
      hijriColor = MenstrualColors.menstrualTextPrimary;
      gregColor = MenstrualColors.menstrualTextSecondary;
      iconColor = MenstrualColors.menstrual;
    } else if (isRamadanMode) {
      bg = RamadanColors.cream;
      border = RamadanColors.goldBorder;
      hijriColor = RamadanColors.goldDark;
      gregColor = RamadanColors.textSecondary;
      iconColor = RamadanColors.accentGold;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: border,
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
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                hijriDate,
                style: TextStyle(
                  color: hijriColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                gregorianDate,
                style: TextStyle(
                  color: gregColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.calendar_today_rounded,
            color: iconColor,
            size: 16,
          ),
        ],
      ),
    );
  }
}
