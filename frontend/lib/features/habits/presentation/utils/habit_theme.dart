import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../features/home/presentation/widgets/home_background.dart';

/// Mode-aware color resolver for the Habits module.
/// Reads from [HomeBackgroundMode] so default, Ramadan, and menstrual modes
/// adhere to cohesive design tokens.
class HabitTheme {
  final HomeBackgroundMode mode;

  const HabitTheme(this.mode);

  Color get sheetBackground {
    switch (mode) {
      case HomeBackgroundMode.ramadan:
        return AppColors.homeBackgroundRamadan;
      case HomeBackgroundMode.menstrual:
        return AppColors.homeBackgroundMenstrual;
      case HomeBackgroundMode.defaultMode:
        return AppColors.journalSheetDefault;
    }
  }

  Color get cardBackground => AppColors.surface;

  Color get cardBorder {
    switch (mode) {
      case HomeBackgroundMode.menstrual:
        return MenstrualColors.menstrualBorder;
      case HomeBackgroundMode.ramadan:
        return AppColors.goldBorder;
      case HomeBackgroundMode.defaultMode:
        return RamadanColors.border;
    }
  }

  Color get primaryAccent {
    switch (mode) {
      case HomeBackgroundMode.menstrual:
        return MenstrualColors.menstrualDark;
      case HomeBackgroundMode.ramadan:
        return RamadanColors.primary;
      case HomeBackgroundMode.defaultMode:
        return AppColors.habitPrimary;
    }
  }

  Color get textPrimary => AppColors.onSurface;

  Color get textSecondary => AppColors.onSurfaceMuted;

  Color get textHint => RamadanColors.textMuted;
}
