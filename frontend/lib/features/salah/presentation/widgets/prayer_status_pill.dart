import 'package:flutter/material.dart';
import '../../data/models/prayer_status.dart';

/// Reusable status pill widget displaying prayer status with consistent colors and badges.
class PrayerStatusPill extends StatelessWidget {
  final PrayerStatus status;

  const PrayerStatusPill({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    String label;
    Color bg;
    Color textColor;

    switch (status) {
      case PrayerStatus.notStarted:
        label = '◯ Not Started';
        bg = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF6B7280);
        break;
      case PrayerStatus.inProgress:
        label = '⏰ In Progress';
        bg = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        break;
      case PrayerStatus.completed:
        label = '✓ Completed';
        bg = const Color(0xFFDCFCE7);
        textColor = const Color(0xFF15803D);
        break;
      case PrayerStatus.qadha:
        label = '✓ Qadha';
        bg = const Color(0xFFE0E7FF);
        textColor = const Color(0xFF4338CA);
        break;
      case PrayerStatus.missed:
        label = '✕ Missed';
        bg = const Color(0xFFFEE2E2);
        textColor = const Color(0xFFB91C1C);
        break;
      case PrayerStatus.exempted:
        label = 'Exempted';
        bg = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF9CA3AF);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
