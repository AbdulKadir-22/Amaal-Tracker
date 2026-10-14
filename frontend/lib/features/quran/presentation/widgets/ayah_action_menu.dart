import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/ayah_entity.dart';
import '../../domain/entities/surah_entity.dart';

class AyahActionMenu extends StatelessWidget {
  final AyahEntity ayah;
  final SurahEntity? surah;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onSetAsLastRead;
  final VoidCallback? onShare;

  const AyahActionMenu({
    super.key,
    required this.ayah,
    this.surah,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onSetAsLastRead,
    this.onShare,
  });

  static Future<void> show(
    BuildContext context, {
    required AyahEntity ayah,
    SurahEntity? surah,
    required bool isBookmarked,
    required VoidCallback onToggleBookmark,
    required VoidCallback onSetAsLastRead,
    VoidCallback? onShare,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => AyahActionMenu(
        ayah: ayah,
        surah: surah,
        isBookmarked: isBookmarked,
        onToggleBookmark: onToggleBookmark,
        onSetAsLastRead: onSetAsLastRead,
        onShare: onShare,
      ),
    );
  }

  void _copyArabic(BuildContext context) {
    Clipboard.setData(ClipboardData(text: ayah.textArabic));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied Arabic text to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _copyArabicAndTranslation(BuildContext context) {
    final trans = ayah.translation ?? '';
    final text = '${ayah.textArabic}\n\n$trans\n(${surah?.nameTransliteration ?? "Surah ${ayah.surahId}"}: ${ayah.surahId}:${ayah.ayahNumber})';
    Clipboard.setData(ClipboardData(text: text));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied Arabic & translation to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _share(BuildContext context) {
    Navigator.pop(context);
    if (onShare != null) {
      onShare!();
    } else {
      final trans = ayah.translation ?? '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${ayah.textArabic}\n"$trans"',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final surahName = surah?.nameTransliteration ?? 'Surah ${ayah.surahId}';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.surfaceDivider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                '($surahName: ${ayah.surahId}:${ayah.ayahNumber})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2E633B),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(color: AppColors.surfaceBorder, height: 1),

            // Bookmark
            ListTile(
              leading: Icon(
                isBookmarked ? Icons.bookmark_remove_rounded : Icons.bookmark_add_rounded,
                color: isBookmarked ? Colors.redAccent : AppColors.primaryMedium,
              ),
              title: Text(isBookmarked ? 'Remove Bookmark' : 'Bookmark Ayah'),
              onTap: () {
                Navigator.pop(context);
                onToggleBookmark();
              },
            ),

            // Copy Arabic
            ListTile(
              leading: const Icon(Icons.copy_rounded, color: AppColors.primaryMedium),
              title: const Text('Copy Arabic'),
              onTap: () => _copyArabic(context),
            ),

            // Copy Arabic & Translation
            if (ayah.translation != null && ayah.translation!.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: AppColors.primaryMedium),
                title: const Text('Copy Arabic & Translation'),
                onTap: () => _copyArabicAndTranslation(context),
              ),

            // Share
            ListTile(
              leading: const Icon(Icons.share_outlined, color: AppColors.primaryMedium),
              title: const Text('Share Ayah'),
              onTap: () => _share(context),
            ),

            // Set as last read
            ListTile(
              leading: const Icon(Icons.history_edu_rounded, color: AppColors.primaryMedium),
              title: const Text('Set as Last Read'),
              onTap: () {
                Navigator.pop(context);
                onSetAsLastRead();
              },
            ),
          ],
        ),
      ),
    );
  }
}
