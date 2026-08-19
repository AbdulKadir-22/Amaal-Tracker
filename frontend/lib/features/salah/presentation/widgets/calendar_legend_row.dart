import 'package:flutter/material.dart';

/// Legend indicators row for calendar day status types.
class CalendarLegendRow extends StatelessWidget {
  final bool hasPeriodDays;

  const CalendarLegendRow({
    super.key,
    this.hasPeriodDays = false,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildLegendItem(const Color(0xFF16A34A), 'Completed'),
          const SizedBox(width: 10),
          _buildLegendItem(const Color(0xFFF59E0B), 'Partial'),
          const SizedBox(width: 10),
          _buildLegendItem(const Color(0xFFEF4444), 'Missed'),
          const SizedBox(width: 10),
          if (hasPeriodDays) ...[
            _buildLegendItem(const Color(0xFF9333EA), 'Period Mode'),
            const SizedBox(width: 10),
          ],
          _buildLegendItem(const Color(0xFF9CA3AF), 'No Data'),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4B5563),
          ),
        ),
      ],
    );
  }
}
