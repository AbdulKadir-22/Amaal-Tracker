import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// 2x3 Grid of Quran Quick Action tiles matching the design.
///
/// Provides access to:
/// 1. Read Qur'an
/// 2. Juz
/// 3. Reading Goal
/// 4. Surahs
/// 5. Bookmarks
/// 6. Last Read
class QuranQuickActions extends StatelessWidget {
  final VoidCallback onReadQuranTap;
  final VoidCallback onJuzTap;
  final VoidCallback onReadingGoalsTap;
  final VoidCallback onSurahsTap;
  final VoidCallback onBookmarksTap;
  final VoidCallback onLastReadTap;

  final String readQuranTitle;
  final String readQuranSubtitle;
  final String juzTitle;
  final String juzSubtitle;
  final String readingGoalTitle;
  final String readingGoalSubtitle;
  final String surahsTitle;
  final String surahsSubtitle;
  final String bookmarksTitle;
  final String bookmarksSubtitle;
  final String lastReadTitle;
  final String lastReadSubtitle;

  const QuranQuickActions({
    super.key,
    required this.onReadQuranTap,
    required this.onJuzTap,
    required this.onReadingGoalsTap,
    required this.onSurahsTap,
    required this.onBookmarksTap,
    required this.onLastReadTap,
    required this.readQuranTitle,
    required this.readQuranSubtitle,
    required this.juzTitle,
    required this.juzSubtitle,
    required this.readingGoalTitle,
    required this.readingGoalSubtitle,
    required this.surahsTitle,
    required this.surahsSubtitle,
    required this.bookmarksTitle,
    required this.bookmarksSubtitle,
    required this.lastReadTitle,
    required this.lastReadSubtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Row 1 ──
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.menu_book_rounded,
                title: readQuranTitle,
                subtitle: readQuranSubtitle,
                onTap: onReadQuranTap,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.layers_outlined,
                title: juzTitle,
                subtitle: juzSubtitle,
                onTap: onJuzTap,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.track_changes_rounded,
                title: readingGoalTitle,
                subtitle: readingGoalSubtitle,
                isHighlighted: true,
                onTap: onReadingGoalsTap,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // ── Row 2 ──
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.format_list_bulleted_rounded,
                title: surahsTitle,
                subtitle: surahsSubtitle,
                onTap: onSurahsTap,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.bookmark_rounded,
                title: bookmarksTitle,
                subtitle: bookmarksSubtitle,
                onTap: onBookmarksTap,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.history_rounded,
                title: lastReadTitle,
                subtitle: lastReadSubtitle,
                onTap: onLastReadTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isHighlighted;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isHighlighted
                  ? const Color(0xFF86EFAC)
                  : AppColors.surfaceBorder,
              width: isHighlighted ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: Color(0xFF16A34A),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF94A3B8),
                    size: 16,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w400,
                  color: AppColors.onSurfaceMuted,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
