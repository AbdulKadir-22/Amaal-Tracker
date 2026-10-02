import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/models/prayer_type.dart';
import '../salah_labels.dart';

enum SortOrder { newestFirst, oldestFirst }

/// Filter bar with 3 dropdown pills: Month selector, Prayer type filter, and Sort order.
class HistoryFilterBar extends StatelessWidget {
  final DateTime selectedMonth;
  final PrayerType? selectedPrayerType;
  final SortOrder sortOrder;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<PrayerType?> onPrayerTypeChanged;
  final ValueChanged<SortOrder> onSortOrderChanged;

  const HistoryFilterBar({
    super.key,
    required this.selectedMonth,
    required this.selectedPrayerType,
    required this.sortOrder,
    required this.onMonthChanged,
    required this.onPrayerTypeChanged,
    required this.onSortOrderChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          // 1. Month Selector Pill
          _buildMonthDropdown(context),

          const SizedBox(width: 8),

          // 2. Prayer Type Filter Pill
          _buildPrayerTypeDropdown(context),

          const SizedBox(width: 8),

          // 3. Sort Order Pill
          _buildSortOrderDropdown(context),
        ],
      ),
    );
  }

  Widget _buildMonthDropdown(BuildContext context) {
    final months = _generateRecentMonths();
    final currentLabel = _formatMonthYear(selectedMonth);

    return PopupMenuButton<DateTime>(
      initialValue: selectedMonth,
      onSelected: onMonthChanged,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => months
          .map(
            (m) => PopupMenuItem<DateTime>(
              value: m,
              child: Text(_formatMonthYear(m)),
            ),
          )
          .toList(),
      child: _buildFilterPill(
        icon: Icons.calendar_today_rounded,
        label: currentLabel,
      ),
    );
  }

  Widget _buildPrayerTypeDropdown(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<PrayerType?>(
          value: selectedPrayerType,
          isDense: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: Color(0xFF6B7280),
          ),
          onChanged: onPrayerTypeChanged,
          items: [
            DropdownMenuItem<PrayerType?>(
              value: null,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.filter_list_rounded, size: 14, color: AppColors.primaryDark),
                  SizedBox(width: 6),
                  Text(
                    'All Prayers',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
            ...PrayerType.values.map(
              (t) => DropdownMenuItem<PrayerType?>(
                value: t,
                child: Text(
                  prayerDisplayName(t),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOrderDropdown(BuildContext context) {
    final label = sortOrder == SortOrder.newestFirst ? 'Newest First' : 'Oldest First';

    return PopupMenuButton<SortOrder>(
      initialValue: sortOrder,
      onSelected: onSortOrderChanged,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: SortOrder.newestFirst,
          child: Text('Newest First'),
        ),
        PopupMenuItem(
          value: SortOrder.oldestFirst,
          child: Text('Oldest First'),
        ),
      ],
      child: _buildFilterPill(
        icon: Icons.swap_vert_rounded,
        label: label,
      ),
    );
  }

  Widget _buildFilterPill({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primaryDark),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: Color(0xFF6B7280),
          ),
        ],
      ),
    );
  }

  List<DateTime> _generateRecentMonths() {
    final now = DateTime.now();
    final list = <DateTime>[];
    for (int i = 0; i < 12; i++) {
      list.add(DateTime(now.year, now.month - i, 1));
    }
    return list;
  }

  String _formatMonthYear(DateTime dt) {
    const monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${monthNames[dt.month - 1]} ${dt.year}';
  }

}
