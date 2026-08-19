import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
import '../../data/models/prayer_type.dart';

/// Compact prayer row used inside [HistoryDayGroup].
class HistoryPrayerRow extends StatelessWidget {
  final PrayerEntry entry;
  final VoidCallback onTap;

  const HistoryPrayerRow({
    super.key,
    required this.entry,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 6.0),
        child: Row(
          children: [
            // 1. Prayer Icon in soft colored circle
            _buildIconCircle(entry.prayerType),

            const SizedBox(width: 10),

            // 2. Prayer Name & Scheduled Time
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getPrayerDisplayName(entry.prayerType),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatTime(entry.scheduledTime),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),

            // 3. Compact Status & Completion Time
            _buildStatusText(entry),

            const SizedBox(width: 8),

            // 4. Chevron Arrow
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF9CA3AF),
              size: 18,
            ),
          ],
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
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bg,
      ),
      child: Icon(iconData, color: iconColor, size: 18),
    );
  }

  Widget _buildStatusText(PrayerEntry entry) {
    IconData icon;
    Color color;
    String statusStr;
    String timeStr = '';

    switch (entry.status) {
      case PrayerStatus.completed:
        icon = Icons.check_circle_rounded;
        color = const Color(0xFF16A34A);
        statusStr = 'Completed';
        if (entry.completedAt != null) {
          timeStr = _formatTime(entry.completedAt!);
        }
        break;
      case PrayerStatus.qadha:
        icon = Icons.access_time_filled_rounded;
        color = const Color(0xFFEA580C);
        statusStr = 'Qadha';
        if (entry.completedAt != null) {
          timeStr = _formatTime(entry.completedAt!);
        }
        break;
      case PrayerStatus.missed:
        icon = Icons.cancel_rounded;
        color = const Color(0xFFEF4444);
        statusStr = 'Missed';
        timeStr = 'Not Completed';
        break;
      case PrayerStatus.inProgress:
        icon = Icons.access_time_rounded;
        color = const Color(0xFFF59E0B);
        statusStr = 'In Progress';
        break;
      case PrayerStatus.notStarted:
        icon = Icons.radio_button_unchecked_rounded;
        color = const Color(0xFF9CA3AF);
        statusStr = 'Not Started';
        break;
      case PrayerStatus.exempted:
        icon = Icons.favorite_rounded;
        color = const Color(0xFFEC4899);
        statusStr = 'Exempted';
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Text(
              statusStr,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        if (timeStr.isNotEmpty) ...[
          const SizedBox(height: 1),
          Text(
            timeStr,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ],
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
