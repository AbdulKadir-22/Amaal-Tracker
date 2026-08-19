import 'package:flutter/material.dart';
import '../../app/localization/app_strings_localized.dart';
import '../../app/theme/app_colors.dart';

enum PasswordStrength { none, weak, fair, good, strong }

class PasswordStrengthIndicator extends StatelessWidget {
  final String password;
  final LocalizedStrings localized;

  const PasswordStrengthIndicator({
    super.key,
    required this.password,
    required this.localized,
  });

  PasswordStrength _calculateStrength(String pwd) {
    if (pwd.isEmpty) return PasswordStrength.none;
    if (pwd.length < 6) return PasswordStrength.weak;

    int score = 0;
    if (pwd.length >= 8) score++;
    if (pwd.contains(RegExp(r'[A-Z]'))) score++;
    if (pwd.contains(RegExp(r'[a-z]'))) score++;
    if (pwd.contains(RegExp(r'[0-9]'))) score++;
    if (pwd.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score++;

    if (score <= 2) return PasswordStrength.fair;
    if (score == 3 || score == 4) return PasswordStrength.good;
    return PasswordStrength.strong;
  }

  int _getFilledSegments(PasswordStrength strength) {
    switch (strength) {
      case PasswordStrength.none:
        return 0;
      case PasswordStrength.weak:
        return 1;
      case PasswordStrength.fair:
        return 2;
      case PasswordStrength.good:
        return 3;
      case PasswordStrength.strong:
        return 4;
    }
  }

  String _getStrengthText(PasswordStrength strength) {
    switch (strength) {
      case PasswordStrength.none:
        return '';
      case PasswordStrength.weak:
        return localized.passwordStrengthWeak;
      case PasswordStrength.fair:
        return localized.passwordStrengthFair;
      case PasswordStrength.good:
        return localized.passwordStrengthGood;
      case PasswordStrength.strong:
        return localized.passwordStrengthStrong;
    }
  }

  Color _getStrengthColor(PasswordStrength strength) {
    switch (strength) {
      case PasswordStrength.none:
        return Colors.transparent;
      case PasswordStrength.weak:
        return const Color(0xFFFF6B6B);
      case PasswordStrength.fair:
        return const Color(0xFFFFB03A);
      case PasswordStrength.good:
        return const Color(0xFF26B079);
      case PasswordStrength.strong:
        return const Color(0xFF10B981);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strength = _calculateStrength(password);
    final filledCount = _getFilledSegments(strength);
    final strengthColor = _getStrengthColor(strength);
    final strengthText = _getStrengthText(strength);

    return Semantics(
      label: '${localized.passwordStrengthLabel} $strengthText',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localized.passwordStrengthLabel,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (strengthText.isNotEmpty)
                Text(
                  strengthText,
                  style: TextStyle(
                    color: strengthColor,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(4, (index) {
              final isFilled = index < filledCount;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 4,
                  margin: EdgeInsets.only(
                    right: index < 3 ? 6.0 : 0.0,
                  ),
                  decoration: BoxDecoration(
                    color: isFilled ? strengthColor : const Color(0x33109B67),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
