import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

class HabitQuickActionsRow extends StatelessWidget {
  final bool isArchived;
  final VoidCallback onEdit;
  final VoidCallback onHistory;
  final VoidCallback onToggleArchive;

  const HabitQuickActionsRow({
    super.key,
    required this.isArchived,
    required this.onEdit,
    required this.onHistory,
    required this.onToggleArchive,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // 1. Edit
        Expanded(
          child: _ActionCard(
            icon: Icons.edit_outlined,
            iconColor: AppColors.habitPrimary,
            label: 'Edit',
            onTap: onEdit,
          ),
        ),

        const SizedBox(width: AppSpacing.sm + 2),

        // 2. History
        Expanded(
          child: _ActionCard(
            icon: Icons.history_rounded,
            iconColor: const Color(0xFF0288D1), // Blue
            label: 'History',
            onTap: onHistory,
          ),
        ),

        const SizedBox(width: AppSpacing.sm + 2),

        // 3. Archive / Unarchive
        Expanded(
          child: _ActionCard(
            icon: isArchived
                ? Icons.unarchive_outlined
                : Icons.archive_outlined,
            iconColor: isArchived ? AppColors.warning : AppColors.error,
            label: isArchived ? 'Unarchive' : 'Archive',
            onTap: onToggleArchive,
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RamadanColors.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
