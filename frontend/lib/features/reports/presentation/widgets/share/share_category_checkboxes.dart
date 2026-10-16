import 'package:flutter/material.dart';
import '../../../../../../app/theme/app_colors.dart';
import '../../../domain/models/share_options.dart';

class ShareCategoryCheckboxes extends StatelessWidget {
  final ShareOptions options;
  final ValueChanged<ShareOptions> onChanged;

  const ShareCategoryCheckboxes({
    super.key,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose What to Share',
          style: TextStyle(
            fontFamily: 'Playfair Display',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E3A2B),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildItem(
              label: 'Salah',
              icon: Icons.mosque_outlined,
              isSelected: options.includeSalah,
              onTap: () => onChanged(options.copyWith(includeSalah: !options.includeSalah)),
            ),
            _buildItem(
              label: 'Quran',
              icon: Icons.menu_book_rounded,
              isSelected: options.includeQuran,
              onTap: () => onChanged(options.copyWith(includeQuran: !options.includeQuran)),
            ),
            _buildItem(
              label: 'Dhikr',
              icon: Icons.flare_rounded,
              isSelected: options.includeDhikr,
              onTap: () => onChanged(options.copyWith(includeDhikr: !options.includeDhikr)),
            ),
            _buildItem(
              label: 'Habits',
              icon: Icons.bar_chart_rounded,
              isSelected: options.includeHabits,
              onTap: () => onChanged(options.copyWith(includeHabits: !options.includeHabits)),
            ),
            _buildItem(
              label: 'Streak',
              icon: Icons.local_fire_department_rounded,
              iconColor: const Color(0xFFE76F51),
              isSelected: options.includeStreak,
              onTap: () => onChanged(options.copyWith(includeStreak: !options.includeStreak)),
            ),
            _buildItem(
              label: 'Badges',
              icon: Icons.emoji_events_rounded,
              iconColor: const Color(0xFFD4AF37),
              isSelected: options.includeAchievements,
              onTap: () => onChanged(
                options.copyWith(includeAchievements: !options.includeAchievements),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildItem({
    required String label,
    required IconData icon,
    Color? iconColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Semantics(
      label: '$label checkbox',
      checked: isSelected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Checkbox square
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryLight : Colors.transparent,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: isSelected ? AppColors.primaryLight : const Color(0xFFC4CEC7),
                      width: 1.5,
                    ),
                  ),
                  child: isSelected
                      ? const Center(
                          child: Icon(
                            Icons.check,
                            size: 13,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 6),
                // Icon
                Icon(
                  icon,
                  size: 22,
                  color: isSelected
                      ? (iconColor ?? AppColors.primaryLight)
                      : const Color(0xFF9AA8A0),
                ),
                const SizedBox(height: 4),
                // Label
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF1E3A2B) : const Color(0xFF8A9A90),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
