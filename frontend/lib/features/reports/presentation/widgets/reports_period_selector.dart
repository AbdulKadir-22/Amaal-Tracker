import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/app_language.dart';
import '../../domain/models/report_period.dart';

/// Segmented pill control for selecting the active [ReportPeriod].
///
/// Daily | Weekly | Monthly | Yearly
class ReportsPeriodSelector extends StatelessWidget {
  final ReportPeriod selectedPeriod;
  final ValueChanged<ReportPeriod> onPeriodSelected;

  const ReportsPeriodSelector({
    super.key,
    required this.selectedPeriod,
    required this.onPeriodSelected,
  });

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(AppLanguage.english);

    final periods = [
      (period: ReportPeriod.daily, label: strings.periodDaily),
      (period: ReportPeriod.weekly, label: strings.periodWeekly),
      (period: ReportPeriod.monthly, label: strings.periodMonthly),
      (period: ReportPeriod.yearly, label: strings.periodYearly),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.habitSegmentBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: periods.map((item) {
          final isSelected = item.period == selectedPeriod;

          return Expanded(
            child: Semantics(
              button: true,
              selected: isSelected,
              label: '${item.label} period',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onPeriodSelected(item.period),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  constraints: const BoxConstraints(minHeight: 38),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryDark
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primaryDark.withValues(alpha: 0.25),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      item.label,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : AppColors.habitSegmentInactiveText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
