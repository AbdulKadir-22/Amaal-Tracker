import 'package:flutter/material.dart';

class NaflIconHelper {
  const NaflIconHelper._();

  static IconData getIcon(String key) {
    switch (key.toLowerCase()) {
      case 'tahajjud':
        return Icons.nightlight_round;
      case 'duha':
        return Icons.wb_sunny_rounded;
      case 'tahiyyat_al_masjid':
        return Icons.mosque_rounded;
      case 'istikhara':
        return Icons.menu_book_rounded;
      case 'tawbah':
        return Icons.menu_book_outlined;
      case 'hajat':
        return Icons.favorite_border_rounded;
      case 'qiyam_al_layl':
        return Icons.nightlight_round;
      case 'tasbih':
        return Icons.star_outline_rounded;
      case 'istisqa':
        return Icons.eco_outlined;
      case 'kusuf':
        return Icons.brightness_medium_rounded;
      case 'khusuf':
        return Icons.brightness_2_rounded;
      default:
        return Icons.spa_outlined;
    }
  }

  static Color getIconColor(String key) {
    switch (key.toLowerCase()) {
      case 'duha':
        return const Color(0xFFD97706);
      case 'tahajjud':
      case 'qiyam_al_layl':
      case 'khusuf':
        return const Color(0xFF0E6343);
      case 'tahiyyat_al_masjid':
      case 'kusuf':
        return const Color(0xFF059669);
      case 'hajat':
      case 'istisqa':
        return const Color(0xFF10B981);
      case 'istikhara':
      case 'tawbah':
      case 'tasbih':
      default:
        return const Color(0xFF16A34A);
    }
  }

  static Color getIconBgColor(String key) {
    switch (key.toLowerCase()) {
      case 'duha':
        return const Color(0xFFFFFBEB);
      case 'tahajjud':
      case 'qiyam_al_layl':
      case 'khusuf':
      case 'tahiyyat_al_masjid':
      case 'kusuf':
      case 'istisqa':
      case 'hajat':
      case 'istikhara':
      case 'tawbah':
      case 'tasbih':
      default:
        return const Color(0xFFECFDF5);
    }
  }
}
