import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/models/daily_prayer_log.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
import '../../data/models/prayer_type.dart';

/// Interactive detail card for the selected calendar day.
class SelectedDayDetailCard extends StatelessWidget {
  final DateTime date;
  final DailyPrayerLog? log;
  final Map<String, PrayerEntry> entriesMap;
  final void Function(PrayerEntry entry) onPrayerTap;

  const SelectedDayDetailCard({
    super.key,
    required this.date,
    required this.log,
    required this.entriesMap,
    required this.onPrayerTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPeriodMode = log?.isPeriodMode ?? false;

    final entries = <PrayerEntry>[];
    if (log != null) {
      for (final id in log!.prayerEntryIds) {
        final e = entriesMap[id];
        if (e != null) entries.add(e);
      }
    }

    int completedCount = 0;
    for (final e in entries) {
      if (e.status == PrayerStatus.completed || e.status == PrayerStatus.qadha) {
        completedCount++;
      }
    }

    final int totalCount = entries.isEmpty ? 5 : entries.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: const Color(0x0F02291B),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: AppColors.primaryDark,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatFullDate(date),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),

              // Status Pill
              if (isPeriodMode)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.favorite_rounded, color: Color(0xFF9333EA), size: 12),
                      SizedBox(width: 4),
                      Text(
                        'Period Mode',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF9333EA),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$completedCount / $totalCount Completed',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF15803D),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          const SizedBox(height: 12),

          // 5 Prayer Rows Horizontal/Grid
          Row(
            children: PrayerType.values.map((type) {
              PrayerEntry? entry;
              for (final e in entries) {
                if (e.prayerType == type) {
                  entry = e;
                  break;
                }
              }

              return Expanded(
                child: _PrayerTileItem(
                  type: type,
                  entry: entry,
                  isPeriodMode: isPeriodMode,
                  onTap: () {
                    if (!isPeriodMode && entry != null) {
                      onPrayerTap(entry);
                    }
                  },
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 14),

          // Bottom Banner / Motivational Quote
          if (isPeriodMode)
            _buildPeriodModeBanner(context)
          else
            _buildMotivationalBanner(context),
        ],
      ),
    );
  }

  Widget _buildMotivationalBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFDCFCE7),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.star_rounded,
            color: Color(0xFF16A34A),
            size: 16,
          ),
          const SizedBox(width: 6),
          const Expanded(
            child: Text(
              'Alhamdulillah! Consistency is the key to success.',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF15803D),
              ),
            ),
          ),
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Sharing coming soon!'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFD1D5DB)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.share_outlined, size: 12, color: AppColors.primaryDark),
                  SizedBox(width: 4),
                  Text(
                    'Share',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodModeBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF4FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFF5D0FE),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: Color(0xFF9333EA),
            size: 16,
          ),
          const SizedBox(width: 6),
          const Expanded(
            child: Text(
              'Salah is disabled during Menstrual Period Mode. You can continue tracking other ibadah.',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF701A75),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              context.push(RouteNames.menstrualModePath);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF9333EA),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: Color(0xFFE9D5FF)),
              ),
            ),
            child: const Text(
              'Learn More',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatFullDate(DateTime dt) {
    const dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final dayStr = dayNames[dt.weekday - 1];
    final monthStr = monthNames[dt.month - 1];
    return '$dayStr, ${dt.day} $monthStr ${dt.year}';
  }
}

class _PrayerTileItem extends StatelessWidget {
  final PrayerType type;
  final PrayerEntry? entry;
  final bool isPeriodMode;
  final VoidCallback onTap;

  const _PrayerTileItem({
    required this.type,
    required this.entry,
    required this.isPeriodMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    IconData iconData;
    Color iconColor;

    switch (type) {
      case PrayerType.fajr:
        iconData = Icons.wb_twilight_rounded;
        iconColor = const Color(0xFF2E7D32);
        break;
      case PrayerType.dhuhr:
        iconData = Icons.wb_sunny_rounded;
        iconColor = const Color(0xFFF57F17);
        break;
      case PrayerType.asr:
        iconData = Icons.wb_sunny_outlined;
        iconColor = const Color(0xFFE65100);
        break;
      case PrayerType.maghrib:
        iconData = Icons.wb_twilight_outlined;
        iconColor = const Color(0xFFC62828);
        break;
      case PrayerType.isha:
        iconData = Icons.nightlight_round;
        iconColor = const Color(0xFF4A148C);
        break;
    }

    final bool isDone = entry?.status == PrayerStatus.completed || entry?.status == PrayerStatus.qadha;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        children: [
          Icon(iconData, color: isPeriodMode ? const Color(0xFF9CA3AF) : iconColor, size: 20),
          const SizedBox(height: 4),
          Text(
            _getPrayerName(type),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isPeriodMode
                ? 'Disabled'
                : (entry != null ? _formatTime(entry!.scheduledTime) : '--:--'),
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
              color: isPeriodMode ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 4),
          if (isPeriodMode)
            const Icon(Icons.block_rounded, color: Color(0xFF9CA3AF), size: 14)
          else if (isDone)
            const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 14)
          else
            const Icon(Icons.cancel_rounded, color: Color(0xFFEF4444), size: 14),
        ],
      ),
    );
  }

  String _getPrayerName(PrayerType type) {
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
