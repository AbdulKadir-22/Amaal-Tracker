import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/quran_reader_provider.dart';

class ReaderSettingsSheet extends StatefulWidget {
  final ReaderSettings settings;
  final ValueChanged<ReaderViewMode> onViewModeChanged;
  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<bool> onShowTranslationChanged;
  final VoidCallback onReset;

  const ReaderSettingsSheet({
    super.key,
    required this.settings,
    required this.onViewModeChanged,
    required this.onFontSizeChanged,
    required this.onShowTranslationChanged,
    required this.onReset,
  });

  static Future<void> show(
    BuildContext context, {
    required ReaderSettings settings,
    required ValueChanged<ReaderViewMode> onViewModeChanged,
    required ValueChanged<double> onFontSizeChanged,
    required ValueChanged<bool> onShowTranslationChanged,
    required VoidCallback onReset,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReaderSettingsSheet(
        settings: settings,
        onViewModeChanged: onViewModeChanged,
        onFontSizeChanged: onFontSizeChanged,
        onShowTranslationChanged: onShowTranslationChanged,
        onReset: onReset,
      ),
    );
  }

  @override
  State<ReaderSettingsSheet> createState() => _ReaderSettingsSheetState();
}

class _ReaderSettingsSheetState extends State<ReaderSettingsSheet> {
  // MUSHAF-DISABLED: _viewMode unused while mode selector is disabled
  // late ReaderViewMode _viewMode;
  late double _fontSize;
  late bool _showTranslation;

  @override
  void initState() {
    super.initState();
    // _viewMode = widget.settings.viewMode;
    _fontSize = widget.settings.arabicFontSize;
    _showTranslation = widget.settings.showTranslation;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            // Handle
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

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Reading Settings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceStrong,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    widget.onReset();
                    setState(() {
                      // MUSHAF-DISABLED: _viewMode reset commented out
                      // _viewMode = ReaderViewMode.ayahList;
                      _fontSize = 26.0;
                      _showTranslation = true;
                    });
                  },
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      color: AppColors.primaryMedium,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 1. Reading View Mode Selector
            // MUSHAF-DISABLED: View mode selector hidden while Mushaf view is disabled
            /*
            const Text(
              'Reading Mode',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurfaceMuted,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _ModeOptionCard(
                    title: 'Ayah List',
                    subtitle: 'Scrollable cards',
                    icon: Icons.format_list_bulleted_rounded,
                    isSelected: _viewMode == ReaderViewMode.ayahList,
                    onTap: () {
                      setState(() => _viewMode = ReaderViewMode.ayahList);
                      widget.onViewModeChanged(ReaderViewMode.ayahList);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ModeOptionCard(
                    title: 'Mushaf View',
                    subtitle: 'Framed page',
                    icon: Icons.auto_stories_rounded,
                    isSelected: _viewMode == ReaderViewMode.mushafPage,
                    onTap: () {
                      setState(() => _viewMode = ReaderViewMode.mushafPage);
                      widget.onViewModeChanged(ReaderViewMode.mushafPage);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            */

            // 2. Arabic Font Size Slider + Live Preview Line
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Arabic Font Size',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
                Text(
                  '${_fontSize.round()} pt',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryMedium,
                  ),
                ),
              ],
            ),
            Slider(
              value: _fontSize,
              min: 20.0,
              max: 44.0,
              divisions: 12,
              activeColor: AppColors.primaryMedium,
              inactiveColor: AppColors.surfaceBorder,
              onChanged: (val) {
                setState(() => _fontSize = val);
                widget.onFontSizeChanged(val);
              },
            ),

            // Live preview box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF9F4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.surfaceBorder, width: 1),
              ),
              alignment: Alignment.center,
              child: Text(
                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: _fontSize,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurfaceStrong,
                  height: 1.8,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Show Translation Toggle
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Show Translation',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
              subtitle: const Text(
                // MUSHAF-DISABLED: Since Mushaf view is disabled, translation is always for Ayah List
                'Display translation beneath Arabic text',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurfaceMuted,
                ),
              ),
              value: _showTranslation,
              activeTrackColor: AppColors.primaryMedium,
              onChanged: (val) {
                setState(() => _showTranslation = val);
                widget.onShowTranslationChanged(val);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
  }
}

// MUSHAF-DISABLED: _ModeOptionCard commented out while Mushaf mode selector is disabled
/*
class _ModeOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8F2EC) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primaryMedium : AppColors.surfaceBorder,
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppColors.primaryMedium : AppColors.onSurfaceMuted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? AppColors.primaryMedium : AppColors.onSurfaceStrong,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? AppColors.primaryMedium.withValues(alpha: 0.8) : AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
*/
