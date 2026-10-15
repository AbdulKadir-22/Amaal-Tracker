import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/app_language.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../domain/models/ibadah_progress.dart';
import '../providers/report_period_provider.dart';
import '../utils/report_formatters.dart';

/// Stub screen for Phase 4 Report Detail navigation.
///
/// Uses the same [ModuleBackground] and theme resolution as the Reports screen.
/// Shows the selected [IbadahType] category name, current period date range,
/// and a back button that preserves period/date state.
///
/// TODO(phase-5): Implement full Report Detail screen with activity history,
/// detailed statistics, period filter, and deep-dive visualization.
class ReportDetailScreen extends ConsumerWidget {
  final IbadahType type;

  const ReportDetailScreen({
    super.key,
    required this.type,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeStateProvider);
    final periodState = ref.watch(reportPeriodProvider);
    final strings = LocalizedStrings.of(AppLanguage.english);

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final categoryName = _resolveCategoryName(type, strings);
    final dateRangeStr = ReportFormatters.formatDateRange(periodState.range);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back Button
              Semantics(
                button: true,
                label: 'Back to reports',
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Category Name & Range Subtitle
              Text(
                categoryName,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${strings.reportsTitle} • $dateRangeStr',
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          ),
        ),
        bodyContent: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.floatingNavBarContentPadding,
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xl),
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
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.habitBannerIconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _resolveCategoryIcon(type),
                    color: AppColors.primaryLight,
                    size: 28,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  strings.reportDetailStubTitle,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceStrong,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.reportDetailStubMessage,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.onSurfaceMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _resolveCategoryName(IbadahType type, LocalizedStrings strings) {
    switch (type) {
      case IbadahType.salah:
        return strings.ibadahSalah;
      case IbadahType.quran:
        return strings.ibadahQuran;
      case IbadahType.dhikr:
        return strings.ibadahDhikr;
      case IbadahType.duas:
        return strings.ibadahDuas;
      case IbadahType.habits:
        return strings.ibadahHabits;
    }
  }

  IconData _resolveCategoryIcon(IbadahType type) {
    switch (type) {
      case IbadahType.salah:
        return Icons.mosque_rounded;
      case IbadahType.quran:
        return Icons.menu_book_rounded;
      case IbadahType.dhikr:
        return Icons.flare_rounded;
      case IbadahType.duas:
        return Icons.front_hand_rounded;
      case IbadahType.habits:
        return Icons.spa_rounded;
    }
  }
}
