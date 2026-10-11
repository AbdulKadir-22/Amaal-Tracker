import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

class HabitIconColorPicker extends StatelessWidget {
  final int selectedIconCodePoint;
  final int selectedColorValue;
  final ValueChanged<int> onIconSelected;
  final ValueChanged<int> onColorSelected;

  const HabitIconColorPicker({
    super.key,
    required this.selectedIconCodePoint,
    required this.selectedColorValue,
    required this.onIconSelected,
    required this.onColorSelected,
  });

  static const List<IconData> presetIcons = [
    Icons.menu_book_rounded,
    Icons.mosque_rounded,
    Icons.trip_origin_rounded,
    Icons.fitness_center_rounded,
    Icons.auto_stories_rounded,
    Icons.description_rounded,
    Icons.favorite_rounded,
    Icons.water_drop_rounded,
    Icons.star_rounded,
    Icons.nightlight_round,
  ];

  static const List<int> presetColors = [
    0xFF0E6343, // Deep Emerald
    0xFF2E9B45, // Leaf Green
    0xFFE5C158, // Gold
    0xFFE65100, // Warm Amber/Orange
    0xFF7C3FB5, // Purple
    0xFF0288D1, // Blue
    0xFFD81B60, // Rose
  ];

  @override
  Widget build(BuildContext context) {
    final currentColor = Color(selectedColorValue);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Preset Icons Row ──
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: presetIcons.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSpacing.sm + 2),
            itemBuilder: (context, index) {
              final icon = presetIcons[index];
              final isSelected = icon.codePoint == selectedIconCodePoint;

              return GestureDetector(
                onTap: () => onIconSelected(icon.codePoint),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? currentColor.withValues(alpha: 0.14)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? currentColor : RamadanColors.border,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      size: 22,
                      color: isSelected
                          ? currentColor
                          : AppColors.onSurfaceMuted,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: AppSpacing.md - 2),

        // ── Preset Colors Row ──
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: presetColors.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSpacing.sm + 4),
            itemBuilder: (context, index) {
              final colorVal = presetColors[index];
              final isSelected = colorVal == selectedColorValue;
              final color = Color(colorVal);

              return GestureDetector(
                onTap: () => onColorSelected(colorVal),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: [
                      if (isSelected)
                        BoxShadow(
                          color: color.withValues(alpha: 0.45),
                          blurRadius: 6,
                          spreadRadius: 1.5,
                        ),
                    ],
                  ),
                  child: isSelected
                      ? const Center(
                          child: Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
