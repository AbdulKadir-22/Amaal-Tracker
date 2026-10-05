import 'package:flutter/material.dart';
import '../../data/models/daily_prayer_log.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
import '../../data/models/prayer_type.dart';
import 'calendar_day_cell.dart';

/// 7-column calendar grid rendering Mon-Sun headers, lead/trail faded days, and month day cells.
class CalendarGrid extends StatelessWidget {
  final DateTime selectedMonth;
  final DateTime selectedDate;
  final PrayerType? selectedPrayerType;
  final List<DailyPrayerLog> logs;
  final Map<String, PrayerEntry> entriesMap;
  final ValueChanged<DateTime> onDaySelected;

  const CalendarGrid({
    super.key,
    required this.selectedMonth,
    required this.selectedDate,
    required this.selectedPrayerType,
    required this.logs,
    required this.entriesMap,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysInMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
    final firstDayOfMonth = DateTime(selectedMonth.year, selectedMonth.month, 1);
    
    // DateTime.weekday: 1=Mon, 7=Sun
    final leadDaysCount = firstDayOfMonth.weekday - 1;

    // Previous month total days for lead numbers
    final prevMonthLastDay = DateTime(selectedMonth.year, selectedMonth.month, 0).day;

    final logsByDay = <int, DailyPrayerLog>{};
    for (final log in logs) {
      if (log.date.year == selectedMonth.year && log.date.month == selectedMonth.month) {
        logsByDay[log.date.day] = log;
      }
    }

    return Container(
      padding: const EdgeInsets.all(10.0),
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
      child: Column(
        children: [
          // Mon - Sun Header Row
          Row(
            children: const [
              _HeaderDay('Mon'),
              _HeaderDay('Tue'),
              _HeaderDay('Wed'),
              _HeaderDay('Thu'),
              _HeaderDay('Fri'),
              _HeaderDay('Sat'),
              _HeaderDay('Sun'),
            ],
          ),
          const SizedBox(height: 6),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          const SizedBox(height: 6),

          // Calendar Days Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.70,
            ),
            itemCount: leadDaysCount + daysInMonth + _calculateTrailCount(leadDaysCount + daysInMonth),
            itemBuilder: (context, index) {
              // 1. Lead Days from Previous Month
              if (index < leadDaysCount) {
                final leadDayNum = prevMonthLastDay - (leadDaysCount - 1 - index);
                return CalendarDayCell(
                  dayNumber: leadDayNum,
                  date: DateTime(selectedMonth.year, selectedMonth.month - 1, leadDayNum),
                  status: CalendarDayStatus.noData,
                  fractionText: '-',
                  isOutsideMonth: true,
                );
              }

              // 2. Month Days
              final dayNum = index - leadDaysCount + 1;
              if (dayNum <= daysInMonth) {
                final cellDate = DateTime(selectedMonth.year, selectedMonth.month, dayNum);
                final log = logsByDay[dayNum];

                final isTodayCell = cellDate.year == today.year &&
                    cellDate.month == today.month &&
                    cellDate.day == today.day;
                final isSelectedCell = cellDate.year == selectedDate.year &&
                    cellDate.month == selectedDate.month &&
                    cellDate.day == selectedDate.day;

                final dayStatusData = _calculateDayStatus(log, selectedPrayerType, entriesMap);

                return CalendarDayCell(
                  dayNumber: dayNum,
                  date: cellDate,
                  status: dayStatusData.status,
                  fractionText: dayStatusData.fractionText,
                  isToday: isTodayCell,
                  isSelected: isSelectedCell,
                  isOutsideMonth: false,
                  onTap: () => onDaySelected(cellDate),
                );
              }

              // 3. Trail Days from Next Month
              final trailDayNum = dayNum - daysInMonth;
              return CalendarDayCell(
                dayNumber: trailDayNum,
                date: DateTime(selectedMonth.year, selectedMonth.month + 1, trailDayNum),
                status: CalendarDayStatus.noData,
                fractionText: '-',
                isOutsideMonth: true,
              );
            },
          ),
        ],
      ),
    );
  }

  int _calculateTrailCount(int currentTotal) {
    final remainder = currentTotal % 7;
    return remainder == 0 ? 0 : 7 - remainder;
  }

  _DayStatusData _calculateDayStatus(
    DailyPrayerLog? log,
    PrayerType? prayerTypeFilter,
    Map<String, PrayerEntry> entriesMap,
  ) {
    if (log == null) {
      return _DayStatusData(CalendarDayStatus.noData, '-');
    }

    if (log.isPeriodMode) {
      return _DayStatusData(CalendarDayStatus.periodMode, 'Period Mode');
    }

    final dayEntries = <PrayerEntry>[];
    for (final id in log.prayerEntryIds) {
      final entry = entriesMap[id];
      if (entry != null) {
        if (prayerTypeFilter == null || entry.prayerType == prayerTypeFilter) {
          dayEntries.add(entry);
        }
      }
    }

    if (dayEntries.isEmpty) {
      return _DayStatusData(CalendarDayStatus.noData, '-');
    }

    int completedCount = 0;
    int qadhaCount = 0;
    int missedCount = 0;
    int exemptedCount = 0;

    for (final e in dayEntries) {
      if (e.status == PrayerStatus.completed) {
        completedCount++;
      } else if (e.status == PrayerStatus.qadha) {
        qadhaCount++;
      } else if (e.status == PrayerStatus.missed) {
        missedCount++;
      } else if (e.status == PrayerStatus.exempted) {
        exemptedCount++;
      }
    }

    final total = dayEntries.length;
    final doneTotal = completedCount + qadhaCount;

    if (exemptedCount == total || (exemptedCount > 0 && doneTotal + exemptedCount == total)) {
      return _DayStatusData(CalendarDayStatus.periodMode, 'Exempt');
    }

    if (doneTotal == total && total > 0) {
      return _DayStatusData(CalendarDayStatus.completed, '$doneTotal/$total');
    } else if (doneTotal > 0) {
      return _DayStatusData(CalendarDayStatus.partial, '$doneTotal/$total');
    } else if (missedCount > 0) {
      return _DayStatusData(CalendarDayStatus.missed, '$doneTotal/$total');
    }
    return _DayStatusData(CalendarDayStatus.noData, '-');
  }
}

class _HeaderDay extends StatelessWidget {
  final String text;
  const _HeaderDay(this.text);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF4B5563),
          ),
        ),
      ),
    );
  }
}

class _DayStatusData {
  final CalendarDayStatus status;
  final String fractionText;
  _DayStatusData(this.status, this.fractionText);
}
