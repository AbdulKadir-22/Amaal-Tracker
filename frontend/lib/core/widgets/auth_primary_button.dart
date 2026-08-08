import 'package:flutter/material.dart';
import 'app_button.dart';

class AuthPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  const AuthPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.icon = Icons.arrow_forward_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton.primary(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
      isFullWidth: true,
      height: 54.0,
    );
  }
}
