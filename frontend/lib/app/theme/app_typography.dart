import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

abstract class AppTypography {
  static TextStyle brandAmaal = GoogleFonts.playfairDisplay(
    fontSize: 54,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 1.2,
    height: 1.0,
  );

  static TextStyle brandTracker = GoogleFonts.montserrat(
    fontSize: 26,
    fontWeight: FontWeight.w600,
    color: AppColors.accentGold,
    letterSpacing: 8.0,
    height: 1.2,
  );

  static TextStyle tagline = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    letterSpacing: 1.1,
  );

  static TextStyle loadingText = GoogleFonts.montserrat(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    letterSpacing: 2.0,
  );

  static TextStyle quranQuote = GoogleFonts.cinzel(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontStyle: FontStyle.normal,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static TextStyle quranRef = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.accentGold,
    letterSpacing: 1.0,
  );

  static TextStyle headlineMedium = GoogleFonts.playfairDisplay(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle bodyMedium = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );

  static TextStyle navLabel = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.navBarInactiveIcon,
  );

  static TextStyle navLabelActive = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.navBarActiveIcon,
  );

  static TextStyle arabicBody = const TextStyle(
    fontFamily: 'AmiriQuran',
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: AppColors.onSurface,
    height: 1.8,
  );

  static TextStyle arabicMushaf = const TextStyle(
    fontFamily: 'AmiriQuran',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 2.0,
  );
}
