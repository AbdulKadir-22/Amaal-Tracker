import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

class HabitHeader extends StatelessWidget {
  final String title;
  final bool isEditMode;
  final bool isArchived;
  final VoidCallback onBack;
  final VoidCallback? onToggleArchive;
  final VoidCallback? onDelete;

  const HabitHeader({
    super.key,
    required this.title,
    this.isEditMode = false,
    this.isArchived = false,
    required this.onBack,
    this.onToggleArchive,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12.0,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: 20,
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (isEditMode)
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_horiz_rounded,
                color: AppColors.textPrimary,
                size: 24,
              ),
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onSelected: (value) {
                if (value == 'archive') {
                  onToggleArchive?.call();
                } else if (value == 'delete') {
                  onDelete?.call();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'archive',
                  child: Row(
                    children: [
                      Icon(
                        isArchived
                            ? Icons.unarchive_outlined
                            : Icons.archive_outlined,
                        size: 18,
                        color: AppColors.habitPrimary,
                      ),
                      const SizedBox(width: AppSpacing.sm + 2),
                      Text(
                        isArchived ? 'Unarchive' : 'Archive',
                        style: GoogleFonts.inter(fontSize: 13.5),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: AppSpacing.sm + 2),
                      Text(
                        'Delete',
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            const SizedBox(width: 48), // Balance back button spacing
        ],
      ),
    );
  }
}
