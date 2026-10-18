import 'package:flutter/material.dart';

abstract class AppColors {
  // Primary Green Palette
  static const Color primaryDark = Color(0xFF02291B);
  static const Color primaryMedium = Color(0xFF07452E);
  static const Color primaryLight = Color(0xFF0E6343);
  static const Color darkBackground = Color(0xFF011C13);

  // Gold Accent Palette
  static const Color accentGold = Color(0xFFE5C158);
  static const Color goldLight = Color(0xFFF7E7A9);
  static const Color goldDark = Color(0xFFB89228);
  static const Color goldGlow = Color(0xFFFFD700);

  // Neutral / Text Palette
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFE0E0E0);
  static const Color textMuted = Color(0xFFA0B2A6);
  static const Color textGold = Color(0xFFE5C158);

  // UI Element Colors
  static const Color loadingTrackBg = Color(0x66042016);
  static const Color loadingBarBorder = Color(0x33E5C158);
  static const Color cardBg = Color(0xFF043322);

  // Navigation Bar Colors
  static const Color navBarBackground = Color(0xFF011C13);
  static const Color navBarActiveBadgeStart = Color(0xFF218C45);
  static const Color navBarActiveBadgeEnd = Color(0xFF0A7D45);
  static const Color navBarActiveIcon = Color(0xFF4ADE80);
  static const Color navBarInactiveIcon = Color(0xFFA0B2A6);
  static const Color navBarIndicatorDot = Color(0xFFFFFFFF);

  // Light Surface Palette — Home's default-mode cards, which sit on the light
  // background rather than on the dark header image.
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceCream = Color(0xFFFFFBEB);
  static const Color surfaceMuted = Color(0xFFE8F5E9);
  static const Color surfaceBorder = Color(0xFFE0EAE4);
  static const Color surfaceBorderAccent = Color(0xFFA5D6A7);
  static const Color surfaceDivider = Color(0xFFE2E8F0);
  static const Color goldBorder = Color(0xFFEAD9A8);
  static const Color onSurface = Color(0xFF17352B);
  static const Color onSurfaceStrong = Color(0xFF112016);
  static const Color onSurfaceMuted = Color(0xFF53665D);
  static const Color onSurfaceSubtle = Color(0xFF475569);
  static const Color onSurfaceSecondary = Color(0xFF334155);
  static const Color emerald = Color(0xFF297933);
  static const Color emeraldDeep = Color(0xFF2E7D32);

  // Home background overlays, one per HomeBackgroundMode.
  static const Color homeBackgroundDefault = Color(0xFFF2F6F4);
  static const Color homeBackgroundRamadan = Color(0xFFFAF3E6);
  static const Color homeBackgroundMenstrual = Color(0xFFF6F0FA);
  static const Color homeBackgroundFallback = Color(0xFFF7F7F5);

  // Veil drawn over the dark header image in default mode so the dark greeting
  // text stays legible; it fades into homeBackgroundDefault.
  static const Color homeHeaderScrim = Color(0xA6F2F6F4);

  // ── Semantic Colors ──
  static const Color error = Color(0xFFD9534F);
  static const Color success = Color(0xFF185538);
  static const Color successLight = Color(0xFF2E9B45);
  static const Color warning = Color(0xFFF0A329);
  static const Color warningBg = Color(0xFFFFF3CD);
  static const Color warningBorder = Color(0xFFFFEEBA);
  static const Color warningText = Color(0xFF856404);
  static const Color successBg = Color(0xFFF0FDF4);
  static const Color errorBg = Color(0xFFFEF2F2);
  static const Color streakFlame = Color(0xFFF97316);
  static const Color progressTrack = Color(0xFFE2E8F0);
  static const Color surfaceVariant = Color(0xFFF8FAFC);

  // ── Habits Module ──
  static const Color habitPrimary = Color(0xFF185538);
  static const Color habitPrimaryDark = Color(0xFF112E21);
  static const Color habitBannerBg = Color(0xFFF1F8F4);
  static const Color habitBannerBorder = Color(0xFFD4E8DC);
  static const Color habitBannerIconBg = Color(0xFFE0F0E6);
  static const Color habitBannerIcon = Color(0xFF1E7E48);
  static const Color habitBannerSubtitle = Color(0xFF4A685B);
  static const Color habitSegmentBg = Color(0xFFEAF1EC);
  static const Color habitSegmentInactiveText = Color(0xFF4E6B5D);

  // Heatmap palette
  static const Color habitHeatmapCompleted = Color(0xFF185538);
  static const Color habitHeatmapPartial = Color(0xFF86EFAC);
  static const Color habitHeatmapMissed = Color(0xFFE2E8F0);
  static const Color habitHeatmapNone = Color(0xFFF1F5F9);

  // ── Journal Module ──
  // Sheet (body) background per app mode
  static const Color journalSheetDefault = Color(0xFFF2F6F4); // soft sage
  static const Color journalSheetRamadan = Color(0xFFFFF8EC); // warm cream
  static const Color journalSheetMenstrual = Color(0xFFF7F2FC); // soft lavender

  // Journal card surface per app mode
  static const Color journalCardDefault = Color(0xFFFFFFFF);
  static const Color journalCardRamadan = Color(0xFFFFFDF7);
  static const Color journalCardMenstrual = Color(0xFFFAF7FF);

  // Accent used for date badge & icons in journal
  static const Color journalAccentDefault = Color(0xFF0E6343); // primaryLight
  static const Color journalAccentRamadan = Color(
    0xFF0A7D45,
  ); // ramadan primary
  static const Color journalAccentMenstrual = Color(
    0xFF7C3FB5,
  ); // menstrual dark

  // Journal subtle text (second-line on card)
  static const Color journalSubtextDefault = Color(0xFF53665D);
  static const Color journalSubtextRamadan = Color(0xFF53665D);
  static const Color journalSubtextMenstrual = Color(0xFF6B5A78);
}

