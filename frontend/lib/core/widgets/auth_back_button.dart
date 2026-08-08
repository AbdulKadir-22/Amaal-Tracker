import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class AuthBackButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isRtl;

  const AuthBackButton({
    super.key,
    required this.onPressed,
    this.isRtl = false,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
        color: AppColors.textPrimary,
        size: 18,
      ),
      style: IconButton.styleFrom(
        backgroundColor: const Color(0x3302291B),
        side: const BorderSide(color: Color(0x33E5C158)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
