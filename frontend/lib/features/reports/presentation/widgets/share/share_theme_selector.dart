import 'package:flutter/material.dart';
import '../../../../../../app/theme/app_colors.dart';
import '../../models/share_card_theme.dart';

class ShareThemeSelector extends StatelessWidget {
  final ShareThemeId selectedThemeId;
  final ValueChanged<ShareThemeId> onThemeSelected;

  const ShareThemeSelector({
    super.key,
    required this.selectedThemeId,
    required this.onThemeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select a Theme',
          style: TextStyle(
            fontFamily: 'Playfair Display',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E3A2B),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ShareCardTheme.allThemes.map((theme) {
            final isSelected = theme.id == selectedThemeId;
            return _buildThumbnailItem(context, theme, isSelected);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildThumbnailItem(
    BuildContext context,
    ShareCardTheme theme,
    bool isSelected,
  ) {
    return Semantics(
      label: '${theme.displayName} theme',
      selected: isSelected,
      button: true,
      child: InkWell(
        onTap: () => onThemeSelected(theme.id),
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 54,
                      height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? AppColors.primaryLight : const Color(0xFFD4DDD7),
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.primaryLight.withValues(alpha: 0.25),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: _buildThumbnailPreview(theme),
                      ),
                    ),
                    if (isSelected)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryLight,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.check,
                              size: 11,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  theme.displayName,
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF1E3A2B) : const Color(0xFF7A8A80),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnailPreview(ShareCardTheme theme) {
    if (theme.backgroundImage != null) {
      return Image.asset(
        theme.backgroundImage!,
        fit: BoxFit.cover,
      );
    }
    if (theme.backgroundGradient != null) {
      return Container(
        decoration: BoxDecoration(
          gradient: theme.backgroundGradient,
        ),
        child: Center(
          child: Icon(
            theme.id == ShareThemeId.sunset
                ? Icons.nights_stay_rounded
                : (theme.id == ShareThemeId.elegant
                    ? Icons.auto_awesome_rounded
                    : Icons.mosque_rounded),
            size: 14,
            color: theme.accentColor.withValues(alpha: 0.6),
          ),
        ),
      );
    }
    return Container(color: theme.panelBackgroundColor);
  }
}