/// Dedicated Color Palette for Ramadan Mode
abstract class RamadanColors {
  // Primary Ramadan Green
  static const Color primary = Color(0xFF0A7D45);
  static const Color primaryDark = Color(0xFF064C32);
  static const Color primaryMedium = Color(0xFF218C45);
  static const Color primaryLight = Color(0xFF4CAF50);

  // Ramadan Background & Cards
  static const Color background = Color(0xFFFFFDF7);
  static const Color cardBackground = Color(0xFFFFFEFA);
  static const Color cream = Color(0xFFF8F3E6);

  // Ramadan Gold
  static const Color accentGold = Color(0xFFE5C158);
  static const Color goldLight = Color(0xFFF6D982);
  static const Color goldDark = Color(0xFFB8860B);
  static const Color goldGlow = Color(0xFFFFD76A);

  // Typography
  static const Color textPrimary = Color(0xFF17352B);
  static const Color textSecondary = Color(0xFF53665D);
  static const Color textMuted = Color(0xFF8A9991);

  // Semantic
  static const Color success = Color(0xFF2E9B45);
  static const Color error = Color(0xFFD9534F);
  static const Color warning = Color(0xFFF0A329);

  // Borders & Dividers
  static const Color divider = Color(0xFFDDE8DF);
  static const Color border = Color(0xFFD5E3D8);
  static const Color goldBorder = AppColors.goldBorder;
}

/// Dedicated Color Palette for Menstrual Mode
abstract class MenstrualColors {
  static const Color menstrual = Color(0xFFB67BE6);
  static const Color menstrualDark = Color(0xFF7C3FB5);
  static const Color menstrualLight = Color(0xFFE9D5FF);
  static const Color menstrualBackground = Color(0xFFF7F2FC);
  static const Color menstrualCard = Color(0xFFFAF7FF);
  static const Color menstrualBorder = Color(0xFFD8B4FE);
  static const Color menstrualIconBg = Color(0xFFEDE0FA);
  static const Color menstrualTextPrimary = Color(0xFF4C1D6F);
  static const Color menstrualTextSecondary = Color(0xFF6B5A78);
  static const Color menstrualDisabled = Color(0xFFC9BED2);
  static const Color menstrualDisabledText = Color(0xFF8F8496);

  // Non-menstrual ibadah colors retain normal emerald
  static const Color success = Color(0xFF0A7D45);
  static const Color goldAccent = Color(0xFFE5C158);
}
