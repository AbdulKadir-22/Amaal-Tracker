import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/router/route_names.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../domain/models/ibadah_progress.dart';

/// "Ibadah Progress" card on the Overview screen (Page 1 UI).
///
/// Contains four canonical ibadah progress rows: Salah, Quran, Dhikr, Habits.
/// (Duas is excluded on the Overview screen per the design requirements).
/// Tapping the card header navigates to Reports.
/// Tapping any row opens the detailed breakdown for that category.
class OverviewIbadahProgressCard extends StatelessWidget {
  /// The progress items for this week up to today.
  final List<IbadahProgress> progressList;

  const OverviewIbadahProgressCard({
    super.key,
    required this.progressList,
  });

  @override
  Widget build(BuildContext context) {
    // Only Salah, Quran, Dhikr, Habits (no Duas on Overview screen)
    final progressMap = {for (final p in progressList) p.type: p};

    final items = [
      _IbadahRowData(
        type: IbadahType.salah,
        label: 'Salah',
        icon: Icons.mosque_outlined,
        progress: progressMap[IbadahType.salah],
      ),
      _IbadahRowData(
        type: IbadahType.quran,
        label: 'Quran',
        icon: Icons.menu_book_rounded,
        progress: progressMap[IbadahType.quran],
      ),
      _IbadahRowData(
        type: IbadahType.dhikr,
        label: 'Dhikr',
        icon: Icons.flare_rounded,
        progress: progressMap[IbadahType.dhikr],
      ),
      _IbadahRowData(
        type: IbadahType.habits,
        label: 'Habits',
        icon: Icons.bar_chart_rounded,
        progress: progressMap[IbadahType.habits],
      ),
    ];

    return Semantics(
      label: 'Ibadah progress card',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.surfaceBorder.withValues(alpha: 0.8),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Header: Title + Chevron to Reports
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ibadah Progress',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceStrong,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.onSurfaceMuted,
                    size: 24,
                  ),
                  tooltip: 'View reports',
                  onPressed: () => context.go(RouteNames.reportsPath),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 4 Rows
            ...items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _buildProgressRow(context, item),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressRow(BuildContext context, _IbadahRowData item) {
    final progress = item.progress;
    final hasTarget = progress != null && progress.target > 0;
    final percent = hasTarget ? progress.percent.round() : 0;
    final percentStr = hasTarget ? '$percent%' : 'No goal';
    final ratio = hasTarget ? progress.ratio : 0.0;

    return InkWell(
      onTap: () {
        context.push('/reports/detail/${item.type.key}');
      },
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          children: [
            // Icon Tile
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFEBF5EE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Icon(
                  item.icon,
                  size: 22,
                  color: AppColors.primaryLight,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Label
            SizedBox(
              width: 54,
              child: Text(
                item.label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Progress Bar
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 7,
                  backgroundColor: const Color(0xFFE8EFEA),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Percentage Text
            SizedBox(
              width: 48,
              child: Text(
                percentStr,
                textAlign: TextAlign.right,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: hasTarget ? AppColors.onSurfaceStrong : AppColors.onSurfaceMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IbadahRowData {
  final IbadahType type;
  final String label;
  final IconData icon;
  final IbadahProgress? progress;

  const _IbadahRowData({
    required this.type,
    required this.label,
    required this.icon,
    this.progress,
  });
}
