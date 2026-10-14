import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// The bottom navigation controls bar for the Quran Reader:
/// Previous, Settings, Next.
/// Presentational only: plain data plus callbacks.
class QuranReaderControls extends StatelessWidget {
  final bool isPreviousEnabled;
  final bool isNextEnabled;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onSettings;

  const QuranReaderControls({
    super.key,
    required this.isPreviousEnabled,
    required this.isNextEnabled,
    required this.onPrevious,
    required this.onNext,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: AppColors.surfaceBorder, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Previous button
          _ControlButton(
            icon: Icons.chevron_left_rounded,
            label: 'Previous',
            isEnabled: isPreviousEnabled,
            onTap: isPreviousEnabled ? onPrevious : null,
          ),

          // Settings button
          _ControlButton(
            icon: Icons.settings_outlined,
            label: 'Settings',
            isEnabled: true,
            onTap: onSettings,
          ),

          // Next button
          _ControlButton(
            icon: Icons.chevron_right_rounded,
            label: 'Next',
            isEnabled: isNextEnabled,
            onTap: isNextEnabled ? onNext : null,
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isEnabled;
  final VoidCallback? onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isEnabled ? AppColors.onSurfaceStrong : AppColors.onSurfaceMuted.withValues(alpha: 0.4);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: color,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
