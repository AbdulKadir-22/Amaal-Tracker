import 'package:flutter/material.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/storage/hive_storage_service.dart';
import '../../../salah/presentation/widgets/calendar_day_cell.dart';
import '../../../salah/presentation/widgets/calendar_legend_row.dart';

/// Modal bottom sheet displaying the calendar of all days Menstrual Mode was active.
class MenstrualCalendarBottomSheet extends StatefulWidget {
  final HiveStorageService storageService;
  final LocalizedStrings strings;

  const MenstrualCalendarBottomSheet({
    super.key,
    required this.storageService,
    required this.strings,
  });

  static Future<void> show(
    BuildContext context, {
    required HiveStorageService storageService,
    required LocalizedStrings strings,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MenstrualCalendarBottomSheet(
        storageService: storageService,
        strings: strings,
      ),
    );
  }

  @override
  State<MenstrualCalendarBottomSheet> createState() =>
      _MenstrualCalendarBottomSheetState();
}

class _MenstrualCalendarBottomSheetState
    extends State<MenstrualCalendarBottomSheet> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cycle = widget.storageService.getMenstrualCycle();
    final activeDays = cycle?.getAllActiveDateDays() ?? <DateTime>{};
    final s = widget.strings;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: MenstrualColors.menstrualIconBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.calendar_month_rounded,
                        color: MenstrualColors.menstrualDark,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      s.homeMenstrualCalendarTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: MenstrualColors.menstrualTextPrimary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.onSurfaceMuted,
                    size: 22,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Empty state if activeDays is completely empty
            if (activeDays.isEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
                decoration: BoxDecoration(
                  color: MenstrualColors.menstrualCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: MenstrualColors.menstrualBorder.withValues(alpha: 0.6),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: MenstrualColors.menstrualIconBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.calendar_today_rounded,
                        color: MenstrualColors.menstrual,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      s.homeMenstrualNoDaysYet,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: MenstrualColors.menstrualTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.homeMenstrualNoDaysSub,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: MenstrualColors.menstrualTextSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Month Navigator
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    color: MenstrualColors.menstrualDark,
                    onPressed: _previousMonth,
                  ),
                  Text(
                    '${_monthName(_selectedMonth.month)} ${_selectedMonth.year}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: MenstrualColors.menstrualTextPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    color: MenstrualColors.menstrualDark,
                    onPressed: _nextMonth,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Calendar Grid
              _buildMonthGrid(activeDays),
              const SizedBox(height: 14),

              // Calendar legend
              const CalendarLegendRow(hasPeriodDays: true),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMonthGrid(Set<DateTime> activeDays) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysInMonth =
        DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
    final firstDayOfMonth =
        DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final leadDaysCount = firstDayOfMonth.weekday - 1; // 1=Mon
    final prevMonthLastDay =
        DateTime(_selectedMonth.year, _selectedMonth.month, 0).day;

    return Container(
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: MenstrualColors.menstrualBorder.withValues(alpha: 0.8),
          width: 1.0,
        ),
      ),
      child: Column(
        children: [
          // Day names header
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

          // Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.75,
            ),
            itemCount: leadDaysCount +
                daysInMonth +
                _calculateTrailCount(leadDaysCount + daysInMonth),
            itemBuilder: (context, index) {
              if (index < leadDaysCount) {
                final leadDayNum =
                    prevMonthLastDay - (leadDaysCount - 1 - index);
                return CalendarDayCell(
                  dayNumber: leadDayNum,
                  date: DateTime(
                    _selectedMonth.year,
                    _selectedMonth.month - 1,
                    leadDayNum,
                  ),
                  status: CalendarDayStatus.noData,
                  fractionText: '-',
                  isOutsideMonth: true,
                );
              }

              final dayNum = index - leadDaysCount + 1;
              if (dayNum <= daysInMonth) {
                final cellDate = DateTime(
                  _selectedMonth.year,
                  _selectedMonth.month,
                  dayNum,
                );
                final isToday = cellDate.year == today.year &&
                    cellDate.month == today.month &&
                    cellDate.day == today.day;
                final isPeriodDay = activeDays.contains(cellDate);

                return CalendarDayCell(
                  dayNumber: dayNum,
                  date: cellDate,
                  status: isPeriodDay
                      ? CalendarDayStatus.periodMode
                      : CalendarDayStatus.noData,
                  fractionText: isPeriodDay ? 'Period' : '-',
                  isToday: isToday,
                  isSelected: false,
                  isOutsideMonth: false,
                );
              }

              final trailDayNum = dayNum - daysInMonth;
              return CalendarDayCell(
                dayNumber: trailDayNum,
                date: DateTime(
                  _selectedMonth.year,
                  _selectedMonth.month + 1,
                  trailDayNum,
                ),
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

  int _calculateTrailCount(int total) {
    final rem = total % 7;
    return rem == 0 ? 0 : 7 - rem;
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[(month - 1).clamp(0, 11)];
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
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: MenstrualColors.menstrualDisabledText,
          ),
        ),
      ),
    );
  }
}
