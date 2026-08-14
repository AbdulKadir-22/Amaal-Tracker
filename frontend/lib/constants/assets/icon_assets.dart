import 'package:flutter/material.dart';

abstract class IconAssets {
  static const String appIcon = 'assets/icons/app_icon.png';
  static const String appIconForeground = 'assets/icons/app_icon_foreground.png';
  static const String logoSvg = 'assets/icons/logo.svg';
  static const String noBgLogoSvg = 'assets/icons/no_bg_logo.svg';
  static const String googleSvg = 'assets/icons/google.svg';
  static const String maleSvg = 'assets/icons/male.svg';
  static const String femaleSvg = 'assets/icons/female.svg';

  // Navigation Icons
  static const IconData navHomeActive = Icons.home_rounded;
  static const IconData navHomeInactive = Icons.home_outlined;

  static const IconData navNamazActive = Icons.mosque_rounded;
  static const IconData navNamazInactive = Icons.mosque_outlined;

  static const IconData navDuaActive = Icons.menu_book_rounded;
  static const IconData navDuaInactive = Icons.menu_book_outlined;

  static const IconData navProgressActive = Icons.show_chart_rounded;
  static const IconData navProgressInactive = Icons.show_chart_outlined;

  static const IconData navProfileActive = Icons.person_rounded;
  static const IconData navProfileInactive = Icons.person_outline_rounded;
}
