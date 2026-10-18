import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/image_assets.dart';

enum ShareThemeId {
  defaultTheme,
  light,
  sunset,
  minimal,
  elegant,
}

class ShareCardTheme {
  final ShareThemeId id;
  final String displayName;
  final bool isDark;
  final Color panelBackgroundColor;
  final Color panelBorderColor;
  final Color primaryTextColor;
  final Color secondaryTextColor;
  final Color quoteTextColor;
  final Color accentColor;
  final Color statValueColor;
  final Color statLabelColor;
  final Color streakCardBackgroundColor;
  final Color streakCardBorderColor;
  final Color footerTextColor;
  final Gradient? backgroundGradient;
  final String? backgroundImage;
  final Widget Function(BuildContext context)? customBackground;

  const ShareCardTheme({
    required this.id,
    required this.displayName,
    required this.isDark,
    required this.panelBackgroundColor,
    required this.panelBorderColor,
    required this.primaryTextColor,
    required this.secondaryTextColor,
    required this.quoteTextColor,
    required this.accentColor,
    required this.statValueColor,
    required this.statLabelColor,
    required this.streakCardBackgroundColor,
    required this.streakCardBorderColor,
    required this.footerTextColor,
    this.backgroundGradient,
    this.backgroundImage,
    this.customBackground,
  });

  static const defaultTheme = ShareCardTheme(
    id: ShareThemeId.defaultTheme,
    displayName: 'Default',
    isDark: true,
    backgroundImage: ImageAssets.mainBg,
    panelBackgroundColor: Colors.white,
    panelBorderColor: Color(0xFFE6E8E6),
    primaryTextColor: Colors.white,
    secondaryTextColor: Color(0xFFD0DDD5),
    quoteTextColor: Color(0xFFE2EBE5),
    accentColor: Color(0xFFD4AF37), // Gold
    statValueColor: AppColors.primaryDark,
    statLabelColor: Color(0xFF71827A),
    streakCardBackgroundColor: Color(0xFFFBFBFB),
    streakCardBorderColor: Color(0xFFEFEFEF),
    footerTextColor: Color(0xFF333333),
  );

  static const light = ShareCardTheme(
    id: ShareThemeId.light,
    displayName: 'Light',
    isDark: false,
    backgroundGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFF9F6F0), Color(0xFFEDE7DC)],
    ),
    panelBackgroundColor: Colors.white,
    panelBorderColor: Color(0xFFE4DDD0),
    primaryTextColor: Color(0xFF23382B),
    secondaryTextColor: Color(0xFF6B726E),
    quoteTextColor: Color(0xFF556059),
    accentColor: Color(0xFFC59E38),
    statValueColor: Color(0xFF1E3A2B),
    statLabelColor: Color(0xFF7A837E),
    streakCardBackgroundColor: Color(0xFFFCFBF8),
    streakCardBorderColor: Color(0xFFEBE6DC),
    footerTextColor: Color(0xFF4A5550),
  );

  static const sunset = ShareCardTheme(
    id: ShareThemeId.sunset,
    displayName: 'Sunset',
    isDark: true,
    backgroundGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF2C1B4D), Color(0xFF863E5B), Color(0xFFE27D60)],
    ),
    panelBackgroundColor: Color(0xFF1F1230),
    panelBorderColor: Color(0xFF5A3158),
    primaryTextColor: Colors.white,
    secondaryTextColor: Color(0xFFFFD4C4),
    quoteTextColor: Color(0xFFFFE0D4),
    accentColor: Color(0xFFFFB067),
    statValueColor: Color(0xFFFFD494),
    statLabelColor: Color(0xFFD1A9B8),
    streakCardBackgroundColor: Color(0xFF2A193F),
    streakCardBorderColor: Color(0xFF4C2A58),
    footerTextColor: Color(0xFFFFEAD8),
  );

  static const minimal = ShareCardTheme(
    id: ShareThemeId.minimal,
    displayName: 'Minimal',
    isDark: false,
    backgroundGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFF3F7F4), Color(0xFFE5EDE7)],
    ),
    panelBackgroundColor: Colors.white,
    panelBorderColor: Color(0xFFD6E2D9),
    primaryTextColor: Color(0xFF1E382B),
    secondaryTextColor: Color(0xFF5A7063),
    quoteTextColor: Color(0xFF3B5244),
    accentColor: Color(0xFF2E7D5B),
    statValueColor: Color(0xFF1E382B),
    statLabelColor: Color(0xFF6A8274),
    streakCardBackgroundColor: Color(0xFFF7FAF8),
    streakCardBorderColor: Color(0xFFDDE6E0),
    footerTextColor: Color(0xFF3B5244),
  );

  static const elegant = ShareCardTheme(
    id: ShareThemeId.elegant,
    displayName: 'Elegant',
    isDark: true,
    backgroundGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF0F1E17), Color(0xFF152A20), Color(0xFF0A140F)],
    ),
    panelBackgroundColor: Color(0xFF16281F),
    panelBorderColor: Color(0xFF2D4E3E),
    primaryTextColor: Color(0xFFF7F3E8),
    secondaryTextColor: Color(0xFFBFD4C8),
    quoteTextColor: Color(0xFFDFECE5),
    accentColor: Color(0xFFE5C158),
    statValueColor: Color(0xFFE5C158),
    statLabelColor: Color(0xFFA5B8AD),
    streakCardBackgroundColor: Color(0xFF1A3025),
    streakCardBorderColor: Color(0xFF2B4C3C),
    footerTextColor: Color(0xFFDFECE5),
  );

  static List<ShareCardTheme> get allThemes => [
    defaultTheme,
    light,
    sunset,
    minimal,
    elegant,
  ];

  static ShareCardTheme fromId(ShareThemeId id) {
    return allThemes.firstWhere(
      (theme) => theme.id == id,
      orElse: () => defaultTheme,
    );
  }
}
