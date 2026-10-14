import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Card showing the user's latest reading progress or prompt to begin reading.
///
/// Features an empty state variant when no progress exists yet.
class ContinueReadingCard extends StatelessWidget {
  final String title;
  final String surahName;
  final int? ayahNumber;
  final int? page;
  final int juz;
  final String? lastReadTime;
  final double? progressFraction;
  final bool isEmptyState;
  final String buttonLabel;
  final String pageLabel;
  final String juzLabel;
  final String lastReadPrefix;
  final VoidCallback onContinue;

  const ContinueReadingCard({
    super.key,
    required this.title,
    required this.surahName,
    this.ayahNumber,
    this.page,
    required this.juz,
    this.lastReadTime,
    this.progressFraction,
    this.isEmptyState = false,
    required this.buttonLabel,
    required this.pageLabel,
    required this.juzLabel,
    required this.lastReadPrefix,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = (progressFraction ?? 0.0).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.surfaceBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Left: Circular Icon Badge ──
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5EE),
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFCDE7D5),
                width: 1,
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.menu_book_rounded,
                color: Color(0xFF16A34A),
                size: 28,
              ),
            ),
          ),

          const SizedBox(width: 14),

          // ── Middle: Progress Content ──
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceStrong,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  surahName,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF16A34A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  page != null
                      ? '$pageLabel $page • $juzLabel $juz'
                      : '$juzLabel $juz',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: 6),

                // Reading Progress Line
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: isEmptyState ? 0.05 : (progress > 0 ? progress : 0.15),
                    minHeight: 4,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF16A34A),
                    ),
                  ),
                ),

                if (lastReadTime != null && lastReadTime!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    '$lastReadPrefix $lastReadTime',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurfaceMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 12),

          // ── Right: Continue Action Button ──
          Material(
            color: const Color(0xFFEAF5EE),
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: onContinue,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFCDE7D5),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.menu_book_outlined,
                      color: Color(0xFF16A34A),
                      size: 15,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      buttonLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
