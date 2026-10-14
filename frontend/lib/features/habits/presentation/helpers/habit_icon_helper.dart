import 'package:flutter/material.dart';
import '../widgets/habit_icon_color_picker.dart';

/// Helper utility to safely map habit icon code points or fallback to default
/// constant icons.
///
/// Using constant icon instances allows Flutter's icon font tree-shaking
/// to optimize release builds without build errors.
class HabitIconHelper {
  const HabitIconHelper._();

  static const List<IconData> insightIcons = [
    Icons.emoji_events_rounded,
    Icons.local_fire_department_rounded,
    Icons.insights_rounded,
    Icons.calendar_today_rounded,
    Icons.check_circle_outline_rounded,
    Icons.military_tech_rounded,
  ];

  /// Returns the matching [IconData] for a codePoint, or a fallback icon.
  static IconData getIcon(int codePoint, {IconData fallback = Icons.menu_book_rounded}) {
    for (final icon in HabitIconColorPicker.presetIcons) {
      if (icon.codePoint == codePoint) return icon;
    }
    for (final icon in insightIcons) {
      if (icon.codePoint == codePoint) return icon;
    }
    return fallback;
  }
}
