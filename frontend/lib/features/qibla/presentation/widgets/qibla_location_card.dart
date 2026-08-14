import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Card showing current location status, sensor accuracy, and tap-to-refresh location action.
class QiblaLocationCard extends StatelessWidget {
  final String locationText;
  final String accuracyText;
  final VoidCallback onRefresh;
  final bool isLoadingLocation;

  const QiblaLocationCard({
    super.key,
    required this.locationText,
    required this.accuracyText,
    required this.onRefresh,
    this.isLoadingLocation = false,
  });

  @override
  Widget build(BuildContext context) {
    Color accuracyColor;
    switch (accuracyText.toLowerCase()) {
      case 'high':
        accuracyColor = const Color(0xFF10B981);
        break;
      case 'medium':
        accuracyColor = const Color(0xFFF59E0B);
        break;
      case 'low':
      default:
        accuracyColor = const Color(0xFFEF4444);
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primaryMedium.withAlpha(40),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // ── Location Pin Icon ──
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF34D399).withAlpha(80),
              ),
            ),
            child: const Icon(
              Icons.location_on_rounded,
              color: Color(0xFF10B981),
              size: 22,
            ),
          ),

          const SizedBox(width: AppSpacing.md),

          // ── Location Details ──
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Location',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  locationText,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: isLoadingLocation ? null : onRefresh,
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Tap to refresh',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isLoadingLocation
                              ? AppColors.textMuted
                              : const Color(0xFF10B981),
                        ),
                      ),
                      const SizedBox(width: 4),
                      if (isLoadingLocation)
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF10B981),
                          ),
                        )
                      else
                        const Icon(
                          Icons.refresh_rounded,
                          size: 14,
                          color: Color(0xFF10B981),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Divider ──
          Container(
            height: 40,
            width: 1,
            color: const Color(0xFFE5E8E5),
          ),

          const SizedBox(width: AppSpacing.md),

          // ── Accuracy Status ──
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Accuracy',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    accuracyText,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: accuracyColor,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: accuracyColor.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.my_location_rounded,
                      size: 16,
                      color: accuracyColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
