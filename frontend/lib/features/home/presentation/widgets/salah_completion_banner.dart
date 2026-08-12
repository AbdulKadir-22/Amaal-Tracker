import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Banner shown conditionally below the Salah row when all 5 Salah are completed.
/// Styled using designer [RamadanColors] palette.
class SalahCompletionBanner extends StatelessWidget {
  const SalahCompletionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: RamadanColors.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: RamadanColors.goldBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Mosque/lantern icon container
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: RamadanColors.goldLight.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mosque_rounded,
              color: RamadanColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),

          // Message text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'You have completed all your Salah for today.',
                  style: TextStyle(
                    color: RamadanColors.primaryDark,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'May Allah accept it from you.',
                  style: TextStyle(
                    color: RamadanColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Alhamdulillah pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: RamadanColors.primaryLight.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: RamadanColors.primaryLight.withValues(alpha: 0.4),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'Alhamdulillah',
                  style: TextStyle(
                    color: RamadanColors.success,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: 3),
                Text(
                  '💚',
                  style: TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
