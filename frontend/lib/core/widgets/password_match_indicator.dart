import 'package:flutter/material.dart';
import '../../app/localization/app_strings_localized.dart';

class PasswordMatchIndicator extends StatelessWidget {
  final String password;
  final String confirmPassword;
  final LocalizedStrings localized;

  const PasswordMatchIndicator({
    super.key,
    required this.password,
    required this.confirmPassword,
    required this.localized,
  });

  @override
  Widget build(BuildContext context) {
    if (confirmPassword.isEmpty) {
      return const SizedBox.shrink();
    }

    final bool isMatch = password == confirmPassword && password.isNotEmpty;
    final Color color = isMatch ? const Color(0xFF26B079) : const Color(0xFFFF6B6B);
    final IconData icon = isMatch ? Icons.check_circle_outline_rounded : Icons.highlight_off_rounded;
    final String text = isMatch ? localized.passwordsMatch : localized.passwordsDoNotMatch;

    return Semantics(
      label: text,
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
