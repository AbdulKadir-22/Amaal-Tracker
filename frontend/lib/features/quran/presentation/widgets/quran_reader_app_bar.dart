import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Top bar for the Quran Reader: back button, title, subtitle, bookmark icon,
/// and "⋮" menu. Presentational only (plain data and callbacks).
class QuranReaderAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final bool isBookmarked;
  final VoidCallback onBack;
  final VoidCallback onToggleBookmark;
  final VoidCallback onSwitchViewMode;
  final VoidCallback onCopyPosition;
  final VoidCallback onShare;

  const QuranReaderAppBar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isBookmarked,
    required this.onBack,
    required this.onToggleBookmark,
    required this.onSwitchViewMode,
    required this.onCopyPosition,
    required this.onShare,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64.0);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: Colors.transparent,
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Back button
            InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.9),
                  border: Border.all(
                    color: AppColors.surfaceBorder,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.onSurfaceStrong,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Title and Subtitle
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurfaceStrong,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurfaceMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Bookmark icon button
            IconButton(
              icon: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: isBookmarked
                    ? AppColors.primaryMedium
                    : AppColors.onSurfaceMuted,
                size: 24,
              ),
              onPressed: onToggleBookmark,
              tooltip: 'Bookmark',
            ),

            // Overflow menu button
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert_rounded,
                color: AppColors.onSurfaceStrong,
                size: 22,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 4,
              onSelected: (value) {
                switch (value) {
                  case 'switch_mode':
                    onSwitchViewMode();
                    break;
                  case 'copy_position':
                    onCopyPosition();
                    break;
                  case 'share':
                    onShare();
                    break;
                }
              },
              itemBuilder: (context) {
                return [
                  /*
                  // MUSHAF-DISABLED: Hide switch view mode popup menu item
                  const PopupMenuItem(
                    value: 'switch_mode',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.swap_horiz_rounded, size: 20, color: AppColors.primaryMedium),
                        SizedBox(width: 10),
                        Flexible(child: Text('Switch view mode', style: TextStyle(fontSize: 13))),
                      ],
                    ),
                  ),
                  */
                  const PopupMenuItem(
                    value: 'copy_position',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.copy_rounded, size: 18, color: AppColors.primaryMedium),
                        SizedBox(width: 10),
                        Flexible(child: Text('Copy position', style: TextStyle(fontSize: 13))),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'share',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.share_outlined, size: 18, color: AppColors.primaryMedium),
                        SizedBox(width: 10),
                        Flexible(child: Text('Share', style: TextStyle(fontSize: 13))),
                      ],
                    ),
                  ),
                ];
              },
            ),
          ],
        ),
      ),
    );
  }
}
