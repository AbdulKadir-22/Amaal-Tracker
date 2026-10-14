import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Three-dropdown selector card from the design: Surah, Page, Juz.
/// Presentational only: plain data plus callbacks.
class QuranReaderSelectorBar extends StatelessWidget {
  final String surahName;
  final int pageNumber;
  final int juzNumber;
  final VoidCallback onTapSurah;
  final VoidCallback onTapPage;
  final VoidCallback onTapJuz;

  const QuranReaderSelectorBar({
    super.key,
    required this.surahName,
    required this.pageNumber,
    required this.juzNumber,
    required this.onTapSurah,
    required this.onTapPage,
    required this.onTapJuz,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.surfaceBorder, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Surah Dropdown
            Expanded(
              flex: 4,
              child: _DropdownItem(
                icon: Icons.menu_book_rounded,
                label: 'Surah',
                value: surahName,
                onTap: onTapSurah,
              ),
            ),
            const VerticalDivider(
              color: AppColors.surfaceDivider,
              thickness: 1,
              width: 16,
              indent: 4,
              endIndent: 4,
            ),

            // Page Dropdown
            Expanded(
              flex: 3,
              child: _DropdownItem(
                icon: Icons.auto_stories_outlined,
                label: 'Page',
                value: '$pageNumber',
                onTap: onTapPage,
              ),
            ),
            const VerticalDivider(
              color: AppColors.surfaceDivider,
              thickness: 1,
              width: 16,
              indent: 4,
              endIndent: 4,
            ),

            // Juz Dropdown
            Expanded(
              flex: 3,
              child: _DropdownItem(
                icon: Icons.bookmark_outline_rounded,
                label: 'Juz',
                value: '$juzNumber',
                onTap: onTapJuz,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DropdownItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: AppColors.primaryMedium,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurfaceMuted,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurfaceStrong,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: AppColors.onSurfaceMuted,
            ),
          ],
        ),
      ),
    );
  }
}
