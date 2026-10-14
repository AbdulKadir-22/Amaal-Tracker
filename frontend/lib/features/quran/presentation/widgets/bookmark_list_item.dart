import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../models/bookmark_item_view.dart';

class BookmarkListItem extends StatelessWidget {
  final BookmarkItemView item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onCopyArabic;
  final VoidCallback? onCopyAll;
  final VoidCallback? onShare;

  const BookmarkListItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    this.onCopyArabic,
    this.onCopyAll,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = item.surahNameTransliteration.isNotEmpty
        ? item.surahNameTransliteration
        : item.surahNameEnglish;
    final title = '$displayName (${item.surahId}:${item.ayahNumber})';
    final metadata = 'Page ${item.page} • Juz ${item.juz}';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFF1F5F9),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Row: Bookmark Icon + Surah Reference + Page/Juz + Action Menu
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.bookmark_rounded,
                    color: Color(0xFF16A34A),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurfaceStrong,
                      ),
                    ),
                  ),
                  Text(
                    metadata,
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(width: 4),
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      size: 20,
                      color: AppColors.onSurfaceMuted,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (val) {
                      switch (val) {
                        case 'copy_arabic':
                          onCopyArabic?.call();
                          break;
                        case 'copy_all':
                          onCopyAll?.call();
                          break;
                        case 'share':
                          onShare?.call();
                          break;
                        case 'delete':
                          onDelete();
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      if (onCopyArabic != null)
                        const PopupMenuItem(
                          value: 'copy_arabic',
                          child: Row(
                            children: [
                              Icon(Icons.copy_rounded, size: 18, color: AppColors.onSurfaceMuted),
                              SizedBox(width: 10),
                              Text('Copy Arabic'),
                            ],
                          ),
                        ),
                      if (onCopyAll != null)
                        const PopupMenuItem(
                          value: 'copy_all',
                          child: Row(
                            children: [
                              Icon(Icons.content_copy_rounded, size: 18, color: AppColors.onSurfaceMuted),
                              SizedBox(width: 10),
                              Text('Copy with Translation'),
                            ],
                          ),
                        ),
                      if (onShare != null)
                        const PopupMenuItem(
                          value: 'share',
                          child: Row(
                            children: [
                              Icon(Icons.share_outlined, size: 18, color: AppColors.onSurfaceMuted),
                              SizedBox(width: 10),
                              Text('Share'),
                            ],
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline_rounded, size: 18, color: Colors.redAccent),
                            SizedBox(width: 10),
                            Text('Delete', style: TextStyle(color: Colors.redAccent)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Arabic snippet (RTL)
              if (item.arabicSnippet.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  item.arabicSnippet,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.arabicBody.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceStrong,
                    height: 1.8,
                  ),
                ),
              ],

              // Translation snippet (LTR)
              if (item.translation.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  item.translation,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.onSurfaceMuted,
                    height: 1.4,
                  ),
                ),
              ],

              // Optional user note
              if (item.note != null && item.note!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.note_outlined, size: 14, color: AppColors.onSurfaceMuted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.note!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
