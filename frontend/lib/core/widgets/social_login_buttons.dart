import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../app/theme/app_colors.dart';
import '../../constants/assets/icon_assets.dart';

enum SocialButtonVariant { outlineDark, filledLight }

class SocialLoginButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool isLoading;
  final SocialButtonVariant variant;

  const SocialLoginButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.variant = SocialButtonVariant.outlineDark,
  });

  factory SocialLoginButton.google({
    Key? key,
    required String title,
    required VoidCallback? onPressed,
    bool isLoading = false,
    SocialButtonVariant variant = SocialButtonVariant.outlineDark,
  }) {
    return SocialLoginButton(
      key: key,
      title: title,
      onPressed: onPressed,
      isLoading: isLoading,
      variant: variant,
      icon: SvgPicture.asset(
        IconAssets.googleSvg,
        width: 22,
        height: 22,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isFilled = variant == SocialButtonVariant.filledLight;

    final Color bgColor = isFilled ? Colors.white : const Color(0x33011C13);
    final Color textColor = isFilled ? const Color(0xFF1F1F1F) : AppColors.textPrimary;
    final BorderSide borderSide = isFilled
        ? BorderSide.none
        : const BorderSide(color: Color(0x33109B67), width: 1.2);

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: bgColor,
          side: borderSide,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: isFilled ? 1 : 0,
        ),
        child: isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isFilled ? AppColors.primaryDark : AppColors.accentGold,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    icon!,
                    const SizedBox(width: 12),
                  ],
                  Flexible(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

