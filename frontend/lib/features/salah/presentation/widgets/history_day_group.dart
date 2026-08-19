import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/models/daily_prayer_log.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
import 'history_prayer_row.dart';

/// Card representing a single calendar day's prayer logs.
class HistoryDayGroup extends StatelessWidget {
  final DailyPrayerLog log;
  final List<PrayerEntry> entries;
  final void Function(PrayerEntry entry) onEntryTap;

  const HistoryDayGroup({
    super.key,
    required this.log,
    required this.entries,
    required this.onEntryTap,
  });

  @override
  Widget build(BuildContext context) {
    int completedCount = 0;
    int qadhaCount = 0;
    int missedCount = 0;

    for (final e in entries) {
      if (e.status == PrayerStatus.completed) {
        completedCount++;
      } else if (e.status == PrayerStatus.qadha) {
        qadhaCount++;
      } else if (e.status == PrayerStatus.missed) {
        missedCount++;
      }
    }

    final int totalCount = entries.length;
    final int doneTotal = completedCount + qadhaCount;

    Color accentColor;
    if (log.isPeriodMode) {
      accentColor = const Color(0xFFEC4899);
    } else if (missedCount > 0) {
      accentColor = const Color(0xFFEF4444);
    } else if (doneTotal == totalCount && totalCount > 0) {
      accentColor = const Color(0xFF16A34A);
    } else {
      accentColor = const Color(0xFFF59E0B);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14.0),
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
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left Accent Bar
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
              ),
            ),

            // Main Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    // Header Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 15,
                              color: AppColors.primaryDark,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _formatDateLabel(log.date),
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),

                        // Completion fraction
                        Text(
                          log.isPeriodMode
                              ? 'Period Mode'
                              : '$doneTotal / $totalCount completed',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),
                    const Divider(height: 1, color: Color(0xFFF3F4F6)),
                    const SizedBox(height: 4),

                    // Prayer Rows
                    ...entries.map(
                      (entry) => HistoryPrayerRow(
                        entry: entry,
                        onTap: () => onEntryTap(entry),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateLabel(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(dt.year, dt.month, dt.day);

    const monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    final dateStr = '${dt.day} ${monthNames[dt.month - 1]} ${dt.year}';

    if (target == today) {
      return 'Today, $dateStr';
    } else if (target == yesterday) {
      return 'Yesterday, $dateStr';
    }
    return dateStr;
  }
}
