import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/image_assets.dart';

enum ShareThemeId {
  emerald,
  sunset,
  classicGreen,
  midnight,
  // Backward compatibility alias for default
  defaultTheme,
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

  /// Card 01 - Emerald & Gold foliage arch
  static const emerald = ShareCardTheme(
    id: ShareThemeId.emerald,
    displayName: 'Emerald',
    isDark: true,
    backgroundImage: ImageAssets.card01,
    panelBackgroundColor: Color(0xFFF9F7EE),
    panelBorderColor: Color(0xFFE2DDCB),
    primaryTextColor: Colors.white,
    secondaryTextColor: Color(0xFFD4E5DB),
    quoteTextColor: Color(0xFFE5EDE8),
    accentColor: Color(0xFFD4AF37), // Warm Gold
    statValueColor: AppColors.primaryDark,
    statLabelColor: Color(0xFF5D7065),
    streakCardBackgroundColor: Color(0xFFF2EFE4),
    streakCardBorderColor: Color(0xFFDFDAC8),
    footerTextColor: Color(0xFF425247),
  );

  /// Card 02 - Sunset Rose floral arch
  static const sunset = ShareCardTheme(
    id: ShareThemeId.sunset,
    displayName: 'Sunset',
    isDark: true,
    backgroundImage: ImageAssets.card02,
    panelBackgroundColor: Color(0xFFFDF7F4),
    panelBorderColor: Color(0xFFEAD6D0),
    primaryTextColor: Colors.white,
    secondaryTextColor: Color(0xFFFFDDD6),
    quoteTextColor: Color(0xFFFFECE7),
    accentColor: Color(0xFFD97D64), // Rose Gold
    statValueColor: Color(0xFF2E1840),
    statLabelColor: Color(0xFF7A5868),
    streakCardBackgroundColor: Color(0xFFF6ECE8),
    streakCardBorderColor: Color(0xFFE3D0CA),
    footerTextColor: Color(0xFF5A394B),
  );

  /// Card 03 - Classic Islamic forest green dome
  static const classicGreen = ShareCardTheme(
    id: ShareThemeId.classicGreen,
    displayName: 'Classic',
    isDark: true,
    backgroundImage: ImageAssets.card03,
    panelBackgroundColor: Color(0xFFFAF7EE),
    panelBorderColor: Color(0xFFE3DDCC),
    primaryTextColor: Colors.white,
    secondaryTextColor: Color(0xFFD4E3D8),
    quoteTextColor: Color(0xFFE4EDE7),
    accentColor: Color(0xFFC59E38), // Islamic Gold
    statValueColor: Color(0xFF0F3824),
    statLabelColor: Color(0xFF5F7366),
    streakCardBackgroundColor: Color(0xFFF3EFE3),
    streakCardBorderColor: Color(0xFFDFD9C7),
    footerTextColor: Color(0xFF3F5447),
  );

  /// Card 04 - Midnight Blue / Royal Navy geometric arch
  static const midnight = ShareCardTheme(
    id: ShareThemeId.midnight,
    displayName: 'Midnight',
    isDark: true,
    backgroundImage: ImageAssets.card04,
    panelBackgroundColor: Color(0xFFF7F8FC),
    panelBorderColor: Color(0xFFD9DEEB),
    primaryTextColor: Colors.white,
    secondaryTextColor: Color(0xFFD8E1F5),
    quoteTextColor: Color(0xFFE8EEFC),
    accentColor: Color(0xFFD4AF37), // Warm Gold
    statValueColor: Color(0xFF1E2C52),
    statLabelColor: Color(0xFF5E6D91),
    streakCardBackgroundColor: Color(0xFFEEF2FA),
    streakCardBorderColor: Color(0xFFD3DCED),
    footerTextColor: Color(0xFF425073),
  );

  // defaultTheme points to emerald for backward compatibility
  static const defaultTheme = emerald;

  static List<ShareCardTheme> get allThemes => [
    emerald,
    sunset,
    classicGreen,
    midnight,
  ];

  static ShareCardTheme fromId(ShareThemeId id) {
    switch (id) {
      case ShareThemeId.emerald:
      case ShareThemeId.defaultTheme:
        return emerald;
      case ShareThemeId.sunset:
        return sunset;
      case ShareThemeId.classicGreen:
        return classicGreen;
      case ShareThemeId.midnight:
        return midnight;
    }
  }
}
