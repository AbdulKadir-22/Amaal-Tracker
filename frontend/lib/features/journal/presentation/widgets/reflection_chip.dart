import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../utils/journal_theme.dart';

class ReflectionChip extends StatelessWidget {
  final String text;
  final VoidCallback? onDelete;
  final JournalTheme? theme;

  const ReflectionChip({
    super.key,
    required this.text,
    this.onDelete,
    this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = theme?.cardBackground ?? const Color(0xFFFFFFFF);
    final borderColor = theme?.cardBorder ?? const Color(0xFFE5E7EB);
    final textColor = theme?.titleText ?? AppColors.textPrimary;
    final subColor = theme?.subtext ?? AppColors.textSecondary;
    final dotColor = theme?.accent ?? AppColors.primaryMedium;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, size: 6, color: dotColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: textColor,
              ),
            ),
          ),
          if (onDelete != null)
            GestureDetector(
              onTap: onDelete,
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: subColor,
              ),
            ),
        ],
      ),
    );
  }
}
