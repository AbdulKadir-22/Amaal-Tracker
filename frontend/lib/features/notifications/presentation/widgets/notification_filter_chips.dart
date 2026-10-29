import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/enums/notification_category.dart';

class NotificationFilterChips extends StatelessWidget {
  final NotificationCategory? selectedCategory;
  final ValueChanged<NotificationCategory?> onCategorySelected;

  const NotificationFilterChips({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildChip(
            label: 'All',
            icon: null,
            isSelected: selectedCategory == null,
            onTap: () => onCategorySelected(null),
          ),
          const SizedBox(width: 8),
          _buildChip(
            label: 'Reminders',
            icon: Icons.access_time_rounded,
            isSelected: selectedCategory == NotificationCategory.reminder,
            onTap: () => onCategorySelected(NotificationCategory.reminder),
          ),
          const SizedBox(width: 8),
          _buildChip(
            label: 'Announcements',
            icon: Icons.campaign_outlined,
            isSelected: selectedCategory == NotificationCategory.announcement,
            onTap: () => onCategorySelected(NotificationCategory.announcement),
          ),
          const SizedBox(width: 8),
          _buildChip(
            label: 'Updates',
            icon: Icons.settings_outlined,
            isSelected: selectedCategory == NotificationCategory.update,
            onTap: () => onCategorySelected(NotificationCategory.update),
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    IconData? icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryDark
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryDark
                : const Color(0xFFE2E8F0),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: isSelected ? Colors.white : const Color(0xFF475569),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : const Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
