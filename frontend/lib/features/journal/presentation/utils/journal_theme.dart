import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../features/home/presentation/widgets/home_background.dart';

/// Mode-aware color and asset resolver for the Journal module.
/// Reads from the centrally-managed [HomeBackgroundMode] so all 3 app
/// modes (default, Ramadan, menstrual) get consistent visuals.
class JournalTheme {
  final HomeBackgroundMode mode;

  const JournalTheme(this.mode);

  // ── Body / Sheet ──────────────────────────────────────────────
  Color get sheetBackground {
    switch (mode) {
      case HomeBackgroundMode.ramadan:
        return AppColors.journalSheetRamadan;
      case HomeBackgroundMode.menstrual:
        return AppColors.journalSheetMenstrual;
      case HomeBackgroundMode.defaultMode:
        return AppColors.journalSheetDefault;
    }
  }

  // ── Card Surface ──────────────────────────────────────────────
  Color get cardBackground {
    switch (mode) {
      case HomeBackgroundMode.ramadan:
        return AppColors.journalCardRamadan;
      case HomeBackgroundMode.menstrual:
        return AppColors.journalCardMenstrual;
      case HomeBackgroundMode.defaultMode:
        return AppColors.journalCardDefault;
    }
  }

  // ── Accent (date badge bg, icons, buttons) ────────────────────
  Color get accent {
    switch (mode) {
      case HomeBackgroundMode.ramadan:
        return AppColors.journalAccentRamadan;
      case HomeBackgroundMode.menstrual:
        return AppColors.journalAccentMenstrual;
      case HomeBackgroundMode.defaultMode:
        return AppColors.journalAccentDefault;
    }
  }

  // ── Subtext ───────────────────────────────────────────────────
  Color get subtext {
    switch (mode) {
      case HomeBackgroundMode.ramadan:
        return AppColors.journalSubtextRamadan;
      case HomeBackgroundMode.menstrual:
        return AppColors.journalSubtextMenstrual;
      case HomeBackgroundMode.defaultMode:
        return AppColors.journalSubtextDefault;
    }
  }

  // ── Strong text (titles) ──────────────────────────────────────
  Color get titleText {
    switch (mode) {
      case HomeBackgroundMode.menstrual:
        return MenstrualColors.menstrualTextPrimary;
      default:
        return AppColors.onSurfaceStrong;
    }
  }

  // ── Border ────────────────────────────────────────────────────
  Color get cardBorder {
    switch (mode) {
      case HomeBackgroundMode.menstrual:
        return MenstrualColors.menstrualBorder;
      case HomeBackgroundMode.ramadan:
        return AppColors.goldBorder;
      default:
        return AppColors.surfaceBorder;
    }
  }
}
