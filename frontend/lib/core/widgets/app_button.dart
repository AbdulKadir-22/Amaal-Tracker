import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

enum AppButtonVariant { primary, secondary, text }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isIconLeading;
  final AppButtonVariant variant;
  final bool isFullWidth;
  final double height;
  final bool isLoading;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.isIconLeading = false,
    this.variant = AppButtonVariant.primary,
    this.isFullWidth = true,
    this.height = 54.0,
    this.isLoading = false,
  });

  const AppButton.primary({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.isIconLeading = false,
    this.isFullWidth = true,
    this.height = 54.0,
    this.isLoading = false,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.isIconLeading = false,
    this.isFullWidth = true,
    this.height = 54.0,
    this.isLoading = false,
  }) : variant = AppButtonVariant.secondary;

  @override
  Widget build(BuildContext context) {
    final bool isPrimary = variant == AppButtonVariant.primary;

    final Color backgroundColor = isPrimary
        ? const Color(0xFFF6BC5B)
        : const Color(0x3302291B);

    final Color foregroundColor = isPrimary
        ? AppColors.primaryDark
        : AppColors.textGold;

    final BorderSide borderSide = isPrimary
        ? BorderSide.none
        : const BorderSide(color: Color(0x99E5C158), width: 1.2);

    Widget content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
            ),
          ),
          const SizedBox(width: 12),
        ],
        if (icon != null && !isLoading && isIconLeading) ...[
          Icon(
            icon,
            size: 20,
            color: foregroundColor,
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        if (icon != null && !isLoading && !isIconLeading) ...[
          const SizedBox(width: 8),
          Icon(
            icon,
            size: 20,
            color: foregroundColor,
          ),
        ],
      ],
    );

    final Widget buttonWidget = SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: isPrimary ? 3 : 0,
          shadowColor: isPrimary ? AppColors.accentGold.withValues(alpha: 0.3) : Colors.transparent,
          side: borderSide,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
        ),
        child: content,
      ),
    );

    return buttonWidget;
  }
}
