import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
import '../../data/models/prayer_type.dart';
import 'prayer_status_pill.dart';

/// Single prayer card displaying prayer icon, name, scheduled time,
/// status pill, and interactive action button.
class PrayerRowTile extends StatelessWidget {
  final PrayerEntry entry;
  final bool isPeriodModeOverride;
  final VoidCallback onTap;
  final VoidCallback onActionTap;

  const PrayerRowTile({
    super.key,
    required this.entry,
    this.isPeriodModeOverride = false,
    required this.onTap,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveStatus =
        isPeriodModeOverride ? PrayerStatus.exempted : entry.status;
    final isExempted = effectiveStatus == PrayerStatus.exempted;

    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(
          color: const Color(0x0F02291B),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: isExempted ? null : onTap,
        borderRadius: BorderRadius.circular(14.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
          child: Row(
            children: [
              // 1. Prayer Icon in colored circle
              _buildIconCircle(entry.prayerType),

              const SizedBox(width: 12),

              // 2. Prayer Name & Time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getPrayerDisplayName(entry.prayerType),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isExempted
                            ? AppColors.textSecondary
                            : AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatTime(entry.scheduledTime),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. Status Pill
              _buildStatusPill(effectiveStatus),

              const SizedBox(width: 10),

              // 4. Action Button / Chevron
              _buildActionButton(effectiveStatus),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconCircle(PrayerType type) {
    Color bg;
    Color iconColor;
    IconData iconData;

    switch (type) {
      case PrayerType.fajr:
        bg = const Color(0xFFE8F5E9);
        iconColor = const Color(0xFF2E7D32);
        iconData = Icons.wb_twilight_rounded;
        break;
      case PrayerType.dhuhr:
        bg = const Color(0xFFFFF8E1);
        iconColor = const Color(0xFFF57F17);
        iconData = Icons.wb_sunny_rounded;
        break;
      case PrayerType.asr:
        bg = const Color(0xFFFFF3E0);
        iconColor = const Color(0xFFE65100);
        iconData = Icons.wb_sunny_outlined;
        break;
      case PrayerType.maghrib:
        bg = const Color(0xFFFFEBEE);
        iconColor = const Color(0xFFC62828);
        iconData = Icons.wb_twilight_outlined;
        break;
      case PrayerType.isha:
        bg = const Color(0xFFEDE7F6);
        iconColor = const Color(0xFF4A148C);
        iconData = Icons.nightlight_round;
        break;
    }

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bg,
      ),
      child: Icon(iconData, color: iconColor, size: 22),
    );
  }

  Widget _buildStatusPill(PrayerStatus status) {
    return PrayerStatusPill(status: status);
  }

  Widget _buildActionButton(PrayerStatus status) {
    if (status == PrayerStatus.exempted) {
      return const Icon(
        Icons.chevron_right_rounded,
        color: Color(0xFFD1D5DB),
        size: 18,
      );
    }

    if (status == PrayerStatus.notStarted) {
      return OutlinedButton(
        onPressed: onActionTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          minimumSize: const Size(60, 32),
          side: const BorderSide(color: Color(0xFF16A34A), width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          foregroundColor: const Color(0xFF16A34A),
        ),
        child: const Text(
          'Start',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    if (status == PrayerStatus.inProgress) {
      return OutlinedButton(
        onPressed: onActionTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          minimumSize: const Size(64, 32),
          side: const BorderSide(color: Color(0xFFD97706), width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          foregroundColor: const Color(0xFFD97706),
        ),
        child: const Text(
          'Continue',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return IconButton(
      icon: const Icon(
        Icons.chevron_right_rounded,
        color: Color(0xFF6B7280),
        size: 20,
      ),
      onPressed: onTap,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
    );
  }

  String _getPrayerDisplayName(PrayerType type) {
    switch (type) {
      case PrayerType.fajr:
        return 'Fajr';
      case PrayerType.dhuhr:
        return 'Dhuhr';
      case PrayerType.asr:
        return 'Asr';
      case PrayerType.maghrib:
        return 'Maghrib';
      case PrayerType.isha:
        return 'Isha';
    }
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final formattedHour = hour.toString().padLeft(2, '0');
    return '$formattedHour:$minute $period';
  }
}
